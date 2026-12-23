-- =====================================================================
-- test_31_weekmail_inhoud.sql — controleert 31_weekmail_inhoud.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen mensen, taken en meldingen, en kijkt welke taken in
--   wiens weekmail komen. Aan het eind wordt ALLES teruggedraaid. Je mag het
--   zo vaak uitvoeren als je wilt. Alleen in DEV.
--
--   De verzonnen mensen (de echte gegevens tellen niet mee: de test kijkt
--   alleen naar taken waarvan de titel met "X31" begint):
--     TestJan    bestuur, geen werkgroep
--     TestKees   vrijwilliger in TestA31
--     TestAnna   vrijwilliger in TestA31
--     TestFred   extern, in TestF31
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (14 regels).
--
-- Uitvoeren na 31_weekmail_inhoud.sql.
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
  jan    uuid := gen_random_uuid();
  kees   uuid := gen_random_uuid();
  anna   uuid := gen_random_uuid();
  fred   uuid := gen_random_uuid();
  wg_a   bigint;
  wg_f   bigint;
  plek   bigint;
  v      date := vandaag_in_nederland();
  t_over bigint;
  t_zelf bigint;
  t_mg   bigint;
  t_mo   bigint;
  k      jsonb;    -- weekmail van Kees
  f      jsonb;    -- weekmail van Fred
  j      jsonb;    -- weekmail van Jan
  vooraf jsonb;
  uitkomst   text;
  uitslag    text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, actief) values
      (jan,  'TestJan31',  'J', 'bestuur',      true),
      (kees, 'TestKees31', 'K', 'vrijwilliger', true),
      (anna, 'TestAnna31', 'A', 'vrijwilliger', true),
      (fred, 'TestFred31', 'F', 'extern',       true);
    insert into werkgroepen (naam) values ('TestA31') returning id into wg_a;
    insert into werkgroepen (naam) values ('TestF31') returning id into wg_f;
    insert into lidmaatschappen (gebruiker, werkgroep) values (kees, wg_a), (anna, wg_a), (fred, wg_f);
    insert into plekken (naam, volgorde) values ('TestPlek31', 900031) returning id into plek;
    vooraf := weekmail_gegevens(jan)->'bestuur';

    -- Open taken van Kees, en vrije taken
    insert into taken (titel, plek, werkgroep, deadline, toegewezen_aan, aangemaakt_door) values
      ('X31 laat',    plek, wg_a, v - 1,  kees, jan),
      ('X31 straks',  plek, wg_a, v + 14, kees, jan),
      ('X31 ver',     plek, wg_a, v + 15, kees, jan),
      ('X31 zonder',  plek, wg_a, null,   kees, jan),
      ('X31 vrij A',  plek, wg_a, v - 30, null, jan),
      ('X31 vrij A2', plek, wg_a, null,   null, jan),
      ('X31 vrij A3', plek, wg_a, v + 15, null, jan),
      ('X31 vrij F',  plek, wg_f, v + 3,  null, jan);
    -- Gereed: door Anna (gemaakt door Kees / door Jan), door Kees zelf, en lang geleden
    insert into taken (titel, plek, werkgroep, toegewezen_aan, aangemaakt_door, status, gereed_gemeld_door, gereed_gemeld_op) values
      ('X31 gereed K', plek, wg_a, anna, kees, 'gereed', anna, now() - interval '1 day'),
      ('X31 gereed J', plek, wg_a, anna, jan,  'gereed', anna, now() - interval '2 days'),
      ('X31 gereed Z', plek, wg_a, kees, jan,  'gereed', kees, now() - interval '1 day'),
      ('X31 gereed O', plek, wg_a, anna, jan,  'gereed', anna, now() - interval '8 days');

    -- Meldingen van Kees: gereed, taak gemaakt, geen actie, en nog nieuw
    insert into taken (titel, plek, werkgroep, toegewezen_aan, aangemaakt_door, status, gereed_gemeld_door, gereed_gemeld_op)
      values ('X31 melding gereed', plek, wg_a, anna, jan, 'gereed', anna, now()) returning id into t_mg;
    insert into taken (titel, plek, werkgroep, deadline, aangemaakt_door)
      values ('X31 melding open', plek, wg_f, v + 40, jan) returning id into t_mo;
    insert into meldingen (plek, foto, toelichting, gemeld_door, taak) values
      (plek, 'x', 'M31 gereed', kees, t_mg), (plek, 'x', 'M31 taak', kees, t_mo);
    insert into meldingen (plek, foto, toelichting, gemeld_door, geen_actie_reden, geen_actie_door)
      values (plek, 'x', 'M31 niets', kees, 'Hoort zo', jan);
    -- (het tijdstip bij "geen actie" zet de database pas bij een wijziging)
    update meldingen set geen_actie_op = now() where toelichting = 'M31 niets';
    if (select geen_actie_op from meldingen where toelichting = 'M31 niets') is null then
      update meldingen set geen_actie_reden = null, geen_actie_door = null where toelichting = 'M31 niets';
      update meldingen set geen_actie_reden = 'Hoort zo', geen_actie_door = jan where toelichting = 'M31 niets';
    end if;
    insert into meldingen (plek, foto, toelichting, gemeld_door) values (plek, 'x', 'M31 nieuw', kees);

    -- Overdracht: Jan geeft een taak van Kees aan Anna; Kees geeft er zelf een terug
    insert into taken (titel, plek, werkgroep, deadline, toegewezen_aan, aangemaakt_door)
      values ('X31 over', plek, wg_a, v + 60, kees, jan) returning id into t_over;
    insert into taken (titel, plek, werkgroep, deadline, toegewezen_aan, aangemaakt_door)
      values ('X31 zelf', plek, wg_a, v + 60, kees, jan) returning id into t_zelf;
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    perform taak_toewijzen(t_over, anna);
    execute 'reset role';
    perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
    execute 'set local role authenticated';
    perform taak_teruggeven(t_zelf);
    execute 'reset role';
    perform set_config('request.jwt.claims', '', true);

    k := weekmail_gegevens(kees);
    f := weekmail_gegevens(fred);
    j := weekmail_gegevens(jan);

    -- Test 1: eigen taken, op datum, zonder datum onderaan, niet verder dan 2 weken
    select string_agg(x->>'titel', ', ' order by nr) into uitkomst
      from jsonb_array_elements(k->'jouw_taken') with ordinality e(x, nr);
    uitslag := uitslag || ('1|Kees: eigen taken|X31 laat, X31 straks, X31 zonder|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'X31 laat, X31 straks, X31 zonder' then 'goed' else 'FOUT' end);

    -- Test 2: vrije taken van de eigen werkgroep
    select string_agg(x->>'titel', ', ' order by nr) into uitkomst
      from jsonb_array_elements(k->'vrij_eigen') with ordinality e(x, nr);
    uitslag := uitslag || ('2|Kees: vrij, eigen werkgroep|X31 vrij A, X31 vrij A2|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'X31 vrij A, X31 vrij A2' then 'goed' else 'FOUT' end);

    -- Test 3: vrije taken van andere werkgroepen
    select string_agg(x->>'titel', ', ' order by nr) into uitkomst
      from jsonb_array_elements(k->'vrij_ander') with ordinality e(x, nr) where x->>'titel' like 'X31%';
    uitslag := uitslag || ('3|Kees: vrij, andere werkgroep|X31 vrij F|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'X31 vrij F' then 'goed' else 'FOUT' end);

    -- Test 4: meldingen met hun status; een nieuwe melding staat er niet in
    select string_agg((x->>'toelichting') || '=' || (x->>'status'), ', ' order by x->>'toelichting') into uitkomst
      from jsonb_array_elements(k->'meldingen') x;
    uitslag := uitslag || ('4|Kees: meldingen|M31 gereed=Gereed, M31 niets=Geen actie nodig, M31 taak=Taak gemaakt|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'M31 gereed=Gereed, M31 niets=Geen actie nodig, M31 taak=Taak gemaakt' then 'goed' else 'FOUT' end);

    -- Test 5: door Kees aangemaakt en gereed
    select string_agg((x->>'titel') || ' door ' || (x->>'gereed_door'), ', ') into uitkomst
      from jsonb_array_elements(k->'gemaakt_gereed') x;
    uitslag := uitslag || ('5|Kees: zelf aangemaakt en gereed|X31 gereed K door TestAnna31|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'X31 gereed K door TestAnna31' then 'goed' else 'FOUT' end);

    -- Test 6: de rest van de werkgroep: niet dubbel, niet wat hij zelf deed,
    -- niet ouder dan een week, niet uit zijn eigen melding
    select string_agg(x->>'titel', ', ') into uitkomst from jsonb_array_elements(k->'werkgroep_gereed') x;
    uitslag := uitslag || ('6|Kees: gereed in de werkgroep|X31 gereed J|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'X31 gereed J' then 'goed' else 'FOUT' end);

    -- Test 7: Jan gaf de taak van Kees aan Anna; wat Kees zelf teruggaf niet
    select string_agg((x->>'titel') || ' naar ' || (x->>'naar'), ', ') into uitkomst
      from jsonb_array_elements(k->'overgedragen') x;
    uitslag := uitslag || ('7|Kees: taak naar iemand anders|X31 over naar TestAnna31|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'X31 over naar TestAnna31' then 'goed' else 'FOUT' end);

    -- Test 8: Kees krijgt geen bestuursdeel
    uitslag := uitslag || ('8|Vrijwilliger zonder bestuursdeel|nee|' || case when k ? 'bestuur' then 'ja' else 'nee' end || '|' ||
      case when k ? 'bestuur' then 'FOUT' else 'goed' end);

    -- Test 9: Jan (bestuur) telt 1 nieuwe melding en 2 te late taken meer dan vooraf
    uitkomst := ((j->'bestuur'->>'nieuwe_meldingen')::int - (vooraf->>'nieuwe_meldingen')::int) || ' en ' ||
                ((j->'bestuur'->>'te_laat')::int - (vooraf->>'te_laat')::int);
    uitslag := uitslag || ('9|Bestuur: nieuwe meldingen en te laat erbij|1 en 2|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = '1 en 2' then 'goed' else 'FOUT' end);

    -- Test 10: Fred (extern) ziet zijn eigen werkgroep, maar niets van een andere
    uitkomst := jsonb_array_length(f->'vrij_eigen') || ' en ' || jsonb_array_length(f->'vrij_ander');
    uitslag := uitslag || ('10|Externe: vrij eigen en ander|1 en 0|' || uitkomst || '|' ||
      case when uitkomst = '1 en 0' then 'goed' else 'FOUT' end);

    -- Test 11: Jan zet de taak meteen terug bij Kees (Ongedaan maken)
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    perform taak_toewijzen(t_over, kees);
    execute 'reset role';
    perform set_config('request.jwt.claims', '', true);
    uitkomst := jsonb_array_length(weekmail_gegevens(kees)->'overgedragen') || ' en ' ||
                jsonb_array_length(weekmail_gegevens(anna)->'overgedragen');
    uitslag := uitslag || ('11|Ongedaan maken: geen bericht voor Kees en Anna|0 en 0|' || uitkomst || '|' ||
      case when uitkomst = '0 en 0' then 'goed' else 'FOUT' end);

    -- Test 12: Jan haalt de taak weg bij Kees, zonder een ander te kiezen
    perform set_config('request.jwt.claims', json_build_object('sub', jan)::text, true);
    execute 'set local role authenticated';
    perform taak_toewijzen(t_over, null);
    execute 'reset role';
    perform set_config('request.jwt.claims', '', true);
    select string_agg((x->>'titel') || ' naar ' || coalesce(x->>'naar', 'niemand'), ', ') into uitkomst
      from jsonb_array_elements(weekmail_gegevens(kees)->'overgedragen') x;
    uitslag := uitslag || ('12|Taak weggehaald, weer van niemand|X31 over naar niemand|' || coalesce(uitkomst, 'niets') || '|' ||
      case when uitkomst = 'X31 over naar niemand' then 'goed' else 'FOUT' end);

    -- Test 13: iemand die is ingelogd, vraagt de weekmail van een ander op
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      perform weekmail_gegevens(jan);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('13|Via de app opvragen|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 14: wie gestopt is, krijgt geen weekmail
    update gebruikers set actief = false where id = anna;
    begin
      perform weekmail_gegevens(anna);
      uitkomst := 'toegestaan';
    exception when others then
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('14|Weekmail voor wie gestopt is|geweigerd|' || uitkomst || '|' ||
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
