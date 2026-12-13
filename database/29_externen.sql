-- =====================================================================
-- 29_externen.sql — iedereen ziet alle taken; externe partijen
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
--    - Nieuwe tabel externe_partijen (naam, aan/uit), beheerd in het
--      beheerscherm.
--    - Nieuwe rol "extern". Iemand met die rol hoort bij precies één
--      partij, zit in geen enkele werkgroep, en is nooit beheerder en
--      krijgt geen mail bij gevaar.
--    - Een taak kan "voor een partij" zijn (kolom taken.externe_partij).
--      Het bestuur kiest bij toewijzen bijvoorbeeld "Frion". Iedereen van
--      Frion ziet de taak dan onder Mijn taken, pakt hem op ("Ik doe dit")
--      of wijst hem toe aan een collega van Frion.
--    - Een externe ziet ALLEEN de taken van de eigen partij. Geen andere
--      taken, geen namen van vrijwilligers (alleen van collega's en het
--      bestuur), en alleen de eigen meldingen.
--    - Een externe mag wel gebreken melden, maar geen taken maken.
--    - Wijs je een taak toe aan een persoon, dan volgt de partij vanzelf:
--      iemand van Frion -> de taak is voor Frion; een vrijwilliger -> de
--      taak is niet (meer) voor een partij (trigger hieronder).
--    - Een terugkerende taak voor een partij blijft de volgende keer voor
--      die partij.
--    - De back-up neemt de partijen mee (versie 4); terugzetten kan ook
--      oude back-ups (versie 1 t/m 3).
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren (DEV en PROD), na 28_email_lijst.sql. Daarna in
--   DEV test_29_externen.sql. De app vraagt de tabel externe_partijen op:
--   in PROD dit bestand uitvoeren VÓÓR het samenvoegen van de app. De
--   Edge Function "beheer" opnieuw plakken (DEV en PROD), anders kan het
--   beheerscherm geen externen toevoegen en mist de back-up de partijen.
--
-- Woordenlijst:
--   trigger = iets wat de database vanzelf doet bij elke wijziging
-- =====================================================================


-- =====================================================================
-- 1. Tabel externe partijen
-- =====================================================================
create table if not exists externe_partijen (
  id      bigint generated always as identity primary key,
  naam    text not null check (length(trim(naam)) between 1 and 40),
  actief  boolean not null default true   -- false = uitgezet (doet niet meer mee)
);
-- Twee keer dezelfde naam mag niet (ook niet met andere hoofdletters)
create unique index if not exists externe_partijen_naam_uniek on externe_partijen (lower(trim(naam)));

alter table externe_partijen enable row level security;
drop policy if exists "zien: actieve gebruikers" on externe_partijen;
create policy "zien: actieve gebruikers" on externe_partijen
  for select to authenticated using (is_actief());
drop policy if exists "beheren: beheerders" on externe_partijen;
create policy "beheren: beheerders" on externe_partijen
  for all to authenticated using (is_beheerder()) with check (is_beheerder());

revoke all on externe_partijen from anon;
grant select, insert, update, delete on externe_partijen to authenticated;
grant all on externe_partijen to service_role;
grant usage, select on sequence externe_partijen_id_seq to authenticated;
grant all on sequence externe_partijen_id_seq to service_role;


-- =====================================================================
-- 2. Nieuwe kolommen en de rol "extern"
-- =====================================================================
-- Bij welke partij hoort deze persoon? (alleen bij rol extern)
alter table gebruikers add column if not exists externe_partij bigint references externe_partijen(id);
-- Voor welke partij is deze taak? (leeg = gewone taak)
alter table taken add column if not exists externe_partij bigint references externe_partijen(id);

-- De rol "extern" erbij (de oude regel heette gebruikers_rol_check)
alter table gebruikers drop constraint if exists gebruikers_rol_check;
alter table gebruikers add constraint gebruikers_rol_check
  check (rol in ('vrijwilliger', 'bestuur', 'coordinator', 'extern'));
-- Een externe hoort bij precies één partij; een ander bij geen
alter table gebruikers drop constraint if exists extern_heeft_partij;
alter table gebruikers add constraint extern_heeft_partij
  check ((rol = 'extern') = (externe_partij is not null));
-- Een externe is nooit beheerder en krijgt geen mail bij gevaar
alter table gebruikers drop constraint if exists extern_geen_vinkjes;
alter table gebruikers add constraint extern_geen_vinkjes
  check (rol <> 'extern' or (not is_beheerder and not krijgt_gevaar_mail));


-- =====================================================================
-- 3. Hulpvragen
-- =====================================================================
-- Is de ingelogde persoon een externe (en actief)?
create or replace function is_extern() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from gebruikers where id = auth.uid() and actief and rol = 'extern'
  );
$$;

-- Bij welke partij hoort de ingelogde persoon? (leeg bij een niet-externe)
create or replace function mijn_externe_partij() returns bigint
language sql stable security definer set search_path = public as $$
  select externe_partij from gebruikers where id = auth.uid() and actief;
$$;

-- In welke werkgroepen zit de ingelogde persoon? Een externe telt nooit
-- als lid van een werkgroep, ook niet als er per ongeluk nog een
-- lidmaatschap staat. (Zo kan een externe ook geen taak maken: dat mag
-- alleen voor een eigen werkgroep, zie 26_foto_bij_taak.sql.)
create or replace function mijn_werkgroepen() returns setof bigint
language sql stable security definer set search_path = public as $$
  select werkgroep from lidmaatschappen
  where gebruiker = auth.uid() and not is_extern();
$$;

-- Mag de ingelogde persoon deze taak gereed melden, weer openen, de foto
-- of opmerking aanpassen, of een vervallen taak weer openen?
--   - bestuur en coördinator: altijd;
--   - een externe: alleen taken van de eigen partij;
--   - een vrijwilliger: taken van de eigen werkgroepen, en taken die aan
--     hem of haar zijn toegewezen (zoals voorheen).
create or replace function mag_taak_bewerken(t taken) returns boolean
language sql stable security definer set search_path = public as $$
  select is_actief() and (
       is_bestuur()
    or (is_extern() and t.externe_partij = mijn_externe_partij())
    or (not is_extern() and (
             t.toegewezen_aan = auth.uid()
          or t.werkgroep in (select mijn_werkgroepen())))
  );
$$;

revoke execute on function is_extern(), mijn_externe_partij() from public, anon;
grant  execute on function is_extern(), mijn_externe_partij() to authenticated;


-- =====================================================================
-- 4. Wie ziet welke taak (later-lijst 22 en 10)
-- =====================================================================
-- Iedereen die meedoet ziet alle taken, behalve externen: die zien alleen
-- de taken van hun eigen partij. Meldingen en foto's volgen vanzelf: de
-- regels daarvoor kijken naar de taken die je mag zien (03_rechten.sql en
-- 26_foto_bij_taak.sql).
drop policy if exists "zien: eigen werkgroepen, toegewezen, bestuur" on taken;
drop policy if exists "zien: iedereen, externen alleen eigen partij" on taken;
create policy "zien: iedereen, externen alleen eigen partij" on taken
  for select to authenticated
  using (
    is_actief() and (
         not is_extern()
      or externe_partij = mijn_externe_partij()
    )
  );

-- Een vrijwilliger die zelf een taak maakt, kan hem niet voor een
-- externe partij maken (dat doet het bestuur). Verder gelijk aan de regel
-- uit 26_foto_bij_taak.sql.
drop policy if exists "aanmaken: eigen werkgroep" on taken;
create policy "aanmaken: eigen werkgroep" on taken
  for insert to authenticated
  with check (
    is_actief()
    -- alleen voor een eigen werkgroep die meedoet
    and werkgroep in (select mijn_werkgroepen())
    and exists (select 1 from werkgroepen w where w.id = werkgroep and w.actief)
    -- op eigen naam of op niemands naam
    and (toegewezen_aan is null or toegewezen_aan = auth.uid())
    -- jij bent de maker, en het is nu
    and aangemaakt_door = auth.uid()
    and aangemaakt_op between now() - interval '1 minute' and now()
    -- een foto bij de taak mag, maar alleen een eigen foto
    and (foto_vooraf is null or is_eigen_foto(foto_vooraf))
    -- een nieuwe, gewone taak
    and status = 'open'
    and project is null
    and herhaling is null
    and volgende_taak is null
    and foto_na_afloop is null
    and opmerking is null
    and opmerking_door is null
    and vervallen_door is null
    and vervallen_op is null
    and externe_partij is null
  );


-- =====================================================================
-- 5. De partij volgt de persoon
-- =====================================================================
-- Wordt een taak aan iemand toegewezen, dan zet de database de partij van
-- de taak gelijk aan die van de persoon: iemand van Frion -> voor Frion;
-- een vrijwilliger of bestuurslid -> niet voor een partij. Gaat de taak
-- terug naar "niemand" (bijv. teruggeven), dan blijft de partij staan:
-- dan staat hij weer open voor iedereen van die partij.
create or replace function taak_partij_volgt_persoon() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.toegewezen_aan is not null then
    new.externe_partij := (select externe_partij from gebruikers where id = new.toegewezen_aan);
  end if;
  return new;
end;
$$;

drop trigger if exists partij_volgt_persoon on taken;
create trigger partij_volgt_persoon
  before insert or update of toegewezen_aan, externe_partij on taken
  for each row execute function taak_partij_volgt_persoon();


-- =====================================================================
-- 6. Vaste acties
-- =====================================================================

-- 🙋 "Ik doe dit": een vrije, open taak oppakken.
--   - bestuur en coördinator: elke taak;
--   - een externe: alleen taken van de eigen partij;
--   - een vrijwilliger: taken van de eigen werkgroep die niet voor een
--     externe partij zijn.
create or replace function taak_oppakken(taak_id bigint) returns void
language plpgsql security definer set search_path = public as $$
declare
  t taken;
begin
  select * into t from taken where id = taak_id for update;
  if not found or not is_actief() then
    raise exception 'Je kunt deze taak niet oppakken. Ververs het scherm.';
  end if;
  if not is_bestuur() then
    if is_extern() then
      if t.externe_partij is distinct from mijn_externe_partij() then
        raise exception 'Je kunt deze taak niet oppakken: hij is niet voor jouw organisatie.';
      end if;
    elsif t.externe_partij is not null then
      raise exception 'Je kunt deze taak niet oppakken: hij is voor een externe partij.';
    elsif t.werkgroep not in (select mijn_werkgroepen()) then
      raise exception 'Je kunt deze taak niet oppakken: hij hoort niet bij jouw werkgroep.';
    end if;
  end if;
  if t.status <> 'open' then
    raise exception 'Deze taak is al gereed.';
  end if;
  if t.toegewezen_aan is not null and t.toegewezen_aan <> auth.uid() then
    raise exception 'Iemand anders heeft deze taak al opgepakt. Ververs het scherm.';
  end if;
  update taken set toegewezen_aan = auth.uid() where id = taak_id;
end;
$$;

-- 👤 Toewijzen met de keuzelijst.
--   - bestuur en coördinator: aan iedereen die meedoet, of aan niemand
--     ("Nog niemand" haalt ook de partij weg);
--   - een externe: een taak van de eigen partij aan een collega van die
--     partij, of terug aan "niemand" (de taak blijft dan voor de partij).
create or replace function taak_toewijzen(taak_id bigint, persoon uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  t taken;
  bestaat boolean;
begin
  select * into t from taken where id = taak_id for update;
  bestaat := found;
  if not is_bestuur() then
    if not (bestaat and is_extern() and t.externe_partij = mijn_externe_partij()) then
      raise exception 'Alleen bestuur en coördinator kunnen taken toewijzen.';
    end if;
    if persoon is not null and not exists (
         select 1 from gebruikers
         where id = persoon and actief and externe_partij = t.externe_partij) then
      raise exception 'Je kunt deze taak alleen toewijzen aan iemand van je eigen organisatie.';
    end if;
  end if;
  if not bestaat then
    raise exception 'Deze taak bestaat niet meer. Ververs het scherm.';
  end if;
  if t.status <> 'open' then
    raise exception 'Deze taak is al gereed gemeld. Zet hem eerst weer open.';
  end if;
  if persoon is not null
     and not exists (select 1 from gebruikers where id = persoon and actief) then
    raise exception 'Deze persoon doet niet (meer) mee. Kies iemand anders.';
  end if;
  if persoon is null and is_bestuur() then
    update taken set toegewezen_aan = null, externe_partij = null where id = taak_id;
  else
    update taken set toegewezen_aan = persoon where id = taak_id;   -- partij volgt (trigger)
  end if;
end;
$$;

-- 🏢 Een taak geven aan een externe partij als geheel (bijv. "Frion").
-- Alleen bestuur en coördinator. De taak is daarna van niemand in het
-- bijzonder: iedereen van de partij ziet hem onder Mijn taken.
create or replace function taak_aan_partij(taak_id bigint, partij bigint) returns void
language plpgsql security definer set search_path = public as $$
declare
  t taken;
begin
  if not is_bestuur() then
    raise exception 'Alleen bestuur en coördinator kunnen taken toewijzen.';
  end if;
  select * into t from taken where id = taak_id for update;
  if not found then
    raise exception 'Deze taak bestaat niet meer. Ververs het scherm.';
  end if;
  if t.status <> 'open' then
    raise exception 'Deze taak is al gereed gemeld. Zet hem eerst weer open.';
  end if;
  if not exists (select 1 from externe_partijen where id = partij and actief) then
    raise exception 'Deze externe partij doet niet (meer) mee. Kies iets anders.';
  end if;
  update taken set toegewezen_aan = null, externe_partij = partij where id = taak_id;
end;
$$;

revoke execute on function taak_aan_partij(bigint, bigint) from public, anon;
grant  execute on function taak_aan_partij(bigint, bigint) to authenticated;

-- ✓ "Gereed melden" (zoals in 27_later.sql). Nieuw: de volgende keer van
-- een terugkerende taak blijft voor dezelfde externe partij (als die nog
-- meedoet), op niemands naam.
create or replace function taak_gereed_melden(taak_id bigint, foto text default null) returns void
language plpgsql security definer set search_path = public as $$
declare
  t taken;
  nieuw_id bigint;
begin
  select * into t from taken where id = taak_id for update;
  if not found or not mag_taak_bewerken(t) then
    raise exception 'Je mag deze taak niet gereed melden.';
  end if;
  if t.toegewezen_aan is null then
    raise exception 'Deze taak is niet (meer) aan iemand toegewezen. Misschien heeft iemand hem net teruggegeven.';
  end if;
  if t.status <> 'open' then
    raise exception 'Deze taak is al gereed gemeld.';
  end if;
  update taken
  set status = 'gereed',
      gereed_gemeld_door = auth.uid(),
      gereed_gemeld_op = now(),
      foto_na_afloop = foto
  where id = taak_id;

  -- Terugkerende taak: de volgende keer klaarzetten (zelfde titel,
  -- omschrijving, plek, onderdeel, werkgroep, Nu/Later en partij; geen
  -- project; op niemands naam; datum in het ritme).
  if t.herhaling is not null then
    insert into taken (titel, omschrijving, plek, onderdeel, werkgroep,
                       herhaling, later, externe_partij, deadline, aangemaakt_door)
    values (t.titel, t.omschrijving, t.plek, t.onderdeel, t.werkgroep,
            t.herhaling, t.later,
            (select id from externe_partijen where id = t.externe_partij and actief),
            volgende_datum(t.deadline, t.herhaling),
            t.aangemaakt_door)
    returning id into nieuw_id;
    update taken set volgende_taak = nieuw_id where id = taak_id;
  end if;
end;
$$;


-- =====================================================================
-- 7. Namen die de app laat zien
-- =====================================================================
-- Zoals in 03_rechten.sql, met twee verschillen:
--   - nieuwe kolom externe_partij (voor de keuzelijst bij toewijzen);
--   - een externe ziet alleen de namen van collega's van de eigen partij
--     en van het bestuur, niet van vrijwilligers (privacy).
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
  g.actief,
  g.externe_partij
from gebruikers g
where is_actief()
  and (
       not is_extern()
    or g.externe_partij = mijn_externe_partij()
    or g.rol in ('bestuur', 'coordinator')
  );


-- =====================================================================
-- 8. Gebruiker wijzigen in het beheerscherm (zoals 08_beheer.sql, met partij)
-- =====================================================================
-- De oude versie had geen partij; die halen we eerst weg.
drop function if exists gebruiker_wijzigen(uuid, text, text, text, boolean, boolean, bigint[]);

create or replace function gebruiker_wijzigen(
  gebruiker_id             uuid,
  nieuwe_voornaam          text,
  nieuwe_achternaam_letter text,
  nieuwe_rol               text,
  wordt_beheerder          boolean,
  krijgt_mail_bij_gevaar   boolean,
  nieuwe_werkgroepen       bigint[],
  nieuwe_externe_partij    bigint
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
  if is_ext and not exists (select 1 from externe_partijen where id = nieuwe_externe_partij and actief) then
    raise exception 'Kies bij welke externe partij deze persoon hoort.';
  end if;
  if is_ext and gebruiker_id = auth.uid() then
    raise exception 'Je kunt jezelf niet extern maken.';
  end if;

  update gebruikers set
    voornaam           = trim(nieuwe_voornaam),
    achternaam_letter  = trim(nieuwe_achternaam_letter),
    rol                = nieuwe_rol,
    externe_partij     = case when is_ext then nieuwe_externe_partij end,
    -- een externe is nooit beheerder en krijgt geen mail bij gevaar
    is_beheerder       = coalesce(wordt_beheerder, false) and not is_ext,
    krijgt_gevaar_mail = coalesce(krijgt_mail_bij_gevaar, false) and not is_ext
  where id = gebruiker_id;

  -- Werkgroepen vervangen (een externe zit in geen enkele werkgroep)
  delete from lidmaatschappen where gebruiker = gebruiker_id;
  if not is_ext then
    insert into lidmaatschappen (gebruiker, werkgroep)
    select distinct gebruiker_id, unnest(coalesce(nieuwe_werkgroepen, '{}'));
  end if;

  -- Open taken van deze persoon: de partij opnieuw laten volgen (trigger),
  -- voor als iemand van of naar een partij is gegaan.
  update taken set toegewezen_aan = toegewezen_aan
  where toegewezen_aan = gebruiker_id and status = 'open';
end;
$$;

revoke execute on function gebruiker_wijzigen(uuid, text, text, text, boolean, boolean, bigint[], bigint) from public, anon;
grant  execute on function gebruiker_wijzigen(uuid, text, text, text, boolean, boolean, bigint[], bigint) to authenticated;


-- =====================================================================
-- 9. Back-up terugzetten (zoals 20_herstel_projecten.sql, met partijen)
-- =====================================================================
-- Versie 4 van de back-up heeft ook de tabel externe_partijen. Oude
-- back-ups (versie 1 t/m 3) kunnen nog steeds: dan zijn er geen partijen.
create or replace function herstel_backup(gegevens jsonb, hersteller uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  t  jsonb := gegevens->'tabellen';
begin
  if coalesce(gegevens->>'versie', '') not in ('1', '2', '3', '4') or t is null then
    raise exception 'Dit is geen back-up van deze app, of een onbekende versie.';
  end if;
  if jsonb_array_length(coalesce(t->'werkgroepen', '[]')) = 0
     or not exists (select 1 from jsonb_array_elements(coalesce(t->'gebruikers', '[]')) g
                    where (g->>'is_beheerder')::boolean and (g->>'actief')::boolean) then
    raise exception 'Deze back-up is onvolledig (geen werkgroepen of geen beheerder). Er is niets veranderd.';
  end if;
  if exists (select 1 from taken) or exists (select 1 from meldingen) then
    raise exception 'Terugzetten kan alleen in een lege database. Er staan al taken of meldingen in. Er is niets veranderd.';
  end if;
  if exists (select 1 from gebruikers where id <> hersteller) then
    raise exception 'Terugzetten kan alleen in een lege database. Er staan al andere gebruikers in. Er is niets veranderd.';
  end if;

  -- Leegmaken (altijd met "where": Supabase weigert anders een delete)
  delete from lidmaatschappen where true;
  delete from back_ups where true;
  delete from projecten where true;
  delete from onderdelen where true;
  delete from plekken where true;
  delete from werkgroepen where true;
  delete from externe_partijen where true;

  -- Terugzetten, in een volgorde waarin alles waar iets naar wijst er al is
  insert into werkgroepen overriding system value
    select * from jsonb_populate_recordset(null::werkgroepen, t->'werkgroepen');
  insert into plekken overriding system value
    select * from jsonb_populate_recordset(null::plekken, t->'plekken');
  insert into onderdelen overriding system value
    select * from jsonb_populate_recordset(null::onderdelen, t->'onderdelen');
  insert into externe_partijen overriding system value
    select * from jsonb_populate_recordset(null::externe_partijen, coalesce(t->'externe_partijen', '[]'));
  insert into gebruikers
    select * from jsonb_populate_recordset(null::gebruikers, t->'gebruikers')
    where id <> hersteller;   -- (heeft de hersteller toevallig hetzelfde nummer: laten staan)
  insert into lidmaatschappen
    select * from jsonb_populate_recordset(null::lidmaatschappen, t->'lidmaatschappen');
  insert into projecten overriding system value
    select * from jsonb_populate_recordset(null::projecten, coalesce(t->'projecten', '[]'));
  insert into taken overriding system value
    select * from jsonb_populate_recordset(null::taken, t->'taken');
  insert into meldingen overriding system value
    select * from jsonb_populate_recordset(null::meldingen, t->'meldingen');
  insert into back_ups overriding system value
    select * from jsonb_populate_recordset(null::back_ups, t->'back_ups');

  -- De tellers voor nieuwe nummers voorbij het hoogste oude nummer zetten
  perform setval(pg_get_serial_sequence('werkgroepen',      'id'), coalesce((select max(id) from werkgroepen),      0) + 1, false);
  perform setval(pg_get_serial_sequence('plekken',          'id'), coalesce((select max(id) from plekken),          0) + 1, false);
  perform setval(pg_get_serial_sequence('onderdelen',       'id'), coalesce((select max(id) from onderdelen),       0) + 1, false);
  perform setval(pg_get_serial_sequence('externe_partijen', 'id'), coalesce((select max(id) from externe_partijen), 0) + 1, false);
  perform setval(pg_get_serial_sequence('projecten',        'id'), coalesce((select max(id) from projecten),        0) + 1, false);
  perform setval(pg_get_serial_sequence('taken',            'id'), coalesce((select max(id) from taken),            0) + 1, false);
  perform setval(pg_get_serial_sequence('meldingen',        'id'), coalesce((select max(id) from meldingen),        0) + 1, false);
  perform setval(pg_get_serial_sequence('back_ups',         'id'), coalesce((select max(id) from back_ups),         0) + 1, false);

  return jsonb_build_object(
    'gebruikers',       (select count(*) from gebruikers),
    'externe_partijen', (select count(*) from externe_partijen),
    'projecten',        (select count(*) from projecten),
    'taken',            (select count(*) from taken),
    'meldingen',        (select count(*) from meldingen)
  );
end;
$$;

revoke execute on function herstel_backup(jsonb, uuid) from public, anon, authenticated;
grant  execute on function herstel_backup(jsonb, uuid) to service_role;


-- Controle (mag je los uitvoeren): moet overal "ja" geven
select
  case when to_regclass('public.externe_partijen') is not null then 'ja' else 'NEE' end as tabel_externe_partijen,
  case when exists (select 1 from information_schema.columns
                    where table_name = 'taken' and column_name = 'externe_partij') then 'ja' else 'NEE' end as kolom_taken,
  case when exists (select 1 from pg_policies
                    where tablename = 'taken' and policyname = 'zien: iedereen, externen alleen eigen partij') then 'ja' else 'NEE' end as regel_zien;
