-- =====================================================================
-- 34_projecten_beheer.sql — beheerders mogen ook projecten beheren
-- =====================================================================
-- Wat doet dit bestand?
--   In het beheerscherm staat een knop "Projecten" (later-lijst 55). Het
--   beheerscherm is voor iedereen met het vinkje "beheerder", ook als die
--   persoon geen bestuur of coördinator is. Tot nu toe mochten alleen bestuur
--   en coördinator projecten aanmaken en wijzigen (19_projecten.sql). Dit
--   bestand voegt de beheerder toe (besluit eigenaar, 23 december 2026).
--   Ook nieuw: een project kan pas afgerond worden als er geen open taken meer
--   bij horen (besluit eigenaar, 24 december 2026). Elke taak moet eerst gereed
--   of vervallen zijn. Dat geldt voor iedereen, ook voor het bestuur.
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


-- Bewaker: afronden mag niet zolang er nog open taken bij het project horen.
-- Een "trigger" is een stukje code dat de database zelf uitvoert bij een
-- wijziging. Deze kijkt alleen als een lopend project op afgerond gaat; de naam
-- wijzigen of weer openen mag altijd. "security definer" = telt alle taken mee,
-- wie het ook vraagt. P0001 (raise exception) = de app toont deze zin letterlijk.
create or replace function project_afronden_controle() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  aantal integer;
begin
  select count(*) into aantal from taken where project = new.id and status = 'open';
  if aantal > 0 then
    raise exception 'Dit project kan nog niet afgerond worden. Eerst moeten alle taken gereed of vervallen zijn (nog open: %).', aantal;
  end if;
  return new;
end;
$$;

drop trigger if exists project_afronden on projecten;
create trigger project_afronden before update on projecten
  for each row when (old.actief and not new.actief)
  execute function project_afronden_controle();


-- =====================================================================
-- Controle (voor in de SQL Editor): staan de regels goed?
-- Verwacht: regels = 4, met_beheerder = 3, bewaker = 1.
-- afgerond_met_open_taken: projecten die al vóór deze regel zijn afgerond en nog
-- open taken hebben. Liefst 0. Anders: open ze weer, of werk de taken af.
-- =====================================================================
select
  count(*)                                             as regels,
  count(*) filter (where policyname like '%beheerder') as met_beheerder,
  (select count(*) from pg_trigger where tgname = 'project_afronden') as bewaker,
  (select count(*) from projecten p where not p.actief
     and exists (select 1 from taken t where t.project = p.id and t.status = 'open')) as afgerond_met_open_taken
from pg_policies
where schemaname = 'public' and tablename = 'projecten';
