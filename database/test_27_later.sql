-- =====================================================================
-- test_27_later.sql — controleert 27_later.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen gebruikers, een werkgroep, een plek en een project,
--   en kijkt of Nu/Later goed werkt en of de volgende keer van een
--   terugkerende taak geen project krijgt. Aan het eind wordt ALLES
--   teruggedraaid. Je mag het zo vaak uitvoeren als je wilt. Alleen in DEV.
--
--   De verzonnen mensen:
--     TestJan   bestuur
--     TestKees  vrijwilliger in TestWerkgroep27
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (6 regels).
--
-- Uitvoeren na 27_later.sql.
-- =====================================================================

drop table if exists testuitslag;
create temp table testuitslag (
  nr        integer,
  wat       text,
  verwacht  text,
  uitkomst  text,
  goed      text
);

do $$
declare
  jan      uuid := gen_random_uuid();
  kees     uuid := gen_random_uuid();
  wg       bigint;
  plek     bigint;
  project  bigint;
  taak_a   bigint;
  taak_b   bigint;
  taak_c   bigint;
  aantal   integer;
  uitkomst text;
  uitslag  text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder, actief) values
      (jan,  'TestJan',  'J', 'bestuur',      false, true),
      (kees, 'TestKees', 'K', 'vrijwilliger', false, true);
    insert into werkgroepen (naam) values ('TestWerkgroep27') returning id into wg;
    insert into lidmaatschappen (gebruiker, werkgroep) values (kees, wg);
    insert into plekken (naam, volgorde) values ('TestPlek27', 900003) returning id into plek;
    insert into projecten (naam) values ('TestProject27 lopend') returning id into project;

    -- Test 1: een taak zonder keuze is Nu (later = nee)
    insert into taken (titel, plek, werkgroep, aangemaakt_door)
      values ('L1', plek, wg, jan) returning id into taak_a;
    select case when later then 'Later' else 'Nu' end into uitkomst from taken where id = taak_a;
    uitslag := uitslag || ('1|Taak zonder keuze is Nu|Nu|' || uitkomst || '|' ||
      case when uitkomst = 'Nu' then 'goed' else 'FOUT' end);

    -- Test 2: Kees (vrijwilliger) maakt een eigen taak op Later
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      execute format('insert into taken (titel, plek, werkgroep, later) values (''L2'', %s, %s, true)', plek, wg);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('2|Vrijwilliger maakt een taak op Later|toegestaan|' || uitkomst || '|' ||
      case when uitkomst = 'toegestaan' then 'goed' else 'FOUT' end);

    -- Test 3: Kees zet een bestaande taak op Later (wijzigen mag hij niet)
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    update taken set later = true where id = taak_a;
    execute 'reset role';
    select case when later then 'gewijzigd' else 'niet gewijzigd' end into uitkomst from taken where id = taak_a;
    uitslag := uitslag || ('3|Vrijwilliger wijzigt Nu/Later van een taak|niet gewijzigd|' || uitkomst || '|' ||
      case when uitkomst = 'niet gewijzigd' then 'goed' else 'FOUT' end);

    -- Test 4: het bestuur zet dezelfde taak op Later
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    update taken set later = true where id = taak_a;
    execute 'reset role';
    select case when later then 'gewijzigd' else 'niet gewijzigd' end into uitkomst from taken where id = taak_a;
    uitslag := uitslag || ('4|Bestuur wijzigt Nu/Later van een taak|gewijzigd|' || uitkomst || '|' ||
      case when uitkomst = 'gewijzigd' then 'goed' else 'FOUT' end);

    -- Test 5: terugkerende taak op Later, in een lopend project; Kees meldt
    -- hem gereed. De volgende keer: Later, en GEEN project.
    insert into taken (titel, plek, werkgroep, project, aangemaakt_door, toegewezen_aan,
                       herhaling, later, deadline)
      values ('L5', plek, wg, project, jan, kees, 'maand', true, current_date)
      returning id into taak_b;
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_gereed_melden(taak_b, null);
    execute 'reset role';
    select case when v.id is null then 'geen volgende'
                else (case when v.later then 'Later' else 'Nu' end) || ', '
                  || (case when v.project is null then 'geen project' else 'met project' end) end
      into uitkomst
      from taken t left join taken v on v.id = t.volgende_taak
      where t.id = taak_b;
    uitslag := uitslag || ('5|Volgende keer van een Later-taak met project|Later, geen project|' || uitkomst || '|' ||
      case when uitkomst = 'Later, geen project' then 'goed' else 'FOUT' end);

    -- Test 6: terugkerende taak op Nu: de volgende keer is ook Nu
    insert into taken (titel, plek, werkgroep, aangemaakt_door, toegewezen_aan, herhaling, deadline)
      values ('L6', plek, wg, jan, kees, 'week', current_date)
      returning id into taak_c;
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_gereed_melden(taak_c, null);
    execute 'reset role';
    select case when v.id is null then 'geen volgende'
                when v.later then 'Later' else 'Nu' end
      into uitkomst
      from taken t left join taken v on v.id = t.volgende_taak
      where t.id = taak_c;
    uitslag := uitslag || ('6|Volgende keer van een Nu-taak|Nu|' || uitkomst || '|' ||
      case when uitkomst = 'Nu' then 'goed' else 'FOUT' end);

    raise exception 'TERUGDRAAIEN';   -- alles hierboven weer weg
  exception when others then
    execute 'reset role';
    if sqlerrm <> 'TERUGDRAAIEN' then
      uitslag := uitslag || ('0|Test kon niet draaien|gelukt|fout: ' || sqlerrm || '|FOUT');
    end if;
  end;

  -- Pas nu opschrijven (na het terugdraaien)
  insert into testuitslag
  select split_part(u, '|', 1)::integer, split_part(u, '|', 2), split_part(u, '|', 3),
         split_part(u, '|', 4), split_part(u, '|', 5)
  from unnest(uitslag) u;
  perform set_config('request.jwt.claims', '', true);
end $$;

select nr, wat, verwacht, uitkomst, goed
from testuitslag
order by nr;
