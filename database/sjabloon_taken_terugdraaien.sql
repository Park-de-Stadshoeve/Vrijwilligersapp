-- =====================================================================
-- sjabloon_taken_terugdraaien.sql — een invoer met het sjabloon weghalen
-- =====================================================================
-- Waarvoor?
--   Heb je met sjabloon_taken_invoeren.sql taken ingevoerd en was dat een
--   vergissing (verkeerde lijst, verkeerd project, tikfouten)? Dan haalt dit
--   bestand die taken weer weg.
--
-- Zo doe je het:
--   1. Supabase > SQL Editor > New query. Plak dit hele bestand.
--   2. Vul hieronder het EERSTE en het LAATSTE taaknummer in. Die stonden in
--      de uitkomst van het sjabloon (kolom taaknummer). Kwijt? Kijk in
--      Table Editor > taken, gesorteerd op id: de taken van één invoer
--      hebben precies dezelfde tijd bij aangemaakt_op.
--   3. Klik op Run.
--
-- Wat doet het?
--   - Het haalt alleen taken weg die bij DEZELFDE invoer horen (zelfde tijd
--     van aanmaken als de eerste taak) en tussen de twee nummers liggen.
--   - Alleen als ze allemaal nog open staan en er nog niets mee gedaan is
--     (niet gereed, niet vervallen, geen melding eraan). Anders gebeurt er
--     NIETS, en zegt het welke taken al gebruikt zijn. Laat die taken dan in
--     de app vervallen, en draai de rest niet terug.
--   - Een taak die aan iemand is toegewezen maar nog open staat, gaat wel weg.
--   - Projecten die daarna helemaal geen taken meer hebben, gaan ook weg
--     (bijvoorbeeld een project dat het sjabloon net had aangemaakt).
-- =====================================================================

drop table if exists pg_temp.teruggedraaid;
create temp table teruggedraaid (wat text, aantal int, namen text);

do $terug$
declare
  -- ===================== VUL IN =====================
  eerste_taak constant bigint := 0;
  laatste_taak constant bigint := 0;

  -- ===================== HIERONDER NIETS VERANDEREN =====================
  tijd       timestamptz;
  gebruikt   text;
  aantal     int;
  projecten_weg text;
  aantal_projecten int;
begin
  if eerste_taak <= 0 or laatste_taak < eerste_taak then
    raise exception 'Er is NIETS teruggedraaid. Vul het eerste en het laatste taaknummer in (het laatste is even groot of groter).';
  end if;

  -- De tijd van de invoer: die van de eerste taak
  select aangemaakt_op into tijd from taken where id = eerste_taak;
  if tijd is null then
    raise exception 'Er is NIETS teruggedraaid. Taak % bestaat niet (meer).', eerste_taak;
  end if;

  -- Is er al iets met deze taken gedaan?
  select string_agg(t.id || ' (' || t.titel || ')', ', ' order by t.id) into gebruikt
  from taken t
  where t.id between eerste_taak and laatste_taak
    and t.aangemaakt_op = tijd
    and (t.status <> 'open'
         or exists (select 1 from meldingen m where m.taak = t.id));
  if gebruikt is not null then
    raise exception 'Er is NIETS teruggedraaid. Met deze taken is al iets gedaan (gereed, vervallen of aan een melding gekoppeld): %. Laat de taken die weg moeten in de app vervallen.', gebruikt;
  end if;

  -- Weghalen (alleen taken van deze ene invoer)
  delete from taken t
  where t.id between eerste_taak and laatste_taak
    and t.aangemaakt_op = tijd;
  get diagnostics aantal = row_count;
  insert into teruggedraaid values ('Taken weggehaald', aantal, null);

  -- Projecten zonder taken: weg
  with weg as (
    delete from projecten p
    where not exists (select 1 from taken t where t.project = p.id)
    returning p.naam
  )
  select count(*), string_agg(naam, ', ' order by naam) into aantal_projecten, projecten_weg from weg;
  insert into teruggedraaid values ('Projecten zonder taken weggehaald', aantal_projecten, projecten_weg);
end
$terug$;

select * from teruggedraaid;
