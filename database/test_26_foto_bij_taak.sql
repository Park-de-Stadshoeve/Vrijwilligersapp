-- =====================================================================
-- test_26_foto_bij_taak.sql — controleert 26_foto_bij_taak.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen gebruikers, werkgroepen en nep-foto's (alleen de
--   naam, geen echt plaatje) en kijkt wie een foto bij een taak mag
--   gebruiken en zien. Aan het eind wordt ALLES teruggedraaid, ook de
--   nep-foto's. Je mag het zo vaak uitvoeren als je wilt. Alleen in DEV.
--
--   De verzonnen mensen:
--     TestJan   bestuur
--     TestKees  vrijwilliger in TestWerkgroep26a
--     TestTom   vrijwilliger in TestWerkgroep26b
--     TestEvi   externe in TestWerkgroep26b
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (8 regels).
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
  jan      uuid := gen_random_uuid();
  kees     uuid := gen_random_uuid();
  tom      uuid := gen_random_uuid();
  evi      uuid := gen_random_uuid();
  wg_a     bigint;
  wg_b     bigint;
  plek     bigint;
  foto_kees text;
  foto_tom  text;
  foto_jan  text;
  taak_her  bigint;
  aantal   integer;
  uitkomst text;
  nrs      integer[];
  wie      uuid[];
  wat      text[];
  opdracht text[];
  verwacht text[];
  i        integer;
  uitslag  text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder, actief) values
      (jan,  'TestJan',  'J', 'bestuur',      false, true),
      (kees, 'TestKees', 'K', 'vrijwilliger', false, true),
      (tom,  'TestTom',  'T', 'vrijwilliger', false, true),
      (evi,  'TestEvi',  'E', 'extern',       false, true);
    insert into werkgroepen (naam) values ('TestWerkgroep26a') returning id into wg_a;
    insert into werkgroepen (naam) values ('TestWerkgroep26b') returning id into wg_b;
    insert into lidmaatschappen (gebruiker, werkgroep) values (kees, wg_a), (tom, wg_b), (evi, wg_b);
    insert into plekken (naam, volgorde) values ('TestPlek26', 900002) returning id into plek;

    -- Nep-foto's, elk in de eigen map. Die van Jan is 8 dagen oud (voor test 6).
    foto_kees := kees || '/test26-kees.jpg';
    foto_tom  := tom  || '/test26-tom.jpg';
    foto_jan  := jan  || '/test26-jan.jpg';
    insert into storage.objects (bucket_id, name) values ('fotos', foto_kees), ('fotos', foto_tom);
    insert into storage.objects (bucket_id, name, created_at)
      values ('fotos', foto_jan, now() - interval '8 days');

    -- ===== Aanmaken met een foto: 1 t/m 3 =====
    nrs      := array[1, 2, 3];
    wie      := array[kees, kees, jan];
    wat      := array[
      'Kees: taak met een foto uit zijn eigen map',
      'Kees: taak met een foto uit de map van Tom',
      'Bestuur: taak met een foto (blijft mogen)'];
    opdracht := array[
      format('insert into taken (titel, plek, werkgroep, foto_vooraf) values (''F1'', %s, %s, %L)', plek, wg_a, foto_kees),
      format('insert into taken (titel, plek, werkgroep, foto_vooraf) values (''F2'', %s, %s, %L)', plek, wg_a, foto_tom),
      format('insert into taken (titel, plek, werkgroep, foto_vooraf) values (''F3'', %s, %s, %L)', plek, wg_a, foto_jan)];
    verwacht := array['toegestaan', 'geweigerd', 'toegestaan'];

    for i in 1 .. array_length(nrs, 1) loop
      begin
        perform set_config('request.jwt.claims', json_build_object('sub', wie[i])::text, true);
        execute 'set local role authenticated';
        execute opdracht[i];
        execute 'reset role';
        uitkomst := 'toegestaan';
      exception when others then
        execute 'reset role';
        uitkomst := 'geweigerd';
      end;
      uitslag := uitslag || (nrs[i] || '|' || wat[i] || '|' || verwacht[i] || '|' || uitkomst || '|' ||
        case when uitkomst = verwacht[i] then 'goed' else 'FOUT' end);
    end loop;

    -- ===== Wie ziet de foto van Jan (bij taak F3, werkgroep van Kees)? =====

    -- Test 4: Kees (zelfde werkgroep) ziet hem
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    select count(*) into aantal from storage.objects where name = foto_jan;
    execute 'reset role';
    uitslag := uitslag || ('4|Kees ziet de foto bij een taak van zijn werkgroep|1|' || aantal || '|' ||
      case when aantal = 1 then 'goed' else 'FOUT' end);

    -- Test 5: Tom (andere werkgroep) ziet hem ook: sinds 29_externen.sql ziet
    -- elke vrijwilliger alle taken
    perform set_config('request.jwt.claims', json_build_object('sub', tom)::text, true);
    execute 'set local role authenticated';
    select count(*) into aantal from storage.objects where name = foto_jan;
    execute 'reset role';
    uitslag := uitslag || ('5|Tom ziet de foto bij een taak van een andere werkgroep|1|' || aantal || '|' ||
      case when aantal = 1 then 'goed' else 'FOUT' end);

    -- Test 6: de foto van Jan is 8 dagen oud, maar hoort bij een taak:
    -- dus niet in de lijst met weg te gooien foto's
    select count(*) into aantal from fotos_zonder_koppeling where foto = foto_jan;
    uitslag := uitslag || ('6|Foto bij een taak staat niet bij fotos_zonder_koppeling|0|' || aantal || '|' ||
      case when aantal = 0 then 'goed' else 'FOUT' end);

    -- Test 7: terugkerende taak met foto; Kees meldt hem gereed.
    -- De volgende keer moet GEEN foto hebben.
    insert into taken (titel, plek, werkgroep, aangemaakt_door, toegewezen_aan, herhaling, deadline, foto_vooraf)
      values ('F7', plek, wg_a, jan, kees, 'maand', current_date, foto_jan)
      returning id into taak_her;
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_gereed_melden(taak_her, null);
    execute 'reset role';
    select case when v.id is null then 'geen volgende'
                when v.foto_vooraf is null then 'zonder foto'
                else 'met foto' end
      into uitkomst
      from taken t left join taken v on v.id = t.volgende_taak
      where t.id = taak_her;
    uitslag := uitslag || ('7|Volgende keer van een terugkerende taak|zonder foto|' || uitkomst || '|' ||
      case when uitkomst = 'zonder foto' then 'goed' else 'FOUT' end);

    -- Test 8: Evi (externe, andere werkgroep) ziet de foto van Jan niet
    perform set_config('request.jwt.claims', json_build_object('sub', evi)::text, true);
    execute 'set local role authenticated';
    select count(*) into aantal from storage.objects where name = foto_jan;
    execute 'reset role';
    uitslag := uitslag || ('8|Externe ziet de foto bij een taak van een andere werkgroep niet|0|' || aantal || '|' ||
      case when aantal = 0 then 'goed' else 'FOUT' end);

    raise exception 'TERUGDRAAIEN';   -- alles hierboven weer weg, ook de nep-foto's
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
