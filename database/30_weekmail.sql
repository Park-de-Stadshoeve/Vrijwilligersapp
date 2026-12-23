-- =====================================================================
-- 30_weekmail.sql — het vinkje "krijgt weekmail" (pakket E, stap 1)
-- =====================================================================
-- Wat doet dit bestand?
--   1. Een nieuwe kolom krijgt_weekmail bij gebruikers: krijgt deze
--      persoon elke donderdag het weekoverzicht per e-mail? Standaard ja,
--      ook voor iedereen die nu al in de app staat, en ook voor externen.
--
--   2. Een kleine bewaker voor oude back-ups. In een back-up van vóór dit
--      bestand staat het vinkje nog niet. Zonder de bewaker zou
--      terugzetten dan mislukken; nu wordt het vinkje gewoon "ja".
--
--   3. De vaste actie gebruiker_wijzigen (uit 29_externen.sql) kan het
--      vinkje nu ook opslaan. Wordt het vinkje niet meegestuurd (door een
--      telefoon met een oudere versie van de app), dan blijft het zoals
--      het was.
--
--   Stopt iemand, dan blijft het vinkje staan zoals het was. Dat kan geen
--   kwaad: alleen wie meedoet krijgt mail. Doet iemand later weer mee, dan
--   telt de oude keuze nog.
--
--   Dit bestand verstuurt nog GEEN mail. Dat komt in stap 2 en 3.
--
-- Hoe gebruik je het?
--   Uitvoeren (DEV en PROD) na 29_externen.sql. Vaker uitvoeren mag.
--   Voer 29_externen.sql daarna niet opnieuw uit: dan staat de oude versie
--   van gebruiker_wijzigen er weer naast. Is dat toch gebeurd, voer dan
--   dit bestand nog een keer uit.
--   Daarna in DEV test_30_weekmail.sql, en de Edge Function "beheer"
--   opnieuw plakken (DEV en PROD). Volgorde in PROD: eerst dit bestand,
--   dan de functie, dan pas de app samenvoegen.
-- =====================================================================


-- 1. Het vinkje
alter table gebruikers add column if not exists krijgt_weekmail boolean not null default true;
comment on column gebruikers.krijgt_weekmail is
  'Ja = krijgt elke week het overzicht per e-mail. Nee = afgemeld.';


-- 2. Oude back-up zonder dit vinkje: dan "ja" invullen
create or replace function weekmail_standaard_ja() returns trigger
language plpgsql set search_path = public as $$
begin
  new.krijgt_weekmail := true;
  return new;
end;
$$;

drop trigger if exists weekmail_standaard on gebruikers;
create trigger weekmail_standaard
  before insert on gebruikers
  for each row when (new.krijgt_weekmail is null)
  execute function weekmail_standaard_ja();


-- 3. Gebruiker wijzigen in het beheerscherm (zoals 29_externen.sql)
-- Nieuw is alleen de laatste regel bij de gegevens: krijgt_wekelijkse_mail.
-- De oude versie moet eerst weg, anders staan er twee naast elkaar.
drop function if exists gebruiker_wijzigen(uuid, text, text, text, boolean, boolean, bigint[]);

create or replace function gebruiker_wijzigen(
  gebruiker_id             uuid,
  nieuwe_voornaam          text,
  nieuwe_achternaam_letter text,
  nieuwe_rol               text,
  wordt_beheerder          boolean,
  krijgt_mail_bij_gevaar   boolean,
  nieuwe_werkgroepen       bigint[],
  krijgt_wekelijkse_mail   boolean default null   -- leeg = laten zoals het was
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
    krijgt_gevaar_mail = coalesce(krijgt_mail_bij_gevaar, false) and not is_ext,
    -- de weekmail mag een externe wel krijgen
    krijgt_weekmail    = coalesce(krijgt_wekelijkse_mail, krijgt_weekmail)
  where id = gebruiker_id;

  -- Werkgroepen: de oude weghalen en de nieuwe neerzetten.
  delete from lidmaatschappen where gebruiker = gebruiker_id;
  insert into lidmaatschappen (gebruiker, werkgroep)
  select distinct gebruiker_id, unnest(coalesce(nieuwe_werkgroepen, '{}'));
end;
$$;

revoke execute on function gebruiker_wijzigen(uuid, text, text, text, boolean, boolean, bigint[], boolean) from public, anon;
grant  execute on function gebruiker_wijzigen(uuid, text, text, text, boolean, boolean, bigint[], boolean) to authenticated;


-- =====================================================================
-- Controle (voor in de SQL Editor): staat alles er?
-- Verwacht: kolom = true, bewaker = true, aantal_functies = 1
-- =====================================================================
select
  exists (select 1 from information_schema.columns
          where table_schema = 'public' and table_name = 'gebruikers'
            and column_name = 'krijgt_weekmail')                    as kolom,
  exists (select 1 from pg_trigger where tgname = 'weekmail_standaard') as bewaker,
  (select count(*) from pg_proc where proname = 'gebruiker_wijzigen')   as aantal_functies;
