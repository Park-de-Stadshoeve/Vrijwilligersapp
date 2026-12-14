-- =====================================================================
-- test_29_externen.sql — controleert 29_externen.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen mensen, werkgroepen, taken en meldingen, en kijkt
--   wie wat ziet en mag. Aan het eind wordt ALLES teruggedraaid. Je mag
--   het zo vaak uitvoeren als je wilt. Alleen in DEV.
--
--   De verzonnen werkgroepen:
--     TestA29     een gewone werkgroep
--     TestFrion29 een externe partij, als werkgroep
--     TestBedr29  nog een externe partij, als werkgroep
--
--   De verzonnen mensen:
--     TestBea    vrijwilliger met vinkje beheerder
--     TestJan    bestuur
--     TestKees   vrijwilliger in TestA29
--     TestFred   extern, in TestFrion29
--     TestFrits  extern, in TestFrion29
--     TestEmma   extern, in TestBedr29
--
--   De verzonnen taken (allemaal open):
--     A  werkgroep TestA29
--     F  werkgroep TestFrion29 (met een melding van Kees erbij)
--     B  werkgroep TestBedr29
--     K  werkgroep TestA29, door het bestuur aan Fred gegeven
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (14 regels).
--
-- Uitvoeren na 29_externen.sql.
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
  fred   uuid := gen_random_uuid();
  frits  uuid := gen_random_uuid();
  emma   uuid := gen_random_uuid();
  wg_a     bigint;
  wg_frion bigint;
  wg_bedr  bigint;
  plek   bigint;
  taak_a bigint;
  taak_f bigint;
  taak_b bigint;
  taak_k bigint;
  n          integer;
  uitkomst   text;
  uitslag    text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien

begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder, actief) values
      (bea,   'TestBea',   'B', 'vrijwilliger', true,  true),
      (jan,   'TestJan',   'J', 'bestuur',      false, true),
      (kees,  'TestKees',  'K', 'vrijwilliger', false, true),
      (fred,  'TestFred',  'F', 'extern',       false, true),
      (frits, 'TestFrits', 'F', 'extern',       false, true),
      (emma,  'TestEmma',  'E', 'extern',       false, true);
    insert into werkgroepen (naam) values ('TestA29')     returning id into wg_a;
    insert into werkgroepen (naam) values ('TestFrion29') returning id into wg_frion;
    insert into werkgroepen (naam) values ('TestBedr29')  returning id into wg_bedr;
    insert into lidmaatschappen (gebruiker, werkgroep) values
      (kees, wg_a), (fred, wg_frion), (frits, wg_frion), (emma, wg_bedr);
    insert into plekken (naam, volgorde) values ('TestPlek29', 900029) returning id into plek;

    insert into taken (titel, plek, werkgroep, aangemaakt_door)
      values ('X29 A', plek, wg_a, jan) returning id into taak_a;
    insert into taken (titel, plek, werkgroep, aangemaakt_door)
      values ('X29 F', plek, wg_frion, jan) returning id into taak_f;
    insert into taken (titel, plek, werkgroep, aangemaakt_door)
      values ('X29 B', plek, wg_bedr, jan) returning id into taak_b;
    insert into taken (titel, plek, werkgroep, aangemaakt_door, toegewezen_aan)
      values ('X29 K', plek, wg_a, jan, fred) returning id into taak_k;
    insert into meldingen (plek, foto, toelichting, gemeld_door, taak)
      values (plek, kees::text || '/' || gen_random_uuid()::text || '.jpg', 'M29 bij F', kees, taak_f);
    insert into meldingen (plek, foto, toelichting, gemeld_door)
      values (plek, kees::text || '/' || gen_random_uuid()::text || '.jpg', 'M29 zonder taak', kees);


    -- Test 1: Kees (vrijwilliger) ziet alle vier de taken, ook die van Frion
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    select count(*) into n from taken where id in (taak_a, taak_f, taak_b, taak_k);
    execute 'reset role';
    uitslag := uitslag || ('1|Vrijwilliger ziet alle taken (ook van Frion)|4|' || n || '|' ||
      case when n = 4 then 'goed' else 'FOUT' end);

    -- Test 2: Kees pakt de taak van Frion op
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      perform taak_oppakken(taak_f);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('2|Vrijwilliger pakt taak van Frion op|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 3: Fred (extern, Frion) ziet alleen taak F (eigen werkgroep) en
    -- taak K (op zijn naam)
    perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
    execute 'set local role authenticated';
    select string_agg(titel, ', ' order by titel) into uitkomst
    from taken where id in (taak_a, taak_f, taak_b, taak_k);
    execute 'reset role';
    uitslag := uitslag || ('3|Externe ziet eigen werkgroep en eigen taken|X29 F, X29 K|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'X29 F, X29 K' then 'goed' else 'FOUT' end);

    -- Test 4: Emma (extern, ander bedrijf) ziet de taak van Frion niet
    perform set_config('request.jwt.claims', json_build_object('sub', emma)::text, true);
    execute 'set local role authenticated';
    select count(*) into n from taken where id = taak_f;
    execute 'reset role';
    uitslag := uitslag || ('4|Externe ziet taak van andere externe partij|niet zichtbaar|' ||
      case when n = 0 then 'niet zichtbaar' else 'zichtbaar' end || '|' || case when n = 0 then 'goed' else 'FOUT' end);

    -- Test 5: Fred pakt taak A (gewone werkgroep) op
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      perform taak_oppakken(taak_a);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('5|Externe pakt taak van gewone werkgroep op|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 6: Fred pakt taak F (eigen werkgroep) op
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      perform taak_oppakken(taak_f);
      execute 'reset role';
      uitkomst := case when (select toegewezen_aan from taken where id = taak_f) = fred
                       then 'opgepakt' else 'niet opgepakt' end;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('6|Externe pakt taak van eigen werkgroep op|opgepakt|' || uitkomst || '|' ||
      case when uitkomst = 'opgepakt' then 'goed' else 'FOUT' end);

    -- Test 7: Frits meldt taak F gereed (collega Fred heeft hem)
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', frits)::text, true);
      execute 'set local role authenticated';
      perform taak_gereed_melden(taak_f, null);
      execute 'reset role';
      select status into uitkomst from taken where id = taak_f;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('7|Externe meldt taak van collega gereed|gereed|' || uitkomst || '|' ||
      case when uitkomst = 'gereed' then 'goed' else 'FOUT' end);

    -- Test 8: Fred maakt zelf een taak voor de eigen werkgroep
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      insert into taken (titel, plek, werkgroep, aangemaakt_door)
        values ('X29 nieuw van Fred', plek, wg_frion, fred);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('8|Externe maakt taak voor eigen werkgroep|toegestaan|' || uitkomst || '|' ||
      case when uitkomst = 'toegestaan' then 'goed' else 'FOUT' end);

    -- Test 9: Fred maakt een taak voor een gewone werkgroep
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      insert into taken (titel, plek, werkgroep, aangemaakt_door)
        values ('X29 fout van Fred', plek, wg_a, fred);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('9|Externe maakt taak voor andere werkgroep|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 10: Fred ziet de melding bij taak F, maar niet de losse melding van Kees
    perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
    execute 'set local role authenticated';
    select string_agg(toelichting, ', ' order by toelichting) into uitkomst
    from meldingen where toelichting like 'M29 %';
    execute 'reset role';
    uitslag := uitslag || ('10|Externe ziet alleen melding bij eigen taak|M29 bij F|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'M29 bij F' then 'goed' else 'FOUT' end);

    -- Test 11: welke namen ziet Fred? Zichzelf, collega Frits en het
    -- bestuur (Jan). Niet Kees, Emma of Bea.
    perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
    execute 'set local role authenticated';
    select string_agg(split_part(naam, ' ', 1), ', ' order by naam) into uitkomst
    from gebruikers_weergave where id in (bea, jan, kees, fred, frits, emma);
    execute 'reset role';
    uitslag := uitslag || ('11|Namen die een externe ziet|TestFred, TestFrits, TestJan|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'TestFred, TestFrits, TestJan' then 'goed' else 'FOUT' end);

    -- Test 12: Kees (vrijwilliger) ziet wel alle zes de namen
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    select count(*) into n from gebruikers_weergave where id in (bea, jan, kees, fred, frits, emma);
    execute 'reset role';
    uitslag := uitslag || ('12|Namen die een vrijwilliger ziet|6|' || n || '|' ||
      case when n = 6 then 'goed' else 'FOUT' end);

    -- Test 13: beheerder Bea maakt Kees extern (met vinkje beheerder aan):
    -- rol wordt extern, vinkje gaat uit. Daarna Bea zichzelf extern: geweigerd.
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(kees, 'TestKees', 'K', 'extern', true, true, array[wg_frion]);
      execute 'reset role';
      select rol || ', ' || case when is_beheerder or krijgt_gevaar_mail then 'vinkje aan' else 'vinkjes uit' end
        into uitkomst from gebruikers where id = kees;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(bea, 'TestBea', 'B', 'extern', false, false, array[wg_frion]);
      execute 'reset role';
      uitkomst := uitkomst || ', zichzelf toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := uitkomst || ', zichzelf geweigerd';
    end;
    uitslag := uitslag || ('13|Beheerder maakt iemand extern|extern, vinkjes uit, zichzelf geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'extern, vinkjes uit, zichzelf geweigerd' then 'goed' else 'FOUT' end);

    -- Test 14: de database weigert een externe met vinkje beheerder
    -- (ook buiten het beheerscherm om)
    begin
      update gebruikers set is_beheerder = true where id = emma;
      uitkomst := 'toegestaan';
    exception when others then
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('14|Externe met vinkje beheerder|geweigerd|' || uitkomst || '|' ||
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
