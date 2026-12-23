-- =====================================================================
-- test_33_oude_fouten.sql — controleert 33_oude_fouten.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het zet twee verzonnen taken neer zoals het terugzetten van een
--   back-up dat doet, en zoekt een naam op zoals de Edge Function
--   "gevaar-mail" dat doet. Aan het eind wordt ALLES teruggedraaid. Je mag
--   het zo vaak uitvoeren als je wilt. Alleen in DEV.
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (4 regels).
--
-- Uitvoeren na 33_oude_fouten.sql.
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
  mia       uuid := gen_random_uuid();
  groep     bigint;
  plaats    bigint;
  rij       jsonb;
  uitkomst  text;
  uitslag   text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, actief)
      values (mia, 'TestMia33', 'M', 'vrijwilliger', true);
    insert into werkgroepen (naam) values ('TestGroep33') returning id into groep;
    insert into plekken (naam, standaard_werkgroep) values ('TestPlek33', groep) returning id into plaats;
    -- Een taak zoals hij in een back-up staat
    rij := jsonb_build_object('id', 999001, 'titel', 'TestTaak33', 'plek', plaats,
             'werkgroep', groep, 'status', 'open', 'aangemaakt_door', mia, 'aangemaakt_op', now());

    -- Test 1: oude back-up, zonder "later"
    begin
      insert into taken overriding system value
        select * from jsonb_populate_recordset(null::taken, jsonb_build_array(rij));
      uitkomst := (select case when later then 'Later' else 'Nu' end from taken where id = 999001);
    exception when others then
      uitkomst := 'mislukt: ' || sqlerrm;
    end;
    uitslag := uitslag || ('1|Taak uit een oude back-up (zonder Nu of Later)|Nu|' || uitkomst || '|' ||
      case when uitkomst = 'Nu' then 'goed' else 'FOUT' end);

    -- Test 2: nieuwe back-up, met "later" = ja: blijft Later
    begin
      insert into taken overriding system value
        select * from jsonb_populate_recordset(null::taken,
          jsonb_build_array(rij || '{"id": 999002, "later": true}'));
      uitkomst := (select case when later then 'Later' else 'Nu' end from taken where id = 999002);
    exception when others then
      uitkomst := 'mislukt: ' || sqlerrm;
    end;
    uitslag := uitslag || ('2|Taak uit een nieuwe back-up op Later|Later|' || uitkomst || '|' ||
      case when uitkomst = 'Later' then 'goed' else 'FOUT' end);

    -- Test 3: de Edge Function zoekt de naam van de melder op
    -- (er is dan niemand ingelogd)
    begin
      perform set_config('request.jwt.claims', '', true);
      execute 'set local role service_role';
      uitkomst := coalesce(weekmail_naam(mia), '(leeg)');
      execute 'reset role';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('3|Edge Function vindt de naam van de melder|TestMia33|' || uitkomst || '|' ||
      case when uitkomst = 'TestMia33' then 'goed' else 'FOUT' end);

    -- Test 4: de app mag dat niet zelf
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', mia)::text, true);
      execute 'set local role authenticated';
      uitkomst := 'toegestaan: ' || coalesce(weekmail_naam(mia), '(leeg)');
      execute 'reset role';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('4|App zoekt zo zelf een naam op|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- ===== Alles terugdraaien =====
    raise exception 'KLAAR';
  exception when others then
    execute 'reset role';
    perform set_config('request.jwt.claims', '', true);
    if sqlerrm <> 'KLAAR' then
      uitslag := uitslag || ('0|Voorbereiding|gelukt|' || replace(sqlerrm, '|', '/') || '|FOUT');
    end if;
  end;

  insert into testuitslag
  select split_part(r, '|', 1)::integer, split_part(r, '|', 2), split_part(r, '|', 3),
         split_part(r, '|', 4), split_part(r, '|', 5)
  from unnest(uitslag) r;
end $$;

select nr, wat, verwacht, uitkomst, goed
from testuitslag
order by nr;
