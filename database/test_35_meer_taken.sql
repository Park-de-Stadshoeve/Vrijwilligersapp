-- =====================================================================
-- test_35_meer_taken.sql — controleert 35_meer_taken.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen mensen en meldingen, maakt drie taken van één
--   melding, en kijkt of de status, de rechten, Laten vervallen, Ongedaan
--   maken, het Overzicht en de weekmail kloppen. Aan het eind wordt ALLES
--   teruggedraaid. Je mag het zo vaak uitvoeren als je wilt. Alleen in DEV.
--   Er gaat geen mail weg.
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (18 regels).
--
-- Uitvoeren na 35_meer_taken.sql.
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
  jan       uuid := gen_random_uuid();   -- bestuur
  kees      uuid := gen_random_uuid();   -- melder, werkgroep B
  ella      uuid := gen_random_uuid();   -- extern, werkgroep C
  groep_a   bigint;
  groep_c   bigint;
  plaats    bigint;
  mel       bigint;
  mel2      bigint;
  t1        bigint;
  t2        bigint;
  t3        bigint;
  t4        bigint;
  los       bigint;
  uitkomst  text;
  verwacht  text;
  j         jsonb;
  uitslag   text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol) values
      (jan,  'TestJan35',  'B', 'bestuur'),
      (kees, 'TestKees35', 'K', 'vrijwilliger'),
      (ella, 'TestElla35', 'E', 'extern');
    insert into werkgroepen (naam) values ('TestGroep35A') returning id into groep_a;
    insert into werkgroepen (naam) values ('TestGroep35C') returning id into groep_c;
    insert into lidmaatschappen (gebruiker, werkgroep) values (ella, groep_c), (kees, groep_a);
    insert into plekken (naam, standaard_werkgroep) values ('TestPlek35', groep_a) returning id into plaats;
    -- gemeld in maart 2001, zodat echte meldingen de cijfers niet veranderen
    insert into meldingen (plek, foto, gemeld_door, toelichting, gemeld_op)
      values (plaats, 'test-35.jpg', kees, 'TEST mast', '2001-03-10 12:00+01') returning id into mel;
    insert into meldingen (plek, foto, gemeld_door, toelichting, gemeld_op)
      values (plaats, 'test-35b.jpg', kees, 'TEST ander', '2001-03-10 12:00+01') returning id into mel2;

    -- Test 1: Jan maakt de eerste en de tweede taak
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
      execute 'set local role authenticated';
      t1 := taak_uit_melding(mel, 'TEST nood', null, plaats, groep_a, kees, current_date, 0);
      t2 := taak_uit_melding(mel, 'TEST luik', null, plaats, groep_c, null, current_date, 1);
      select status || ' ' || aantal_gereed || '/' || aantal_taken into uitkomst
        from meldingen_met_status where id = mel;
      execute 'reset role';
    exception when others then execute 'reset role'; uitkomst := 'fout: ' || sqlerrm; end;
    verwacht := 'Toegewezen 0/2';
    uitslag := uitslag || ('1|Twee taken uit één melding|' || verwacht || '|' || uitkomst || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- Test 2: een app die het getal niet meestuurt (oude versie) mag niet per ongeluk een extra taak maken
    begin
      execute 'set local role authenticated';
      perform taak_uit_melding(mel, 'TEST dubbel', null, plaats, groep_a, null, current_date);
      execute 'reset role'; uitkomst := 'toegestaan';
    exception when others then execute 'reset role'; uitkomst := 'geweigerd'; end;
    uitslag := uitslag || ('2|Taak maken zonder te weten dat er al taken zijn|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 3: hooguit drie
    begin
      execute 'set local role authenticated';
      t3 := taak_uit_melding(mel, 'TEST derde', null, plaats, groep_a, null, current_date, 2);
      begin
        perform taak_uit_melding(mel, 'TEST vierde', null, plaats, groep_a, null, current_date, 3);
        uitkomst := 'vierde toegestaan';
      exception when others then uitkomst := sqlerrm; end;
      execute 'reset role';
    exception when others then execute 'reset role'; uitkomst := 'fout: ' || sqlerrm; end;
    uitslag := uitslag || ('3|Derde mag, vierde niet|Van één melding kun je hooguit 3 taken maken.|' || uitkomst || '|' ||
      case when uitkomst = 'Van één melding kun je hooguit 3 taken maken.' then 'goed' else 'FOUT' end);

    -- Test 4: vrijwilliger mag dit niet
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      perform taak_uit_melding(mel2, 'TEST', null, plaats, groep_a, null, current_date, 0);
      execute 'reset role'; uitkomst := 'toegestaan';
    exception when others then execute 'reset role'; uitkomst := 'geweigerd'; end;
    uitslag := uitslag || ('4|Vrijwilliger maakt taak van melding|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 5: vrijwilliger hangt een eigen taak aan een melding
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      insert into taken (titel, plek, werkgroep, toegewezen_aan, aangemaakt_door, extra_melding)
        values ('TEST stiekem', plaats, groep_a, kees, kees, mel2);
      execute 'reset role'; uitkomst := 'toegestaan';
    exception when others then execute 'reset role'; uitkomst := 'geweigerd'; end;
    uitslag := uitslag || ('5|Vrijwilliger hangt eigen taak aan een melding|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 6: externe (werkgroep C) ziet de melding via de tweede taak, en alleen die koppeling
    perform set_config('request.jwt.claims', json_build_object('sub', ella)::text, true);
    execute 'set local role authenticated';
    select (select count(*) from meldingen where id in (mel, mel2)) || ' melding, taak ' ||
           coalesce((select string_agg(case taak when t2 then 'twee' else 'andere' end, ',')
                     from taken_met_melding where melding = mel), 'geen') into uitkomst;
    execute 'reset role';
    verwacht := '1 melding, taak twee';
    uitslag := uitslag || ('6|Externe ziet melding via de extra taak|' || verwacht || '|' || uitkomst || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- Test 7: Jan ziet alle drie de koppelingen
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    select count(*)::text into uitkomst from taken_met_melding where melding = mel;
    execute 'reset role';
    uitslag := uitslag || ('7|Bestuur ziet de koppelingen|3|' || uitkomst || '|' ||
      case when uitkomst = '3' then 'goed' else 'FOUT' end);

    -- Test 8: eerste taak gereed: melding nog niet
    execute 'set local role authenticated';
    perform taak_gereed_melden(t1);
    select status || ' ' || aantal_gereed || '/' || aantal_taken into uitkomst from meldingen_met_status where id = mel;
    execute 'reset role';
    verwacht := 'Taak gemaakt 1/3';
    uitslag := uitslag || ('8|Eén van drie gereed|' || verwacht || '|' || uitkomst || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- Test 9: weekmail van de melder: deels klaar, en de taak niet dubbel onder "werkgroep"
    j := weekmail_gegevens(kees);
    select (select m->>'status' || ', ' || (m->>'opmerking') from jsonb_array_elements(j->'meldingen') m where (m->>'nr')::bigint = mel)
           || ', dubbel ' || (select count(*) from jsonb_array_elements(j->'werkgroep_gereed') x where (x->>'nr')::bigint in (t1, t2, t3))
      into uitkomst;
    verwacht := 'Taak gemaakt, 1 van 3 taken klaar, dubbel 0';
    uitslag := uitslag || ('9|Weekmail: deels klaar|' || verwacht || '|' || coalesce(uitkomst, 'leeg') || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- Test 10: een extra taak vervalt: telt niet meer mee
    execute 'set local role authenticated';
    uitkomst := case when taak_laten_vervallen(t3, 'TEST niet nodig') = mel then 'gekoppeld geweest, ' else 'onbekend, ' end;
    select uitkomst || aantal_gereed || '/' || aantal_taken into uitkomst from meldingen_met_status where id = mel;
    execute 'reset role';
    verwacht := 'gekoppeld geweest, 1/2';
    uitslag := uitslag || ('10|Extra taak laten vervallen|' || verwacht || '|' || uitkomst || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- Test 11: Ongedaan maken: hij hoort er weer bij
    execute 'set local role authenticated';
    perform taak_vervallen_terug(t3, mel);
    select aantal_gereed || '/' || aantal_taken into uitkomst from meldingen_met_status where id = mel;
    execute 'reset role';
    uitslag := uitslag || ('11|Vervallen ongedaan maken|1/3|' || uitkomst || '|' ||
      case when uitkomst = '1/3' then 'goed' else 'FOUT' end);

    -- Test 12: alles gereed: melding Gereed
    execute 'set local role authenticated';
    perform taak_toewijzen(t2, kees); perform taak_gereed_melden(t2);
    perform taak_toewijzen(t3, kees); perform taak_gereed_melden(t3);
    select status || ' ' || aantal_gereed || '/' || aantal_taken into uitkomst from meldingen_met_status where id = mel;
    execute 'reset role';
    uitslag := uitslag || ('12|Alle taken gereed|Gereed 3/3|' || uitkomst || '|' ||
      case when uitkomst = 'Gereed 3/3' then 'goed' else 'FOUT' end);

    -- Test 13: Overzicht: 2 meldingen, 1 opgelost (na meer dan 30 dagen), 1 nog niet
    execute 'set local role authenticated';
    j := rapportage_meldingen('2001-03-01', '2001-03-31');
    execute 'reset role';
    uitkomst := (j->>'gemeld') || ' gemeld, ' || (j->'opgelost'->5->>'alle') || ' opgelost, ' || (j->'opgelost'->6->>'alle') || ' nog niet';
    verwacht := '2 gemeld, 1 opgelost, 1 nog niet';
    uitslag := uitslag || ('13|Overzicht telt de melding één keer|' || verwacht || '|' || uitkomst || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- Test 14: na Gereed toch een extra taak (melding 2)
    execute 'set local role authenticated';
    t4 := taak_uit_melding(mel2, 'TEST eerst', null, plaats, groep_a, kees, current_date, 0);
    perform taak_gereed_melden(t4);
    select status into uitkomst from meldingen_met_status where id = mel2;
    los := taak_uit_melding(mel2, 'TEST later', null, plaats, groep_a, null, current_date, 1);
    select uitkomst || ' > ' || status into uitkomst from meldingen_met_status where id = mel2;
    execute 'reset role';
    verwacht := 'Gereed > Taak gemaakt';
    uitslag := uitslag || ('14|Extra taak na Gereed: weer open|' || verwacht || '|' || uitkomst || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- Test 15: extra taak weghalen (Ongedaan maken): weer Gereed
    execute 'set local role authenticated';
    delete from taken where id = los;
    select status || ' ' || aantal_taken into uitkomst from meldingen_met_status where id = mel2;
    execute 'reset role';
    uitslag := uitslag || ('15|Extra taak ongedaan maken|Gereed 1|' || uitkomst || '|' ||
      case when uitkomst = 'Gereed 1' then 'goed' else 'FOUT' end);

    -- Test 16: de EERSTE taak valt weg: de extra taak schuift door
    execute 'set local role authenticated';
    los := taak_uit_melding(mel2, 'TEST opvolger', null, plaats, groep_a, null, current_date, 1);
    perform taak_heropenen(t4);
    delete from taken where id = t4;
    execute 'reset role';
    select case when m.taak = los and t.extra_melding is null then 'doorgeschoven' else 'niet goed' end
      into uitkomst from meldingen m join taken t on t.id = los where m.id = mel2;
    uitslag := uitslag || ('16|Eerste taak weg, extra taak schuift door|doorgeschoven|' || coalesce(uitkomst, 'leeg') || '|' ||
      case when uitkomst = 'doorgeschoven' then 'goed' else 'FOUT' end);

    -- Test 17: de laatste taak vervalt: melding weer Nieuw, en "Geen actie nodig" kan weer
    execute 'set local role authenticated';
    perform taak_laten_vervallen(los, 'TEST');
    select status into uitkomst from meldingen_met_status where id = mel2;
    update meldingen set geen_actie_reden = 'TEST', geen_actie_door = jan where id = mel2 and taak is null;
    select uitkomst || ' > ' || status into uitkomst from meldingen_met_status where id = mel2;
    execute 'reset role';
    verwacht := 'Nieuw > Geen actie nodig';
    uitslag := uitslag || ('17|Laatste taak weg: melding weer Nieuw|' || verwacht || '|' || uitkomst || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- Test 18: melding verwijderd: de extra taken blijven bestaan, zonder melding
    delete from meldingen where id = mel;
    select count(*) || ' taken, ' || count(extra_melding) || ' met melding' into uitkomst
      from taken where id in (t1, t2, t3);
    verwacht := '3 taken, 0 met melding';
    uitslag := uitslag || ('18|Melding weg: taken blijven|' || verwacht || '|' || uitkomst || '|' ||
      case when uitkomst = verwacht then 'goed' else 'FOUT' end);

    -- ===== Alles terugdraaien =====
    raise exception 'KLAAR';
  exception when others then
    execute 'reset role';
    perform set_config('request.jwt.claims', '', true);
    if sqlerrm <> 'KLAAR' then
      uitslag := uitslag || ('0|Voorbereiding of een van de tests|gelukt|' || replace(sqlerrm, '|', '/') || '|FOUT');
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
