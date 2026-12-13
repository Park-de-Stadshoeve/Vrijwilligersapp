-- =====================================================================
-- 28_email_lijst.sql — beheerders kopiëren alle e-mailadressen in één keer
-- =====================================================================
-- Wat doet dit bestand?
--   In het beheerscherm (Gebruikers) staat de knop "E-mailadressen
--   kopiëren". Daarmee maakt een beheerder snel een lijst om in Outlook in
--   het BCC-veld te plakken, bijvoorbeeld voor een mail vanuit app@ over
--   een nieuwe versie van de app (later-lijst 35).
--
--   De e-mailadressen staan niet in onze eigen tabellen, maar in het
--   inlogdeel van Supabase (auth.users). Deze vaste actie email_lijst geeft
--   de adressen van alle ACTIEVE gebruikers, of alleen van één werkgroep.
--   Alleen een beheerder mag hem gebruiken (net als gebruiker_email in
--   09_email.sql, die één adres geeft).
--
--   Er wordt niets bewaard of verstuurd: de app zet de lijst alleen op het
--   klembord van de beheerder.
--
-- Hoe gebruik je het?
--   Eén keer uitvoeren (DEV en PROD), na 27_later.sql.
--   Daarna in DEV test_28_email_lijst.sql.
-- =====================================================================


-- 📧 E-mailadressen van alle actieve gebruikers (alleen voor beheerders).
-- werkgroep_id leeg (null) = iedereen; anders alleen de leden van die werkgroep.
-- Geeft een lijst met adressen, op alfabet, zonder dubbele.
create or replace function email_lijst(werkgroep_id bigint default null)
returns setof text
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_beheerder() then
    raise exception 'Alleen beheerders kunnen e-mailadressen zien.';
  end if;

  return query
    select distinct lower(a.email)::text
    from gebruikers g
    join auth.users a on a.id = g.id          -- alleen wie een inlogaccount heeft
    where g.actief
      and a.email is not null
      and (werkgroep_id is null
           or exists (select 1 from lidmaatschappen l
                      where l.gebruiker = g.id and l.werkgroep = werkgroep_id))
    order by 1;
end;
$$;

-- Alleen ingelogde gebruikers mogen de functie aanroepen (de functie
-- controleert daarna zelf of je beheerder bent).
revoke execute on function email_lijst(bigint) from public, anon;
grant  execute on function email_lijst(bigint) to authenticated;


-- Controle (mag je los uitvoeren): bestaat de functie?
select count(*) = 1 as functie_email_lijst_bestaat
from pg_proc where proname = 'email_lijst';
