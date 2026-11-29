-- =====================================================================
-- test_22_rapportage.sql — controleert 22_rapportage.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen gebruikers, drie werkgroepen en een paar taken, en
--   kijkt of het overzicht goed telt en wie het mag zien. Alles wordt aan
--   het eind teruggedraaid. Je mag het zo vaak uitvoeren als je wilt.
--
--   De verzonnen gebruikers:
--     Jan     bestuur
--     Kees    vrijwilliger (ook met vinkje beheerder: dat telt hier niet)
--
--   De verzonnen werkgroepen:
--     TestWerkgroep   aan, met 8 taken:
--                     5 open (1 te laat, 1 vandaag op naam van Kees,
--                     1 over 5 dagen van niemand, 1 over 40 dagen,
--                     1 zonder datum),
--                     2 gereed (3 dagen geleden en 60 dagen geleden),
--                     1 vervallen (2 dagen geleden)
--     TestUit         uit, zonder taken      -> hoort NIET in het overzicht
--     TestUitMetTaak  uit, met 1 open taak   -> hoort WEL in het overzicht
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan.
--
-- Uitvoeren na 22_rapportage.sql.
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
  wg_uit   bigint;
  wg_taak  bigint;
  plek     bigint;
  vandaag  date := (now() at time zone 'Europe/Amsterdam')::date;
  antwoord jsonb;
  rij      jsonb;
  tekst    text;
  uitslag  text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder) values
      (jan,  'TestJan',  'J', 'bestuur',      false),
      (kees, 'TestKees', 'K', 'vrijwilliger', true);
    insert into werkgroepen (naam) values ('TestWerkgroep') returning id into wg;
    insert into werkgroepen (naam, actief) values ('TestUit', false) returning id into wg_uit;
    insert into werkgroepen (naam, actief) values ('TestUitMetTaak', false) returning id into wg_taak;
    insert into plekken (naam, volgorde) values ('TestPlek', 900001) returning id into plek;

    insert into taken (titel, plek, werkgroep, deadline, aangemaakt_door) values
      ('TEST te laat',      plek, wg, vandaag - 5, jan),
      ('TEST later',        plek, wg, vandaag + 5, jan),
      ('TEST ver weg',      plek, wg, vandaag + 40, jan),
      ('TEST zonder datum', plek, wg, null,        jan),
      ('TEST oude groep',   plek, wg_taak, null,   jan);
    insert into taken (titel, plek, werkgroep, deadline, toegewezen_aan, aangemaakt_door) values
      ('TEST vandaag', plek, wg, vandaag, kees, jan);
    insert into taken (titel, plek, werkgroep, toegewezen_aan, status,
                       gereed_gemeld_door, gereed_gemeld_op, aangemaakt_door) values
      ('TEST gereed kort geleden', plek, wg, kees, 'gereed', kees, now() - interval '3 days',  jan),
      ('TEST gereed lang geleden', plek, wg, kees, 'gereed', kees, now() - interval '60 days', jan);
    insert into taken (titel, plek, werkgroep, status, vervallen_door, vervallen_op, aangemaakt_door) values
      ('TEST vervallen', plek, wg, 'vervallen', jan, now() - interval '2 days', jan);

    -- Test 1: Jan (bestuur) vraagt de afgelopen 30 dagen op
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    antwoord := rapportage_taken(vandaag - 30, vandaag);
    execute 'reset role';
    select r into rij from jsonb_array_elements(antwoord->'werkgroepen') r
      where (r->>'id')::bigint = wg;
    tekst := 'open ' || (rij->>'open') || ', te laat ' || (rij->>'te_laat') ||
             ', gereed ' || (rij->>'gereed') || ', vervallen ' || (rij->>'vervallen');
    uitslag := uitslag || ('1|Bestuur: cijfers afgelopen 30 dagen|open 5, te laat 1, gereed 1, vervallen 1|' ||
      tekst || '|' ||
      case when tekst = 'open 5, te laat 1, gereed 1, vervallen 1' then 'goed' else 'FOUT' end);

    -- Test 7: komende 30 dagen: vandaag en over 5 dagen tellen, te laat en
    -- over 40 dagen niet. Nog van niemand: alleen die van over 5 dagen.
    tekst := 'binnenkort ' || (rij->>'binnenkort') || ', van niemand ' || (rij->>'binnenkort_vrij');
    uitslag := uitslag || ('7|Komende 30 dagen en nog van niemand|binnenkort 2, van niemand 1|' ||
      tekst || '|' ||
      case when tekst = 'binnenkort 2, van niemand 1' then 'goed' else 'FOUT' end);

    -- Test 2: dit jaar (90 dagen terug): de oude gereed melding telt nu ook mee
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    antwoord := rapportage_taken(vandaag - 90, vandaag);
    execute 'reset role';
    select r into rij from jsonb_array_elements(antwoord->'werkgroepen') r
      where (r->>'id')::bigint = wg;
    uitslag := uitslag || ('2|Langere periode: gereed telt beide|2|' || (rij->>'gereed') || '|' ||
      case when rij->>'gereed' = '2' then 'goed' else 'FOUT' end);

    -- Test 3: uitgezette werkgroep zonder taken staat er niet in, met taak wel
    tekst := case when exists (select 1 from jsonb_array_elements(antwoord->'werkgroepen') r
                               where (r->>'id')::bigint = wg_uit) then 'TestUit ja' else 'TestUit nee' end
          || ', ' ||
             case when exists (select 1 from jsonb_array_elements(antwoord->'werkgroepen') r
                               where (r->>'id')::bigint = wg_taak) then 'TestUitMetTaak ja' else 'TestUitMetTaak nee' end;
    uitslag := uitslag || ('3|Uitgezette werkgroepen|TestUit nee, TestUitMetTaak ja|' || tekst || '|' ||
      case when tekst = 'TestUit nee, TestUitMetTaak ja' then 'goed' else 'FOUT' end);

    -- Test 4: de periode komt mee terug in het antwoord
    tekst := (antwoord->>'van') || ' t/m ' || (antwoord->>'tot');
    uitslag := uitslag || ('4|Periode in het antwoord|' || (vandaag - 90) || ' t/m ' || vandaag || '|' ||
      tekst || '|' ||
      case when tekst = (vandaag - 90) || ' t/m ' || vandaag then 'goed' else 'FOUT' end);

    -- Test 5: Kees (vrijwilliger, wel beheerder) mag het niet zien
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      antwoord := rapportage_taken(vandaag - 30, vandaag);
      execute 'reset role';
      uitslag := uitslag || '5|Vrijwilliger vraagt overzicht op|geweigerd|toegestaan|FOUT'::text;
    exception when others then
      execute 'reset role';
      uitslag := uitslag || ('5|Vrijwilliger vraagt overzicht op|geweigerd|geweigerd: ' || sqlerrm || '|goed');
    end;

    -- Test 6: een periode die achterstevoren staat wordt geweigerd
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
      execute 'set local role authenticated';
      antwoord := rapportage_taken(vandaag, vandaag - 30);
      execute 'reset role';
      uitslag := uitslag || '6|Periode achterstevoren|geweigerd|toegestaan|FOUT'::text;
    exception when others then
      execute 'reset role';
      uitslag := uitslag || ('6|Periode achterstevoren|geweigerd|geweigerd: ' || sqlerrm || '|goed');
    end;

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
