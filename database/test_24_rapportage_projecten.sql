-- =====================================================================
-- test_24_rapportage_projecten.sql — controleert 24_rapportage_projecten.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen gebruikers, drie projecten en een paar taken, en
--   kijkt of het overzicht goed telt en wie het mag zien. Alles wordt aan
--   het eind teruggedraaid. Je mag het zo vaak uitvoeren als je wilt.
--
--   De verzonnen projecten:
--     TestProject24   lopend, met 6 taken:
--                     4 open (1 te laat, 1 over 10 dagen, 1 over 40 dagen,
--                     1 zonder datum), 1 gereed, 1 vervallen
--                     -> taken 5, gereed 1, open 4, te laat 1,
--                        laatste datum = over 40 dagen
--     TestLeeg24      lopend, zonder taken -> alles 0, geen laatste datum
--     TestAf24        afgerond, met 1 gereed taak -> staat erin als afgerond
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan.
--
-- Uitvoeren na 24_rapportage_projecten.sql.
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
  pr       bigint;
  pr_leeg  bigint;
  pr_af    bigint;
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
    insert into werkgroepen (naam) values ('TestWerkgroep24') returning id into wg;
    insert into plekken (naam, volgorde) values ('TestPlek24', 900001) returning id into plek;
    insert into projecten (naam) values ('TestProject24') returning id into pr;
    insert into projecten (naam) values ('TestLeeg24') returning id into pr_leeg;
    insert into projecten (naam, actief) values ('TestAf24', false) returning id into pr_af;

    insert into taken (titel, plek, werkgroep, project, deadline, aangemaakt_door) values
      ('TEST te laat',      plek, wg, pr, vandaag - 5,  jan),
      ('TEST over 10',      plek, wg, pr, vandaag + 10, jan),
      ('TEST over 40',      plek, wg, pr, vandaag + 40, jan),
      ('TEST zonder datum', plek, wg, pr, null,         jan);
    insert into taken (titel, plek, werkgroep, project, toegewezen_aan, status,
                       gereed_gemeld_door, gereed_gemeld_op, aangemaakt_door) values
      ('TEST gereed',       plek, wg, pr,    kees, 'gereed', kees, now(), jan),
      ('TEST gereed oud',   plek, wg, pr_af, kees, 'gereed', kees, now(), jan);
    insert into taken (titel, plek, werkgroep, project, status, vervallen_door, vervallen_op, aangemaakt_door) values
      ('TEST vervallen',    plek, wg, pr, 'vervallen', jan, now(), jan);

    -- Jan (bestuur) vraagt het overzicht op
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    antwoord := rapportage_projecten();
    execute 'reset role';

    -- Test 1: het lopende project met taken
    select r into rij from jsonb_array_elements(antwoord->'projecten') r
      where (r->>'id')::bigint = pr;
    tekst := 'taken ' || (rij->>'taken') || ', gereed ' || (rij->>'gereed') ||
             ', open ' || (rij->>'open') || ', te laat ' || (rij->>'te_laat');
    uitslag := uitslag || ('1|Lopend project: tellen (vervallen telt niet)|taken 5, gereed 1, open 4, te laat 1|' ||
      coalesce(tekst, 'niet gevonden') || '|' ||
      case when tekst = 'taken 5, gereed 1, open 4, te laat 1' then 'goed' else 'FOUT' end);

    -- Test 2: laatste datum = de laatste open taak (over 40 dagen)
    uitslag := uitslag || ('2|Laatste datum|' || (vandaag + 40) || '|' ||
      coalesce(rij->>'laatste_datum', 'leeg') || '|' ||
      case when rij->>'laatste_datum' = (vandaag + 40)::text then 'goed' else 'FOUT' end);

    -- Test 3: project zonder taken staat erin, met 0 en zonder datum
    select r into rij from jsonb_array_elements(antwoord->'projecten') r
      where (r->>'id')::bigint = pr_leeg;
    tekst := 'taken ' || (rij->>'taken') || ', datum ' || coalesce(rij->>'laatste_datum', 'leeg');
    uitslag := uitslag || ('3|Project zonder taken|taken 0, datum leeg|' ||
      coalesce(tekst, 'niet gevonden') || '|' ||
      case when tekst = 'taken 0, datum leeg' then 'goed' else 'FOUT' end);

    -- Test 4: afgerond project staat erin, als afgerond
    select r into rij from jsonb_array_elements(antwoord->'projecten') r
      where (r->>'id')::bigint = pr_af;
    tekst := 'lopend ' || (rij->>'actief') || ', gereed ' || (rij->>'gereed');
    uitslag := uitslag || ('4|Afgerond project|lopend false, gereed 1|' ||
      coalesce(tekst, 'niet gevonden') || '|' ||
      case when tekst = 'lopend false, gereed 1' then 'goed' else 'FOUT' end);

    -- Test 5: Kees (vrijwilliger, wel beheerder) mag het niet zien
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      antwoord := rapportage_projecten();
      execute 'reset role';
      uitslag := uitslag || '5|Vrijwilliger vraagt overzicht op|geweigerd|toegestaan|FOUT'::text;
    exception when others then
      execute 'reset role';
      uitslag := uitslag || ('5|Vrijwilliger vraagt overzicht op|geweigerd|geweigerd: ' || sqlerrm || '|goed');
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
