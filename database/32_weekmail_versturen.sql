-- =====================================================================
-- 32_weekmail_versturen.sql — weekmail vanzelf versturen en afmelden
-- =====================================================================
-- (pakket E, stap 3)
--
-- Wat doet dit bestand?
--   1. Een kleine tabel weekmail_verzending, met per persoon:
--        code          een lange, willekeurige code. Die staat in de
--                      afmeldlink onderaan de mail. Wie de code heeft, kan
--                      alleen de weekmail van die persoon uit- of aanzetten;
--                      verder niets.
--        laatste_week  de maandag van de week waarin de laatste weekmail
--                      wegging. Zo krijgt niemand er twee in één week.
--
--   2. weekmail_voorkeur: de afmeldpagina (afmelden.html) gebruikt deze
--      actie. Dit mag zonder inloggen, want de code is het bewijs.
--
--   3. Drie acties voor de Edge Function "weekmail": wie krijgen er nog
--      mail, "deze persoon doe ik nu" en "het versturen is mislukt".
--
--   4. start_weekmail: geeft de Edge Function het startsein, op donderdag
--      vanaf 8 uur 's ochtends (Nederlandse tijd). Er gaat een geheim woord
--      mee, zodat niemand anders de mails kan laten versturen. De database
--      verzint dat woord zelf; je hoeft het nooit te zien of in te vullen.
--
--   Na dit bestand gaat er nog NIETS vanzelf weg. Dat zet je apart aan, zie
--   helemaal onderaan.
--
-- Vooraf nodig:
--   31_weekmail_inhoud.sql, en het adres van de gevaar-mail in
--   app_instellingen (zie 14_gevaar_mail.sql). Het adres van de weekmail
--   wordt daarvan afgeleid.
--
-- Hoe gebruik je het?
--   Uitvoeren (DEV en PROD) na 31. Vaker uitvoeren mag: codes en het geheime
--   woord blijven dan hetzelfde. Daarna in DEV
--   test_32_weekmail_versturen.sql.
-- =====================================================================


-- =====================================================================
-- 1. Per persoon: de afmeldcode en de week van de laatste mail
-- =====================================================================
-- Gaat niet mee in de back-up. Na terugzetten krijgt iedereen een nieuwe
-- code; alleen de afmeldlinks in oude mails werken dan niet meer.
create table if not exists weekmail_verzending (
  gebruiker     uuid primary key references gebruikers(id) on delete cascade,
  code          uuid not null unique default gen_random_uuid(),
  laatste_week  date
);
-- Rijbeveiliging aan en geen regels: via de app kan niemand erbij.
alter table weekmail_verzending enable row level security;
revoke all on weekmail_verzending from anon, authenticated;


-- =====================================================================
-- 2. Afmelden (en Ongedaan maken) met de code uit de mail
-- =====================================================================
-- Geeft ja als het gelukt is, en nee als de code niet (meer) bestaat.
create or replace function weekmail_voorkeur(afmeldcode uuid, wil_weekmail boolean) returns boolean
language plpgsql security definer set search_path = public as $$
begin
  update gebruikers g set krijgt_weekmail = wil_weekmail
  from weekmail_verzending v
  where v.code = afmeldcode and g.id = v.gebruiker and g.actief
    and wil_weekmail is not null;
  return found;
end;
$$;
revoke execute on function weekmail_voorkeur(uuid, boolean) from public;
grant  execute on function weekmail_voorkeur(uuid, boolean) to anon, authenticated;


-- =====================================================================
-- 3. Voor de Edge Function "weekmail"
-- =====================================================================
-- De maandag van deze week (Nederlandse tijd)
create or replace function deze_week() returns date
language sql stable set search_path = public as $$
  select date_trunc('week', vandaag_in_nederland()::timestamp)::date;
$$;

-- De afmeldcode van één persoon; maakt hem als hij er nog niet is
create or replace function weekmail_code(persoon uuid) returns uuid
language plpgsql security definer set search_path = public as $$
begin
  insert into weekmail_verzending (gebruiker) values (persoon) on conflict do nothing;
  return (select code from weekmail_verzending where gebruiker = persoon);
end;
$$;

-- Wie moeten deze week nog een mail krijgen? Alleen met het geheime woord.
create or replace function weekmail_ronde(geheim text)
returns table (persoon uuid, email text)
language plpgsql stable security definer set search_path = public as $$
begin
  if not exists (select 1 from app_instellingen where naam = 'weekmail_geheim' and waarde = geheim) then
    raise exception 'Het geheime woord klopt niet.';
  end if;
  return query
    select g.id, a.email::text
    from gebruikers g
    join auth.users a on a.id = g.id
    left join weekmail_verzending v on v.gebruiker = g.id
    where g.actief and g.krijgt_weekmail and a.email is not null
      and v.laatste_week is distinct from deze_week()
    order by g.voornaam, g.id;
end;
$$;

-- "Deze persoon doe ik nu." Zet de week vast en geeft de afmeldcode. Geeft
-- niets als iemand anders al bezig was, of als de persoon zich net afmeldde.
-- Dit gebeurt VOOR het versturen: liever een keer geen mail dan twee.
create or replace function weekmail_begin(persoon uuid) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  uitkomst uuid;
begin
  insert into weekmail_verzending as v (gebruiker, laatste_week)
  select g.id, deze_week() from gebruikers g
  where g.id = persoon and g.actief and g.krijgt_weekmail
  on conflict (gebruiker) do update set laatste_week = excluded.laatste_week
    where v.laatste_week is distinct from excluded.laatste_week
  returning code into uitkomst;
  return uitkomst;
end;
$$;

-- "Het versturen is mislukt." De volgende poging (een uur later) neemt deze
-- persoon dan weer mee.
create or replace function weekmail_mislukt(persoon uuid) returns void
language sql security definer set search_path = public as $$
  update weekmail_verzending set laatste_week = null where gebruiker = persoon;
$$;

revoke execute on function deze_week()            from public, anon, authenticated;
revoke execute on function weekmail_code(uuid)    from public, anon, authenticated;
revoke execute on function weekmail_ronde(text)   from public, anon, authenticated;
revoke execute on function weekmail_begin(uuid)   from public, anon, authenticated;
revoke execute on function weekmail_mislukt(uuid) from public, anon, authenticated;
grant  execute on function weekmail_code(uuid)    to service_role;
grant  execute on function weekmail_ronde(text)   to service_role;
grant  execute on function weekmail_begin(uuid)   to service_role;
grant  execute on function weekmail_mislukt(uuid) to service_role;


-- =====================================================================
-- 4. Het startsein
-- =====================================================================
-- Het adres van de Edge Function: hetzelfde als dat van de gevaar-mail, met
-- een andere naam erachter.
insert into app_instellingen (naam, waarde)
select 'weekmail_adres', regexp_replace(waarde, '/gevaar-mail/?$', '/weekmail')
from app_instellingen where naam = 'gevaar_mail_adres'
on conflict (naam) do nothing;

-- Het geheime woord: twee willekeurige codes achter elkaar
insert into app_instellingen (naam, waarde)
values ('weekmail_geheim', gen_random_uuid()::text || gen_random_uuid()::text)
on conflict (naam) do nothing;

-- De database kijkt donderdag elk uur (zie onderaan). De klok van de
-- database kent geen zomertijd; daarom controleert deze actie zelf of het in
-- Nederland donderdag tussen 8 en 12 uur is. De eerste keer dat dat klopt,
-- gaan de mails weg. De uren erna zijn een vangnet: wie zijn mail al heeft,
-- wordt overgeslagen.
-- nu_meteen = true: niet naar dag en tijd kijken (om te testen).
create or replace function start_weekmail(nu_meteen boolean default false) returns text
language plpgsql security definer set search_path = public as $$
declare
  hier  timestamp := now() at time zone 'Europe/Amsterdam';
  adres text := (select waarde from app_instellingen where naam = 'weekmail_adres');
begin
  if not nu_meteen
     and not (extract(isodow from hier) = 4 and extract(hour from hier) between 8 and 11) then
    return 'Nog niet: het is geen donderdag tussen 8 en 12 uur.';
  end if;
  if adres is null then
    raise exception 'Het adres van de weekmail ontbreekt in app_instellingen.';
  end if;
  perform net.http_post(
    url     := adres,
    body    := jsonb_build_object('actie', 'ronde',
                 'geheim', (select waarde from app_instellingen where naam = 'weekmail_geheim')),
    headers := jsonb_build_object('Content-Type', 'application/json')
  );
  return 'Gestart.';
end;
$$;
revoke execute on function start_weekmail(boolean) from public, anon, authenticated;


-- =====================================================================
-- Controle (voor in de SQL Editor): staat alles er?
-- Verwacht: adres eindigt op /functions/v1/weekmail, geheim_woord = true,
--           afmelden_mag = true, starten_mag = false
-- =====================================================================
select
  (select waarde from app_instellingen where naam = 'weekmail_adres')               as adres,
  exists (select 1 from app_instellingen where naam = 'weekmail_geheim')            as geheim_woord,
  has_function_privilege('anon', 'weekmail_voorkeur(uuid, boolean)', 'execute')     as afmelden_mag,
  has_function_privilege('authenticated', 'start_weekmail(boolean)', 'execute')     as starten_mag;


-- =====================================================================
-- DAARNA, APART UITVOEREN (zonder de streepjes ervoor):
--
-- Testen in DEV: nu meteen versturen aan iedereen in DEV met de weekmail aan.
--   select start_weekmail(true);
-- Nog een keer testen in dezelfde week? Eerst "al gehad" weghalen:
--   update weekmail_verzending set laatste_week = null where true;
--
-- Vanzelf versturen AANZETTEN (alleen in PROD). Eerst de extensie pg_cron
-- aanzetten: Supabase > Database > Extensions > zoek "pg_cron".
--   select cron.schedule('weekmail', '0 6-10 * * 4', 'select public.start_weekmail()');
--
-- UITZETTEN:
--   select cron.unschedule('weekmail');
--
-- Staat het aan?
--   select jobname, schedule, active from cron.job;
-- Hoeveel mensen kregen deze week een mail?
--   select count(*) from weekmail_verzending
--   where laatste_week = date_trunc('week', now() at time zone 'Europe/Amsterdam')::date;
-- =====================================================================
