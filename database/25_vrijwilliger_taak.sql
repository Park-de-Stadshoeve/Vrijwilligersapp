-- =====================================================================
-- 25_vrijwilliger_taak.sql — vrijwilligers mogen zelf een taak aanmaken
-- =====================================================================
-- Wat doet dit bestand?
--   Tot nu toe konden alleen bestuur en coördinator een taak aanmaken
--   (regel "aanmaken: bestuur" in 03_rechten.sql). Dit bestand voegt twee
--   regels toe (later-lijst 21, besluit eigenaar december 2026):
--
--   1. "aanmaken: eigen werkgroep" — iedereen die meedoet mag een taak
--      aanmaken, maar alleen:
--        - voor een eigen werkgroep die meedoet (actief);
--        - op eigen naam, of op niemands naam ("Nog niemand");
--        - als open taak, zonder project, herhaling, foto of opmerking
--          (dat blijft voor het bestuur);
--        - met jezelf als maker (aangemaakt_door) en de tijd van nu.
--   2. "verwijderen: eigen nieuwe taak" — je mag een taak die je zelf net
--      hebt gemaakt weer weghalen, maar alleen binnen 10 minuten en zolang
--      hij open is. Dat is voor de knop "Ongedaan maken".
--
--   Wijzigen of laten vervallen blijft alleen voor bestuur en coördinator.
--   De bestaande regels voor het bestuur blijven gewoon staan. (Twee regels
--   voor hetzelfde = het mag als één van beide regels het toestaat.)
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 24_rapportage_projecten.sql. Daarna
--   test_25_vrijwilliger_taak.sql. Opnieuw uitvoeren mag (de regels worden
--   eerst weggehaald als ze al bestaan).
--   In PROD vóór het samenvoegen van de app (anders krijgt een vrijwilliger
--   die een taak aanmaakt de melding "Dit mag je niet doen").
-- =====================================================================


-- 1. Aanmaken voor een eigen werkgroep
drop policy if exists "aanmaken: eigen werkgroep" on taken;
create policy "aanmaken: eigen werkgroep" on taken
  for insert to authenticated
  with check (
    is_actief()
    -- een eigen werkgroep, die meedoet
    and werkgroep in (select mijn_werkgroepen())
    and exists (select 1 from werkgroepen w where w.id = werkgroep and w.actief)
    -- op eigen naam of op niemands naam
    and (toegewezen_aan is null or toegewezen_aan = auth.uid())
    -- jij bent de maker, en het is nu
    and aangemaakt_door = auth.uid()
    and aangemaakt_op between now() - interval '1 minute' and now()
    -- een gewone open taak; de rest is voor het bestuur
    and status = 'open'
    and project is null
    and herhaling is null
    and volgende_taak is null
    and foto_na_afloop is null
    and opmerking is null
    and opmerking_door is null
    and vervallen_door is null
    and vervallen_op is null
  );


-- 2. Je eigen nieuwe taak weer weghalen (voor "Ongedaan maken")
drop policy if exists "verwijderen: eigen nieuwe taak" on taken;
create policy "verwijderen: eigen nieuwe taak" on taken
  for delete to authenticated
  using (
    is_actief()
    and aangemaakt_door = auth.uid()
    and status = 'open'
    and aangemaakt_op > now() - interval '10 minutes'
  );


-- Controle (voor de SQL Editor): beide regels moeten in de lijst staan.
select policyname, cmd
from pg_policies
where tablename = 'taken'
order by cmd, policyname;
