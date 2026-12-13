-- =====================================================================
-- 27_later.sql — taken voor "Nu" en voor "Later", en terugkerende taken
--                zonder project (pakket B, december 2026)
-- =====================================================================
-- Wat doet dit bestand?
--   1. Nieuwe kolom later (ja/nee) bij taken (later-lijst 32).
--      nee = Nu aan de beurt; ja = Later, als er tijd is (de "backlog").
--      In de app staan Later-taken onderaan, dichtgeklapt onder "Later (N)".
--      In de database is de standaard "nee": alle taken die er al zijn,
--      taken uit een melding en taken uit het Excel-sjabloon zijn dus Nu.
--      (In het taakformulier van de app staat de keuze standaard op Later;
--      dat regelt de app, besluit eigenaar december 2026.)
--   2. Gereed melden (taak_gereed_melden, uit 21) opnieuw:
--      - de volgende keer van een terugkerende taak krijgt GEEN project meer
--        (later-lijst 25, besluit eigenaar: een project hoort vaak bij één
--        klusochtend; de volgende keer hoort daar niet bij);
--      - de volgende keer krijgt dezelfde keuze Nu of Later.
--
--   Wat blijft zoals het was:
--   - Wie mag Nu of Later kiezen? Iedereen die de taak mag maken: bestuur en
--     coördinator, en ook een vrijwilliger bij een eigen nieuwe taak (besluit
--     eigenaar). De regel "aanmaken: eigen werkgroep" (26) laat de kolom
--     vrij, dus die hoeft niet te veranderen. Wijzigen blijft bestuur
--     (regel "wijzigen: bestuur" uit 03).
--   - Back-up en terugzetten nemen de kolom vanzelf mee (select * en
--     jsonb_populate_recordset). Een oude back-up zonder deze kolom geeft
--     "nee" (= Nu).
--   - Rapportage telt Later-taken gewoon mee.
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 26_foto_bij_taak.sql. Daarna test_27_later.sql
--   (alleen DEV). Opnieuw uitvoeren mag.
--   test_21_herhaling.sql is aangepast: test 1 verwacht nu geen project.
--   In PROD VÓÓR het samenvoegen van de app: de app vraagt de kolom later
--   op. Zonder die kolom laadt hij geen taken.
-- =====================================================================


-- 1. De nieuwe kolom
alter table taken add column if not exists later boolean not null default false;
comment on column taken.later is
  'Later = ja: niet nu aan de beurt, als er tijd is (backlog). Nee = nu aan de beurt.';


-- 2. Gereed melden: zelfde als in 21_herhaling.sql, met twee verschillen
--    bij de volgende keer: geen project, en dezelfde keuze Nu/Later.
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

  -- Herhalende taak? Dan de volgende keer klaarzetten, zonder project.
  if t.herhaling is not null then
    insert into taken (titel, omschrijving, plek, onderdeel, werkgroep,
                       herhaling, later, deadline, aangemaakt_door)
    values (t.titel, t.omschrijving, t.plek, t.onderdeel, t.werkgroep,
            t.herhaling, t.later, volgende_datum(t.deadline, t.herhaling),
            -- zelfde maker als de eerste taak (meestal iemand van het bestuur)
            t.aangemaakt_door)
    returning id into nieuw_id;

    update taken set volgende_taak = nieuw_id where id = taak_id;
  end if;
end;
$$;


-- Controle (voor de SQL Editor): de kolom moet er zijn ("ja").
select case when exists (
  select 1 from information_schema.columns
  where table_name = 'taken' and column_name = 'later'
) then 'ja' else 'NEE' end as kolom_later_bestaat;
