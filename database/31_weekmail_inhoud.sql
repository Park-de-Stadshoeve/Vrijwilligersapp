-- =====================================================================
-- 31_weekmail_inhoud.sql — wat er in de weekmail staat (pakket E, stap 2)
-- =====================================================================
-- Wat doet dit bestand?
--   1. Onthouden dat een taak naar iemand anders is gegaan: twee kolommen
--      bij taken (overgedragen_van en overgedragen_op). Een "seintje"
--      (trigger) vult ze in als iemand anders dan jijzelf jouw taak
--      weghaalt of aan een ander geeft. Geef je hem zelf terug, dan niet.
--      Alleen de laatste keer wordt onthouden.
--
--   2. De vaste actie weekmail_gegevens(persoon): zoekt voor één persoon
--      alles op wat in de weekmail hoort. De Edge Function "weekmail"
--      maakt er een mail van. De delen:
--        jouw_taken       open taken van jou: te laat, komende 2 weken, en
--                         zonder datum
--        overgedragen     taken die van jou waren en naar een ander gingen
--        vrij_eigen       van niemand, je eigen werkgroepen
--        vrij_ander       van niemand, andere werkgroepen (niet voor externen)
--        meldingen        wat er met jouw meldingen gebeurde
--        gemaakt_gereed   door jou aangemaakt, door een ander gereed gemeld
--        werkgroep_gereed overige gereed gemelde taken van je werkgroepen
--        bestuur          tellingen, alleen voor bestuur en coördinator
--      Een gereed gemelde taak staat in hooguit één deel. Wat je zelf
--      gereed hebt gemeld, staat er niet in.
--
-- Wie mag het gebruiken?
--   Alleen de Edge Function (service_role). De app kan er niet bij: anders
--   zou iemand het overzicht van een ander kunnen opvragen.
--
-- Hoe gebruik je het?
--   Uitvoeren (DEV en PROD) na 30_weekmail.sql. Vaker uitvoeren mag.
--   Daarna in DEV test_31_weekmail_inhoud.sql.
--
-- Zelf kijken wat er in iemands mail komt (SQL Editor):
--   select jsonb_pretty(weekmail_gegevens(id)) from gebruikers where voornaam = '…';
-- =====================================================================


-- =====================================================================
-- 1. Onthouden dat een taak naar iemand anders ging
-- =====================================================================
alter table taken add column if not exists overgedragen_van uuid
  references gebruikers(id) on delete set null;
alter table taken add column if not exists overgedragen_op timestamptz;

create or replace function onthoud_overdracht() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  -- "Ongedaan maken" binnen een minuut: doen alsof er niets gebeurd is
  if new.toegewezen_aan = old.overgedragen_van
     and old.overgedragen_op > now() - interval '1 minute' then
    new.overgedragen_van := null;
    new.overgedragen_op  := null;
  -- Iemand anders haalde de taak weg bij wie hem had. (auth.uid() is leeg als
  -- iemand stopt; dan is er niemand om het aan te vertellen.)
  elsif old.toegewezen_aan is not null and auth.uid() <> old.toegewezen_aan then
    new.overgedragen_van := old.toegewezen_aan;
    new.overgedragen_op  := now();
  end if;
  return new;
end;
$$;
revoke execute on function onthoud_overdracht() from public, anon, authenticated;

drop trigger if exists taak_overdracht on taken;
create trigger taak_overdracht
  before update of toegewezen_aan on taken
  for each row when (old.toegewezen_aan is distinct from new.toegewezen_aan and new.status = 'open')
  execute function onthoud_overdracht();


-- =====================================================================
-- 2. Hulpjes
-- =====================================================================
-- De naam zoals de app hem toont ("Piet" of "Piet P."). De app gebruikt
-- gebruikers_weergave, maar die is leeg als er niemand is ingelogd, en de
-- weekmail wordt gemaakt zonder ingelogde persoon.
create or replace function weekmail_naam(wie uuid) returns text
language sql stable security definer set search_path = public as $$
  select g.voornaam
    || case
         when exists (
           select 1 from gebruikers ander
           where ander.actief
             and ander.id <> g.id
             and lower(trim(ander.voornaam)) = lower(trim(g.voornaam))
         )
         then ' ' || trim(g.achternaam_letter) || '.'
         else ''
       end
  from gebruikers g where g.id = wie;
$$;

-- Eén taak, met alles wat de mail erover kan laten zien
create or replace function weekmail_taak(t taken) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'nr',           t.id,
    'titel',        t.titel,
    'omschrijving', t.omschrijving,
    'plek',         (select p.naam from plekken p where p.id = t.plek),
    'werkgroep',    (select w.naam from werkgroepen w where w.id = t.werkgroep),
    'deadline',     t.deadline,
    'te_laat',      coalesce(t.deadline < vandaag_in_nederland(), false),
    'gereed_door',  weekmail_naam(t.gereed_gemeld_door),
    'opmerking',    t.opmerking
  );
$$;


-- =====================================================================
-- 3. Alles voor de weekmail van één persoon
-- =====================================================================
-- dagen = hoe ver terugkijken ("de afgelopen week" = 7)
create or replace function weekmail_gegevens(persoon uuid, dagen integer default 7) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  ik          gebruikers;
  mijn_wg     bigint[];
  vanaf       timestamptz := now() - make_interval(days => dagen);
  grens       date := vandaag_in_nederland() + 14;   -- de komende 2 weken
  extern      boolean;
  uitkomst    jsonb;
begin
  select * into ik from gebruikers where id = persoon;
  if not found or not ik.actief then
    raise exception 'Deze persoon doet niet (meer) mee.';
  end if;
  extern := ik.rol = 'extern';
  select coalesce(array_agg(l.werkgroep), '{}') into mijn_wg
  from lidmaatschappen l where l.gebruiker = persoon;

  uitkomst := jsonb_build_object(
    'voornaam', ik.voornaam,

    -- (1) Jouw open taken
    'jouw_taken', (
      select coalesce(jsonb_agg(weekmail_taak(t) order by t.deadline nulls last, t.id), '[]')
      from taken t
      where t.status = 'open' and t.toegewezen_aan = persoon
        and (t.deadline is null or t.deadline <= grens)
    ),

    -- (1b) Jouw taak ging naar iemand anders ("naar" leeg = weer van niemand).
    -- Een externe ziet alleen nog taken van de eigen werkgroep.
    'overgedragen', (
      select coalesce(jsonb_agg(
        weekmail_taak(t) || jsonb_build_object('naar', weekmail_naam(t.toegewezen_aan))
        order by t.id), '[]')
      from taken t
      where t.overgedragen_van = persoon and t.overgedragen_op >= vanaf
        and t.toegewezen_aan is distinct from persoon
        and t.status = 'open'
        and (not extern or t.werkgroep = any(mijn_wg))
    ),

    -- (2) Van niemand: te laat, komende 2 weken, of zonder datum
    'vrij_eigen', (
      select coalesce(jsonb_agg(weekmail_taak(t) order by t.deadline nulls last, t.id), '[]')
      from taken t
      where t.status = 'open' and t.toegewezen_aan is null
        and (t.deadline is null or t.deadline <= grens)
        and t.werkgroep = any(mijn_wg)
    ),
    'vrij_ander', (
      select coalesce(jsonb_agg(weekmail_taak(t) order by t.deadline nulls last, t.id), '[]')
      from taken t
      where not extern
        and t.status = 'open' and t.toegewezen_aan is null
        and (t.deadline is null or t.deadline <= grens)
        and not (t.werkgroep = any(mijn_wg))
    ),

    -- (3) Jouw meldingen waar deze week iets mee gebeurde
    'meldingen', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'nr',          m.id,
        'plek',        (select p.naam from plekken p where p.id = m.plek),
        'toelichting', m.toelichting,
        'status',      case when m.geen_actie_reden is not null then 'Geen actie nodig'
                            when t.status = 'gereed'            then 'Gereed'
                            else                                     'Taak gemaakt' end,
        'reden',       m.geen_actie_reden,
        -- een externe mag niet elke taak zien; dan ook geen opmerking
        'opmerking',   case when t.status = 'gereed'
                             and (not extern or t.werkgroep = any(mijn_wg) or t.toegewezen_aan = persoon)
                            then t.opmerking end
      ) order by m.id), '[]')
      from meldingen m
      left join taken t on t.id = m.taak
      where m.gemeld_door = persoon
        and (   (m.geen_actie_reden is not null and m.geen_actie_op >= vanaf)
             or (t.status = 'gereed' and t.gereed_gemeld_op >= vanaf)
             or (t.status = 'open'   and t.aangemaakt_op >= vanaf))
    ),

    -- (4) Door jou aangemaakt, door een ander gereed gemeld
    'gemaakt_gereed', (
      select coalesce(jsonb_agg(weekmail_taak(t) order by t.gereed_gemeld_op desc, t.id), '[]')
      from taken t
      where t.status = 'gereed' and t.gereed_gemeld_op >= vanaf
        and t.gereed_gemeld_door <> persoon
        and t.aangemaakt_door = persoon
        and (not extern or t.werkgroep = any(mijn_wg))
        and not exists (select 1 from meldingen m where m.taak = t.id and m.gemeld_door = persoon)
    ),

    -- (5) De overige gereed gemelde taken van je werkgroepen
    'werkgroep_gereed', (
      select coalesce(jsonb_agg(weekmail_taak(t) order by t.gereed_gemeld_op desc, t.id), '[]')
      from taken t
      where t.status = 'gereed' and t.gereed_gemeld_op >= vanaf
        and t.gereed_gemeld_door <> persoon
        and t.aangemaakt_door <> persoon
        and t.werkgroep = any(mijn_wg)
        and not exists (select 1 from meldingen m where m.taak = t.id and m.gemeld_door = persoon)
    )
  );

  -- (6) Alleen voor bestuur en coördinator
  if ik.rol in ('bestuur', 'coordinator') then
    uitkomst := uitkomst || jsonb_build_object('bestuur', (
      select jsonb_build_object(
        'nieuwe_meldingen', count(*),
        'gevaarlijk',       count(*) filter (where m.gevaarlijk),
        'oudste',           min(m.gemeld_op),
        'te_laat',          (select count(*) from taken t
                             where t.status = 'open' and t.deadline < vandaag_in_nederland())
      )
      from meldingen m
      where m.taak is null and m.geen_actie_reden is null
    ));
  end if;

  return uitkomst;
end;
$$;


-- Alleen de Edge Function (service_role) mag deze acties gebruiken
revoke execute on function weekmail_naam(uuid)              from public, anon, authenticated;
revoke execute on function weekmail_taak(taken)             from public, anon, authenticated;
revoke execute on function weekmail_gegevens(uuid, integer) from public, anon, authenticated;
grant  execute on function weekmail_gegevens(uuid, integer) to service_role;


-- =====================================================================
-- Controle (voor in de SQL Editor): staat alles er?
-- Verwacht: kolommen = 2, seintje = true, app_mag_dit = false
-- =====================================================================
select
  (select count(*) from information_schema.columns
   where table_schema = 'public' and table_name = 'taken'
     and column_name in ('overgedragen_van', 'overgedragen_op'))      as kolommen,
  exists (select 1 from pg_trigger where tgname = 'taak_overdracht')  as seintje,
  has_function_privilege('authenticated', 'weekmail_gegevens(uuid, integer)', 'execute') as app_mag_dit;
