-- =====================================================================
-- test_23_rapportage_meldingen.sql — controleert 23_rapportage_meldingen.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen gebruikers, twee plekken en een paar meldingen, en
--   kijkt of het overzicht goed telt (ook per groep: hoe snel), of de datum bij "Geen actie
--   nodig" goed wordt ingevuld, en wie het overzicht mag zien. Alles wordt
--   aan het eind teruggedraaid. Je mag het zo vaak uitvoeren als je wilt.
--   Er gaat geen e-mail weg (ook niet bij de gevaarlijke melding): het
--   terugdraaien houdt het seintje tegen.
--
--   De verzonnen meldingen liggen in maart 2001, zodat echte meldingen in
--   het project de tijden niet beïnvloeden:
--     A  TestPlekA, gevaarlijk, taak na 2 uur, taak gereed na 72 uur
--     B  TestPlekA, "Geen actie nodig" na 10 uur
--     C  TestPlekA, taak na 48 uur, taak nog open
--     D  TestPlekB, nog Nieuw
--     E  TestPlekB, gevaarlijk, nog Nieuw, gemeld in 2002 (buiten de periode)
--   Verwacht voor maart 2001:
--     gemeld 4 (1 gevaarlijk);
--     reactie:  minder dan 1 dag 2 (1 gevaarlijk: A), 1–3 dagen 1 (C),
--               nog niet 1 (D);
--     opgelost: 1–3 dagen 1 (1 gevaarlijk: A), nog niet 2 (C en D);
--               B telt niet mee (Geen actie nodig);
--     TestPlekA 3, TestPlekB 1.
--     Nog Nieuw (nu): 2 meer dan zonder de test (1 gevaarlijk).
--   Daarnaast: de grenzen van de groepen (bijv. precies 24 uur = 1–3 dagen).
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan.
--
-- Uitvoeren na 23_rapportage_meldingen.sql.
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
  plek_a   bigint;
  plek_b   bigint;
  taak_a   bigint;
  taak_c   bigint;
  melding_d bigint;
  begin_a  timestamptz := '2001-03-01 10:00:00+01';
  begin_b  timestamptz := '2001-03-02 10:00:00+01';
  begin_c  timestamptz := '2001-03-03 10:00:00+01';
  voor     jsonb;   -- antwoord vóór de testmeldingen (voor "nog nieuw")
  antwoord jsonb;
  tekst    text;
  datum    timestamptz;
  uitslag  text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder) values
      (jan,  'TestJan',  'J', 'bestuur',      false),
      (kees, 'TestKees', 'K', 'vrijwilliger', true);
    insert into werkgroepen (naam) values ('TestWerkgroep23') returning id into wg;
    insert into plekken (naam, volgorde) values ('TestPlekA', 900001) returning id into plek_a;
    insert into plekken (naam, volgorde) values ('TestPlekB', 900002) returning id into plek_b;

    -- Hoeveel staan er nu al op Nieuw (echte meldingen in het project)?
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    voor := rapportage_meldingen('2001-03-01', '2001-03-31');
    execute 'reset role';

    -- Taken bij A (gereed na 72 uur) en C (open)
    insert into taken (titel, plek, werkgroep, toegewezen_aan, status,
                       gereed_gemeld_door, gereed_gemeld_op, aangemaakt_door, aangemaakt_op)
      values ('TEST taak A', plek_a, wg, kees, 'gereed', kees,
              begin_a + interval '72 hours', jan, begin_a + interval '2 hours')
      returning id into taak_a;
    insert into taken (titel, plek, werkgroep, aangemaakt_door, aangemaakt_op)
      values ('TEST taak C', plek_a, wg, jan, begin_c + interval '48 hours')
      returning id into taak_c;

    insert into meldingen (plek, foto, gemeld_door, toelichting, gevaarlijk, gemeld_op, taak) values
      (plek_a, 'test-23.jpg', kees, 'TEST melding A', true,  begin_a, taak_a),
      (plek_a, 'test-23.jpg', kees, 'TEST melding C', false, begin_c, taak_c);
    insert into meldingen (plek, foto, gemeld_door, toelichting, gemeld_op,
                           geen_actie_reden, geen_actie_door, geen_actie_op) values
      (plek_a, 'test-23.jpg', kees, 'TEST melding B', begin_b,
       'TEST geen actie', jan, begin_b + interval '10 hours');
    insert into meldingen (plek, foto, gemeld_door, toelichting, gemeld_op)
      values (plek_b, 'test-23.jpg', kees, 'TEST melding D', '2001-03-04 10:00:00+01')
      returning id into melding_d;
    insert into meldingen (plek, foto, gemeld_door, toelichting, gevaarlijk, gemeld_op)
      values (plek_b, 'test-23.jpg', kees, 'TEST melding E', true, '2002-01-01 10:00:00+01');

    -- Jan (bestuur) vraagt maart 2001 op
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    antwoord := rapportage_meldingen('2001-03-01', '2001-03-31');
    execute 'reset role';

    -- Test 1: aantallen in de periode
    tekst := 'gemeld ' || (antwoord->>'gemeld') || ', gevaarlijk ' || (antwoord->>'gemeld_gevaarlijk');
    uitslag := uitslag || ('1|Gemeld in de periode|gemeld 4, gevaarlijk 1|' || tekst || '|' ||
      case when tekst = 'gemeld 4, gevaarlijk 1' then 'goed' else 'FOUT' end);

    -- Test 2: nog Nieuw (nu): 2 meer dan vóór de test, waarvan 1 gevaarlijk
    tekst := 'erbij ' || ((antwoord->>'nog_nieuw')::int - (voor->>'nog_nieuw')::int) ||
             ', gevaarlijk erbij ' ||
             ((antwoord->>'nog_nieuw_gevaarlijk')::int - (voor->>'nog_nieuw_gevaarlijk')::int);
    uitslag := uitslag || ('2|Nog Nieuw (ook buiten de periode)|erbij 2, gevaarlijk erbij 1|' || tekst || '|' ||
      case when tekst = 'erbij 2, gevaarlijk erbij 1' then 'goed' else 'FOUT' end);

    -- Test 3: reactie per groep (alleen groepen met meldingen; alle/gevaarlijk)
    select string_agg((r->>'groep') || ' ' || (r->>'alle') || '/' || (r->>'gevaarlijk'), ', ' order by nr)
      into tekst from jsonb_array_elements(antwoord->'reactie') with ordinality as x(r, nr)
      where (r->>'alle')::int > 0;
    uitslag := uitslag || ('3|Reactie per groep (alle/gevaarlijk)|Minder dan 1 dag 2/1, 1–3 dagen 1/0, Nog niet 1/0|' ||
      coalesce(tekst, 'leeg') || '|' ||
      case when tekst = 'Minder dan 1 dag 2/1, 1–3 dagen 1/0, Nog niet 1/0' then 'goed' else 'FOUT' end);

    -- Test 4: opgelost per groep (Geen actie nodig telt niet mee) en alle 7 groepen aanwezig
    select string_agg((r->>'groep') || ' ' || (r->>'alle') || '/' || (r->>'gevaarlijk'), ', ' order by nr)
      into tekst from jsonb_array_elements(antwoord->'opgelost') with ordinality as x(r, nr)
      where (r->>'alle')::int > 0;
    tekst := coalesce(tekst, 'leeg') || ' (' || jsonb_array_length(antwoord->'opgelost') || ' groepen)';
    uitslag := uitslag || ('4|Opgelost per groep (alle/gevaarlijk)|1–3 dagen 1/1, Nog niet 2/0 (7 groepen)|' ||
      tekst || '|' ||
      case when tekst = '1–3 dagen 1/1, Nog niet 2/0 (7 groepen)' then 'goed' else 'FOUT' end);

    -- Test 5: per plek, de meeste bovenaan
    select string_agg((p->>'naam') || ' ' || (p->>'meldingen') || '/' || (p->>'gevaarlijk'), ', ' order by nr)
      into tekst from jsonb_array_elements(antwoord->'plekken') with ordinality as x(p, nr);
    uitslag := uitslag || ('5|Per plek (meldingen/gevaarlijk)|TestPlekA 3/1, TestPlekB 1/0|' ||
      coalesce(tekst, 'leeg') || '|' ||
      case when tekst = 'TestPlekA 3/1, TestPlekB 1/0' then 'goed' else 'FOUT' end);

    -- Test 6: "Geen actie nodig" kiezen vult de datum in
    update meldingen set geen_actie_reden = 'TEST', geen_actie_door = jan where id = melding_d;
    select geen_actie_op into datum from meldingen where id = melding_d;
    uitslag := uitslag || ('6|Geen actie nodig kiezen: datum = nu|nu|' ||
      coalesce(datum::text, 'leeg') || '|' ||
      case when datum = now() then 'goed' else 'FOUT' end);

    -- Test 7: de datum met de hand veranderen lukt niet
    update meldingen set geen_actie_op = '2000-01-01' where id = melding_d;
    select geen_actie_op into datum from meldingen where id = melding_d;
    uitslag := uitslag || ('7|Datum met de hand veranderen|blijft nu|' ||
      coalesce(datum::text, 'leeg') || '|' ||
      case when datum = now() then 'goed' else 'FOUT' end);

    -- Test 8: "Weer openen" maakt de datum leeg
    update meldingen set geen_actie_reden = null, geen_actie_door = null where id = melding_d;
    select geen_actie_op into datum from meldingen where id = melding_d;
    uitslag := uitslag || ('8|Weer openen: datum leeg|leeg|' ||
      coalesce(datum::text, 'leeg') || '|' ||
      case when datum is null then 'goed' else 'FOUT' end);

    -- Test 9: Kees (vrijwilliger, wel beheerder) mag het niet zien
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      antwoord := rapportage_meldingen('2001-03-01', '2001-03-31');
      execute 'reset role';
      uitslag := uitslag || '9|Vrijwilliger vraagt overzicht op|geweigerd|toegestaan|FOUT'::text;
    exception when others then
      execute 'reset role';
      uitslag := uitslag || ('9|Vrijwilliger vraagt overzicht op|geweigerd|geweigerd: ' || sqlerrm || '|goed');
    end;

    -- Test 10: een periode die achterstevoren staat wordt geweigerd
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
      execute 'set local role authenticated';
      antwoord := rapportage_meldingen('2001-03-31', '2001-03-01');
      execute 'reset role';
      uitslag := uitslag || '10|Periode achterstevoren|geweigerd|toegestaan|FOUT'::text;
    exception when others then
      execute 'reset role';
      uitslag := uitslag || ('10|Periode achterstevoren|geweigerd|geweigerd: ' || sqlerrm || '|goed');
    end;

    -- Test 11: de grenzen van de groepen (uren na melden -> groep)
    tekst := snelheid_groep(23.9) || ' ' || snelheid_groep(24) || ' ' ||
             snelheid_groep(95.9) || ' ' || snelheid_groep(96) || ' ' ||
             snelheid_groep(191.9) || ' ' || snelheid_groep(192) || ' ' ||
             snelheid_groep(359.9) || ' ' || snelheid_groep(360) || ' ' ||
             snelheid_groep(743.9) || ' ' || snelheid_groep(744) || ' ' ||
             snelheid_groep(null);
    uitslag := uitslag || ('11|Grenzen: 23,9 24 95,9 96 191,9 192 359,9 360 743,9 744 uur en leeg|1 2 2 3 3 4 4 5 5 6 7|' ||
      tekst || '|' ||
      case when tekst = '1 2 2 3 3 4 4 5 5 6 7' then 'goed' else 'FOUT' end);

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
