-- =====================================================================
-- 29_externen.sql — iedereen ziet alle taken; rol "extern"
-- =====================================================================
-- Wat doet dit bestand? Twee dingen (later-lijst 22 en 10):
--
-- A. Vrijwilligers zien ALLE taken, niet alleen die van hun eigen
--    werkgroepen (besluit eigenaar december 2026). Ze zien de hele taak,
--    net als het bestuur, ook de foto, de toelichting en de naam van de
--    melder. Oppakken, gereed melden en weer openen blijft voor de eigen
--    werkgroep (en voor wie de taak heeft).
--
-- B. Externe partijen, zoals Frion (dagbesteding) of een klusbedrijf.
--    Besluit eigenaar december 2026: een externe partij is gewoon een
--    WERKGROEP (bijv. werkgroep "Frion"), die de beheerder aanmaakt onder
--    Beheer > Werkgroepen. De medewerkers krijgen elk een eigen login met
--    de nieuwe rol "extern" en zitten in die werkgroep.
--    - Een externe ziet ALLEEN de taken van de eigen werkgroep(en) en de
--      taken die op zijn of haar naam staan. Geen taken van andere
--      werkgroepen.
--    - Verder mag een externe precies hetzelfde als een vrijwilliger:
--      "Ik doe dit", teruggeven, gereed melden, zelf een taak maken voor
--      de eigen werkgroep, en gebreken melden. Daar is niets nieuws voor
--      nodig: die regels kijken al naar de eigen werkgroep.
--    - Namen: een externe ziet alleen de namen van het bestuur, van
--      collega's uit de eigen werkgroep, en van wie er bij een taak staat
--      die hij of zij mag zien. Niet de namen van alle vrijwilligers.
--    - Een externe is nooit beheerder en krijgt geen mail bij gevaar.
--    - Vrijwilligers en bestuur zien de taken van werkgroep Frion wel
--      (punt A). Een vrijwilliger pakt ze niet op: het is niet zijn of
--      haar werkgroep.
--    Er komt geen nieuwe tabel en de back-up blijft hetzelfde (versie 3).
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren (DEV en PROD), na 28_email_lijst.sql. Daarna in
--   DEV test_29_externen.sql. De Edge Function "beheer" opnieuw plakken
--   (DEV en PROD), anders kan het beheerscherm niemand met rol Extern
--   toevoegen. Volgorde in PROD: eerst dit bestand en de functie, dan pas
--   de app samenvoegen.
-- =====================================================================


-- =====================================================================
-- 1. De rol "extern"
-- =====================================================================
-- De oude regel (01_tabellen.sql) heette gebruikers_rol_check
alter table gebruikers drop constraint if exists gebruikers_rol_check;
alter table gebruikers add constraint gebruikers_rol_check
  check (rol in ('vrijwilliger', 'bestuur', 'coordinator', 'extern'));

-- Een externe is nooit beheerder en krijgt geen mail bij gevaar
alter table gebruikers drop constraint if exists extern_geen_vinkjes;
alter table gebruikers add constraint extern_geen_vinkjes
  check (rol <> 'extern' or (not is_beheerder and not krijgt_gevaar_mail));


-- =====================================================================
-- 2. Hulpvraag: is de ingelogde persoon een externe?
-- =====================================================================
create or replace function is_extern() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from gebruikers where id = auth.uid() and actief and rol = 'extern'
  );
$$;

revoke execute on function is_extern() from public, anon;
grant  execute on function is_extern() to authenticated;


-- =====================================================================
-- 3. Wie ziet welke taak (later-lijst 22 en 10)
-- =====================================================================
-- Iedereen die meedoet ziet alle taken. Een externe alleen de taken van de
-- eigen werkgroep(en) en de taken op zijn of haar naam (dat was vroeger de
-- regel voor iedereen, 03_rechten.sql).
-- Meldingen en foto's volgen vanzelf: de regels daarvoor kijken naar de
-- taken die je mag zien (03_rechten.sql en 26_foto_bij_taak.sql).
drop policy if exists "zien: eigen werkgroepen, toegewezen, bestuur" on taken;
drop policy if exists "zien: iedereen, externen alleen eigen werkgroep" on taken;
create policy "zien: iedereen, externen alleen eigen werkgroep" on taken
  for select to authenticated
  using (
    is_actief() and (
         not is_extern()
      or toegewezen_aan = auth.uid()
      or werkgroep in (select mijn_werkgroepen())
    )
  );


-- =====================================================================
-- 4. Namen die de app laat zien
-- =====================================================================
-- Zoals in 03_rechten.sql, maar een externe ziet niet alle namen. Wel:
--   - zichzelf;
--   - het bestuur en de coördinator;
--   - collega's die in dezelfde werkgroep zitten;
--   - wie er bij een taak staat die de externe mag zien (wie hem doet,
--     wie hem gemaakt of gereed gemeld heeft, enz.), anders lijkt zo'n
--     taak van niemand.
-- (Dit overzicht draait met de rechten van de maker; daarom kijken we
-- hier zelf welke taken de externe mag zien.)
create or replace view gebruikers_weergave
with (security_invoker = false) as
select
  g.id,
  g.voornaam
    || case
         when exists (
           select 1 from gebruikers ander
           where ander.actief
             and ander.id <> g.id
             and lower(trim(ander.voornaam)) = lower(trim(g.voornaam))
         )
         then ' ' || trim(g.achternaam_letter) || '.'
         else ''
       end as naam,
  g.actief
from gebruikers g
where is_actief()
  and (
       not is_extern()
    or g.id = auth.uid()
    or g.rol in ('bestuur', 'coordinator')
    or exists (
         select 1 from lidmaatschappen l
         where l.gebruiker = g.id
           and l.werkgroep in (select mijn_werkgroepen())
       )
    or exists (
         select 1 from taken t
         where (t.werkgroep in (select mijn_werkgroepen()) or t.toegewezen_aan = auth.uid())
           and g.id in (t.toegewezen_aan, t.aangemaakt_door, t.gereed_gemeld_door,
                        t.opmerking_door, t.vervallen_door)
       )
  );


-- =====================================================================
-- 5. Gebruiker wijzigen in het beheerscherm (zoals 08_beheer.sql)
-- =====================================================================
-- Nieuw: rol "extern" mag. Bij een externe zet de database de vinkjes
-- beheerder en mail bij gevaar zelf uit. Jezelf extern maken kan niet
-- (dan ben je geen beheerder meer).
create or replace function gebruiker_wijzigen(
  gebruiker_id             uuid,
  nieuwe_voornaam          text,
  nieuwe_achternaam_letter text,
  nieuwe_rol               text,
  wordt_beheerder          boolean,
  krijgt_mail_bij_gevaar   boolean,
  nieuwe_werkgroepen       bigint[]
) returns void
language plpgsql security definer set search_path = public as $$
declare
  is_ext boolean := nieuwe_rol = 'extern';
begin
  if not is_beheerder() then
    raise exception 'Alleen beheerders kunnen gebruikers wijzigen.';
  end if;
  if not exists (select 1 from gebruikers where id = gebruiker_id) then
    raise exception 'Deze persoon bestaat niet meer. Ververs het scherm.';
  end if;
  if length(trim(coalesce(nieuwe_voornaam, ''))) not between 1 and 40 then
    raise exception 'Vul een voornaam in (hooguit 40 tekens).';
  end if;
  if length(trim(coalesce(nieuwe_achternaam_letter, ''))) not between 1 and 3 then
    raise exception 'Vul de eerste letter van de achternaam in (hooguit 3 tekens).';
  end if;
  if nieuwe_rol is null or nieuwe_rol not in ('vrijwilliger', 'bestuur', 'coordinator', 'extern') then
    raise exception 'Kies een rol.';
  end if;
  if is_ext and gebruiker_id = auth.uid() then
    raise exception 'Je kunt jezelf niet extern maken.';
  end if;

  update gebruikers set
    voornaam           = trim(nieuwe_voornaam),
    achternaam_letter  = trim(nieuwe_achternaam_letter),
    rol                = nieuwe_rol,
    -- een externe is nooit beheerder en krijgt geen mail bij gevaar
    is_beheerder       = coalesce(wordt_beheerder, false) and not is_ext,
    krijgt_gevaar_mail = coalesce(krijgt_mail_bij_gevaar, false) and not is_ext
  where id = gebruiker_id;

  -- Werkgroepen: de oude weghalen en de nieuwe neerzetten.
  delete from lidmaatschappen where gebruiker = gebruiker_id;
  insert into lidmaatschappen (gebruiker, werkgroep)
  select distinct gebruiker_id, unnest(coalesce(nieuwe_werkgroepen, '{}'));
end;
$$;

revoke execute on function gebruiker_wijzigen(uuid, text, text, text, boolean, boolean, bigint[]) from public, anon;
grant  execute on function gebruiker_wijzigen(uuid, text, text, text, boolean, boolean, bigint[]) to authenticated;


-- =====================================================================
-- Controle (voor in de SQL Editor): staat alles er?
-- Verwacht: rol_extern = true, zien_regel = true, functie = true
-- =====================================================================
select
  exists (select 1 from pg_constraint
          where conname = 'gebruikers_rol_check'
            and pg_get_constraintdef(oid) like '%extern%')                  as rol_extern,
  exists (select 1 from pg_policies
          where tablename = 'taken'
            and policyname = 'zien: iedereen, externen alleen eigen werkgroep') as zien_regel,
  exists (select 1 from pg_proc where proname = 'is_extern')                as functie;
