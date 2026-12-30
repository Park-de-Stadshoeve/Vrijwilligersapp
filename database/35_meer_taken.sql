-- =====================================================================
-- 35_meer_taken.sql — meer taken uit één melding (hooguit 3)
-- =====================================================================
-- Wat doet dit bestand?
--   Tot nu toe hoorde bij een melding precies één taak. Nu kunnen het er
--   drie zijn. Voorbeeld: een kapotte cameramast. Taak 1: noodreparatie
--   (Klussen). Taak 2: een nieuw luik bestellen (bestuur).
--
-- Hoe is het opgeslagen?
--   - De eerste taak staat bij de melding, zoals altijd: meldingen.taak.
--   - Een tweede of derde taak onthoudt zelf bij welke melding hij hoort:
--     de nieuwe kolom taken.extra_melding (leeg = gewone taak).
--   - Valt de eerste taak weg (Laten vervallen, of Ongedaan maken), dan
--     schuift een extra taak vanzelf door naar de eerste plek. Zo blijft
--     deze regel altijd gelden: meldingen.taak leeg = nog geen enkele taak.
--
-- Besluiten (eigenaar, 30 december 2026):
--   - Een melding is pas Gereed als ALLE taken gereed zijn. Een vervallen
--     taak telt niet mee.
--   - Een extra taak kan altijd, ook als de melding al Gereed is. De
--     melding staat dan weer open.
--
-- Waarom geen "references" bij extra_melding?
--   Met een tweede verwijzing tussen taken en meldingen weet Supabase niet
--   meer welke hij moet volgen als de app "de melding bij deze taak" vraagt.
--   De app die nu in gebruik is, zou dan geen taken meer laden. Daarom
--   bewaken de vaste acties en een trigger hieronder de koppeling.
--
-- Back-up: de kolom gaat vanzelf mee, en een oude back-up zonder deze kolom
-- is gewoon terug te zetten.
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 34_projecten_beheer.sql. Daarna
--   test_35_meer_taken.sql (alleen DEV). Opnieuw uitvoeren mag. Voer 03, 06,
--   15, 23, 26 en 31 daarna niet opnieuw uit (die zetten oude versies terug).
--   In PROD VÓÓR het samenvoegen van de app: de app vraagt het overzicht
--   taken_met_melding op. Zonder dat laadt hij geen taken.
-- =====================================================================


-- =====================================================================
-- 1. De nieuwe kolom
-- =====================================================================
alter table taken add column if not exists extra_melding bigint;
comment on column taken.extra_melding is
  'Tweede of derde taak uit een melding: het nummer van die melding. Leeg = gewone taak, of de eerste taak (die staat in meldingen.taak).';

-- Alle taken van één melding: de eerste en de extra taken. Alleen voor de
-- andere functies in de database, niet voor de app.
create or replace function taken_van_melding(welke_melding bigint) returns setof taken
language sql stable security definer set search_path = public as $$
  select t.* from taken t
  where t.extra_melding = welke_melding
     or t.id = (select m.taak from meldingen m where m.id = welke_melding);
$$;
revoke execute on function taken_van_melding(bigint) from public, anon, authenticated;


-- =====================================================================
-- 2. De koppeling bewaken
-- =====================================================================
-- De eerste taak valt weg: de oudste extra taak neemt de plek over
create or replace function melding_volgende_taak() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  opvolger bigint;
begin
  select min(id) into opvolger from taken where extra_melding = old.id;
  if opvolger is not null then
    update taken set extra_melding = null where id = opvolger;
    new.taak := opvolger;
  end if;
  return new;
end;
$$;
revoke execute on function melding_volgende_taak() from public, anon, authenticated;

drop trigger if exists melding_volgende_taak on meldingen;
create trigger melding_volgende_taak
  before update of taak on meldingen
  for each row when (old.taak is not null and new.taak is null)
  execute function melding_volgende_taak();

-- De melding wordt verwijderd: extra taken worden gewone taken
create or replace function melding_weg_taken_los() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update taken set extra_melding = null where extra_melding = old.id;
  return null;
end;
$$;
revoke execute on function melding_weg_taken_los() from public, anon, authenticated;

drop trigger if exists melding_weg_taken_los on meldingen;
create trigger melding_weg_taken_los
  after delete on meldingen
  for each row execute function melding_weg_taken_los();


-- =====================================================================
-- 3. Wie mag wat
-- =====================================================================
-- Melding zien: ook via een extra taak die jij mag zien
-- (Zelfde regel als in 03, met één regel erbij.)
drop policy if exists "zien: eigen, via taak, bestuur" on meldingen;
create policy "zien: eigen, via taak, bestuur" on meldingen
  for select to authenticated
  using (
    is_actief() and (
         gemeld_door = auth.uid()
      or is_bestuur()
      or taak in (select t.id from taken t)
      or id in (select t.extra_melding from taken t where t.extra_melding is not null)
    )
  );

-- Vrijwilliger maakt zelf een taak: die mag hij of zij niet aan een melding
-- hangen (anders kon je zo andermans melding bekijken).
-- (Zelfde regel als in 26, met één regel erbij: extra_melding.)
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
    -- een foto bij de taak mag, maar alleen een foto uit je eigen map
    and (foto_vooraf is null or is_eigen_foto(foto_vooraf))
    -- een gewone open taak; de rest is voor het bestuur
    and status = 'open'
    and project is null
    and herhaling is null
    and volgende_taak is null
    and extra_melding is null
    and foto_na_afloop is null
    and opmerking is null
    and opmerking_door is null
    and vervallen_door is null
    and vervallen_op is null
  );


-- =====================================================================
-- 4. De status van een melding
-- =====================================================================
--   Gereed        alle taken zijn gereed
--   Toegewezen    minstens één open taak staat op iemands naam
--   Taak gemaakt  er is een open taak, maar nog van niemand
create or replace function melding_status(m meldingen) returns text
language sql stable security definer set search_path = public as $$
  select case
    when m.geen_actie_reden is not null then 'Geen actie nodig'
    when m.taak is null                 then 'Nieuw'
    else (
      select case
        when bool_and(t.status = 'gereed') then 'Gereed'
        when bool_or(t.status = 'open' and t.toegewezen_aan is not null) then 'Toegewezen'
        else 'Taak gemaakt'
      end
      from taken_van_melding(m.id) t
    )
  end;
$$;

-- Hoeveel taken heeft de melding, en hoeveel daarvan zijn gereed? Net als de
-- status met volledige rechten: de melder ziet "1 van 2 taken klaar", ook als
-- hij of zij de taken zelf niet mag zien (een externe). Alleen een getal.
create or replace function melding_aantal_taken(m meldingen, alleen_gereed boolean) returns integer
language sql stable security definer set search_path = public as $$
  select count(*)::integer from taken_van_melding(m.id) t
  where not alleen_gereed or t.status = 'gereed';
$$;
revoke execute on function melding_aantal_taken(meldingen, boolean) from public, anon;
grant  execute on function melding_aantal_taken(meldingen, boolean) to authenticated;

-- Het overzicht dat de app gebruikt, met de twee getallen erbij
drop view if exists meldingen_met_status;
create view meldingen_met_status
with (security_invoker = true) as
select m.*,
       melding_status(m)              as status,
       melding_aantal_taken(m, false) as aantal_taken,
       melding_aantal_taken(m, true)  as aantal_gereed
from meldingen m;

-- Welke melding hoort bij welke taak? Eén regel per taak uit een melding.
-- security_invoker = de gewone regels gelden: je ziet alleen regels waarvan
-- je de taak én de melding mag zien.
drop view if exists taken_met_melding;
create view taken_met_melding
with (security_invoker = true) as
select t.id as taak, m.id as melding, m.foto, m.toelichting, m.gemeld_door
from taken t
join meldingen m on m.taak = t.id or m.id = t.extra_melding;

revoke all on meldingen_met_status, taken_met_melding from anon, authenticated;
grant select on meldingen_met_status, taken_met_melding to authenticated;


-- =====================================================================
-- 5. Vaste acties
-- =====================================================================
-- 📋 Maak taak (vervangt 06). Nieuw: "al_gemaakt" = hoeveel taken van deze
-- melding degene die tikt op het scherm ziet. Klopt dat niet meer (iemand
-- anders was net eerder), dan stopt de actie. Een app die het getal nog niet
-- meestuurt, kan alleen de eerste taak maken, net als vroeger.
drop function if exists taak_uit_melding(bigint, text, text, bigint, bigint, uuid, date);
create or replace function taak_uit_melding(
  melding_id    bigint,
  titel         text,
  omschrijving  text,
  plek          bigint,
  werkgroep     bigint,
  persoon       uuid,     -- leeg (null) = nog niemand
  deadline      date,
  al_gemaakt    integer default 0
) returns bigint
language plpgsql security definer set search_path = public as $$
declare
  m          meldingen;
  aantal     integer;
  nieuwe_id  bigint;
begin
  if not is_bestuur() then
    raise exception 'Alleen bestuur en coördinator kunnen een taak maken van een melding.';
  end if;

  -- "for update" = houd deze melding even vast, zodat niemand anders hem
  -- tegelijk kan afhandelen
  select * into m from meldingen where id = melding_id for update;
  if not found then
    raise exception 'Deze melding bestaat niet meer. Misschien is hij ingetrokken. Ververs het scherm.';
  end if;
  if m.geen_actie_reden is not null then
    raise exception 'Deze melding is al afgehandeld. Ververs het scherm.';
  end if;
  select count(*) into aantal from taken_van_melding(melding_id);
  if aantal <> coalesce(al_gemaakt, 0) then
    raise exception 'Iemand anders heeft net iets veranderd aan de taken van deze melding. Tik op Meldingen om te zien wat.';
  end if;
  if aantal >= 3 then
    raise exception 'Van één melding kun je hooguit 3 taken maken.';
  end if;
  if persoon is not null
     and not exists (select 1 from gebruikers where id = persoon and actief) then
    raise exception 'Deze persoon doet niet (meer) mee. Kies iemand anders.';
  end if;

  insert into taken (titel, omschrijving, plek, werkgroep, toegewezen_aan, deadline, aangemaakt_door, extra_melding)
  values (titel, omschrijving, plek, werkgroep, persoon, deadline, auth.uid(),
          case when aantal > 0 then melding_id end)   -- de eerste taak komt bij de melding zelf
  returning id into nieuwe_id;

  if aantal = 0 then
    update meldingen set taak = nieuwe_id where id = melding_id;
  end if;
  return nieuwe_id;
end;
$$;
revoke execute on function taak_uit_melding(bigint, text, text, bigint, bigint, uuid, date, integer) from public, anon;
grant  execute on function taak_uit_melding(bigint, text, text, bigint, bigint, uuid, date, integer) to authenticated;


-- ✕ Laten vervallen (vervangt 15): ook een extra taak gaat los van de melding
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
  -- is de melding weer "Nieuw". Zijn er meer, dan regelt de trigger bij 2 dat
  -- een extra taak de eerste plek overneemt.
  update meldingen set taak = null where taak = taak_id returning id into melding;
  if melding is null then
    melding := t.extra_melding;
  end if;

  update taken
  set status = 'vervallen',
      extra_melding = null,
      vervallen_door = auth.uid(),
      vervallen_op = now(),
      opmerking = tekst,
      opmerking_door = case when tekst is null then null else auth.uid() end
  where id = taak_id;

  return melding;
end;
$$;


-- ↺ Weer openen (vervangt 15): zet de taak ook terug als extra taak
create or replace function taak_vervallen_terug(taak_id bigint, melding_id bigint default null) returns void
language plpgsql security definer set search_path = public as $$
declare
  t taken;
  m meldingen;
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
      opmerking = null,
      opmerking_door = null,
      -- Doet de toegewezen persoon niet meer mee? Dan weer vrij.
      toegewezen_aan = case
        when exists (select 1 from gebruikers where id = t.toegewezen_aan and actief)
        then t.toegewezen_aan else null end
  where id = taak_id;

  -- De melding weer koppelen (alleen bestuur). Heeft de melding intussen geen
  -- taak: dan als eerste taak. Heeft hij er een of twee: dan als extra taak.
  -- Heeft hij er al drie, of "Geen actie nodig": dan blijft de taak los.
  if melding_id is not null and is_bestuur() then
    select * into m from meldingen where id = melding_id for update;
    if found and m.geen_actie_reden is null then
      if m.taak is null then
        update meldingen set taak = taak_id where id = melding_id;
      elsif (select count(*) from taken_van_melding(melding_id)) < 3 then
        update taken set extra_melding = melding_id where id = taak_id;
      end if;
    end if;
  end if;
end;
$$;


-- =====================================================================
-- 6. Overzicht (vervangt rapportage_meldingen uit 23)
-- =====================================================================
-- Reactie = de eerste taak die er nu bij hoort. Opgelost = toen de laatste
-- taak gereed was, en alleen als alle taken gereed zijn.
create or replace function rapportage_meldingen(van date, tot date) returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_bestuur() then
    raise exception 'Alleen bestuur en coördinator kunnen het overzicht zien.';
  end if;
  if van is null or tot is null or van > tot then
    raise exception 'De periode klopt niet. Kies de periode opnieuw.';
  end if;

  return (
    -- Alle meldingen, met in welke groep de reactie en het oplossen vallen
    with alle as (
      select
        m.plek,
        m.gevaarlijk,
        (m.taak is null and m.geen_actie_reden is null) as nog_nieuw,
        (m.gemeld_op at time zone 'Europe/Amsterdam')::date as gemeld_dag,
        snelheid_groep(extract(epoch from (
          coalesce(t.eerste_gemaakt, m.geen_actie_op)
          - m.gemeld_op)) / 3600) as reactie_groep,
        -- Bij "Geen actie nodig" valt er niets op te lossen: geen groep
        case when m.geen_actie_reden is not null then null
             else snelheid_groep(extract(epoch from (
                    case when t.alles_gereed then t.laatste_gereed end
                    - m.gemeld_op)) / 3600)
        end as opgelost_groep
      from meldingen m
      left join lateral (
        select min(tk.aangemaakt_op)        as eerste_gemaakt,
               max(tk.gereed_gemeld_op)     as laatste_gereed,
               bool_and(tk.status = 'gereed') as alles_gereed
        from taken_van_melding(m.id) tk
      ) t on true
      -- (Een oude melding met "Geen actie nodig" zonder datum komt bij
      -- reactie onder "nog niet". Dat kan alleen bij meldingen van vóór
      -- bestand 23.)
    ),
    -- Alleen de meldingen uit de periode
    periode as (
      select * from alle where gemeld_dag between van and tot
    ),
    -- De groepen, in deze volgorde op het scherm
    groepen (nr, naam) as (
      values (1, 'Minder dan 1 dag'), (2, '1–3 dagen'), (3, '4–7 dagen'),
             (4, '8–14 dagen'), (5, '15–30 dagen'), (6, 'Meer dan 30 dagen'),
             (7, 'Nog niet')
    )
    select jsonb_build_object(
      'van', van,
      'tot', tot,
      'nog_nieuw',            (select count(*) from alle where nog_nieuw),
      'nog_nieuw_gevaarlijk', (select count(*) from alle where nog_nieuw and gevaarlijk),
      'gemeld',               (select count(*) from periode),
      'gemeld_gevaarlijk',    (select count(*) from periode where gevaarlijk),

      'reactie', (
        select jsonb_agg(jsonb_build_object(
                 'groep', g.naam,
                 'alle', (select count(*) from periode p where p.reactie_groep = g.nr),
                 'gevaarlijk', (select count(*) from periode p
                                where p.reactie_groep = g.nr and p.gevaarlijk))
               order by g.nr)
        from groepen g),

      'opgelost', (
        select jsonb_agg(jsonb_build_object(
                 'groep', g.naam,
                 'alle', (select count(*) from periode p where p.opgelost_groep = g.nr),
                 'gevaarlijk', (select count(*) from periode p
                                where p.opgelost_groep = g.nr and p.gevaarlijk))
               order by g.nr)
        from groepen g),

      -- Per plek: alleen plekken met meldingen in de periode, de meeste bovenaan
      'plekken', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'naam', pl.naam, 'actief', pl.actief,
                 'meldingen', per.meldingen, 'gevaarlijk', per.gevaarlijk)
               order by per.meldingen desc, pl.naam)
        from (select plek, count(*) as meldingen,
                     count(*) filter (where gevaarlijk) as gevaarlijk
              from periode group by plek) per
        join plekken pl on pl.id = per.plek
      ), '[]'::jsonb)
    )
  );
end;
$$;


-- =====================================================================
-- 7. Weekmail (vervangt weekmail_gegevens uit 31)
-- =====================================================================
-- "Jouw meldingen" kijkt nu naar alle taken van een melding. Zijn er meer
-- taken en is een deel klaar, dan staat dat erbij ("1 van 2 taken klaar").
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
                            when t.alles_gereed                 then 'Gereed'
                            else                                     'Taak gemaakt' end,
        'reden',       m.geen_actie_reden,
        'opmerking',   nullif(concat_ws(' · ',
                         case when t.gereed > 0 and not t.alles_gereed
                              then t.gereed || ' van ' || t.aantal || ' taken klaar' end,
                         t.opmerkingen), '')
      ) order by m.id), '[]')
      from meldingen m
      left join lateral (
        select count(*)                                        as aantal,
               count(*) filter (where tk.status = 'gereed')    as gereed,
               bool_and(tk.status = 'gereed')                  as alles_gereed,
               max(tk.gereed_gemeld_op)                        as laatste_gereed,
               max(tk.aangemaakt_op) filter (where tk.status = 'open') as laatste_gemaakt,
               -- een externe mag niet elke taak zien; dan ook geen opmerking
               string_agg(tk.opmerking, ' · ' order by tk.id) filter (where tk.status = 'gereed'
                 and (not extern or tk.werkgroep = any(mijn_wg) or tk.toegewezen_aan = persoon)) as opmerkingen
        from taken_van_melding(m.id) tk
      ) t on true
      where m.gemeld_door = persoon
        and (   (m.geen_actie_reden is not null and m.geen_actie_op >= vanaf)
             or t.laatste_gereed  >= vanaf
             or t.laatste_gemaakt >= vanaf)
    ),

    -- (4) Door jou aangemaakt, door een ander gereed gemeld
    'gemaakt_gereed', (
      select coalesce(jsonb_agg(weekmail_taak(t) order by t.gereed_gemeld_op desc, t.id), '[]')
      from taken t
      where t.status = 'gereed' and t.gereed_gemeld_op >= vanaf
        and t.gereed_gemeld_door <> persoon
        and t.aangemaakt_door = persoon
        and (not extern or t.werkgroep = any(mijn_wg))
        and not exists (select 1 from meldingen m where (m.taak = t.id or m.id = t.extra_melding) and m.gemeld_door = persoon)
    ),

    -- (5) De overige gereed gemelde taken van je werkgroepen
    'werkgroep_gereed', (
      select coalesce(jsonb_agg(weekmail_taak(t) order by t.gereed_gemeld_op desc, t.id), '[]')
      from taken t
      where t.status = 'gereed' and t.gereed_gemeld_op >= vanaf
        and t.gereed_gemeld_door <> persoon
        and t.aangemaakt_door <> persoon
        and t.werkgroep = any(mijn_wg)
        and not exists (select 1 from meldingen m where (m.taak = t.id or m.id = t.extra_melding) and m.gemeld_door = persoon)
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


-- =====================================================================
-- Controle (voor in de SQL Editor): staat alles er?
-- Verwacht: kolom = true, overzicht = true, bewakers = 2,
--           vrijwilliger_geen_melding = true
-- =====================================================================
select
  exists (select 1 from information_schema.columns
          where table_schema = 'public' and table_name = 'taken'
            and column_name = 'extra_melding')                             as kolom,
  to_regclass('public.taken_met_melding') is not null                      as overzicht,
  (select count(*) from pg_trigger
   where tgname in ('melding_volgende_taak', 'melding_weg_taken_los'))     as bewakers,
  exists (select 1 from pg_policies
          where tablename = 'taken' and policyname = 'aanmaken: eigen werkgroep'
            and with_check like '%extra_melding%')                         as vrijwilliger_geen_melding;
