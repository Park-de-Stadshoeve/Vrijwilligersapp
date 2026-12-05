-- =====================================================================
-- test_25_vrijwilliger_taak.sql — controleert 25_vrijwilliger_taak.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen gebruikers en werkgroepen en probeert als
--   vrijwilliger allerlei taken aan te maken, weg te halen en te wijzigen.
--   Alles wordt aan het eind teruggedraaid. Je mag het zo vaak uitvoeren
--   als je wilt. Alleen in DEV.
--
--   De verzonnen mensen:
--     TestJan   bestuur
--     TestKees  vrijwilliger in TestWerkgroep25a en TestUit25 (uitgezet)
--     TestTom   vrijwilliger in TestWerkgroep25b
--     TestOud   vrijwilliger in TestWerkgroep25a, gestopt (actief nee)
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (15 regels).
--
-- Uitvoeren na 25_vrijwilliger_taak.sql.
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
  tom      uuid := gen_random_uuid();
  oud      uuid := gen_random_uuid();
  wg_a     bigint;
  wg_b     bigint;
  wg_uit   bigint;
  plek     bigint;
  pr       bigint;
  taak_jan bigint;
  taak_oud bigint;
  taak_eigen bigint;
  aantal   integer;
  uitkomst text;
  -- De pogingen om een taak aan te maken: wie, wat, de SQL, wat we verwachten
  nrs      integer[];
  wie      uuid[];
  wat      text[];
  opdracht text[];
  verwacht text[];
  i        integer;
  uitslag  text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder, actief) values
      (jan,  'TestJan',  'J', 'bestuur',      false, true),
      (kees, 'TestKees', 'K', 'vrijwilliger', false, true),
      (tom,  'TestTom',  'T', 'vrijwilliger', false, true),
      (oud,  'TestOud',  'O', 'vrijwilliger', false, false);
    insert into werkgroepen (naam) values ('TestWerkgroep25a') returning id into wg_a;
    insert into werkgroepen (naam) values ('TestWerkgroep25b') returning id into wg_b;
    insert into werkgroepen (naam, actief) values ('TestUit25', false) returning id into wg_uit;
    insert into lidmaatschappen (gebruiker, werkgroep) values
      (kees, wg_a), (kees, wg_uit), (tom, wg_b), (oud, wg_a);
    insert into plekken (naam, volgorde) values ('TestPlek25', 900001) returning id into plek;
    insert into projecten (naam) values ('TestProject25') returning id into pr;

    -- Een taak van het bestuur in de werkgroep van Kees, en een oude taak van Kees
    insert into taken (titel, plek, werkgroep, aangemaakt_door)
      values ('TEST van Jan', plek, wg_a, jan) returning id into taak_jan;
    insert into taken (titel, plek, werkgroep, aangemaakt_door, aangemaakt_op)
      values ('TEST oud van Kees', plek, wg_a, kees, now() - interval '11 minutes') returning id into taak_oud;

    -- ===== Aanmaken: 1 t/m 10 =====
    nrs      := array[1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
    wie      := array[kees, kees, kees, kees, kees, kees, kees, kees, oud, jan];
    wat      := array[
      'Kees: eigen werkgroep, op eigen naam',
      'Kees: eigen werkgroep, op niemands naam',
      'Kees: andere werkgroep',
      'Kees: op naam van Tom',
      'Kees: met project',
      'Kees: met herhaling',
      'Kees: met Tom als maker',
      'Kees: eigen werkgroep die is uitgezet',
      'Gestopte vrijwilliger',
      'Bestuur: andere werkgroep, op naam van Tom (blijft mogen)'];
    opdracht := array[
      format('insert into taken (titel, plek, werkgroep, toegewezen_aan) values (''T1'', %s, %s, %L)', plek, wg_a, kees),
      format('insert into taken (titel, plek, werkgroep) values (''T2'', %s, %s)', plek, wg_a),
      format('insert into taken (titel, plek, werkgroep) values (''T3'', %s, %s)', plek, wg_b),
      format('insert into taken (titel, plek, werkgroep, toegewezen_aan) values (''T4'', %s, %s, %L)', plek, wg_a, tom),
      format('insert into taken (titel, plek, werkgroep, project) values (''T5'', %s, %s, %s)', plek, wg_a, pr),
      format('insert into taken (titel, plek, werkgroep, herhaling) values (''T6'', %s, %s, ''maand'')', plek, wg_a),
      format('insert into taken (titel, plek, werkgroep, aangemaakt_door) values (''T7'', %s, %s, %L)', plek, wg_a, tom),
      format('insert into taken (titel, plek, werkgroep) values (''T8'', %s, %s)', plek, wg_uit),
      format('insert into taken (titel, plek, werkgroep) values (''T9'', %s, %s)', plek, wg_a),
      format('insert into taken (titel, plek, werkgroep, toegewezen_aan) values (''T10'', %s, %s, %L)', plek, wg_b, tom)];
    verwacht := array['toegestaan', 'toegestaan', 'geweigerd', 'geweigerd', 'geweigerd',
                      'geweigerd', 'geweigerd', 'geweigerd', 'geweigerd', 'toegestaan'];

    for i in 1 .. array_length(nrs, 1) loop
      begin
        perform set_config('request.jwt.claims', json_build_object('sub', wie[i])::text, true);
        execute 'set local role authenticated';
        execute opdracht[i];
        execute 'reset role';
        uitkomst := 'toegestaan';
      exception when others then
        execute 'reset role';
        uitkomst := 'geweigerd';
      end;
      uitslag := uitslag || (nrs[i] || '|' || wat[i] || '|' || verwacht[i] || '|' || uitkomst || '|' ||
        case when uitkomst = verwacht[i] then 'goed' else 'FOUT' end);
    end loop;

    -- De taak uit test 1 (van Kees, net gemaakt)
    select id into taak_eigen from taken where titel = 'T1' and aangemaakt_door = kees;

    -- ===== Weghalen en wijzigen: 11 t/m 15 (als Kees) =====
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';

    -- Test 11: taak van Jan weghalen -> niets weg
    delete from taken where id = taak_jan;
    get diagnostics aantal = row_count;
    uitslag := uitslag || ('11|Kees haalt taak van het bestuur weg|0 weg|' || aantal || ' weg|' ||
      case when aantal = 0 then 'goed' else 'FOUT' end);

    -- Test 12: eigen taak van 11 minuten oud weghalen -> niets weg
    delete from taken where id = taak_oud;
    get diagnostics aantal = row_count;
    uitslag := uitslag || ('12|Kees haalt eigen taak van 11 minuten oud weg|0 weg|' || aantal || ' weg|' ||
      case when aantal = 0 then 'goed' else 'FOUT' end);

    -- Test 13: eigen nieuwe taak wijzigen -> niets gewijzigd
    update taken set titel = 'Anders' where id = taak_eigen;
    get diagnostics aantal = row_count;
    uitslag := uitslag || ('13|Kees wijzigt eigen nieuwe taak|0 gewijzigd|' || aantal || ' gewijzigd|' ||
      case when aantal = 0 then 'goed' else 'FOUT' end);

    -- Test 14: eigen nieuwe taak weghalen (Ongedaan maken) -> 1 weg
    delete from taken where id = taak_eigen;
    get diagnostics aantal = row_count;
    uitslag := uitslag || ('14|Kees haalt eigen nieuwe taak weg (Ongedaan maken)|1 weg|' || aantal || ' weg|' ||
      case when aantal = 1 then 'goed' else 'FOUT' end);
    execute 'reset role';

    -- Test 15: de maker en de tijd zijn vanzelf ingevuld (taak uit test 2)
    select case when aangemaakt_door = kees and aangemaakt_op > now() - interval '1 minute'
                then 'Kees, nu' else 'anders' end
      into uitkomst
      from taken where titel = 'T2';
    uitslag := uitslag || ('15|Maker en tijd vanzelf ingevuld|Kees, nu|' || coalesce(uitkomst, 'niet gevonden') || '|' ||
      case when uitkomst = 'Kees, nu' then 'goed' else 'FOUT' end);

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
