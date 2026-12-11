-- =====================================================================
-- 26_foto_bij_taak.sql — een foto bij een nieuwe taak (niet verplicht)
-- =====================================================================
-- Wat doet dit bestand?
--   Bij het aanmaken van een taak kun je een foto toevoegen, bijvoorbeeld
--   hoe het er nu uitziet, of waar het materiaal ligt (eigen wens, december
--   2026). In de app heet hij "Foto bij de taak".
--
--   1. Nieuwe kolom foto_vooraf in taken: waar die foto in de fotomap staat
--      (leeg = geen foto). Los van foto_na_afloop (de foto bij gereed melden).
--   2. De regel "aanmaken: eigen werkgroep" (uit 25) opnieuw, met één regel
--      erbij: een vrijwilliger mag alleen een foto uit zijn eigen map
--      gebruiken (zoals bij een melding).
--   3. De regel "fotos: zien" (uit 04) opnieuw, met de foto bij de taak erbij:
--      wie de taak mag zien, mag ook de foto zien.
--   4. Het overzicht fotos_zonder_koppeling (uit 04) opnieuw, zodat een foto
--      bij een taak niet als "weg te gooien" in de lijst komt.
--
--   Wat blijft zoals het was:
--   - Bestuur en coördinator mogen al alles bij een taak wijzigen (regel
--     "wijzigen: bestuur" uit 03), dus ook de foto vervangen of weghalen.
--     Vrijwilligers kunnen een taak niet wijzigen, dus de foto ook niet.
--   - Bij een terugkerende taak gaat de foto NIET mee naar de volgende keer
--     (besluit eigenaar): taak_gereed_melden (21) neemt alleen de kolommen
--     mee die er met naam in staan, en foto_vooraf staat daar niet bij.
--   - Back-up en terugzetten nemen de kolom vanzelf mee (select * en
--     jsonb_populate_recordset), de foto zelf zit in de fotomap.
--   - Bewaren: 12 maanden, net als de andere foto's.
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren, na 25_vrijwilliger_taak.sql. Daarna
--   test_26_foto_bij_taak.sql (alleen DEV). Opnieuw uitvoeren mag.
--   In PROD VÓÓR het samenvoegen van de app: de app vraagt de kolom
--   foto_vooraf op. Zonder die kolom laadt hij geen taken.
-- =====================================================================


-- 1. De nieuwe kolom
alter table taken add column if not exists foto_vooraf text;
comment on column taken.foto_vooraf is
  'Foto bij de taak (bij aanmaken, niet verplicht): pad in de fotomap. Leeg = geen foto.';


-- 2. Vrijwilliger maakt een taak: alleen een foto uit de eigen map
--    (Zelfde regel als in 25, met één regel erbij: foto_vooraf.)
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
    and foto_na_afloop is null
    and opmerking is null
    and opmerking_door is null
    and vervallen_door is null
    and vervallen_op is null
  );


-- 3. Foto's zien: ook de foto bij de taak
--    (Zelfde regel als in 04, met één regel erbij.)
drop policy if exists "fotos: zien" on storage.objects;
create policy "fotos: zien" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'fotos'
    and public.is_actief()
    and (
         public.is_eigen_foto(objects.name)
      or exists (select 1 from public.meldingen m where m.foto = objects.name)
      or exists (select 1 from public.taken t where t.foto_na_afloop = objects.name)
      or exists (select 1 from public.taken t where t.foto_vooraf = objects.name)
    )
  );


-- 4. Foto's die nergens meer bij horen: ook de foto bij de taak telt mee
create or replace view fotos_zonder_koppeling as
select o.name as foto, o.created_at as geplaatst_op
from storage.objects o
where o.bucket_id = 'fotos'
  and o.created_at < now() - interval '7 days'
  and not exists (select 1 from meldingen m where m.foto = o.name)
  and not exists (select 1 from taken t where t.foto_na_afloop = o.name)
  and not exists (select 1 from taken t where t.foto_vooraf = o.name);

revoke all on fotos_zonder_koppeling from anon, authenticated;   -- alleen via het dashboard


-- Controle (voor de SQL Editor): de kolom moet er zijn ("ja").
select case when exists (
  select 1 from information_schema.columns
  where table_name = 'taken' and column_name = 'foto_vooraf'
) then 'ja' else 'NEE' end as kolom_foto_vooraf_bestaat;
