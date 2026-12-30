-- =====================================================================
-- testgegevens.sql — ALLEEN voor de automatische controle
-- =====================================================================
-- Voer dit NOOIT uit in Supabase. Wordt uitgevoerd na 14_gevaar_mail.sql.
-- In DEV en PROD staan deze dingen er al:
--   1. het adres voor de gevaar-mail (hier een adres dat niet bestaat)
--   2. minstens één beheerder; anders houdt de bewaker uit 08_beheer.sql
--      het opruimen van de testgebruikers tegen.
--   3. een taak en een melding; test_13 en test_20 kijken of terugzetten
--      geweigerd wordt als er al gegevens zijn.
-- =====================================================================
insert into app_instellingen (naam, waarde)
values ('gevaar_mail_adres', 'https://voorbeeld.invalid/functions/v1/gevaar-mail');

insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder)
values (gen_random_uuid(), 'VasteBeheerder', 'V', 'bestuur', true);

insert into taken (titel, plek, werkgroep, aangemaakt_door)
select 'Vaste taak', p.id, w.id, g.id
from plekken p, werkgroepen w, gebruikers g
where p.naam = 'Gebouw' and w.naam = 'Klussen' and g.voornaam = 'VasteBeheerder';

insert into meldingen (plek, foto, gemeld_door)
select p.id, g.id || '/vast.jpg', g.id
from plekken p, gebruikers g
where p.naam = 'Gebouw' and g.voornaam = 'VasteBeheerder';
