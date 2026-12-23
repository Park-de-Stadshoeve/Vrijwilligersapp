-- =====================================================================
-- test_30_weekmail.sql — controleert 30_weekmail.sql
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt verzonnen mensen en kijkt of het vinkje "krijgt weekmail"
--   goed bewaard wordt. Aan het eind wordt ALLES teruggedraaid. Je mag het
--   zo vaak uitvoeren als je wilt. Alleen in DEV.
--
--   De verzonnen mensen:
--     TestBea    vrijwilliger met vinkje beheerder
--     TestKees   vrijwilliger
--     TestFred   extern
--
-- Hoe lees je de uitkomst?
--   In de kolom "goed" moet overal "goed" staan (8 regels).
--
-- Uitvoeren na 30_weekmail.sql.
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
  kees   uuid := gen_random_uuid();
  fred   uuid := gen_random_uuid();
  oud    uuid := gen_random_uuid();
  g          gebruikers;
  uitkomst   text;
  uitslag    text[] := '{}';   -- uitslagen, opgeschreven na het terugdraaien
begin
  begin
    -- ===== Voorbereiding (als beheerder van de database) =====
    insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder, actief) values
      (bea,  'TestBea',  'B', 'vrijwilliger', true,  true),
      (kees, 'TestKees', 'K', 'vrijwilliger', false, true),
      (fred, 'TestFred', 'F', 'extern',       false, true);

    -- Test 1: wie nieuw is, krijgt de weekmail (standaard ja)
    select * into g from gebruikers where id = kees;
    uitslag := uitslag || ('1|Nieuwe persoon krijgt de weekmail|ja|' ||
      case when g.krijgt_weekmail then 'ja' else 'nee' end || '|' ||
      case when g.krijgt_weekmail then 'goed' else 'FOUT' end);

    -- Test 2: Bea (beheerder) zet de weekmail van Kees uit
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(kees, 'TestKees', 'K', 'vrijwilliger', false, false, '{}'::bigint[], false);
      execute 'reset role';
      select * into g from gebruikers where id = kees;
      uitkomst := case when g.krijgt_weekmail then 'ja' else 'nee' end;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('2|Beheerder zet weekmail uit|nee|' || uitkomst || '|' ||
      case when uitkomst = 'nee' then 'goed' else 'FOUT' end);

    -- Test 3: een oudere versie van de app stuurt het vinkje niet mee
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(kees, 'TestKees3', 'K', 'vrijwilliger', false, false, '{}'::bigint[]);
      execute 'reset role';
      select * into g from gebruikers where id = kees;
      uitkomst := g.voornaam || ', ' || case when g.krijgt_weekmail then 'ja' else 'nee' end;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('3|Vinkje niet meegestuurd: blijft uit|TestKees3, nee|' || uitkomst || '|' ||
      case when uitkomst = 'TestKees3, nee' then 'goed' else 'FOUT' end);

    -- Test 4: Bea zet hem weer aan
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(kees, 'TestKees', 'K', 'vrijwilliger', false, false, '{}'::bigint[], true);
      execute 'reset role';
      select * into g from gebruikers where id = kees;
      uitkomst := case when g.krijgt_weekmail then 'ja' else 'nee' end;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('4|Beheerder zet weekmail weer aan|ja|' || uitkomst || '|' ||
      case when uitkomst = 'ja' then 'goed' else 'FOUT' end);

    -- Test 5: een externe mag de weekmail krijgen (mail bij gevaar niet)
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', bea)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(fred, 'TestFred', 'F', 'extern', true, true, '{}'::bigint[], true);
      execute 'reset role';
      select * into g from gebruikers where id = fred;
      uitkomst := case when g.krijgt_weekmail then 'weekmail ja' else 'weekmail nee' end || ', ' ||
                  case when g.krijgt_gevaar_mail then 'gevaar ja' else 'gevaar nee' end;
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd: ' || sqlerrm;
    end;
    uitslag := uitslag || ('5|Externe: weekmail wel, gevaar niet|weekmail ja, gevaar nee|' || uitkomst || '|' ||
      case when uitkomst = 'weekmail ja, gevaar nee' then 'goed' else 'FOUT' end);

    -- Test 6: Kees (geen beheerder) wijzigt het vinkje van Fred
    begin
      perform set_config('request.jwt.claims', json_build_object('sub', kees)::text, true);
      execute 'set local role authenticated';
      perform gebruiker_wijzigen(fred, 'TestFred', 'F', 'extern', false, false, '{}'::bigint[], false);
      execute 'reset role';
      uitkomst := 'toegestaan';
    exception when others then
      execute 'reset role';
      uitkomst := 'geweigerd';
    end;
    uitslag := uitslag || ('6|Vrijwilliger wijzigt het vinkje van een ander|geweigerd|' || uitkomst || '|' ||
      case when uitkomst = 'geweigerd' then 'goed' else 'FOUT' end);

    -- Test 7: stoppen verandert de keuze niet
    update gebruikers set krijgt_weekmail = false where id = kees;
    perform zet_gebruiker_stop(kees);
    perform zet_gebruiker_terug(kees, '{}'::bigint[], false, false);
    select * into g from gebruikers where id = kees;
    uitslag := uitslag || ('7|Stoppen en weer meedoen: keuze blijft|nee|' ||
      case when g.krijgt_weekmail then 'ja' else 'nee' end || '|' ||
      case when not g.krijgt_weekmail then 'goed' else 'FOUT' end);

    -- Test 8: iemand uit een oude back-up, zonder dit vinkje. Op dezelfde
    -- manier als terugzetten het doet (20_herstel_projecten.sql).
    begin
      insert into gebruikers
        select * from jsonb_populate_recordset(null::gebruikers, jsonb_build_array(
          (select to_jsonb(k) from gebruikers k where k.id = kees)
          - 'krijgt_weekmail' || jsonb_build_object('id', oud)));
      select * into g from gebruikers where id = oud;
      uitkomst := case when g.krijgt_weekmail then 'ja' else 'nee' end;
    exception when others then
      uitkomst := 'mislukt: ' || sqlerrm;
    end;
    uitslag := uitslag || ('8|Oude back-up zonder vinkje terugzetten|ja|' || uitkomst || '|' ||
      case when uitkomst = 'ja' then 'goed' else 'FOUT' end);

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
