-- =====================================================================
-- test_32_weekmail_versturen.sql — controleert 32_weekmail_versturen.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen mensen en kijkt of afmelden werkt, en of niemand
--   twee weekmails in één week krijgt. Er gaat GEEN mail weg. Aan het eind
--   wordt ALLES teruggedraaid. Vaker uitvoeren mag. Alleen in DEV.
--
--   De verzonnen mensen:
--     TestKees   vrijwilliger, weekmail aan
--     TestAnna   vrijwilliger, weekmail uit
--     TestStan   gestopt, weekmail aan
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (12 regels).
--
-- Uitvoeren na 32_weekmail_versturen.sql.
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
  kees   uuid := gen_random_uuid();
  anna   uuid := gen_random_uuid();
  stan   uuid := gen_random_uuid();
  geheim text := (select waarde from app_instellingen where naam = 'weekmail_geheim');
  c1         uuid;
  c2         uuid;
  uitkomst   text;
  uitslag    text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into auth.users (id, email) values
      (kees, 'testkees32@voorbeeld.invalid'),
      (anna, 'testanna32@voorbeeld.invalid'),
      (stan, 'teststan32@voorbeeld.invalid');
    insert into gebruikers (id, voornaam, achternaam_letter, rol, actief, krijgt_weekmail) values
      (kees, 'TestKees', 'K', 'vrijwilliger', true,  true),
      (anna, 'TestAnna', 'A', 'vrijwilliger', true,  false),
      (stan, 'TestStan', 'S', 'vrijwilliger', false, true);

    -- Test 1: alleen wie meedoet én de weekmail wil, staat op de lijst
    select string_agg(g.voornaam, ', ') into uitkomst
      from weekmail_ronde(geheim) r join gebruikers g on g.id = r.persoon
      where r.persoon in (kees, anna, stan);
    uitslag := uitslag || ('1|Wie krijgt mail|TestKees|' || coalesce(uitkomst, 'niemand') || '|' ||
      case when uitkomst = 'TestKees' then 'goed' else 'FOUT' end);

    -- Test 2: een verkeerd geheim woord
    begin
      perform * from weekmail_ronde('verkeerd');
      uitkomst := 'toegestaan';
    exception when others then
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('2|Verkeerd geheim woord|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 3: Kees aan de beurt; een tweede keer in dezelfde week niet meer
    c1 := weekmail_begin(kees);
    c2 := weekmail_begin(kees);
    uitkomst := case when c1 is null then 'geen' else 'wel' end || ', ' ||
                case when c2 is null then 'geen' else 'wel' end;
    uitslag := uitslag || ('3|Twee keer in één week|wel, geen|' || uitkomst || '|' ||
      case when uitkomst = 'wel, geen' then 'goed' else 'FOUT' end);

    -- Test 4: en Kees staat niet meer op de lijst
    select count(*)::text into uitkomst from weekmail_ronde(geheim) where persoon = kees;
    uitslag := uitslag || ('4|Na versturen niet meer op de lijst|0|' || uitkomst || '|' ||
      case when uitkomst = '0' then 'goed' else 'FOUT' end);

    -- Test 5: versturen mislukt: Kees komt weer op de lijst, met dezelfde code
    perform weekmail_mislukt(kees);
    select count(*)::text into uitkomst from weekmail_ronde(geheim) where persoon = kees;
    c2 := weekmail_begin(kees);
    uitkomst := uitkomst || case when c2 = c1 then ', zelfde code' else ', andere code' end;
    uitslag := uitslag || ('5|Mislukt: opnieuw proberen|1, zelfde code|' || uitkomst || '|' ||
      case when uitkomst = '1, zelfde code' then 'goed' else 'FOUT' end);

    -- Test 6: vorige week gehad: deze week weer
    update weekmail_verzending set laatste_week = laatste_week - 7 where gebruiker = kees;
    uitkomst := case when weekmail_begin(kees) is null then 'geen' else 'wel' end;
    uitslag := uitslag || ('6|Een week later weer|wel|' || uitkomst || '|' ||
      case when uitkomst = 'wel' then 'goed' else 'FOUT' end);

    -- Test 7: wie zich heeft afgemeld of gestopt is, komt nooit aan de beurt
    uitkomst := case when weekmail_begin(anna) is null and weekmail_begin(stan) is null
                     then 'geen' else 'wel' end;
    uitslag := uitslag || ('7|Afgemeld of gestopt|geen|' || uitkomst || '|' ||
      case when uitkomst = 'geen' then 'goed' else 'FOUT' end);

    -- Test 8: afmelden met de code, zonder inloggen
    begin
      execute 'set local role anon';
      uitkomst := weekmail_voorkeur(c1, false)::text;
      execute 'reset role';
      uitkomst := uitkomst || ', ' || (select krijgt_weekmail::text from gebruikers where id = kees);
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('8|Afmelden zonder inloggen|true, false|' || uitkomst || '|' ||
      case when uitkomst = 'true, false' then 'goed' else 'FOUT' end);

    -- Test 9: Ongedaan maken
    uitkomst := weekmail_voorkeur(c1, true)::text;
    uitkomst := uitkomst || ', ' || (select krijgt_weekmail::text from gebruikers where id = kees);
    uitslag := uitslag || ('9|Afmelden ongedaan maken|true, true|' || uitkomst || '|' ||
      case when uitkomst = 'true, true' then 'goed' else 'FOUT' end);

    -- Test 10: een verzonnen code doet niets
    uitkomst := weekmail_voorkeur(gen_random_uuid(), false)::text;
    uitslag := uitslag || ('10|Verzonnen code|false|' || uitkomst || '|' ||
      case when uitkomst = 'false' then 'goed' else 'FOUT' end);

    -- Test 11: via de app de codes bekijken
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      perform * from weekmail_verzending;
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('11|Codes bekijken via de app|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 12: via de app het versturen starten
    begin
      execute 'set local role authenticated';
      perform start_weekmail(true);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('12|Versturen starten via de app|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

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
