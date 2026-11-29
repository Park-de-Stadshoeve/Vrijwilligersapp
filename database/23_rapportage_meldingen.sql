-- =====================================================================
-- 23_rapportage_meldingen.sql — meldingen in het scherm "Overzicht"
-- =====================================================================
-- Wat doet dit bestand?
--   1. Een nieuwe kolom bij meldingen: geen_actie_op. Daarin staat wanneer
--      iemand "Geen actie nodig" koos. (Wanneer er een taak van een melding
--      is gemaakt, wisten we al: dat is de aanmaakdatum van de taak.)
--   2. Een trigger (een regel die de database zelf uitvoert bij elke
--      wijziging) die die kolom invult. De app hoeft daar niets voor te doen,
--      en niemand kan de datum met de hand veranderen:
--        - "Geen actie nodig" gekozen   -> geen_actie_op = nu
--        - "Weer openen"                -> geen_actie_op = leeg
--        - de reden alleen anders       -> de datum blijft staan
--      Meldingen die al eerder op "Geen actie nodig" stonden, hebben geen
--      datum. Die staan bij Reactie onder "Nog niet" (dat kan alleen bij
--      meldingen van vóór dit bestand).
--   3. Een vaste actie: rapportage_meldingen. Alleen bestuur en coördinator.
--      Alleen aantallen, geen namen. Die geeft:
--        - nog_nieuw (+ _gevaarlijk)   meldingen die NU nog niemand heeft
--                                       afgehandeld
--        - gemeld (+ _gevaarlijk)      meldingen gedaan IN DE PERIODE
--        - reactie                     hoe snel er iets mee gebeurde (een
--                                       taak gemaakt of "Geen actie nodig"),
--                                       als aantallen per groep
--        - opgelost                    hoe snel de taak gereed was, als
--                                       aantallen per groep (meldingen met
--                                       "Geen actie nodig" tellen hier niet)
--        - plekken                     per plek: meldingen en gevaarlijk in
--                                       de periode, de meeste bovenaan
--      De groepen: minder dan 1 dag, 1–3 dagen, 4–7 dagen, 8–14 dagen,
--      15–30 dagen, meer dan 30 dagen, en "nog niet" (er is nog niets mee
--      gedaan, of de taak is nog niet gereed). Een dag = 24 uur na melden.
--      Per groep: alle meldingen en alleen de gevaarlijke.
--      Het gaat steeds over meldingen die IN DE PERIODE gemeld zijn.
--      De namen van de groepen staan hieronder (snelheid_groep en de lijst
--      groepen in rapportage_meldingen). Wil je andere groepen? Pas ze op
--      allebei de plekken aan.
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 22_rapportage.sql. Daarna
--   test_23_rapportage_meldingen.sql. Opnieuw uitvoeren mag: de kolom en de
--   meldingen blijven zoals ze zijn, de functies worden vervangen.
--   In PROD vóór het samenvoegen van de app (anders geeft de knop Overzicht
--   een fout).
-- =====================================================================


-- 1. De nieuwe kolom
alter table meldingen add column if not exists geen_actie_op timestamptz;


-- 2. De trigger die de kolom invult
create or replace function melding_geen_actie_tijd() returns trigger
language plpgsql set search_path = public as $$
begin
  if new.geen_actie_reden is null then
    new.geen_actie_op := null;                 -- geen "Geen actie nodig" (meer)
  elsif old.geen_actie_reden is null then
    new.geen_actie_op := now();                -- net "Geen actie nodig" gekozen
  else
    new.geen_actie_op := old.geen_actie_op;    -- al eerder gekozen: datum blijft
  end if;
  return new;
end;
$$;

drop trigger if exists melding_geen_actie_tijd on meldingen;
create trigger melding_geen_actie_tijd
  before update on meldingen
  for each row execute function melding_geen_actie_tijd();
-- Alleen bij wijzigen, niet bij toevoegen. Zo zet "Back-up terugzetten" de
-- oude datums gewoon terug.


-- 3. In welke groep valt een tijd? (1 = minder dan 1 dag … 6 = meer dan
--    30 dagen, 7 = nog niet). "uren" = hoeveel uur na het melden.
create or replace function snelheid_groep(uren double precision) returns integer
language sql immutable set search_path = public as $$
  select case
    when uren is null      then 7   -- nog niet
    when uren < 24         then 1   -- minder dan 1 dag
    when uren < 4 * 24     then 2   -- 1–3 dagen
    when uren < 8 * 24     then 3   -- 4–7 dagen
    when uren < 15 * 24    then 4   -- 8–14 dagen
    when uren < 31 * 24    then 5   -- 15–30 dagen
    else                        6   -- meer dan 30 dagen
  end;
$$;


-- 4. 📊 Cijfers over meldingen (alleen bestuur en coördinator)
create or replace function rapportage_meldingen(van date, tot date) returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_bestuur() then
    raise exception 'Alleen bestuur en coördinator kunnen het overzicht zien.';
  end if;
  if van is null or tot is null or van > tot then
    raise exception 'De periode klopt niet. Kies de periode opnieuw.';
  end if;

  return (
    -- Alle meldingen, met in welke groep de reactie en het oplossen vallen
    with alle as (
      select
        m.plek,
        m.gevaarlijk,
        (m.taak is null and m.geen_actie_reden is null) as nog_nieuw,
        (m.gemeld_op at time zone 'Europe/Amsterdam')::date as gemeld_dag,
        snelheid_groep(extract(epoch from (
          case when t.id is not null then t.aangemaakt_op else m.geen_actie_op end
          - m.gemeld_op)) / 3600) as reactie_groep,
        -- Bij "Geen actie nodig" valt er niets op te lossen: geen groep
        case when m.geen_actie_reden is not null then null
             else snelheid_groep(extract(epoch from (
                    case when t.status = 'gereed' then t.gereed_gemeld_op end
                    - m.gemeld_op)) / 3600)
        end as opgelost_groep
      from meldingen m
      left join taken t on t.id = m.taak
      -- (Een oude melding met "Geen actie nodig" zonder datum komt bij
      -- reactie onder "nog niet". Dat kan alleen bij meldingen van vóór
      -- bestand 23.)
    ),
    -- Alleen de meldingen uit de periode
    periode as (
      select * from alle where gemeld_dag between van and tot
    ),
    -- De groepen, in deze volgorde op het scherm
    groepen (nr, naam) as (
      values (1, 'Minder dan 1 dag'), (2, '1–3 dagen'), (3, '4–7 dagen'),
             (4, '8–14 dagen'), (5, '15–30 dagen'), (6, 'Meer dan 30 dagen'),
             (7, 'Nog niet')
    )
    select jsonb_build_object(
      'van', van,
      'tot', tot,
      'nog_nieuw',            (select count(*) from alle where nog_nieuw),
      'nog_nieuw_gevaarlijk', (select count(*) from alle where nog_nieuw and gevaarlijk),
      'gemeld',               (select count(*) from periode),
      'gemeld_gevaarlijk',    (select count(*) from periode where gevaarlijk),

      'reactie', (
        select jsonb_agg(jsonb_build_object(
                 'groep', g.naam,
                 'alle', (select count(*) from periode p where p.reactie_groep = g.nr),
                 'gevaarlijk', (select count(*) from periode p
                                where p.reactie_groep = g.nr and p.gevaarlijk))
               order by g.nr)
        from groepen g),

      'opgelost', (
        select jsonb_agg(jsonb_build_object(
                 'groep', g.naam,
                 'alle', (select count(*) from periode p where p.opgelost_groep = g.nr),
                 'gevaarlijk', (select count(*) from periode p
                                where p.opgelost_groep = g.nr and p.gevaarlijk))
               order by g.nr)
        from groepen g),

      -- Per plek: alleen plekken met meldingen in de periode, de meeste bovenaan
      'plekken', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'naam', pl.naam, 'actief', pl.actief,
                 'meldingen', per.meldingen, 'gevaarlijk', per.gevaarlijk)
               order by per.meldingen desc, pl.naam)
        from (select plek, count(*) as meldingen,
                     count(*) filter (where gevaarlijk) as gevaarlijk
              from periode group by plek) per
        join plekken pl on pl.id = per.plek
      ), '[]'::jsonb)
    )
  );
end;
$$;


-- Wie mag de acties gebruiken? Alleen ingelogde mensen (en de actie
-- controleert zelf of je bestuur of coördinator bent).
revoke execute on function snelheid_groep(double precision) from public, anon;
revoke execute on function rapportage_meldingen(date, date) from public, anon;
grant  execute on function rapportage_meldingen(date, date) to authenticated;


-- =====================================================================
-- CONTROLE (niet nodig bij het uitvoeren; mag je los gebruiken)
-- Meldingen per plek in de afgelopen 30 dagen, en hoeveel er nog Nieuw
-- zijn. Selecteer alleen de regels hieronder (zonder de -- ervoor) en klik
-- op Run.
--
-- select p.naam, count(*) as meldingen,
--   count(*) filter (where m.gevaarlijk) as gevaarlijk,
--   count(*) filter (where m.taak is null and m.geen_actie_reden is null) as nog_nieuw
-- from meldingen m join plekken p on p.id = m.plek
-- where (m.gemeld_op at time zone 'Europe/Amsterdam')::date >= vandaag_in_nederland() - 29
-- group by p.naam order by meldingen desc;
-- =====================================================================
