-- Otázky pubquiz pilotáže (pubquiz 8. 12.). Spouštěj celé, až po pubquiz/supabase.sql.
-- Smaže otázky kvízu a vloží je znovu. Když už k nim existují odpovědi,
-- mazání selže a nic se nezmění (ochrana dat). Viz README, sekce Pubquiz.
--
-- kind:  'open'     otevřená, accepted = uznávané varianty (velikost písmen,
--                   diakritika a interpunkce se ignorují)
--        'choice'   ABCD, options = možnosti v pořadí, accepted = správné písmeno
--        'estimate' tipovačka, correct_number = správně, tolerance = povolená odchylka
-- media_url: obrázek (zobrazí se) nebo audio/video (odkaz „Přehrát ukázku“).
--
-- Stav: rozpracované návrhy z dokumentu. 8 témat po 5 otázkách + tipovačka.
-- 'DOPLNIT' a correct_number 0 = odpověď zatím chybí.
begin;

delete from public.quiz_questions where quiz_slug = 'pubquiz-pilot';

insert into public.quiz_questions
  (quiz_slug, question_no, topic, kind, prompt, options, unit, accepted, correct_number, tolerance, media_url)
values
  -- 1. Aktuality
  ('pubquiz-pilot', 1, 'Aktuality', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 2, 'Aktuality', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 3, 'Aktuality', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 4, 'Aktuality', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 5, 'Aktuality', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  -- Do media_url patří obrázek s hodnocením od recenzentů (bude dodán).
  ('pubquiz-pilot', 6, 'Aktuality', 'estimate',
   'Profesionální recenzenti dali GTA VI na Metacritic 99 bodů ze 100. Kolik procent mu dali hráči?',
   null, '%', null, 0 /* DOPLNIT */, 5, null),

  -- 2. Psychologie: Emoce edition
  -- Bodování po 0,25 za emoci, vyhodnotit ručně (correct_override).
  ('pubquiz-pilot', 7, 'Psychologie: Emoce edition', 'open',
   'Vyjmenujte aspoň 2 ze 4 nových emocí, které přibyly ve filmu V hlavě 2.',
   null, null, array['úzkost, závist, nuda, trapnost'], null, null, null),
  ('pubquiz-pilot', 8, 'Psychologie: Emoce edition', 'open',
   'Otázka se doplní (návrh: obraz, který inspiroval emotikonu).', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 9, 'Psychologie: Emoce edition', 'open',
   'Otázka se doplní (návrh: výrazné znechucení a souvislost s paranoiou).', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 10, 'Psychologie: Emoce edition', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 11, 'Psychologie: Emoce edition', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 12, 'Psychologie: Emoce edition', 'estimate', 'Tipovačka se doplní.', null, null, null, 0, 0, null),

  -- 3. KPS
  ('pubquiz-pilot', 13, 'KPS', 'open',
   'Celetná dostala jméno podle něčeho, co se tu ve středověku peklo. Podle čeho?',
   null, null, array['calty', 'calta', 'caltů', 'pletené housky', 'pletená houska'], null, null, null),
  ('pubquiz-pilot', 14, 'KPS', 'open',
   'V jaké obci se každoročně pořádá Kognitivní škola?',
   null, null, array['Malá Skála'], null, null, null),
  ('pubquiz-pilot', 15, 'KPS', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 16, 'KPS', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 17, 'KPS', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 18, 'KPS', 'estimate', 'Kolik schodišť je v Celetné?', null, null, null, 0 /* DOPLNIT */, 0, null),

  -- 4. AI (garant Ondra; nápad na formát: hudba)
  -- Písnička ze Suna; přehrávač ukazuje její název, ten v Sunu nastavit neutrální.
  ('pubquiz-pilot', 19, 'AI', 'open', 'Otázka se doplní (ukázka písně vytvořené AI).', null, null, array['DOPLNIT'], null, null,
   'https://suno.com/embed/5d91c1f1-3f18-49b9-a79e-a460b7e3d48c'),
  ('pubquiz-pilot', 20, 'AI', 'open', 'Otázka se doplní (ukázka písně vytvořené AI).', null, null, array['DOPLNIT'], null, null,
   'https://suno.com/embed/91a61cdb-87b5-40c0-b94d-2034dce8912d'),
  ('pubquiz-pilot', 21, 'AI', 'open', 'Otázka se doplní (ukázka písně vytvořené AI).', null, null, array['DOPLNIT'], null, null,
   'https://suno.com/embed/842d7038-95c9-4f5d-9739-e2981928a081'),
  ('pubquiz-pilot', 22, 'AI', 'open', 'Otázka se doplní (ukázka písně vytvořené AI).', null, null, array['DOPLNIT'], null, null,
   'https://suno.com/embed/8d548b83-ea80-4273-8565-e68198123e80'),
  ('pubquiz-pilot', 23, 'AI', 'open', 'Otázka se doplní (ukázka písně vytvořené AI).', null, null, array['DOPLNIT'], null, null,
   'https://suno.com/embed/1318559e-c805-4aa9-be97-c56ed7e419df'),
  ('pubquiz-pilot', 24, 'AI', 'estimate', 'Tipovačka se doplní.', null, null, null, 0, 0, null),

  -- 5. Krillion (garant Martin). Bodování podle vzácnosti odpovědi,
  -- do accepted patří všechny platné odpovědi; rozložení ukáže quiz_answer_review.
  ('pubquiz-pilot', 25, 'Krillion', 'open', 'Uveďte zemi, ve které je francouzština úředním jazykem.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 26, 'Krillion', 'open', 'Uveďte zemi, která byla kolonizována Španělskem nebo Portugalskem.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 27, 'Krillion', 'open', 'Uveďte chemický prvek, z něhož se skládá lidské tělo.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 28, 'Krillion', 'open', 'Uveďte zemi, ve které alespoň 50 % obyvatel mluví anglicky.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 29, 'Krillion', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 30, 'Krillion', 'estimate', 'Tipovačka se doplní.', null, null, null, 0, 0, null),

  -- 6. Vánoce
  ('pubquiz-pilot', 31, 'Vánoce', 'open',
   'Který režisér uvádí v polovině prosince, těsně před Vánoci, do kin třetí Dunu?',
   null, null, array['Denis Villeneuve', 'Villeneuve'], null, null, null),
  ('pubquiz-pilot', 32, 'Vánoce', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 33, 'Vánoce', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 34, 'Vánoce', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 35, 'Vánoce', 'open', 'Otázka se doplní.', null, null, array['DOPLNIT'], null, null, null),
  -- Návrh z brainstormu volných témat.
  ('pubquiz-pilot', 36, 'Vánoce', 'estimate',
   'Kolik procent celoročního prodeje kaprů připadá na prosinec?', null, '%', null, 80, 10, null),

  -- 7. Schody (garant Bára)
  ('pubquiz-pilot', 37, 'Schody', 'open',
   'Jakou přezdívku mají schody v newyorském Bronxu, známé také jako Shakespeare Steps, které proslavil film z roku 2019?',
   null, null, array['Joker Stairs', 'Jokerovy schody', 'Joker schody', 'Joker steps'], null, null, null),
  -- Ukázku písně doplnit do media_url, bez ní je otázka moc snadná.
  ('pubquiz-pilot', 38, 'Schody', 'open',
   'Poznejte a napište název slovenské písně Richarda Müllera a skupiny Banket.',
   null, null, array['Po schodoch', 'Po schodech'], null, null, null),
  ('pubquiz-pilot', 39, 'Schody', 'open',
   'Kde se nachází slavné barokní schodiště Španělské schody?',
   null, null, array['Řím', 'v Římě', 'Rome', 'Roma'], null, null, null),
  ('pubquiz-pilot', 40, 'Schody', 'open',
   'Na kterém schodu má podle filmu Vesničko má středisková pivo ideální teplotu?',
   null, null, array['7', 'na 7', 'sedmém', 'na sedmém', 'sedmý', 'na sedmý'], null, null, null),
  ('pubquiz-pilot', 41, 'Schody', 'open',
   'Kdo je autorem této písně?',
   null, null, array['Uhlíř', 'Jaroslav Uhlíř'], null, null, 'https://www.youtube.com/watch?v=ZZxL9IdOr3w'),
  ('pubquiz-pilot', 42, 'Schody', 'estimate',
   'Kolik schodišť mají Bradavice v Harrym Potterovi?', null, null, null, 142, 10, null),

  -- 8. Kulturní dědictví (garant Marek)
  ('pubquiz-pilot', 43, 'Kulturní dědictví', 'choice',
   'Co z následujícího bylo v minulosti skutečnou profesí?',
   array['Čistič paruk', 'Plačka na pohřbech', 'Profesionální posluchač zvonů', 'Královský ochutnávač knih'],
   null, array['DOPLNIT'], null, null, null),
  -- Garant chce znění ještě upravit, původ je složitější. Rumunsko je zatím jen předběžně.
  ('pubquiz-pilot', 44, 'Kulturní dědictví', 'choice',
   'Na území jakého dnešního státu má původ známá pochoutka hojně prodávaná nejen v centru Prahy?',
   array['Česká republika', 'Rakousko', 'Rumunsko', 'Turecko'], null, array['C'], null, null, null),
  ('pubquiz-pilot', 45, 'Kulturní dědictví', 'open',
   'Kdo je považován za zakladatele českého obloženého chlebíčku?',
   null, null, array['Jan Paukert', 'Paukert'], null, null, null),
  ('pubquiz-pilot', 46, 'Kulturní dědictví', 'choice',
   'Která z následujících věcí je původem český vynález?',
   array['Kostka cukru', 'Papírový kapesník', 'Zápalky', 'Kuličkové pero'], null, array['A'], null, null, null),
  ('pubquiz-pilot', 47, 'Kulturní dědictví', 'open',
   'Jak se jmenuje instituce působící v Česku, jejímž posláním je podpora znalosti německého jazyka v zahraničí, rozvoj mezinárodní kulturní spolupráce a zprostředkování aktuálního obrazu Německa?',
   null, null, array['Goethe-Institut', 'Goethe Institut', 'Goetheho institut', 'Goethe'], null, null, null),
  ('pubquiz-pilot', 48, 'Kulturní dědictví', 'estimate',
   'Kolik % uživatelského hodnocení má film „Dědictví aneb Kurvahošigutntág“ na ČSFD?',
   null, '%', null, 0 /* DOPLNIT k datu konání */, 3, null);

commit;
