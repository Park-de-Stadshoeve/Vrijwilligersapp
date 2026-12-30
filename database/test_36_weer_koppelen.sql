-- =====================================================================
-- test_36_weer_koppelen.sql — controleert 36_weer_koppelen.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het laat verzonnen taken uit een melding vervallen en opent ze weer, en
--   kijkt of de melding weer gekoppeld is. Aan het eind wordt ALLES
--   teruggedraaid. Alleen in DEV. In de kolom "goed" moet overal "goed"
--   staan (7 regels). Uitvoeren na 36_weer_koppelen.sql.
-- =====================================================================

drop table if exists testuitslag;
create temp table testuitslag (nr integer, wat text, verwacht text, uitkomst text, goed text);

do $$
declare
  jan      uuid := gen_random_uuid();   -- bestuur
  kees     uuid := gen_random_uuid();   -- vrijwilliger in de werkgroep
  groep    bigint;
  plaats   bigint;
  mel      bigint;
  t1       bigint;
  t2       bigint;
  t3       bigint;
  t4       bigint;
  u        text[] := '{}';   -- uitkomsten, opgeschreven na het terugdraaien
  regel    text;
begin
  begin
    insert into gebruikers (id, voornaam, achternaam_letter, rol) values
      (jan, 'TestJan36', 'B', 'bestuur'), (kees, 'TestKees36', 'K', 'vrijwilliger');
    insert into werkgroepen (naam) values ('TestGroep36') returning id into groep;
    insert into lidmaatschappen (gebruiker, werkgroep) values (kees, groep);
    insert into plekken (naam, standaard_werkgroep) values ('TestPlek36', groep) returning id into plaats;
    insert into meldingen (plek, foto, gemeld_door) values (plaats, 'test-36.jpg', kees) returning id into mel;

    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    t1 := taak_uit_melding(mel, 'TEST een', null, plaats, groep, kees, current_date, 0);
    t2 := taak_uit_melding(mel, 'TEST twee', null, plaats, groep, null, current_date, 1);

    -- Test 1: taak twee vervalt, taak een gereed: melding Gereed
    perform taak_laten_vervallen(t2, 'TEST');
    perform taak_gereed_melden(t1);
    select status || ' ' || aantal_taken into regel from meldingen_met_status where id = mel;
    u := u || ('1|Een gereed, twee vervallen|Gereed 1|' || regel);

    -- Test 2: Kees (werkgroep) opent taak twee later weer: melding niet meer Gereed
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    perform taak_vervallen_terug(t2);
    select status || ' ' || aantal_gereed || '/' || aantal_taken into regel from meldingen_met_status where id = mel;
    u := u || ('2|Weer openen koppelt de melding|Taak gemaakt 1/2|' || regel);

    -- Test 3: Kees kan geen andere melding meegeven
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    insert into taken (titel, plek, werkgroep) values ('TEST los', plaats, groep) returning id into t3;
    perform taak_laten_vervallen(t3, 'TEST');
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    perform taak_vervallen_terug(t3, mel);
    select aantal_taken::text into regel from meldingen_met_status where id = mel;
    u := u || ('3|Vrijwilliger geeft zelf een melding mee: telt niet|2|' || regel);

    -- Test 4: Ongedaan maken door het bestuur werkt nog
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    perform taak_laten_vervallen(t2, 'TEST');
    perform taak_vervallen_terug(t2, mel);
    select aantal_taken::text into regel from meldingen_met_status where id = mel;
    u := u || ('4|Ongedaan maken|2|' || regel);

    -- Test 5: melding heeft intussen al 3 taken: taak blijft los, wel open
    perform taak_laten_vervallen(t2, 'TEST');
    t3 := taak_uit_melding(mel, 'TEST drie', null, plaats, groep, null, current_date, 1);
    t4 := taak_uit_melding(mel, 'TEST vier', null, plaats, groep, null, current_date, 2);
    perform taak_vervallen_terug(t2);
    select aantal_taken || ' ' || (select status from taken where id = t2) into regel
      from meldingen_met_status where id = mel;
    u := u || ('5|Al 3 taken: blijft los|3 open|' || regel);

    -- Test 6: enige taak vervallen en melding op Geen actie nodig: blijft los
    perform taak_laten_vervallen(t3, 'TEST');
    perform taak_laten_vervallen(t4, 'TEST');
    perform taak_heropenen(t1);
    perform taak_laten_vervallen(t1, 'TEST');
    update meldingen set geen_actie_reden = 'TEST', geen_actie_door = jan where id = mel;
    perform taak_vervallen_terug(t1);
    select status || ' ' || aantal_taken into regel from meldingen_met_status where id = mel;
    u := u || ('6|Geen actie nodig blijft staan|Geen actie nodig 0|' || regel);

    -- Test 7: melding weer Nieuw, taak vier weer open: gekoppeld als eerste taak
    update meldingen set geen_actie_reden = null, geen_actie_door = null where id = mel;
    perform taak_vervallen_terug(t4);
    select status || ' ' || aantal_taken into regel from meldingen_met_status where id = mel;
    u := u || ('7|Melding was Nieuw: weer een taak|Taak gemaakt 1|' || regel);

    raise exception 'KLAAR';   -- alles terugdraaien
  exception when others then
    execute 'reset role';
    perform set_config('request.jwt.claims', '', true);
    if sqlerrm <> 'KLAAR' then
      u := u || ('0|De test stopte|gelukt|' || replace(sqlerrm, '|', '/'));
    end if;
  end;

  insert into testuitslag
  select split_part(r, '|', 1)::integer, split_part(r, '|', 2), split_part(r, '|', 3), split_part(r, '|', 4),
         case when split_part(r, '|', 3) = split_part(r, '|', 4) then 'goed' else 'FOUT' end
  from unnest(u) r;
end $$;

select nr, wat, verwacht, uitkomst, goed from testuitslag order by nr;
