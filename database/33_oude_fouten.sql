-- =====================================================================
-- 33_oude_fouten.sql — twee kleine fouten oplossen (december 2026)
-- =====================================================================
-- Wat doet dit bestand?
--   1. Oude back-ups terugzetten.
--      Sinds 27_later.sql (13 december 2026) moet bij elke taak "Nu of
--      Later" ingevuld zijn. In een back-up van vóór die datum staat dat
--      nog niet, en daardoor mislukte het terugzetten. Nu vult een kleine
--      bewaker dan zelf "Nu" in. (Zelfde oplossing als bij het vinkje
--      krijgt_weekmail in 30_weekmail.sql.)
--
--   2. De naam van de melder in de gevaar-mail.
--      Daar stond altijd "Gemeld door: iemand". De Edge Function
--      "gevaar-mail" zocht de naam op in gebruikers_weergave, maar die
--      lijst is leeg als er niemand is ingelogd. De functie gebruikt nu
--      weekmail_naam (uit 31_weekmail_inhoud.sql). Hier krijgt hij daar
--      toestemming voor. De app zelf kan er nog steeds niet bij.
--
-- Hoe gebruik je het?
--   Uitvoeren (DEV en PROD) na 31_weekmail_inhoud.sql. Vaker uitvoeren mag,
--   maar voer je 31 opnieuw uit, doe dit bestand dan daarna ook opnieuw.
--   Daarna in DEV test_33_oude_fouten.sql, en de Edge Function
--   "gevaar-mail" opnieuw plakken (DEV en PROD).
-- =====================================================================


-- 1. Oude back-up zonder "Nu of Later": dan Nu (later = nee)
create or replace function later_standaard_nee() returns trigger
language plpgsql set search_path = public as $$
begin
  new.later := false;
  return new;
end;
$$;

drop trigger if exists later_standaard on taken;
create trigger later_standaard
  before insert on taken
  for each row when (new.later is null)
  execute function later_standaard_nee();


-- 2. De Edge Functions (service_role) mogen de naam van iemand opzoeken
grant execute on function weekmail_naam(uuid) to service_role;


-- =====================================================================
-- Controle (voor in de SQL Editor)
-- Verwacht: bewaker = true, functie_mag_naam = true, app_mag_naam = false
-- =====================================================================
select
  exists (select 1 from pg_trigger where tgname = 'later_standaard')          as bewaker,
  has_function_privilege('service_role',  'weekmail_naam(uuid)', 'execute')   as functie_mag_naam,
  has_function_privilege('authenticated', 'weekmail_naam(uuid)', 'execute')   as app_mag_naam;
