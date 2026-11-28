-- =====================================================================
-- 21_herhaling.sql — terugkerende taken
-- =====================================================================
-- Wat doet dit bestand?
--   Een taak kan "herhalen": elke week, elke 2 weken, elke maand, elk
--   kwartaal, elk half jaar of elk jaar. Meld je zo'n taak gereed, dan zet
--   de database meteen de VOLGENDE keer klaar. Er staat dus altijd maar één
--   taak per klus in de lijst (besluit eigenaar, november 2026).
--
--   1. Kolom herhaling bij taken (leeg = niet herhalen).
--   2. Kolom volgende_taak: welke taak er bij het gereed melden is
--      klaargezet. Nodig om die bij "Weer openen" weer weg te halen.
--   3. Gereed melden (taak_gereed_melden) zet de volgende taak klaar:
--      - zelfde titel, omschrijving, plek, onderdeel, werkgroep, project
--        en herhaling; op niemands naam (vrij om op te pakken);
--      - datum = oude datum + 1 keer de herhaling (vast ritme). Is die al
--        voorbij (heel laat gereed gemeld), dan de eerstvolgende datum na
--        vandaag in hetzelfde ritme;
--      - een afgerond project gaat niet mee (de nieuwe taak heeft dan geen
--        project).
--   4. Weer openen (taak_heropenen, ook "Ongedaan maken" na gereed melden)
--      haalt de volgende taak weer weg, als nog niemand hem heeft opgepakt.
--      Heeft iemand hem al opgepakt (of is hij gereed of vervallen), dan
--      blijft hij staan, en herhaalt de heropende taak zelf niet meer. Zo
--      ontstaan er nooit twee reeksen naast elkaar.
--   5. Laten vervallen stopt de herhaling vanzelf: een vervallen taak wordt
--      nooit gereed gemeld, dus er komt geen volgende.
--
-- Wie mag wat?
--   Herhaling instellen: bestuur en coördinator (zoals alles in het
--   taakformulier, regel "wijzigen: bestuur" uit 03_rechten.sql).
--   De volgende taak maakt de database zelf, ook als een vrijwilliger de
--   taak gereed meldt.
--
-- Back-up: de back-up neemt alle kolommen van taken mee, en terugzetten
-- (20_herstel_projecten.sql) vult ze ook. Er hoeft daar niets te veranderen.
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 20_herstel_projecten.sql. Daarna
--   test_21_herhaling.sql. Eerst in het testproject (DEV), daarna in PROD,
--   en pas daarna de app samenvoegen (de app vraagt de kolom herhaling op;
--   zonder die kolom laadt hij geen taken).
-- =====================================================================


-- 1. en 2. De kolommen
alter table taken
  add column herhaling text
    check (herhaling in ('week', '2_weken', 'maand', 'kwartaal', 'half_jaar', 'jaar')),
  add column volgende_taak bigint references taken(id) on delete set null;


-- Hoeveel tijd hoort bij een herhaling? (null = niet herhalen)
create or replace function herhaling_stap(herhaling text) returns interval
language sql immutable as $$
  select case herhaling
    when 'week'      then interval '7 days'
    when '2_weken'   then interval '14 days'
    when 'maand'     then interval '1 month'
    when 'kwartaal'  then interval '3 months'
    when 'half_jaar' then interval '6 months'
    when 'jaar'      then interval '1 year'
  end;
$$;

-- De datum van de volgende keer: vanaf de oude datum, 1, 2, 3 … keer de
-- stap verder, tot de eerste datum na vandaag. (Telkens vanaf de oude datum
-- rekenen, zodat "elke maand op de 31e" niet verschuift naar de 28e.)
create or replace function volgende_datum(oude_datum date, herhaling text) returns date
language plpgsql stable as $$
declare
  stap interval := herhaling_stap(herhaling);
  begin_datum date := coalesce(oude_datum, current_date);
  keer int := 1;
  nieuw date;
begin
  if stap is null then return null; end if;
  loop
    nieuw := (begin_datum + keer * stap)::date;
    exit when nieuw > current_date;
    keer := keer + 1;
  end loop;
  return nieuw;
end;
$$;


-- 3. Gereed melden: zelfde als in 05_toewijzen.sql, plus de volgende keer
create or replace function taak_gereed_melden(taak_id bigint, foto text default null) returns void
language plpgsql security definer set search_path = public as $$
declare
  t taken;
  nieuw_id bigint;
  nieuw_project bigint;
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

  -- Herhalende taak? Dan de volgende keer klaarzetten.
  if t.herhaling is not null then
    -- Een afgerond project gaat niet mee
    select id into nieuw_project from projecten where id = t.project and actief;

    insert into taken (titel, omschrijving, plek, onderdeel, werkgroep, project,
                       herhaling, deadline, aangemaakt_door)
    values (t.titel, t.omschrijving, t.plek, t.onderdeel, t.werkgroep, nieuw_project,
            t.herhaling, volgende_datum(t.deadline, t.herhaling),
            -- zelfde maker als de eerste taak (meestal iemand van het bestuur)
            t.aangemaakt_door)
    returning id into nieuw_id;

    update taken set volgende_taak = nieuw_id where id = taak_id;
  end if;
end;
$$;


-- 4. Weer openen: zelfde als in 11_opmerking.sql, plus de volgende keer
--    weghalen (als nog niemand hem heeft opgepakt)
create or replace function taak_heropenen(taak_id bigint) returns void
language plpgsql security definer set search_path = public as $$
declare
  t taken;
  weggehaald int := 0;
begin
  select * into t from taken where id = taak_id for update;
  if not found or not mag_taak_bewerken(t) then
    raise exception 'Je mag deze taak niet weer openen.';
  end if;
  if t.status <> 'gereed' then
    raise exception 'Deze taak staat al open.';
  end if;

  -- De volgende keer weghalen, maar alleen als die nog onaangeroerd is:
  -- open, op niemands naam, en niet aan een melding gekoppeld.
  if t.volgende_taak is not null then
    delete from taken v
    where v.id = t.volgende_taak
      and v.status = 'open'
      and v.toegewezen_aan is null
      and not exists (select 1 from meldingen m where m.taak = v.id);
    get diagnostics weggehaald = row_count;
  end if;

  update taken
  set status = 'open',
      gereed_gemeld_door = null,
      gereed_gemeld_op = null,
      foto_na_afloop = null,
      opmerking = null,
      opmerking_door = null,
      volgende_taak = null,
      -- Bleef de volgende keer staan (iemand had hem al opgepakt)? Dan gaat
      -- de reeks daar verder, en herhaalt deze taak niet meer.
      herhaling = case
                    when t.volgende_taak is not null and weggehaald = 0
                         and exists (select 1 from taken v where v.id = t.volgende_taak)
                    then null
                    else herhaling
                  end
  where id = taak_id;
end;
$$;
