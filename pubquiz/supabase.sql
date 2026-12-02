-- Pubquiz pilotáž: otázky, odeslané odpovědi a vyhodnocení.
-- Spouštěj celý skript. Jde spustit opakovaně, data nemaže.
-- Samotné otázky jsou v pubquiz/questions.sql.
begin;

create extension if not exists unaccent with schema extensions;

-- Otázky včetně správných odpovědí. Veřejnost je čte jen přes get_quiz_questions,
-- která správné odpovědi nevrací.
create table if not exists public.quiz_questions (
  quiz_slug text not null,
  question_no integer not null check (question_no > 0),
  topic text not null,
  kind text not null check (kind in ('open', 'choice', 'estimate')),
  prompt text not null,
  options text[],          -- choice: možnosti v pořadí A, B, C, D
  unit text,               -- estimate: jednotka za políčkem (volitelné)
  accepted text[],         -- open: uznávané varianty; choice: správné písmeno
  correct_number numeric,  -- estimate: správná hodnota
  tolerance numeric,       -- estimate: povolená odchylka (+/-)
  primary key (quiz_slug, question_no),
  constraint quiz_questions_answer_key check (
    (kind = 'estimate' and correct_number is not null)
    or (kind in ('open', 'choice') and cardinality(accepted) > 0)
  ),
  constraint quiz_questions_choice_options check (
    kind <> 'choice' or cardinality(options) between 2 and 8
  )
);

-- Obrázek (zobrazí se ve stránce) nebo audio/video (zobrazí se jako odkaz).
alter table public.quiz_questions add column if not exists media_url text;

create table if not exists public.quiz_submissions (
  id uuid primary key,  -- generuje prohlížeč, opakované odeslání tak nevytvoří duplikát
  quiz_slug text not null,
  respondent_name text not null check (char_length(respondent_name) between 1 and 80),
  duration_seconds integer,
  created_at timestamptz not null default now()
);

create table if not exists public.quiz_answers (
  id bigint generated always as identity primary key,
  submission_id uuid not null references public.quiz_submissions (id) on delete cascade,
  quiz_slug text not null,
  question_no integer not null,
  answer text check (char_length(answer) <= 500),
  difficulty smallint check (difficulty between 1 and 3),  -- 1 lehká, 2 střední, 3 těžká
  guessed boolean not null default false,
  unclear boolean not null default false,
  comment text check (char_length(comment) <= 1000),
  correct_override boolean,  -- ruční přehodnocení; null = platí automatické vyhodnocení
  -- Otázku nejde smazat, dokud na ni existují odpovědi.
  foreign key (quiz_slug, question_no) references public.quiz_questions (quiz_slug, question_no),
  unique (submission_id, question_no)
);

-- "Václav  Havel!" -> "vaclav havel"
create or replace function public.quiz_normalize(value text)
returns text
language sql
stable
set search_path = public, extensions, pg_catalog
as $$
  select btrim(regexp_replace(lower(extensions.unaccent(coalesce(value, ''))), '[^a-z0-9]+', ' ', 'g'));
$$;

-- "1 200,5" -> 1200.5, cokoli jiného -> null
create or replace function public.quiz_parse_number(value text)
returns numeric
language sql
immutable
set search_path = pg_catalog
as $$
  select case
    when replace(regexp_replace(coalesce(value, ''), '\s', '', 'g'), ',', '.') ~ '^-?[0-9]+(\.[0-9]+)?$'
      then replace(regexp_replace(value, '\s', '', 'g'), ',', '.')::numeric
  end;
$$;

-- Otázky pro stránku, bez správných odpovědí.
create or replace function public.get_quiz_questions(target_quiz_slug text)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_catalog
as $$
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'no', question_no,
        'topic', topic,
        'kind', kind,
        'prompt', prompt,
        'options', options,
        'unit', unit,
        'media', media_url
      )
      order by question_no
    ),
    '[]'::jsonb
  )
  from public.quiz_questions
  where quiz_slug = target_quiz_slug;
$$;

-- Jediný zápis pro frontend. Vrací 'saved', nebo 'duplicate', když stejné
-- odeslání (stejné submission_id) už v databázi je.
create or replace function public.submit_quiz(
  submission_id uuid,
  target_quiz_slug text,
  respondent_name text,
  duration_seconds integer,
  answers jsonb
)
returns text
language plpgsql
security definer
set search_path = public, pg_catalog
as $$
declare
  inserted_count integer;
begin
  if not exists (select 1 from public.quiz_questions where quiz_slug = target_quiz_slug) then
    raise exception using errcode = 'P0001', message = 'QUIZ_NOT_AVAILABLE';
  end if;

  if jsonb_typeof(submit_quiz.answers) is distinct from 'array'
     or jsonb_array_length(submit_quiz.answers) > 200 then
    raise exception using errcode = 'P0001', message = 'INVALID_ANSWERS';
  end if;

  insert into public.quiz_submissions (id, quiz_slug, respondent_name, duration_seconds)
  values (
    submit_quiz.submission_id,
    target_quiz_slug,
    btrim(submit_quiz.respondent_name),
    least(greatest(submit_quiz.duration_seconds, 0), 86400)
  )
  on conflict (id) do nothing;

  get diagnostics inserted_count = row_count;
  if inserted_count = 0 then
    return 'duplicate';
  end if;

  insert into public.quiz_answers
    (submission_id, quiz_slug, question_no, answer, difficulty, guessed, unclear, comment)
  select
    submit_quiz.submission_id,
    target_quiz_slug,
    a.no,
    nullif(btrim(a.answer), ''),
    a.difficulty,
    coalesce(a.guessed, false),
    coalesce(a.unclear, false),
    nullif(btrim(a.comment), '')
  from jsonb_to_recordset(submit_quiz.answers)
    as a(no integer, answer text, difficulty smallint, guessed boolean, unclear boolean, comment text);

  return 'saved';
end;
$$;

-- Každá odpověď s automatickým vyhodnocením. Vyhodnocuje se při každém dotazu,
-- takže po doplnění varianty do quiz_questions.accepted se výsledky hned přepočítají.
create or replace view public.quiz_answer_review
with (security_invoker = true)
as
select
  a.id,
  a.quiz_slug,
  a.question_no,
  q.topic,
  q.kind,
  q.prompt,
  s.respondent_name,
  a.answer,
  case when q.kind = 'estimate' then q.correct_number::text else array_to_string(q.accepted, ' | ') end
    as spravne,
  coalesce(
    case
      when a.answer is null then false
      when q.kind = 'open' then
        public.quiz_normalize(a.answer) in (select public.quiz_normalize(x) from unnest(q.accepted) x)
      when q.kind = 'choice' then
        upper(a.answer) in (select upper(btrim(x)) from unnest(q.accepted) x)
      when q.kind = 'estimate' then
        abs(public.quiz_parse_number(a.answer) - q.correct_number) <= coalesce(q.tolerance, 0)
    end,
    false
  ) as auto_correct,
  a.correct_override,
  case when q.kind = 'estimate' then public.quiz_parse_number(a.answer) - q.correct_number end
    as odchylka,
  a.difficulty,
  a.guessed,
  a.unclear,
  a.comment,
  a.submission_id,
  s.created_at
from public.quiz_answers a
join public.quiz_questions q using (quiz_slug, question_no)
join public.quiz_submissions s on s.id = a.submission_id;

-- Přehled po otázkách: úspěšnost, nejasnost, hádání, obtížnost, komentáře.
create or replace view public.quiz_question_stats
with (security_invoker = true)
as
with r as (
  select *, coalesce(correct_override, auto_correct) as is_correct
  from public.quiz_answer_review
)
select
  q.quiz_slug,
  q.question_no,
  q.topic,
  q.kind,
  q.prompt,
  count(r.id) as respondentu,
  count(r.answer) as vyplneno,
  count(*) filter (where r.is_correct) as spravne,
  round(100.0 * count(*) filter (where r.is_correct) / nullif(count(r.id), 0)) as uspesnost_pct,
  count(*) filter (where r.unclear) as nejasne,
  count(*) filter (where r.guessed) as hadano,
  count(*) filter (where r.guessed and r.is_correct) as hadano_spravne,
  round(avg(r.difficulty), 2) as obtiznost_prumer,
  percentile_cont(0.5) within group (order by abs(r.odchylka)) as median_odchylky,
  string_agg(r.respondent_name || ': ' || r.comment, E'\n') filter (where r.comment is not null)
    as komentare
from public.quiz_questions q
left join r using (quiz_slug, question_no)
group by q.quiz_slug, q.question_no, q.topic, q.kind, q.prompt;

-- Neuznané odpovědi seskupené podle znění, pro rychlou ruční kontrolu.
create or replace view public.quiz_unmatched_answers
with (security_invoker = true)
as
select
  quiz_slug,
  question_no,
  prompt,
  spravne,
  public.quiz_normalize(answer) as odpoved,
  count(*) as pocet
from public.quiz_answer_review
where answer is not null
  and kind <> 'estimate'
  and not coalesce(correct_override, auto_correct)
group by quiz_slug, question_no, prompt, spravne, public.quiz_normalize(answer);

-- Skóre a čas jednotlivých respondentů.
create or replace view public.quiz_respondent_scores
with (security_invoker = true)
as
select
  r.quiz_slug,
  s.respondent_name,
  count(*) filter (where coalesce(r.correct_override, r.auto_correct)) as spravne,
  count(r.answer) as vyplneno,
  count(*) as otazek,
  round(s.duration_seconds / 60.0, 1) as minut,
  s.created_at,
  s.id as submission_id
from public.quiz_answer_review r
join public.quiz_submissions s on s.id = r.submission_id
group by r.quiz_slug, s.id, s.respondent_name, s.duration_seconds, s.created_at;

alter table public.quiz_questions enable row level security;
alter table public.quiz_submissions enable row level security;
alter table public.quiz_answers enable row level security;

-- Veřejnost smí jen načíst otázky (bez odpovědí) a odeslat vyplněný kvíz.
revoke all on table public.quiz_questions, public.quiz_submissions, public.quiz_answers
  from anon, authenticated;
revoke all on table public.quiz_answer_review, public.quiz_question_stats,
  public.quiz_unmatched_answers, public.quiz_respondent_scores
  from anon, authenticated;
revoke all on function public.get_quiz_questions(text) from public;
grant execute on function public.get_quiz_questions(text) to anon, authenticated;
revoke all on function public.submit_quiz(uuid, text, text, integer, jsonb) from public;
grant execute on function public.submit_quiz(uuid, text, text, integer, jsonb) to anon, authenticated;

commit;
