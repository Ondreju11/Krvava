# Krvava hodina

Jednostránková registrační stránka pro akci **Krvavá hodina**. Je navržená jako čistý statický web, takže ji můžeš bez build procesu nasadit na GitHub Pages.

## Co je hotové

- minimalistická landing page v temném stylu s akcentem na Blood on the Clocktower
- formulář pro uložení `jméno + e-mail` do Supabase
- po naplnění kapacity 15 lidí se další zájemci přihlašují jako náhradníci
- veřejný klient se může jen přihlásit přes funkci `register_for_event`,
  tabulku nečte ani do ní přímo nezapisuje

## Soubory

- `index.html`: obsah stránky
- `full.html`: stará adresa stránky „plno“, přesměruje na `index.html`
- `styles.css`: vzhled
- `app.js`: Supabase klient a odeslání formuláře
- `supabase.sql`: SQL pro vytvoření tabulky a funkcí

## Nastavení Supabase

Aktuální termín je **20. 10. 2026 od 18:15**, kapacita **15 lidí**.
Registrace používají nový identifikátor `krvava-hodina-2026-10-20`.
Staré registrace zůstávají v databázi pod původním identifikátorem a nepočítají
se do nové kapacity. Stejný e-mail se může přihlásit na nový termín.

1. V Supabase otevři SQL Editor.
2. Spusť obsah souboru `supabase.sql`.
3. Zkontroluj, že se vytvořila tabulka `public.event_registrations`.
4. Registrace pak uvidíš v Table Editoru.

Skript je možné spustit i nad stávající databází; aktualizuje funkce a pravidla
v jedné transakci, nemaže registrace. Spusť jej před zveřejněním nové verze webu.
Původní termín poté již nepřijímá registrace.

Po aktualizaci ověř v SQL Editoru:

```sql
select public.get_event_registration_status('krvava-hodina-2026-10-20');
```

Výsledek má mít limit 15 a počet registrací jen pro říjnový termín.

## Náhradníci

Po obsazení 15 míst formulář zůstává, jen se z něj stane přihláška náhradníka.
Uživatel uvidí, že je přihlášený jako náhradník a že mu dáme e-mailem vědět,
až se uvolní místo. Počet náhradníků se veřejně nezobrazuje.

- Sloupec `status` v `event_registrations`: `registered` = má místo,
  `waitlist` = náhradník. Stav určuje databáze, ne prohlížeč.
- `created_at` nastavuje databáze ve chvíli zápisu, takže odpovídá skutečnému
  pořadí přihlášení.
- Pořadí uvidíš ve view `event_registration_order` (sloupec `poradi` se počítá
  zvlášť pro přihlášené a pro náhradníky):

```sql
select status, poradi, full_name, email, created_at
from public.event_registration_order
where event_slug = 'krvava-hodina-2026-10-20';
```

Když se někdo odhlásí, smaž jeho řádek a prvního náhradníka posuň mezi
přihlášené. Pak mu pošli e-mail:

```sql
update public.event_registrations
set status = 'registered'
where id = '<id prvního náhradníka>';
```

E-maily se posílají ručně. Po přihlášení web ukáže, že kdo nemůže dorazit, má
dát vědět na Facebooku nebo e-mailem (`signup-done-note` v `index.html`).

## Bowling

Složka `bowling/` je samostatná přihláška na bowling 11. 11. 2026
(identifikátor `bowling-2026-11-11`, kapacita 16), cílová adresa
`https://akce.psynaffuk.cz/bowling/` (v `Psyna_kalendar` jako `public/bowling`).
Používá stejnou tabulku jako Krvavá hodina. Po přihlášení ukáže QR Platbu
(180 Kč, zpráva „Jméno Příjmení - bowling“ bez diakritiky). Po naplnění
kapacity formulář zmizí a stránka odkáže na čekačku přes Instagram @misa._.pulp.

Kapacity všech akcí jsou ve funkci `event_registration_limit` v `supabase.sql`.
Seznam přihlášených:

```sql
select poradi, full_name, email, created_at
from public.event_registration_order
where event_slug = 'bowling-2026-11-11' and status = 'registered';
```

## Pubquiz pilotáž

Složka `pubquiz/` je dotazník pro pilotáž pubquizu, cílová adresa
`https://akce.psynaffuk.cz/pubquiz/` (v `Psyna_kalendar` jako `public/pubquiz`).
Respondent vyplní jméno, odpovědi (otevřené, ABCD, tipovačky) a ke každé otázce
volitelně obtížnost, „hádal/a jsem“, „nejasné zadání“ a komentář. Rozepsané
odpovědi se ukládají v prohlížeči a průběžně i do databáze (`save_quiz_draft`,
`submitted_at` je pak null), takže nezmizí ani bez odeslání.

Kolečko „admin“ vpravo nahoře otevře po zadání hesla přehled statistik, komentářů,
odpovědí a respondentů (`admin.js`, data z funkce `get_quiz_admin`). Heslo je
v databázi jen jako hash v tabulce `quiz_admin`. Nastavení je v komentáři
v `supabase.sql`.

Otázky i správné odpovědi jsou jen v databázi (identifikátor `pubquiz-pilot`),
stránka správné odpovědi nikdy nedostane. Změna otázek = jen SQL, web se znovu
nenasazuje. Výjimka jsou obrázky k otázkám: leží v `pubquiz/img` a v produkci
v `public/pubquiz/img`, `media_url` na ně odkazuje celou adresou.

Po odeslání respondent uvidí svoje odpovědi vedle správných (`get_quiz_results`,
jen k odeslanému vyplnění). Znění správné odpovědi je ve sloupci `display_answer`;
když chybí, ukáže se první varianta z `accepted`. Po doplnění chybějící odpovědi
přepiš i `display_answer`.

1. Jednou spusť `pubquiz/supabase.sql` (tabulky, funkce, přehledy).
2. Spusť `pubquiz/questions.sql` s otázkami. Formát je popsaný v hlavičce souboru.
   Když už k otázkám existují odpovědi, skript selže a nic nezmění. Testovací
   odeslání před ostrou pilotáží smažeš takto:

```sql
delete from public.quiz_submissions where quiz_slug = 'pubquiz-pilot';
```

Po spuštění pilotáže otázky už jen upravuj (`update public.quiz_questions ...`),
nemaž je.

Vyhodnocení (SQL Editor):

```sql
-- úspěšnost po otázkách, nejtěžší nahoře
select * from public.quiz_question_stats
where quiz_slug = 'pubquiz-pilot' order by uspesnost_pct nulls last;

-- neuznané odpovědi; správnou variantu přidej do accepted a přehledy se přepočítají
select * from public.quiz_unmatched_answers
where quiz_slug = 'pubquiz-pilot' order by question_no, pocet desc;

update public.quiz_questions
set accepted = accepted || array['Havel']
where quiz_slug = 'pubquiz-pilot' and question_no = 7;

-- jednotlivá odpověď ručně (true/false; null = automaticky)
update public.quiz_answers set correct_override = true where id = 123;

-- skóre a čas respondentů
select * from public.quiz_respondent_scores
where quiz_slug = 'pubquiz-pilot' order by spravne desc;
```

Otevřená odpověď se uzná, když po odstranění diakritiky, velikosti písmen
a interpunkce přesně odpovídá některé variantě v `accepted`. Tipovačka se uzná
v rozmezí `correct_number ± tolerance`. Sloupec `odchylka` v `quiz_answer_review`
ukazuje, o kolik se respondent spletl. Čas vyplňování se měří od první odpovědi
do odeslání, takže zahrnuje i případné přestávky.

Použitý frontend klíč je publishable key, což je pro veřejný frontend v pořádku. Bezpečnost stojí na právech v databázi: veřejnost smí jen volat dvě funkce. Nepoužívej ve frontendu service role key.

## GitHub Pages

Cílová adresa je `https://akce.psynaffuk.cz/krvava/`. Produkční soubory
`index.html`, `full.html`, `styles.css` a `app.js` jsou také v repozitáři
`Ondreju11/Psyna_kalendar` ve složce `public/krvava`. Nasazují se společně
s kalendářem jeho stávajícím workflow. DNS ani nastavení domény se nemění.
Při dalších úpravách aktualizuj i tuto produkční kopii.

Protože je to čistý statický web, stačí repozitář pushnout na GitHub a zapnout Pages nad rootem nebo nad branchí, kde tyto soubory leží.

Pokud bude projekt běžet pod adresou typu `https://uzivatel.github.io/repozitar/`, tahle verze funguje bez dalších úprav, protože používá relativní cesty k assetům.

## Poznámka k veřejnému formuláři

Tahle verze je vhodná pro jednoduchou akční registraci. Pokud bys později chtěl omezit spam nebo mít potvrzovací e-maily, další logický krok je přidat CAPTCHA a případně Supabase Edge Function.
