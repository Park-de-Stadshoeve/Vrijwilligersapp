-- =====================================================================
-- 24_rapportage_projecten.sql — projecten in het scherm "Overzicht"
-- =====================================================================
-- Wat doet dit bestand?
--   Het maakt één vaste actie: rapportage_projecten. Alleen bestuur en
--   coördinator. Die geeft per project (lopend én afgerond):
--     - taken          hoeveel taken er bij het project horen
--     - gereed         hoeveel daarvan gereed zijn
--     - open           hoeveel er nog open staan
--     - te_laat        hoeveel open taken te laat zijn (de datum is voorbij)
--     - laatste_datum  de datum van de laatste open taak (leeg als er geen
--                      open taak met een datum is)
--   Vervallen taken tellen niet mee: die horen niet meer bij het werk.
--   Alles gaat over NU; de periode op het scherm geldt niet voor projecten.
--   Alleen namen van projecten en aantallen, geen namen van mensen.
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 23_rapportage_meldingen.sql. Daarna
--   test_24_rapportage_projecten.sql. Opnieuw uitvoeren mag ("create or
--   replace" vervangt de oude versie).
--   In PROD vóór het samenvoegen van de app (anders geeft de knop Overzicht
--   een fout).
-- =====================================================================


-- 📊 Cijfers per project (alleen bestuur en coördinator)
create or replace function rapportage_projecten() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_bestuur() then
    raise exception 'Alleen bestuur en coördinator kunnen het overzicht zien.';
  end if;

  return jsonb_build_object(
    'vandaag', vandaag_in_nederland(),
    'projecten', coalesce((
      select jsonb_agg(rij order by rij.naam)
      from (
        select
          p.id,
          p.naam,
          p.actief,
          count(t.id) filter (where t.status <> 'vervallen') as taken,
          count(t.id) filter (where t.status = 'gereed')     as gereed,
          count(t.id) filter (where t.status = 'open')       as open,
          count(t.id) filter (where t.status = 'open'
                                and t.deadline < vandaag_in_nederland()) as te_laat,
          max(t.deadline) filter (where t.status = 'open')   as laatste_datum
        from projecten p
        left join taken t on t.project = p.id
        group by p.id
      ) rij
    ), '[]'::jsonb)
  );
end;
$$;


-- Wie mag de actie gebruiken? Alleen ingelogde mensen (en de actie
-- controleert zelf of je bestuur of coördinator bent).
revoke execute on function rapportage_projecten() from public, anon;
grant  execute on function rapportage_projecten() to authenticated;


-- =====================================================================
-- CONTROLE (niet nodig bij het uitvoeren; mag je los gebruiken)
-- Dezelfde cijfers als het scherm. Selecteer alleen de regels hieronder
-- (zonder de -- ervoor) en klik op Run.
--
-- select p.naam, p.actief as lopend,
--   count(t.id) filter (where t.status <> 'vervallen') as taken,
--   count(t.id) filter (where t.status = 'gereed') as gereed,
--   count(t.id) filter (where t.status = 'open') as open,
--   count(t.id) filter (where t.status = 'open' and t.deadline < vandaag_in_nederland()) as te_laat,
--   max(t.deadline) filter (where t.status = 'open') as laatste_datum
-- from projecten p left join taken t on t.project = p.id
-- group by p.id order by p.actief desc, p.naam;
-- =====================================================================
