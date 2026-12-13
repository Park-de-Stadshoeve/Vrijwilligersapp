-- =====================================================================
-- test_28_email_lijst.sql — controleert email_lijst (28_email_lijst.sql)
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen gebruikers (met verzonnen inlogaccounts) en een
--   verzonnen werkgroep, en kijkt welke adressen email_lijst geeft en wie
--   hem mag gebruiken. Daarna ruimt het alles op.
--   Je mag het zo vaak uitvoeren als je wilt. Alleen in DEV.
--
--   De verzonnen gebruikers:
--     Bea     vrijwilliger met vinkje beheerder
--     Jan     bestuur, geen beheerder
--     Kees    vrijwilliger, lid van TestWerkgroep28, actief
--     Piet    vrijwilliger, geen lid van TestWerkgroep28, actief
--     Gert    vrijwilliger, lid van TestWerkgroep28, GESTOPT
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan.
--
-- Uitvoeren na 28_email_lijst.sql. Supabase kan waarschuwen voor
-- "destructive operation" (het opruimen); je kunt bevestigen.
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
  bea    uuid := gen_random_uuid();
  jan    uuid := gen_random_uuid();
  kees   uuid := gen_random_uuid();
  piet   uuid := gen_random_uuid();
  gert   uuid := gen_random_uuid();
  wg     bigint;
  lijst  text[];
begin
  -- ===== Voorbereiding (als beheerder van de database) =====
  -- ".invalid" is een domein dat nooit bestaat: hier gaat nooit mail heen.
  insert into auth.users (id, email) values
    (kees, 'kees28@voorbeeld.invalid'),
    (piet, 'piet28@voorbeeld.invalid'),
    (gert, 'gert28@voorbeeld.invalid');
  insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder, actief) values
    (bea,  'TestBea',  'B', 'vrijwilliger', true,  true),
    (jan,  'TestJan',  'J', 'bestuur',      false, true),
    (kees, 'TestKees', 'K', 'vrijwilliger', false, true),
    (piet, 'TestPiet', 'P', 'vrijwilliger', false, true),
    (gert, 'TestGert', 'G', 'vrijwilliger', false, false);
  insert into werkgroepen (naam) values ('TestWerkgroep28') returning id into wg;
  insert into lidmaatschappen (gebruiker, werkgroep) values (kees, wg), (gert, wg);


  -- Test 1: beheerder vraagt de lijst van TestWerkgroep28: alleen Kees
  -- (Gert is gestopt en hoort er dus niet bij)
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
    execute 'set local role authenticated';
    lijst := array(select email_lijst(wg));
    execute 'reset role';
    insert into testuitslag values (1, 'Beheerder: lijst van één werkgroep', 'alleen kees28',
      array_to_string(lijst, ', '),
      case when lijst = array['kees28@voorbeeld.invalid'] then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (1, 'Beheerder: lijst van één werkgroep', 'alleen kees28', 'geweigerd: ' || sqlerrm, 'FOUT');
  end;

  -- Test 2: beheerder vraagt iedereen: Kees en Piet erin, Gert (gestopt) niet
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
    execute 'set local role authenticated';
    lijst := array(select email_lijst());
    execute 'reset role';
    insert into testuitslag values (2, 'Beheerder: iedereen (zonder gestopten)', 'kees28 en piet28, geen gert28',
      case when 'gert28@voorbeeld.invalid' = any(lijst) then 'gert28 staat erin' else 'kees28 ' || ('kees28@voorbeeld.invalid' = any(lijst))::text || ', piet28 ' || ('piet28@voorbeeld.invalid' = any(lijst))::text end,
      case when 'kees28@voorbeeld.invalid' = any(lijst)
            and 'piet28@voorbeeld.invalid' = any(lijst)
            and not 'gert28@voorbeeld.invalid' = any(lijst) then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (2, 'Beheerder: iedereen (zonder gestopten)', 'kees28 en piet28, geen gert28', 'geweigerd: ' || sqlerrm, 'FOUT');
  end;

  -- Test 3: bestuur zonder beheerder-vinkje: geweigerd
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    lijst := array(select email_lijst());
    execute 'reset role';
    insert into testuitslag values (3, 'Bestuur (geen beheerder) vraagt lijst', 'geweigerd', 'toegestaan', 'FOUT');
  exception when others then
    execute 'reset role';
    insert into testuitslag values (3, 'Bestuur (geen beheerder) vraagt lijst', 'geweigerd', 'geweigerd: ' || sqlerrm, 'goed');
  end;

  -- Test 4: vrijwilliger: geweigerd
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    lijst := array(select email_lijst(wg));
    execute 'reset role';
    insert into testuitslag values (4, 'Vrijwilliger vraagt lijst', 'geweigerd', 'toegestaan', 'FOUT');
  exception when others then
    execute 'reset role';
    insert into testuitslag values (4, 'Vrijwilliger vraagt lijst', 'geweigerd', 'geweigerd: ' || sqlerrm, 'goed');
  end;

  -- Test 5: niet ingelogd (anon): geweigerd
  begin
    perform set_config('request.jwt.claims', '', true);
    execute 'set local role anon';
    lijst := array(select email_lijst());
    execute 'reset role';
    insert into testuitslag values (5, 'Niet ingelogd vraagt lijst', 'geweigerd', 'toegestaan', 'FOUT');
  exception when others then
    execute 'reset role';
    insert into testuitslag values (5, 'Niet ingelogd vraagt lijst', 'geweigerd', 'geweigerd: ' || sqlerrm, 'goed');
  end;


  -- ===== Opruimen (als beheerder van de database) =====
  execute 'reset role';
  perform set_config('request.jwt.claims', '', true);
  delete from lidmaatschappen where werkgroep = wg;
  delete from gebruikers where id in (bea, jan, kees, piet, gert);
  delete from werkgroepen where id = wg;
  delete from auth.users where id in (kees, piet, gert);
end $$;

select nr, wat, verwacht, uitkomst, goed
from testuitslag
order by nr;
