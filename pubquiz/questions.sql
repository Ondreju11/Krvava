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
-- Tipovačky na kvízu vyhrává nejbližší odpověď; v pilotu se jen tipuje, proto
-- tolerance null a odchylku ukáže quiz_answer_review.
-- Dílčí body (0,25 / 0,5) a popisné odpovědi se hodnotí ručně (correct_override).
-- 'DOPLNIT' a correct_number 0 = odpověď zatím chybí.
begin;

delete from public.quiz_questions where quiz_slug = 'pubquiz-pilot';

insert into public.quiz_questions
  (quiz_slug, question_no, topic, kind, prompt, options, unit, accepted, correct_number, tolerance, media_url)
values
  -- 1. Aktuality
  -- Popisná odpověď, hodnotit ručně.
  ('pubquiz-pilot', 1, 'Aktuality', 'open',
   'Řada zpravodajských médií minulý týden informovala o neobvyklém pochybení plzeňské lékařky, která obdržela důtku od České lékařské komory. Za co tento trest dostala?',
   null, null, array['prohlásila ženu za mrtvou', 'prohlásila živou ženu za mrtvou', 'živou ženu prohlásila za mrtvou', 'prohlásila živého člověka za mrtvého'], null, null, null),
  ('pubquiz-pilot', 2, 'Aktuality', 'open',
   'Jak se jmenuje společnost, jež je hlavním vývojářem dlouho očekávané GTA VI?',
   null, null, array['Rockstar Games', 'Rockstar', 'Rockstar North'], null, null, null),
  -- Popisná odpověď, hodnotit ručně.
  ('pubquiz-pilot', 3, 'Aktuality', 'open',
   'Jak se u příležitosti finále televizní show Zrádci proměnilo 2. prosince pražské panorama?',
   null, null, array['Žižkovská televizní věž svítila zeleným paprskem', 'Žižkovská věž svítila zeleně', 'zelený paprsek z Žižkovské věže', 'zelený paprsek', 'věž svítila zeleně'], null, null, null),
  ('pubquiz-pilot', 4, 'Aktuality', 'open',
   'Minulý víkend (5.–6. 12.) se v kongresovém centru O2 universum konalo mistrovství světa v jakém sportu?',
   null, null, array['nohejbal', 'v nohejbale', 'mužský nohejbal', 'v mužském nohejbale'], null, null, null),
  -- Popisná odpověď, hodnotit ručně.
  ('pubquiz-pilot', 5, 'Aktuality', 'open',
   'Titulek Týdeníku policie začínal: „Muž v Olomouci přepadl poštu. Když nedostal peníze, …“ Doplňte, jaké mělo přepadení pokračování.',
   null, null, array['trval na tom aby na něj zavolali policii', 'chtěl aby na něj zavolali policii', 'chtěl aby zavolali policii', 'nechal na sebe zavolat policii'], null, null, null),
  -- Uživatelské skóre na Metacritic 5,7/10 (130 494 hodnocení, snímek z dokumentu). K datu kvízu ověřit.
  ('pubquiz-pilot', 6, 'Aktuality', 'estimate',
   'Profesionální recenzenti dali GTA VI na Metacritic 99 bodů ze 100. Kolik bodů ze 100 mu dali hráči?',
   null, 'bodů', null, 57, null, 'https://akce.psynaffuk.cz/pubquiz/img/gta-metacritic.png'),

  -- 2. Psychologie: Emoce edition
  -- 0,25 bodu za emoci, hodnotit ručně.
  ('pubquiz-pilot', 7, 'Psychologie: Emoce edition', 'open',
   'Jaké nové emoce přibyly ve filmu V hlavě 2? (Za každou emoci 0,25 bodu.)',
   null, null, array['úzkost, závist, nuda, trapnost'], null, null, null),
  ('pubquiz-pilot', 8, 'Psychologie: Emoce edition', 'open',
   'Jak se nazývá fenomén charakterizovaný sníženou schopností pociťovat, identifikovat a popsat vlastní emoce?',
   null, null, array['alexithymie', 'alexitymie', 'alexithymia', 'alexitymia'], null, null, null),
  ('pubquiz-pilot', 9, 'Psychologie: Emoce edition', 'open',
   'Jak je někdy česky nazývána stresová kardiomyopatie?',
   null, null, array['syndrom zlomeného srdce', 'zlomené srdce'], null, null, null),
  ('pubquiz-pilot', 10, 'Psychologie: Emoce edition', 'open',
   'Která emoce je podle tradiční čínské medicíny spojována s ledvinami?',
   null, null, array['strach'], null, null, null),
  ('pubquiz-pilot', 11, 'Psychologie: Emoce edition', 'open',
   'V digitální komunikaci emoce nezřídka vyjadřujeme pomocí emotikon. Jaký obraz byl inspirací ke vzniku jedné takové emotikony?',
   null, null, array['Výkřik', 'Munchův Výkřik', 'Výkřik od Muncha', 'The Scream', 'Skrik'], null, null, null),
  ('pubquiz-pilot', 12, 'Psychologie: Emoce edition', 'estimate',
   'Kolik máme mimických svalů?', null, null, null, 43, null, null),

  -- 3. KPS. Výjimečně 6 otázek a 2 tipovačky, v pilotu se uvidí, co vyřadit.
  ('pubquiz-pilot', 13, 'KPS (kdo není z KPS, může přeskočit)', 'open',
   'Celetná dostala jméno podle calt, což je výraz známý ve středověku. S jakým řemeslem si ho můžete spojit?',
   null, null, array['pekařství', 'pečení', 'pekař', 'pekaři', 'pečivo', 'pekárna', 'pečení chleba'], null, null, null),
  ('pubquiz-pilot', 14, 'KPS (kdo není z KPS, může přeskočit)', 'open',
   'V jaké obci se každoročně pořádá Kognitivní škola?',
   null, null, array['Malá Skála'], null, null, null),
  ('pubquiz-pilot', 15, 'KPS (kdo není z KPS, může přeskočit)', 'open',
   'Kdo je aktuální šéfredaktor Počitku?',
   null, null, array['Theodor Brož', 'Teodor Brož', 'Brož'], null, null, null),
  ('pubquiz-pilot', 16, 'KPS (kdo není z KPS, může přeskočit)', 'open',
   'V jaké místnosti sedí Hradcová?',
   null, null, array['DOPLNIT'], null, null, null),
  -- V domě Celetná 15 jsou Steel Art Museum (Galerie ocelových figurín) a Lumia Gallery.
  ('pubquiz-pilot', 17, 'KPS (kdo není z KPS, může přeskočit)', 'open',
   'Jmenujte muzeum nebo galerii v domě Celetná 15, kousek od katedry.',
   null, null, array['Steel Art Museum', 'Steel Art', 'Galerie ocelových figurín', 'Muzeum ocelových figurín', 'Lumia Gallery', 'Lumia'], null, null, null),
  ('pubquiz-pilot', 18, 'KPS (kdo není z KPS, může přeskočit)', 'open',
   'Kdo bude na KPS novým profesorem?',
   null, null, array['DOPLNIT'], null, null, null),
  ('pubquiz-pilot', 19, 'KPS (kdo není z KPS, může přeskočit)', 'estimate',
   'Kolik schodišť je v Celetné?', null, null, null, 0 /* DOPLNIT */, null, null),
  -- Samostatná katedra 1951, Psychologický ústav, který jí předcházel, 1921.
  ('pubquiz-pilot', 20, 'KPS (kdo není z KPS, může přeskočit)', 'estimate',
   'Ve kterém roce vznikla na FF UK samostatná Katedra psychologie?', null, null, null, 1951, null, null),

  -- 4. AI. Přesný překlad textu, zhudebněný v Sunu. Názvy skladeb v Sunu jsou jen čísla.
  -- Interpret i název po 0,5 bodu; jen jedno z toho hodnotit ručně.
  ('pubquiz-pilot', 21, 'AI', 'open',
   'Text známé anglické písně jsme doslova přeložili do češtiny a umělá inteligence (Suno) ho nově zhudebnila. Poznejte původní píseň: napište interpreta a název (0,5 bodu za každé).',
   null, null, array['Toto Africa', 'Africa Toto'], null, null,
   'https://suno.com/embed/5d91c1f1-3f18-49b9-a79e-a460b7e3d48c'),
  ('pubquiz-pilot', 22, 'AI', 'open',
   'Text známé anglické písně jsme doslova přeložili do češtiny a umělá inteligence (Suno) ho nově zhudebnila. Poznejte původní píseň: napište interpreta a název (0,5 bodu za každé).',
   null, null, array['Rick Astley Never Gonna Give You Up', 'Never Gonna Give You Up Rick Astley'], null, null,
   'https://suno.com/embed/91a61cdb-87b5-40c0-b94d-2034dce8912d'),
  ('pubquiz-pilot', 23, 'AI', 'open',
   'Text známé anglické písně jsme doslova přeložili do češtiny a umělá inteligence (Suno) ho nově zhudebnila. Poznejte původní píseň: napište interpreta a název (0,5 bodu za každé).',
   null, null, array['Queen Bohemian Rhapsody', 'Bohemian Rhapsody Queen'], null, null,
   'https://suno.com/embed/842d7038-95c9-4f5d-9739-e2981928a081'),
  ('pubquiz-pilot', 24, 'AI', 'open',
   'Text známé anglické písně jsme doslova přeložili do češtiny a umělá inteligence (Suno) ho nově zhudebnila. Poznejte původní píseň: napište interpreta a název (0,5 bodu za každé).',
   null, null, array['Adele Someone Like You', 'Someone Like You Adele'], null, null,
   'https://suno.com/embed/8d548b83-ea80-4273-8565-e68198123e80'),
  ('pubquiz-pilot', 25, 'AI', 'open',
   'Text známé anglické písně jsme doslova přeložili do češtiny a umělá inteligence (Suno) ho nově zhudebnila. Poznejte původní píseň: napište interpreta a název (0,5 bodu za každé).',
   null, null, array['Linkin Park Numb', 'Numb Linkin Park'], null, null,
   'https://suno.com/embed/1318559e-c805-4aa9-be97-c56ed7e419df'),
  -- Deezer + Ipsos, listopad 2025: slepý test, dvě AI skladby a jedna od člověka.
  ('pubquiz-pilot', 26, 'AI', 'estimate',
   'V průzkumu Deezeru a Ipsosu (9 000 lidí v 8 zemích) lidé poslouchali tři skladby a měli poznat, které jsou od AI. Kolik procent to nedokázalo?',
   null, '%', null, 97, null, null),

  -- 5. Krillion. Boduje se vzácnost odpovědi podle rozložení z Krillionu (má Martin),
  -- hodnotí se ručně; 'RUČNĚ' se schválně s žádnou odpovědí neshoduje.
  -- V závorce počet uznávaných odpovědí v Krillionu.
  ('pubquiz-pilot', 27, 'Krillion (čím vzácnější správná odpověď, tím víc bodů)', 'open',
   'Jmenujte město, které má více obyvatel než hlavní město jeho země.', null, null, array['RUČNĚ'], null, null, null), -- 321
  ('pubquiz-pilot', 28, 'Krillion (čím vzácnější správná odpověď, tím víc bodů)', 'open',
   'Jmenujte žijící zvíře, které se pohybuje po dvou nohou a neumí létat.', null, null, array['RUČNĚ'], null, null, null), -- 340
  ('pubquiz-pilot', 29, 'Krillion (čím vzácnější správná odpověď, tím víc bodů)', 'open',
   'Jmenujte jeden z chemických prvků, které tvoří lidské tělo.', null, null, array['RUČNĚ'], null, null, null), -- 66
  ('pubquiz-pilot', 30, 'Krillion (čím vzácnější správná odpověď, tím víc bodů)', 'open',
   'Jmenujte film od studia Pixar, DreamWorks Animation, Illumination, Disney Animation, Sony Pictures Animation nebo Blue Sky Studios.', null, null, array['RUČNĚ'], null, null, null), -- 292
  ('pubquiz-pilot', 31, 'Krillion (čím vzácnější správná odpověď, tím víc bodů)', 'open',
   'Jmenujte sport, ve kterém je dovoleno kopat do míče.', null, null, array['RUČNĚ'], null, null, null), -- 536
  ('pubquiz-pilot', 32, 'Krillion (čím vzácnější správná odpověď, tím víc bodů)', 'estimate',
   'Otázka s dosud největším počtem různých správných odpovědí v Krillionu je „Jmenuj album od umělce s alespoň 1 milionem měsíčních posluchačů na Spotify“. Kolik má správných odpovědí?',
   null, null, null, 195234, null, null),

  -- 6. Vánoce
  ('pubquiz-pilot', 33, 'Vánoce', 'open',
   'Který režisér uvádí v polovině prosince, těsně před Vánoci, do kin třetí Dunu?',
   null, null, array['Denis Villeneuve', 'Villeneuve'], null, null, null),
  -- Sandra Flemrová, reklama z roku 2003, bylo jí 3 roky -> letos asi 26 (dokument uvádí 27). Uznává se 25–28.
  ('pubquiz-pilot', 34, 'Vánoce', 'open',
   'Kolik let je letos holčičce z vánoční reklamy na Kofolu?',
   null, null, array['25', '26', '27', '28', '25 let', '26 let', '27 let', '28 let'], null, null, null),
  ('pubquiz-pilot', 35, 'Vánoce', 'open',
   'Kdo hrál Grinche ve stejnojmenném filmu z roku 2000?',
   null, null, array['Jim Carrey', 'Carrey', 'Jim Carey', 'Carey'], null, null, 'https://akce.psynaffuk.cz/pubquiz/img/grinch.jpg'),
  ('pubquiz-pilot', 36, 'Vánoce', 'open',
   'Co se typicky jí na Vánoce v Japonsku?',
   null, null, array['KFC', 'Kentucky Fried Chicken', 'Kentucky', 'kuře z KFC', 'smažené kuře z KFC', 'smažené kuře'], null, null, null),
  -- Zdroje se shodují, že smažený kapr přišel z Vídně; masově až po 2. světové válce.
  ('pubquiz-pilot', 37, 'Vánoce', 'open',
   'Smažený kapr se v českých domácnostech rozšířil až ve 20. století. Z jakého evropského hlavního města jsme tento zvyk převzali?',
   null, null, array['Vídeň', 'z Vídně', 'Wien', 'Vienna'], null, null, null),
  -- Muzeum Jindřichohradecka: 1398 figurek a předmětů, 133 pohyblivých.
  ('pubquiz-pilot', 38, 'Vánoce', 'estimate',
   'Krýzovy jesličky v Jindřichově Hradci jsou největší lidový mechanický betlém světa. Tomáš Krýza na nich pracoval 60 let. Kolik mají figurek lidí, zvířat a předmětů? (133 z nich se pohybuje.)',
   null, null, null, 1398, null, null),

  -- 7. Schody
  ('pubquiz-pilot', 39, 'Schody', 'open',
   'Jak se jinak přezdívá schodům v newyorském Bronxu, známým také jako Shakespeare Steps, které se proslavily díky scéně ze slavného filmu z roku 2019?',
   null, null, array['Joker Stairs', 'Joker Steps', 'Jokerovy schody', 'Joker schody', 'Jokerovo schodiště', 'schody z Jokera', 'Joker'], null, null,
   'https://akce.psynaffuk.cz/pubquiz/img/joker-stairs.jpg'),
  -- Jen zpěvák nebo jen kapela hodnotit ručně.
  ('pubquiz-pilot', 40, 'Schody', 'open',
   'Kdo je interpretem slovenské písně Po schodoch? (Hledáme zpěváka a kapelu.)',
   null, null, array['Richard Müller a Banket', 'Richard Müller a skupina Banket', 'Richard Müller Banket', 'Müller a Banket', 'Banket a Richard Müller', 'Banket Richard Müller'], null, null, null),
  ('pubquiz-pilot', 41, 'Schody', 'open',
   'V jakém městě se nachází slavné barokní schodiště Španělské schody?',
   null, null, array['Řím', 'v Římě', 'Rome', 'Roma'], null, null, null),
  ('pubquiz-pilot', 42, 'Schody', 'open',
   'Na jakém schodu má podle legendárního filmu Vesničko má středisková pivo ideální teplotu?',
   null, null, array['7', 'na 7', 'sedmý', 'na sedmý', 'sedmém', 'na sedmém', '7 schod', 'na 7 schodu', 'sedmý schod', 'na sedmém schodu'], null, null, null),
  -- Píseň Hospoda, autoři Jaroslav Uhlíř a Zdeněk Svěrák. Na bod jsou potřeba oba.
  ('pubquiz-pilot', 43, 'Schody', 'open',
   'Jaká dvojice je autorem této písně?',
   null, null, array['Uhlíř a Svěrák', 'Svěrák a Uhlíř', 'Jaroslav Uhlíř a Zdeněk Svěrák', 'Zdeněk Svěrák a Jaroslav Uhlíř', 'Uhlíř Svěrák', 'Svěrák Uhlíř'], null, null,
   'https://www.youtube.com/watch?v=ZZxL9IdOr3w'),
  -- Harry Potter a Kámen mudrců, 8. kapitola.
  ('pubquiz-pilot', 44, 'Schody', 'estimate',
   'Kolik schodišť bylo v Bradavicích podle knihy Harry Potter a Kámen mudrců?', null, null, null, 142, null, null),

  -- 8. Kulturní dědictví (celé ABCD, pořadí možností zamíchané)
  -- Protahovač prken: vymyšlený nástroj, pro který mistři posílali učně.
  ('pubquiz-pilot', 45, 'Kulturní dědictví', 'choice',
   'Co z následujícího NEBYLO v minulosti skutečnou profesí?',
   array['Plačka na pohřbech', 'Lidský budík', 'Protahovač prken', 'Likvidátor uhynulých zvířat'], null, array['C'], null, null, null),
  ('pubquiz-pilot', 46, 'Kulturní dědictví', 'choice',
   'Podle čeho dostal svůj název trdelník, pochoutka hojně prodávaná nejen v centru Prahy?',
   array['Podle dřevěného válcovitého nástroje, na kterém se připravuje', 'Podle jména uherského šlechtice, který rozšířil jeho recepturu', 'Podle staročeského označení pro sladké kynuté těsto', 'Podle názvu tradiční pece, ve které se původně pekl'],
   null, array['A'], null, null, null),
  ('pubquiz-pilot', 47, 'Kulturní dědictví', 'choice',
   'Kdo je považován za vynálezce českého obloženého chlebíčku?',
   array['Marie Janků-Sandtnerová', 'Magdalena Dobromila Rettigová', 'Vilém Mrštík', 'Jan Paukert'], null, array['D'], null, null, null),
  ('pubquiz-pilot', 48, 'Kulturní dědictví', 'choice',
   'Která z následujících věcí je původem český vynález?',
   array['Papírový kapesník', 'Kostka cukru', 'Zápalky', 'Kuličkové pero'], null, array['B'], null, null, null),
  ('pubquiz-pilot', 49, 'Kulturní dědictví', 'choice',
   'Jak se nazývá instituce působící v Česku, která má jako své poslání podporu znalosti německého jazyka v zahraničí, rozvoj mezinárodní kulturní spolupráce a zprostředkování aktuálního obrazu Německa?',
   array['Schiller-Institut', 'Institut Thomase Manna', 'Goethe-Institut', 'Hesse-Institut'], null, array['C'], null, null, null),
  -- Hodnota v den kvízu (v dokumentu 81 %, 121. nejoblíbenější film). K datu kvízu ověřit.
  ('pubquiz-pilot', 50, 'Kulturní dědictví', 'estimate',
   'Kolik procent má film „Dědictví aneb Kurvahošigutntág“ v uživatelském hodnocení na ČSFD?',
   null, '%', null, 81, null, null);

-- Čitelné správné odpovědi, které respondent uvidí po odeslání. Kde chybí, ukáže se
-- první varianta z accepted, u ABCD písmeno s možností, u tipovačky číslo s jednotkou.
-- Když už existují odpovědi, stačí spustit jen tenhle update (delete výše selže).
-- Po doplnění odpovědi u 'DOPLNIT' přepiš i display_answer.
update public.quiz_questions q
set display_answer = v.display
from (values
  (1, 'Koronerka prohlásila ženu za mrtvou, v pohřebním ústavu pak zjistili, že je jen v bezvědomí.'),
  (3, 'Žižkovská televizní věž svítila zeleným paprskem.'),
  (4, 'Nohejbal (mužský)'),
  (5, '„…trval na tom, aby na něj zavolali policii.“'),
  (6, '57 bodů (uživatelské skóre 5,7 z 10)'),
  (7, 'Úzkost, závist, nuda, trapnost'),
  (8, 'Alexithymie'),
  (9, 'Syndrom zlomeného srdce'),
  (10, 'Strach'),
  (11, 'Výkřik (Edvard Munch), emoji 😱'),
  (13, 'Pekařství (calta je druh pečiva, pekařům se říkalo caltnéři)'),
  (16, 'Odpověď doplníme.'),
  (17, 'Steel Art Museum (Galerie ocelových figurín) nebo Lumia Gallery'),
  (18, 'Odpověď doplníme.'),
  (19, 'Odpověď doplníme.'),
  (20, '1951 (Psychologický ústav, který katedře předcházel, vznikl 1921)'),
  (21, 'Toto – Africa'),
  (22, 'Rick Astley – Never Gonna Give You Up'),
  (23, 'Queen – Bohemian Rhapsody'),
  (24, 'Adele – Someone Like You'),
  (25, 'Linkin Park – Numb'),
  (27, 'Boduje se vzácnost: čím méně lidí v Krillionu napsalo stejnou správnou odpověď, tím víc bodů.'),
  (28, 'Boduje se vzácnost: čím méně lidí v Krillionu napsalo stejnou správnou odpověď, tím víc bodů.'),
  (29, 'Boduje se vzácnost: čím méně lidí v Krillionu napsalo stejnou správnou odpověď, tím víc bodů.'),
  (30, 'Boduje se vzácnost: čím méně lidí v Krillionu napsalo stejnou správnou odpověď, tím víc bodů.'),
  (31, 'Boduje se vzácnost: čím méně lidí v Krillionu napsalo stejnou správnou odpověď, tím víc bodů.'),
  (32, '195 234'),
  (34, '26 let (uznává se 25–28)'),
  (36, 'KFC (smažené kuře)'),
  (38, '1 398'),
  (39, 'Joker Stairs (Jokerovy schody z filmu Joker)'),
  (40, 'Richard Müller a skupina Banket'),
  (42, 'Na 7. schodu'),
  (43, 'Jaroslav Uhlíř a Zdeněk Svěrák (píseň Hospoda)')
) as v(no, display)
where q.quiz_slug = 'pubquiz-pilot' and q.question_no = v.no;

commit;
