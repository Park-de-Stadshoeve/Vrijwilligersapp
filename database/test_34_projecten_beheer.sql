-- =====================================================================
-- test_34_projecten_beheer.sql — controleert 34_projecten_beheer.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt vier verzonnen gebruikers en een paar projecten, en kijkt wie
--   wat mag. Alles wordt aan het eind teruggedraaid. Je mag het zo vaak
--   uitvoeren als je wilt.
--
--   De verzonnen gebruikers:
--     Vera    vrijwilliger
--     Bram    vrijwilliger met het vinkje beheerder
--     Jan     bestuur, geen beheerder
--     Rita    beheerder (er moet er altijd één overblijven als Bram stopt)
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (10 tests).
--
-- Uitvoeren na 34_projecten_beheer.sql (alleen in het testproject; er moet
-- minstens één werkgroep en één plek zijn).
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
  vera     uuid := gen_random_uuid();
  bram     uuid := gen_random_uuid();
  jan      uuid := gen_random_uuid();
  rita     uuid := gen_random_uuid();
  p1       bigint;
  p2       bigint;
  p3       bigint;
  aantal   integer;
  uitslag  text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder) values
      (vera, 'TestVera', 'V', 'vrijwilliger', false),
      (bram, 'TestBram', 'B', 'vrijwilliger', true),
      (jan,  'TestJan',  'J', 'bestuur',      false),
      (rita, 'TestRita', 'R', 'bestuur',      true);

    -- Test 1: Bram (beheerder, geen bestuur) maakt een project aan
    perform set_config('request.jwt.claims', json_build_object('sub', bram)::text, true);
    execute 'set local role authenticated';
    insert into projecten (naam) values ('TestProject van Bram') returning id into p1;
    execute 'reset role';
    uitslag := uitslag || ('1|Beheerder maakt project|toegestaan|' ||
      case when p1 is not null then 'toegestaan' else 'niets' end || '|' ||
      case when p1 is not null then 'goed' else 'FOUT' end);

    -- Test 2: Bram wijzigt de naam en rondt het project af
    execute 'set local role authenticated';
    update projecten set naam = 'TestProject nieuwe naam', actief = false where id = p1;
    execute 'reset role';
    select count(*) into aantal from projecten where id = p1 and naam = 'TestProject nieuwe naam' and not actief;
    uitslag := uitslag || ('2|Beheerder wijzigt en rondt af|1|' || aantal || '|' ||
      case when aantal = 1 then 'goed' else 'FOUT' end);

    -- Test 3: Bram verwijdert een project zonder taken
    execute 'set local role authenticated';
    insert into projecten (naam) values ('TestProject leeg') returning id into p2;
    delete from projecten where id = p2;
    execute 'reset role';
    select count(*) into aantal from projecten where id = p2;
    uitslag := uitslag || ('3|Beheerder verwijdert leeg project|0 over|' || aantal || ' over|' ||
      case when aantal = 0 then 'goed' else 'FOUT' end);

    -- Test 4: een project met een taak kan niet weg, ook niet door een beheerder
    insert into taken (titel, plek, werkgroep, aangemaakt_door, project)
      values ('TestTaak', (select min(id) from plekken), (select min(id) from werkgroepen), jan, p1);
    begin
      execute 'set local role authenticated';
      delete from projecten where id = p1;
      execute 'reset role';
      uitslag := uitslag || '4|Project met taak verwijderen|geweigerd|toegestaan|FOUT'::text;
    exception when foreign_key_violation then
      execute 'reset role';
      uitslag := uitslag || '4|Project met taak verwijderen|geweigerd|geweigerd|goed'::text;
    end;

    -- Test 5: Jan (bestuur, geen beheerder) kan alles nog
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    insert into projecten (naam) values ('TestProject van Jan') returning id into p3;
    update projecten set actief = false where id = p3;
    execute 'reset role';
    select count(*) into aantal from projecten where id = p3 and not actief;
    uitslag := uitslag || ('5|Bestuur maakt en rondt af|1|' || aantal || '|' ||
      case when aantal = 1 then 'goed' else 'FOUT' end);

    -- Test 6: Vera (vrijwilliger) maakt een project aan
    perform set_config('request.jwt.claims', json_build_object('sub', vera)::text, true);
    begin
      execute 'set local role authenticated';
      insert into projecten (naam) values ('TestProject van Vera');
      execute 'reset role';
      uitslag := uitslag || '6|Vrijwilliger maakt project|geweigerd|toegestaan|FOUT'::text;
    exception when insufficient_privilege then
      execute 'reset role';
      uitslag := uitslag || '6|Vrijwilliger maakt project|geweigerd|geweigerd|goed'::text;
    end;

    -- Test 7: Vera wijzigt en verwijdert (de regel laat dat stil niets doen)
    execute 'set local role authenticated';
    update projecten set naam = 'TestProject gekaapt' where id = p3;
    delete from projecten where id = p3;
    execute 'reset role';
    select count(*) into aantal from projecten where id = p3 and naam = 'TestProject van Jan';
    uitslag := uitslag || ('7|Vrijwilliger wijzigt of verwijdert|blijft staan|' ||
      case when aantal = 1 then 'blijft staan' else 'veranderd' end || '|' ||
      case when aantal = 1 then 'goed' else 'FOUT' end);

    -- Test 8: Bram stopt (niet meer actief) en mag dan niets meer
    update gebruikers set actief = false where id = bram;
    perform set_config('request.jwt.claims', json_build_object('sub', bram)::text, true);
    begin
      execute 'set local role authenticated';
      insert into projecten (naam) values ('TestProject na stoppen');
      execute 'reset role';
      uitslag := uitslag || '8|Gestopte beheerder maakt project|geweigerd|toegestaan|FOUT'::text;
    exception when insufficient_privilege then
      execute 'reset role';
      uitslag := uitslag || '8|Gestopte beheerder maakt project|geweigerd|geweigerd|goed'::text;
    end;

    -- Test 9: Jan rondt een project af met een open, een gereed en een vervallen taak
    update projecten set actief = true where id = p3;
    insert into taken (titel, plek, werkgroep, aangemaakt_door, project)
      values ('TestOpen', (select min(id) from plekken), (select min(id) from werkgroepen), jan, p3);
    insert into taken (titel, plek, werkgroep, aangemaakt_door, project, status, toegewezen_aan, gereed_gemeld_door, gereed_gemeld_op)
      values ('TestGereed', (select min(id) from plekken), (select min(id) from werkgroepen), jan, p3, 'gereed', jan, jan, now());
    insert into taken (titel, plek, werkgroep, aangemaakt_door, project, status, vervallen_door, vervallen_op)
      values ('TestVervallen', (select min(id) from plekken), (select min(id) from werkgroepen), jan, p3, 'vervallen', jan, now());
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    begin
      execute 'set local role authenticated';
      update projecten set actief = false where id = p3;
      execute 'reset role';
      uitslag := uitslag || '9|Afronden met een open taak|geweigerd|toegestaan|FOUT'::text;
    exception when raise_exception then
      execute 'reset role';
      uitslag := uitslag || ('9|Afronden met een open taak|geweigerd|geweigerd: ' || sqlerrm || '|goed');
    end;

    -- Test 10: de naam wijzigen mag wel; en na het vervallen van de open taak ook afronden
    execute 'set local role authenticated';
    update projecten set naam = 'TestProject andere naam' where id = p3;
    execute 'reset role';
    update taken set status = 'vervallen', vervallen_door = jan, vervallen_op = now()
      where project = p3 and status = 'open';
    execute 'set local role authenticated';
    update projecten set actief = false where id = p3;
    execute 'reset role';
    select count(*) into aantal from projecten where id = p3 and naam = 'TestProject andere naam' and not actief;
    uitslag := uitslag || ('10|Alles gereed of vervallen: afronden|1|' || aantal || '|' ||
      case when aantal = 1 then 'goed' else 'FOUT' end);

    raise exception 'TERUGDRAAIEN';   -- alles hierboven weer weg
  exception when others then
    execute 'reset role';
    if sqlerrm <> 'TERUGDRAAIEN' then
      uitslag := uitslag || ('0|Test kon niet draaien|gelukt|fout: ' || sqlerrm || '|FOUT');
    end if;
  end;

  insert into testuitslag
  select split_part(u, '|', 1)::integer, split_part(u, '|', 2), split_part(u, '|', 3),
         split_part(u, '|', 4), split_part(u, '|', 5)
  from unnest(uitslag) u;
  perform set_config('request.jwt.claims', '', true);
end $$;

select nr, wat, verwacht, uitkomst, goed
from testuitslag
order by nr;
