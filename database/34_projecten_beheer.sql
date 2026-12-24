-- =====================================================================
-- 34_projecten_beheer.sql — beheerders mogen ook projecten beheren
-- =====================================================================
-- Wat doet dit bestand?
--   In het beheerscherm staat een knop "Projecten" (later-lijst 55). Het
--   beheerscherm is voor iedereen met het vinkje "beheerder", ook als die
--   persoon geen bestuur of coördinator is. Tot nu toe mochten alleen bestuur
--   en coördinator projecten aanmaken en wijzigen (19_projecten.sql). Dit
--   bestand voegt de beheerder toe (besluit eigenaar, 23 december 2026).
--
-- Wie mag wat, na dit bestand?
--   Zien (de namen):                    iedereen die is ingelogd en actief is
--                                       (niet veranderd).
--   Aanmaken, wijzigen, verwijderen:    bestuur, coördinator en beheerders.
--   Een project waar nog taken bij horen kan niemand verwijderen: de kolom
--   project bij taken verwijst ernaar, en dan weigert de database.
--
-- Hoe gebruik je het?
--   Uitvoeren (DEV en PROD) na 33_oude_fouten.sql. Vaker uitvoeren mag.
--   Daarna in DEV test_34_projecten_beheer.sql.
--   In PROD vóór het samenvoegen van de app: anders krijgt een beheerder die
--   geen bestuur is "Dit mag je niet doen".
-- =====================================================================

-- De oude regels (alleen bestuur) en, bij nog een keer uitvoeren, de nieuwe weg
drop policy if exists "aanmaken: bestuur"                 on projecten;
drop policy if exists "wijzigen: bestuur"                 on projecten;
drop policy if exists "verwijderen: bestuur"              on projecten;
drop policy if exists "aanmaken: bestuur of beheerder"    on projecten;
drop policy if exists "wijzigen: bestuur of beheerder"    on projecten;
drop policy if exists "verwijderen: bestuur of beheerder" on projecten;

create policy "aanmaken: bestuur of beheerder" on projecten
  for insert to authenticated with check (is_bestuur() or is_beheerder());
create policy "wijzigen: bestuur of beheerder" on projecten
  for update to authenticated using (is_bestuur() or is_beheerder())
  with check (is_bestuur() or is_beheerder());
create policy "verwijderen: bestuur of beheerder" on projecten
  for delete to authenticated using (is_bestuur() or is_beheerder());


-- =====================================================================
-- Controle (voor in de SQL Editor): staan de regels goed?
-- Verwacht: regels = 4, met_beheerder = 3
-- =====================================================================
select
  count(*)                                             as regels,
  count(*) filter (where policyname like '%beheerder') as met_beheerder
from pg_policies
where schemaname = 'public' and tablename = 'projecten';
