-- =====================================================================
-- test_21_herhaling.sql — controleert 21_herhaling.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen gebruikers, taken en projecten, meldt taken gereed
--   en weer open, en kijkt of de volgende keer goed wordt klaargezet en
--   weer weggehaald. Daarna ruimt het alles weer op. Je mag het zo vaak
--   uitvoeren als je wilt.
--
--   De verzonnen gebruikers:
--     Jan     bestuur
--     Kees    vrijwilliger, werkgroep Klussen
--     Tom     vrijwilliger, werkgroep Klussen
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan.
--
-- Uitvoeren na 21_herhaling.sql. Supabase kan waarschuwen voor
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
  jan      uuid := gen_random_uuid();
  kees     uuid := gen_random_uuid();
  tom      uuid := gen_random_uuid();
  plek     bigint;
  klussen  bigint;
  lopend   bigint;
  afgerond bigint;
  taak1    bigint;
  taak2    bigint;
  taak3    bigint;
  taak4    bigint;
  taak5    bigint;
  t        taken;
  v        taken;
  volgende bigint;   -- nummer van de volgende keer
begin
  -- ===== Voorbereiding (als beheerder van de database) =====
  -- Een plek en een werkgroep die meedoen. Niet op naam zoeken: in het
  -- testproject kunnen namen veranderd zijn (beheerscherm uitproberen).
  -- ("klussen" is hier alleen de naam van de variabele.)
  select id into plek from plekken where actief order by id limit 1;
  select id into klussen from werkgroepen where actief order by id limit 1;
  if plek is null or klussen is null then
    raise exception 'Test kan niet: er is geen plek of werkgroep die meedoet.';
  end if;
  insert into gebruikers (id, voornaam, achternaam_letter, rol) values
    (jan,  'TestJan',  'J', 'bestuur'),
    (kees, 'TestKees', 'K', 'vrijwilliger'),
    (tom,  'TestTom',  'T', 'vrijwilliger');
  insert into lidmaatschappen (gebruiker, werkgroep) values (kees, klussen), (tom, klussen);
  insert into projecten (naam) values ('TEST lopend project') returning id into lopend;
  insert into projecten (naam, actief) values ('TEST afgerond project', false) returning id into afgerond;

  -- taak 1: elke maand, datum over 10 dagen, project loopt, op naam van Kees
  insert into taken (titel, omschrijving, plek, werkgroep, project, herhaling, deadline, toegewezen_aan, aangemaakt_door)
  values ('TEST maandtaak', 'Uitleg', plek, klussen, lopend, 'maand', current_date + 10, kees, jan)
  returning id into taak1;
  -- taak 2: elke maand, datum 70 dagen geleden (heel laat), project afgerond
  insert into taken (titel, plek, werkgroep, project, herhaling, deadline, toegewezen_aan, aangemaakt_door)
  values ('TEST late taak', plek, klussen, afgerond, 'maand', current_date - 70, kees, jan)
  returning id into taak2;
  -- taak 3: herhaalt niet
  insert into taken (titel, plek, werkgroep, deadline, toegewezen_aan, aangemaakt_door)
  values ('TEST gewone taak', plek, klussen, current_date + 5, kees, jan)
  returning id into taak3;
  -- taak 4: elk kwartaal, voor de test "volgende keer al opgepakt"
  insert into taken (titel, plek, werkgroep, herhaling, deadline, toegewezen_aan, aangemaakt_door)
  values ('TEST kwartaaltaak', plek, klussen, 'kwartaal', current_date + 3, kees, jan)
  returning id into taak4;
  -- taak 5: herhaalt niet, voor de test "vrijwilliger zet herhaling"
  insert into taken (titel, plek, werkgroep, deadline, aangemaakt_door)
  values ('TEST taak zonder herhaling', plek, klussen, current_date + 5, jan)
  returning id into taak5;


  -- Test 1: Kees meldt de maandtaak gereed: de volgende keer staat klaar
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_gereed_melden(taak1, null);
    execute 'reset role';
    select * into t from taken where id = taak1;
    select * into v from taken where id = t.volgende_taak;
    insert into testuitslag values (1, 'Gereed melden zet de volgende keer klaar', 'nieuwe taak, vrij, 1 maand later',
      coalesce(v.titel || ' / ' || v.deadline || ' / ' || coalesce(v.toegewezen_aan::text, 'vrij'), 'geen nieuwe taak'),
      case when v.id is not null and v.status = 'open' and v.toegewezen_aan is null
                and v.deadline = (t.deadline + interval '1 month')::date
                -- sinds 27_later.sql gaat het project nooit mee (vóór 27: v.project = lopend)
                and v.herhaling = 'maand' and v.project is null
                and v.omschrijving = 'Uitleg' and v.werkgroep = klussen and v.plek = plek
           then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (1, 'Gereed melden zet de volgende keer klaar', 'nieuwe taak', 'fout: ' || sqlerrm, 'FOUT');
  end;

  -- Test 2: Kees zet de maandtaak weer open (Ongedaan maken): volgende keer weg
  begin
    select volgende_taak into volgende from taken where id = taak1;   -- nummer onthouden
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_heropenen(taak1);
    execute 'reset role';
    select * into t from taken where id = taak1;
    insert into testuitslag values (2, 'Weer openen haalt de volgende keer weg', 'weg, taak herhaalt nog',
      case when exists (select 1 from taken where id = volgende) then 'nog aanwezig' else 'weg' end
        || ' / herhaling ' || coalesce(t.herhaling, 'leeg'),
      case when not exists (select 1 from taken where id = volgende)
                and t.status = 'open' and t.herhaling = 'maand' and t.volgende_taak is null
           then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (2, 'Weer openen haalt de volgende keer weg', 'weg', 'fout: ' || sqlerrm, 'FOUT');
  end;

  -- Test 3: heel laat gereed gemeld: de nieuwe datum ligt na vandaag, in het ritme
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_gereed_melden(taak2, null);
    execute 'reset role';
    select * into t from taken where id = taak2;
    select * into v from taken where id = t.volgende_taak;
    insert into testuitslag values (3, 'Laat gereed: eerstvolgende datum na vandaag', 'na vandaag, eerste in het ritme',
      coalesce(v.deadline::text, 'geen nieuwe taak'),
      case when v.deadline > current_date
                and (v.deadline - interval '1 month')::date <= current_date
                and exists (select 1 from generate_series(1, 12) n
                            where (t.deadline + n * interval '1 month')::date = v.deadline)
           then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (3, 'Laat gereed: eerstvolgende datum na vandaag', 'na vandaag', 'fout: ' || sqlerrm, 'FOUT');
  end;

  -- Test 4: afgerond project gaat niet mee
  select * into t from taken where id = taak2;
  select * into v from taken where id = t.volgende_taak;
  insert into testuitslag values (4, 'Afgerond project gaat niet mee', 'geen project',
    coalesce(v.project::text, 'geen project'),
    case when v.id is not null and v.project is null then 'goed' else 'FOUT' end);

  -- Test 5: een taak zonder herhaling gereed melden: geen nieuwe taak
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_gereed_melden(taak3, null);
    execute 'reset role';
    select * into t from taken where id = taak3;
    insert into testuitslag values (5, 'Zonder herhaling: geen volgende keer', 'geen nieuwe taak',
      coalesce(t.volgende_taak::text, 'geen nieuwe taak'),
      case when t.status = 'gereed' and t.volgende_taak is null then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (5, 'Zonder herhaling: geen volgende keer', 'geen nieuwe taak', 'fout: ' || sqlerrm, 'FOUT');
  end;

  -- Test 6: volgende keer al opgepakt door Tom, dan weer openen:
  --         volgende keer blijft, heropende taak herhaalt niet meer
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_gereed_melden(taak4, null);
    execute 'reset role';
    select * into t from taken where id = taak4;
    perform set_config('request.jwt.claims', json_build_object('sub', tom)::text, true);
    execute 'set local role authenticated';
    perform taak_oppakken(t.volgende_taak);
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    perform taak_heropenen(taak4);
    execute 'reset role';
    select * into v from taken where id = t.volgende_taak;
    select * into t from taken where id = taak4;
    insert into testuitslag values (6, 'Volgende keer al opgepakt, dan weer openen', 'blijft staan, oude herhaalt niet meer',
      coalesce('volgende op naam van Tom: ' || (v.toegewezen_aan = tom)::text, 'volgende weg')
        || ' / herhaling oude taak ' || coalesce(t.herhaling, 'leeg'),
      case when v.id is not null and v.toegewezen_aan = tom and t.status = 'open' and t.herhaling is null
           then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (6, 'Volgende keer al opgepakt, dan weer openen', 'blijft staan', 'fout: ' || sqlerrm, 'FOUT');
  end;

  -- Test 7: een vrijwilliger zet zelf een herhaling (mag niet)
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    update taken set herhaling = 'week' where id = taak5;
    execute 'reset role';
    select * into t from taken where id = taak5;
    insert into testuitslag values (7, 'Vrijwilliger zet een herhaling', 'niet gewijzigd',
      coalesce(t.herhaling, 'niet gewijzigd'),
      case when t.herhaling is null then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (7, 'Vrijwilliger zet een herhaling', 'niet gewijzigd', 'geweigerd: ' || sqlerrm, 'goed');
  end;

  -- Test 8: bestuur zet een herhaling (mag)
  begin
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    update taken set herhaling = 'jaar' where id = taak5;
    execute 'reset role';
    select * into t from taken where id = taak5;
    insert into testuitslag values (8, 'Bestuur zet een herhaling', 'jaar',
      coalesce(t.herhaling, 'niet gewijzigd'),
      case when t.herhaling = 'jaar' then 'goed' else 'FOUT' end);
  exception when others then
    execute 'reset role';
    insert into testuitslag values (8, 'Bestuur zet een herhaling', 'jaar', 'geweigerd: ' || sqlerrm, 'FOUT');
  end;

  -- Test 9: een onbekende herhaling (mag niet)
  begin
    update taken set herhaling = 'elke dag' where id = taak5;
    insert into testuitslag values (9, 'Onbekende herhaling', 'geweigerd', 'toegestaan', 'FOUT');
  exception when others then
    insert into testuitslag values (9, 'Onbekende herhaling', 'geweigerd', 'geweigerd: ' || sqlerrm, 'goed');
  end;

  -- Test 10: elke maand vanaf de 31e: blijft de 31e als het kan
  insert into testuitslag values (10, 'Maand vanaf 31 januari 2099', '2099-02-28',
    volgende_datum(date '2099-01-31', 'maand')::text,
    case when volgende_datum(date '2099-01-31', 'maand') = date '2099-02-28' then 'goed' else 'FOUT' end);


  -- ===== Opruimen (als beheerder van de database) =====
  execute 'reset role';
  perform set_config('request.jwt.claims', '', true);
  delete from taken      where aangemaakt_door in (jan, kees, tom);
  delete from projecten  where id in (lopend, afgerond);
  delete from gebruikers where id in (jan, kees, tom);
end $$;

select nr, wat, verwacht, uitkomst, goed
from testuitslag
order by nr;
