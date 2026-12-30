-- =====================================================================
-- 36_weer_koppelen.sql — vervallen taak weer openen: ook de melding terug
-- =====================================================================
-- Wat doet dit bestand?
--   Een taak die vervalt, gaat los van zijn melding. Alleen "Ongedaan
--   maken" (meteen daarna) koppelde ze weer. Wie de taak later terughaalde
--   met "Weer openen", kreeg een losse taak. De melding kon dan op Gereed
--   staan terwijl die taak nog open was.
--   Nu onthoudt de taak uit welke melding hij kwam (kolom vervallen_melding),
--   en koppelt "Weer openen" hem daar weer aan.
--
--   Wanneer blijft de taak toch los?
--     - de melding is intussen weggehaald of staat op "Geen actie nodig";
--     - de melding heeft al 3 taken;
--     - de taak was al vervallen vóór dit bestand (toen werd het nog niet
--       onthouden).
--
--   Wie mag het? Iedereen die de taak weer mag openen (ook de werkgroep). Het
--   nummer van de melding komt uit de database zelf, niet uit de app.
--
-- Geen "references": zelfde reden als bij extra_melding (35_meer_taken.sql).
-- Back-up: de kolom gaat vanzelf mee; een oude back-up blijft bruikbaar.
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 35_meer_taken.sql. Daarna
--   test_36_weer_koppelen.sql (alleen DEV). Opnieuw uitvoeren mag. Voer 15 en
--   35 daarna niet opnieuw uit. De app hoeft er niet voor te veranderen.
-- =====================================================================


-- 1. De nieuwe kolom
alter table taken add column if not exists vervallen_melding bigint;
comment on column taken.vervallen_melding is
  'Alleen bij een vervallen taak: de melding waar hij bij hoorde, om hem bij Weer openen weer te koppelen.';


-- 2. ✕ Laten vervallen (vervangt 35): onthoudt de melding
create or replace function taak_laten_vervallen(taak_id bigint, reden text default null) returns bigint
language plpgsql security definer set search_path = public as $$
declare
  t        taken;
  tekst    text := nullif(trim(coalesce(reden, '')), '');
  melding  bigint;
begin
  if not is_bestuur() then
    raise exception 'Alleen bestuur en coördinator kunnen een taak laten vervallen.';
  end if;
  select * into t from taken where id = taak_id for update;
  if not found then
    raise exception 'Deze taak bestaat niet meer. Ververs het scherm.';
  end if;
  if t.status <> 'open' then
    raise exception 'Alleen een open taak kan vervallen. Zet hem eerst weer open.';
  end if;
  if length(tekst) > 500 then
    raise exception 'De reden is te lang (hooguit 500 tekens). Maak hem korter.';
  end if;

  -- Komt de taak uit een melding? Dan loskoppelen. Was dit de enige taak, dan
  -- is de melding weer "Nieuw". Zijn er meer, dan regelt een trigger (35) dat
  -- een extra taak de eerste plek overneemt.
  update meldingen set taak = null where taak = taak_id returning id into melding;
  if melding is null then
    melding := t.extra_melding;
  end if;

  update taken
  set status = 'vervallen',
      extra_melding = null,
      vervallen_melding = melding,   -- voor "Weer openen"; leeg = geen melding
      vervallen_door = auth.uid(),
      vervallen_op = now(),
      opmerking = tekst,
      opmerking_door = case when tekst is null then null else auth.uid() end
  where id = taak_id;

  return melding;
end;
$$;


-- 3. ↺ Weer openen (vervangt 35): koppelt de melding weer, ook later.
--    melding_id stuurt de app mee bij "Ongedaan maken" (alleen bestuur);
--    anders geldt de melding die bij het vervallen is onthouden.
create or replace function taak_vervallen_terug(taak_id bigint, melding_id bigint default null) returns void
language plpgsql security definer set search_path = public as $$
declare
  t taken;
  m meldingen;
  welke bigint;   -- de melding om weer te koppelen (leeg = geen)
begin
  select * into t from taken where id = taak_id for update;
  if not found or not mag_taak_bewerken(t) then
    raise exception 'Je mag deze taak niet weer openen.';
  end if;
  if t.status <> 'vervallen' then
    raise exception 'Deze taak is niet vervallen. Ververs het scherm.';
  end if;

  update taken
  set status = 'open',
      vervallen_door = null,
      vervallen_op = null,
      vervallen_melding = null,
      opmerking = null,
      opmerking_door = null,
      -- Doet de toegewezen persoon niet meer mee? Dan weer vrij.
      toegewezen_aan = case
        when exists (select 1 from gebruikers where id = t.toegewezen_aan and actief)
        then t.toegewezen_aan else null end
  where id = taak_id;

  -- De melding weer koppelen. Heeft de melding intussen geen
  -- taak: dan als eerste taak. Heeft hij er een of twee: dan als extra taak.
  -- Heeft hij er al drie, of "Geen actie nodig": dan blijft de taak los.
  welke := coalesce(case when is_bestuur() then melding_id end, t.vervallen_melding);
  if welke is not null then
    select * into m from meldingen where id = welke for update;
    if found and m.geen_actie_reden is null then
      if m.taak is null then
        update meldingen set taak = taak_id where id = welke;
      elsif (select count(*) from taken_van_melding(welke)) < 3 then
        update taken set extra_melding = welke where id = taak_id;
      end if;
    end if;
  end if;
end;
$$;


-- Controle (voor in de SQL Editor). Verwacht: kolom = true, onthoudt = true,
-- koppelt = true
select
  exists (select 1 from information_schema.columns
          where table_schema = 'public' and table_name = 'taken'
            and column_name = 'vervallen_melding')                              as kolom,
  pg_get_functiondef('taak_laten_vervallen(bigint, text)'::regprocedure)
    like '%vervallen_melding = melding%'                                        as onthoudt,
  pg_get_functiondef('taak_vervallen_terug(bigint, bigint)'::regprocedure)
    like '%t.vervallen_melding%'                                                as koppelt;
