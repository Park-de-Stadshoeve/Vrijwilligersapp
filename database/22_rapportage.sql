-- =====================================================================
-- 22_rapportage.sql — cijfers voor het scherm "Overzicht" (bestuur)
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt één vaste actie: rapportage_taken. Die telt per werkgroep:
--     - open       hoeveel taken er NU open staan
--     - te_laat    hoeveel daarvan NU te laat zijn (de datum is voorbij)
--     - binnenkort hoeveel open taken een datum hebben in de KOMENDE 30
--                  DAGEN (vandaag en 29 dagen erna; te laat telt hier niet)
--     - binnenkort_vrij  hoeveel daarvan nog van niemand zijn
--     - gereed     hoeveel taken er IN DE PERIODE gereed zijn gemeld
--     - vervallen  hoeveel taken er IN DE PERIODE zijn vervallen
--
--   Alleen bestuur en coördinator mogen dit opvragen. De actie geeft alleen
--   aantallen terug, geen namen.
--
--   Let op bij "binnenkort": van een terugkerende taak staat alleen de
--   eerstvolgende keer in de database (de keer daarna ontstaat pas bij gereed
--   melden). Daarom kijkt het overzicht maar 30 dagen vooruit.
--
--   Data: de app geeft de eerste en de laatste dag van de periode mee
--   (allebei tellen mee). Tijden worden omgerekend naar Nederlandse tijd,
--   zodat een taak die om 00:30 's nachts gereed is gemeld op de goede dag
--   telt (de database zelf rekent in UTC, dat is 1 of 2 uur eerder).
--
--   Welke werkgroepen staan erin? Alle werkgroepen die aan staan, plus
--   werkgroepen die uit staan maar nog wel iets te tellen hebben. Op
--   volgorde (zie 17_werkgroep_volgorde.sql).
--
-- Zelf de cijfers bekijken in de SQL Editor (bijv. ter controle)?
--   In de SQL Editor ben je niet ingelogd als bestuurslid, dus daar weigert
--   de actie. Gebruik dan de vraag onderaan dit bestand (bij "CONTROLE").
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 21_herhaling.sql. Daarna test_22_rapportage.sql.
--   Wil je de actie later aanpassen? Dan mag je dit bestand opnieuw
--   uitvoeren ("create or replace" vervangt de oude versie).
-- =====================================================================


-- De datum van vandaag in Nederland (de database zelf rekent in UTC)
create or replace function vandaag_in_nederland() returns date
language sql stable set search_path = public as $$
  select (now() at time zone 'Europe/Amsterdam')::date;
$$;


-- 📊 Cijfers per werkgroep (alleen bestuur en coördinator)
create or replace function rapportage_taken(van date, tot date) returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_bestuur() then
    raise exception 'Alleen bestuur en coördinator kunnen het overzicht zien.';
  end if;
  if van is null or tot is null or van > tot then
    raise exception 'De periode klopt niet. Kies de periode opnieuw.';
  end if;

  return jsonb_build_object(
    'van', van,
    'tot', tot,
    'vandaag', vandaag_in_nederland(),
    'werkgroepen', coalesce((
      select jsonb_agg(rij order by rij.volgorde nulls last, rij.id)
      from (
        select
          w.id,
          w.naam,
          w.actief,
          w.volgorde,
          count(*) filter (where t.status = 'open') as open,
          count(*) filter (where t.status = 'open'
                             and t.deadline < vandaag_in_nederland()) as te_laat,
          count(*) filter (where t.status = 'open'
                             and t.deadline between vandaag_in_nederland()
                                 and vandaag_in_nederland() + 29) as binnenkort,
          count(*) filter (where t.status = 'open'
                             and t.toegewezen_aan is null
                             and t.deadline between vandaag_in_nederland()
                                 and vandaag_in_nederland() + 29) as binnenkort_vrij,
          count(*) filter (where t.status = 'gereed'
                             and (t.gereed_gemeld_op at time zone 'Europe/Amsterdam')::date
                                 between van and tot) as gereed,
          count(*) filter (where t.status = 'vervallen'
                             and (t.vervallen_op at time zone 'Europe/Amsterdam')::date
                                 between van and tot) as vervallen
        from werkgroepen w
        left join taken t on t.werkgroep = w.id
        group by w.id
      ) rij
      -- Uitgezette werkgroepen alleen als er iets te tellen is
      where rij.actief or rij.open + rij.gereed + rij.vervallen > 0
    ), '[]'::jsonb)
  );
end;
$$;


-- Wie mag de actie gebruiken? Alleen ingelogde mensen (en de actie
-- controleert zelf of je bestuur of coördinator bent).
revoke execute on function vandaag_in_nederland() from public, anon;
revoke execute on function rapportage_taken(date, date) from public, anon;
grant  execute on function vandaag_in_nederland() to authenticated;
grant  execute on function rapportage_taken(date, date) to authenticated;


-- =====================================================================
-- CONTROLE (niet nodig bij het uitvoeren; mag je los gebruiken)
-- Dezelfde cijfers als het scherm, voor de afgelopen 30 dagen. Selecteer
-- alleen de regels hieronder (zonder de -- ervoor) en klik op Run.
--
-- select w.naam,
--   count(*) filter (where t.status = 'open') as open,
--   count(*) filter (where t.status = 'open' and t.deadline < vandaag_in_nederland()) as te_laat,
--   count(*) filter (where t.status = 'open'
--     and t.deadline between vandaag_in_nederland() and vandaag_in_nederland() + 29) as binnenkort,
--   count(*) filter (where t.status = 'open' and t.toegewezen_aan is null
--     and t.deadline between vandaag_in_nederland() and vandaag_in_nederland() + 29) as binnenkort_vrij,
--   count(*) filter (where t.status = 'gereed'
--     and (t.gereed_gemeld_op at time zone 'Europe/Amsterdam')::date >= vandaag_in_nederland() - 30) as gereed,
--   count(*) filter (where t.status = 'vervallen'
--     and (t.vervallen_op at time zone 'Europe/Amsterdam')::date >= vandaag_in_nederland() - 30) as vervallen
-- from werkgroepen w left join taken t on t.werkgroep = w.id
-- group by w.id order by w.volgorde, w.id;
-- =====================================================================
