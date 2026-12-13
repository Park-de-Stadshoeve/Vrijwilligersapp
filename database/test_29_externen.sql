-- =====================================================================
-- test_29_externen.sql — controleert 29_externen.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen mensen, werkgroepen, externe partijen, taken en
--   meldingen, en kijkt wie wat ziet en mag. Aan het eind wordt ALLES
--   teruggedraaid. Je mag het zo vaak uitvoeren als je wilt. Alleen in DEV.
--
--   De verzonnen mensen:
--     TestBea    vrijwilliger met vinkje beheerder
--     TestJan    bestuur
--     TestKees   vrijwilliger in TestWerkgroepA29
--     TestPiet   vrijwilliger in TestWerkgroepB29
--     TestFred   extern, partij TestPartij1
--     TestFrits  extern, partij TestPartij1
--     TestEmma   extern, partij TestPartij2
--
--   De verzonnen taken (allemaal open):
--     A  werkgroep B, gewone taak
--     B  werkgroep A, voor TestPartij1 (met een melding van Kees erbij)
--     C  werkgroep A, gewone taak
--     D  werkgroep A, voor TestPartij2
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (17 regels).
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
  piet   uuid := gen_random_uuid();
  fred   uuid := gen_random_uuid();
  frits  uuid := gen_random_uuid();
  emma   uuid := gen_random_uuid();
  wg_a   bigint;
  wg_b   bigint;
  p1     bigint;
  p2     bigint;
  plek   bigint;
  taak_a bigint;
  taak_b bigint;
  taak_c bigint;
  taak_d bigint;
  taak_e bigint;
  taak_f bigint;
  m_bij_b    bigint;
  m_zonder   bigint;
  n          integer;
  uitkomst   text;
  uitslag    text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien

begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into externe_partijen (naam) values ('TestPartij1 29') returning id into p1;
    insert into externe_partijen (naam) values ('TestPartij2 29') returning id into p2;
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder, actief, externe_partij) values
      (bea,   'TestBea',   'B', 'vrijwilliger', true,  true, null),
      (jan,   'TestJan',   'J', 'bestuur',      false, true, null),
      (kees,  'TestKees',  'K', 'vrijwilliger', false, true, null),
      (piet,  'TestPiet',  'P', 'vrijwilliger', false, true, null),
      (fred,  'TestFred',  'F', 'extern',       false, true, p1),
      (frits, 'TestFrits', 'F', 'extern',       false, true, p1),
      (emma,  'TestEmma',  'E', 'extern',       false, true, p2);
    insert into werkgroepen (naam) values ('TestWerkgroepA29') returning id into wg_a;
    insert into werkgroepen (naam) values ('TestWerkgroepB29') returning id into wg_b;
    insert into lidmaatschappen (gebruiker, werkgroep) values (kees, wg_a), (piet, wg_b);
    insert into plekken (naam, volgorde) values ('TestPlek29', 900029) returning id into plek;

    insert into taken (titel, plek, werkgroep, aangemaakt_door)
      values ('X29 A', plek, wg_b, jan) returning id into taak_a;
    insert into taken (titel, plek, werkgroep, aangemaakt_door, externe_partij)
      values ('X29 B', plek, wg_a, jan, p1) returning id into taak_b;
    insert into taken (titel, plek, werkgroep, aangemaakt_door)
      values ('X29 C', plek, wg_a, jan) returning id into taak_c;
    insert into taken (titel, plek, werkgroep, aangemaakt_door, externe_partij)
      values ('X29 D', plek, wg_a, jan, p2) returning id into taak_d;
    insert into meldingen (plek, foto, toelichting, gemeld_door, taak)
      values (plek, kees::text || '/' || gen_random_uuid()::text || '.jpg', 'M29 bij B', kees, taak_b)
      returning id into m_bij_b;
    insert into meldingen (plek, foto, toelichting, gemeld_door)
      values (plek, kees::text || '/' || gen_random_uuid()::text || '.jpg', 'M29 zonder taak', kees)
      returning id into m_zonder;


    -- Test 1: Kees (vrijwilliger, werkgroep A) ziet taak A van werkgroep B
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    select count(*) into n from taken where id = taak_a;
    execute 'reset role';
    uitslag := uitslag || ('1|Vrijwilliger ziet taak van andere werkgroep|zichtbaar|' ||
      case when n = 1 then 'zichtbaar' else 'niet zichtbaar' end || '|' || case when n = 1 then 'goed' else 'FOUT' end);

    -- Test 2: Kees pakt taak A (andere werkgroep) op
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      perform taak_oppakken(taak_a);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('2|Vrijwilliger pakt taak van andere werkgroep op|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 3: Kees pakt taak B op (eigen werkgroep, maar voor TestPartij1)
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      perform taak_oppakken(taak_b);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('3|Vrijwilliger pakt taak voor een partij op|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 4: Fred (TestPartij1) ziet van A, B, C, D alleen B
    perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
    execute 'set local role authenticated';
    select coalesce(string_agg(titel, ', ' order by titel), 'niets') into uitkomst
      from taken where id in (taak_a, taak_b, taak_c, taak_d);
    execute 'reset role';
    uitslag := uitslag || ('4|Externe ziet alleen taken van eigen partij|X29 B|' || uitkomst || '|' ||
      case when uitkomst = 'X29 B' then 'goed' else 'FOUT' end);

    -- Test 5: Fred pakt gewone taak C op (ziet hem niet, probeert het toch)
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      perform taak_oppakken(taak_c);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('5|Externe pakt gewone taak op|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 6: Fred pakt taak B op; de taak blijft voor TestPartij1
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      perform taak_oppakken(taak_b);
      execute 'reset role';
      select case when toegewezen_aan = fred and externe_partij = p1 then 'van Fred, voor partij 1' else 'anders' end
        into uitkomst from taken where id = taak_b;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('6|Externe pakt taak van eigen partij op|van Fred, voor partij 1|' || uitkomst || '|' ||
      case when uitkomst = 'van Fred, voor partij 1' then 'goed' else 'FOUT' end);

    -- Test 7: Fred geeft taak B aan collega Frits
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      perform taak_toewijzen(taak_b, frits);
      execute 'reset role';
      select case when toegewezen_aan = frits then 'van Frits' else 'anders' end into uitkomst from taken where id = taak_b;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('7|Externe wijst toe aan collega|van Frits|' || uitkomst || '|' ||
      case when uitkomst = 'van Frits' then 'goed' else 'FOUT' end);

    -- Test 8: Fred geeft taak B aan vrijwilliger Kees
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      perform taak_toewijzen(taak_b, kees);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('8|Externe wijst toe aan een vrijwilliger|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 9: welke namen ziet Fred? Wel collega Frits en bestuurslid Jan, niet Kees.
    perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
    execute 'set local role authenticated';
    select 'Frits ' || case when exists (select 1 from gebruikers_weergave where id = frits) then 'ja' else 'nee' end
        || ', Jan '  || case when exists (select 1 from gebruikers_weergave where id = jan)   then 'ja' else 'nee' end
        || ', Kees ' || case when exists (select 1 from gebruikers_weergave where id = kees)  then 'ja' else 'nee' end
      into uitkomst;
    execute 'reset role';
    uitslag := uitslag || ('9|Namen die een externe ziet|Frits ja, Jan ja, Kees nee|' || uitkomst || '|' ||
      case when uitkomst = 'Frits ja, Jan ja, Kees nee' then 'goed' else 'FOUT' end);

    -- Test 10: Fred ziet de melding bij taak B, niet de andere melding van Kees
    perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
    execute 'set local role authenticated';
    select coalesce(string_agg(toelichting, ', ' order by toelichting), 'niets') into uitkomst
      from meldingen where id in (m_bij_b, m_zonder);
    execute 'reset role';
    uitslag := uitslag || ('10|Externe ziet alleen de melding bij eigen taak|M29 bij B|' || uitkomst || '|' ||
      case when uitkomst = 'M29 bij B' then 'goed' else 'FOUT' end);

    -- Test 11: Fred maakt zelf een taak
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      execute format('insert into taken (titel, plek, werkgroep) values (''X29 eigen'', %s, %s)', plek, wg_a);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('11|Externe maakt een taak|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 12: Kees maakt een taak voor een externe partij
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      execute format('insert into taken (titel, plek, werkgroep, externe_partij) values (''X29 kees'', %s, %s, %s)',
                     plek, wg_a, p1);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('12|Vrijwilliger maakt een taak voor een partij|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 13: bestuur geeft taak C aan TestPartij2, daarna aan Kees:
    -- de partij gaat dan vanzelf weg
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
      execute 'set local role authenticated';
      perform taak_aan_partij(taak_c, p2);
      execute 'reset role';
      select case when externe_partij = p2 and toegewezen_aan is null then 'partij 2' else 'anders' end
        into uitkomst from taken where id = taak_c;
      execute 'set local role authenticated';
      perform taak_toewijzen(taak_c, kees);
      execute 'reset role';
      select uitkomst || ' -> ' || case when externe_partij is null and toegewezen_aan = kees then 'Kees, geen partij' else 'anders' end
        into uitkomst from taken where id = taak_c;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('13|Bestuur: aan partij, dan aan vrijwilliger|partij 2 -> Kees, geen partij|' || uitkomst || '|' ||
      case when uitkomst = 'partij 2 -> Kees, geen partij' then 'goed' else 'FOUT' end);

    -- Test 14: Emma (TestPartij2) ziet van A, B, D alleen D
    perform set_config('request.jwt.claims', json_build_object('sub', emma)::text, true);
    execute 'set local role authenticated';
    select coalesce(string_agg(titel, ', ' order by titel), 'niets') into uitkomst
      from taken where id in (taak_a, taak_b, taak_d);
    execute 'reset role';
    uitslag := uitslag || ('14|Andere partij ziet alleen eigen taak|X29 D|' || uitkomst || '|' ||
      case when uitkomst = 'X29 D' then 'goed' else 'FOUT' end);

    -- Test 15: terugkerende taak voor TestPartij1, Fred meldt gereed:
    -- de volgende keer is weer voor TestPartij1, op niemands naam
    insert into taken (titel, plek, werkgroep, aangemaakt_door, toegewezen_aan, herhaling, deadline)
      values ('X29 E', plek, wg_a, jan, fred, 'maand', current_date) returning id into taak_e;
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      perform taak_gereed_melden(taak_e, null);
      execute 'reset role';
      select case when v.id is null then 'geen volgende'
                  when v.externe_partij = p1 and v.toegewezen_aan is null then 'partij 1, niemand'
                  else 'anders' end
        into uitkomst
        from taken t left join taken v on v.id = t.volgende_taak where t.id = taak_e;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('15|Volgende keer blijft voor de partij|partij 1, niemand|' || uitkomst || '|' ||
      case when uitkomst = 'partij 1, niemand' then 'goed' else 'FOUT' end);

    -- Test 16: beheerder maakt Piet extern zonder partij (geweigerd), dan
    -- met TestPartij1: werkgroepen weg, en zijn open taak gaat mee naar de partij
    insert into taken (titel, plek, werkgroep, aangemaakt_door, toegewezen_aan)
      values ('X29 F', plek, wg_b, jan, piet) returning id into taak_f;
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(piet, 'TestPiet', 'P', 'extern', false, false, array[wg_b], null);
      execute 'reset role';
      uitkomst := 'zonder partij toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'zonder partij geweigerd';
    end;
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(piet, 'TestPiet', 'P', 'extern', true, false, array[wg_b], p1);
      execute 'reset role';
      select uitkomst || ', ' || (select count(*) from lidmaatschappen where gebruiker = piet)::text || ' werkgroepen, '
          || case when (select externe_partij from taken where id = taak_f) = p1 then 'taak mee' else 'taak niet mee' end
          || ', ' || case when (select is_beheerder from gebruikers where id = piet) then 'beheerder' else 'geen beheerder' end
        into uitkomst;
    exception when others then
      execute 'reset role';
      uitkomst := uitkomst || ', met partij geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('16|Beheerder maakt iemand extern|zonder partij geweigerd, 0 werkgroepen, taak mee, geen beheerder|' ||
      uitkomst || '|' ||
      case when uitkomst = 'zonder partij geweigerd, 0 werkgroepen, taak mee, geen beheerder' then 'goed' else 'FOUT' end);

    -- Test 17: Fred meldt taak B gereed (die nu bij collega Frits staat)
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', fred)::text, true);
      execute 'set local role authenticated';
      perform taak_gereed_melden(taak_b, null);
      execute 'reset role';
      select status into uitkomst from taken where id = taak_b;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('17|Externe meldt taak van collega gereed|gereed|' || uitkomst || '|' ||
      case when uitkomst = 'gereed' then 'goed' else 'FOUT' end);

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
