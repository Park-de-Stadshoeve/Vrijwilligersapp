-- =====================================================================
-- sjabloon_taken_invoeren.sql — veel taken tegelijk invoeren
-- =====================================================================
-- Waarvoor?
--   Om in één keer veel taken in de app te zetten, bijvoorbeeld de
--   jaarplanning onderhoud. Je maakt de lijst in Excel, kopieert de regels
--   en plakt ze hieronder. Daarna voer je dit bestand uit in Supabase.
--
-- Zo doe je het:
--   1. Supabase > je project > SQL Editor > New query.
--      Probeer het EERST in het testproject (DEV), daarna pas in het echte
--      project (PROD).
--   2. Kopieer dit hele bestand en plak het in de SQL Editor.
--   3. STAP 1 (hieronder): vul je eigen e-mailadres in, zoals je inlogt in de
--      app. Je moet bestuur of coördinator zijn. De taken komen op jouw naam
--      als maker te staan.
--   4. STAP 2: haal de voorbeeldregels weg en plak je eigen regels uit Excel.
--   5. Klik op Run.
--      - Klopt alles? Dan zie je onderaan een tabel met de ingevoerde taken.
--        Schrijf het eerste en het laatste taaknummer op: daarmee kun je de
--        invoer terugdraaien (sjabloon_taken_terugdraaien.sql).
--      - Is er iets mis? Dan staat er een foutmelding met per regel wat er
--        mis is, en is er NIETS ingevoerd. Verbeter de regels en klik
--        opnieuw op Run.
--
-- De kolommen in Excel (in deze volgorde, de eerste regel met de kopjes
-- mag je meekopiëren):
--   Titel | Omschrijving | Plek | Werkgroep | Uiterlijk klaar op | Project | Persoon | Herhaling
--
--   Titel               verplicht.
--   Omschrijving        mag leeg. Gebruik geen Enter in een cel.
--   Plek                verplicht. Precies zoals in de app (hoofdletters
--                       maken niet uit), bijv. Gebouw.
--   Werkgroep           mag leeg: dan de standaardwerkgroep van de plek,
--                       net als in de app.
--   Uiterlijk klaar op  verplicht. Bijv. 15-3-2027 of 2027-03-15.
--   Project             mag leeg. Bestaat het project nog niet, dan maakt
--                       dit sjabloon het aan (en zegt dat in de uitkomst).
--   Persoon             mag leeg (dan is de taak vrij om op te pakken).
--                       Schrijf de naam zoals de app hem laat zien: de
--                       voornaam, en als twee mensen dezelfde voornaam hebben
--                       met de letter(s) erachter, bijv. Piet P.
--   Herhaling           mag leeg (= niet herhalen). Net als in de app: Elke
--                       week, Elke 2 weken, Elke maand, Elk kwartaal, Elk half
--                       jaar of Elk jaar. Bij gereed melden zet de app dan de
--                       volgende keer klaar (21_herhaling.sql). Zet een
--                       terugkerende taak er dus maar ÉÉN keer in, met de
--                       eerste datum.
--
-- Zonder Excel? Dan mag je de kolommen ook scheiden met een puntkomma (;),
-- bijvoorbeeld:  Hek schilderen;;Gebouw;;1-5-2027;;;Elk jaar
--
-- Wat controleert dit sjabloon?
--   Elke regel: is de titel ingevuld, bestaan plek, werkgroep en persoon
--   (en doen ze nog mee), klopt de datum, en staat de taak er niet al
--   (zelfde titel, plek en datum)? Zo geeft twee keer uitvoeren geen dubbele
--   taken. Eén fout = niets ingevoerd.
--
-- LET OP: zet je echte takenlijst NIET in GitHub (het is een intern stuk).
-- Plak hem alleen in de SQL Editor van Supabase. In dit bestand op GitHub
-- staan alleen verzonnen voorbeeldregels.
-- =====================================================================

-- Hier komt na afloop te staan wat er is ingevoerd (alleen voor deze keer)
drop table if exists pg_temp.ingevoerd;
create temp table ingevoerd (
  regel               int,
  taaknummer          bigint,
  titel               text,
  plek                text,
  werkgroep           text,
  uiterlijk_klaar_op  date,
  project             text,
  persoon             text,
  herhaling           text
);

do $sjabloon$
declare
  -- ===================== STAP 1: JOUW E-MAILADRES =====================
  mijn_email constant text := 'jouw.adres@voorbeeld.nl';

  -- ===================== STAP 2: PLAK HIERONDER DE REGELS =============
  -- Tussen de twee regels met $plak$. Haal de voorbeeldregels weg.
  geplakt constant text := $plak$
Titel	Omschrijving	Plek	Werkgroep	Uiterlijk klaar op	Project	Persoon	Herhaling
Dakgoot schoonmaken	Bladeren eruit halen, ook achter de schuur	Gebouw	Klussen	15-3-2027	Jaarplanning 2027		Elk half jaar
Hek bij de weide schilderen		Weides		1-5-2027	Jaarplanning 2027		Elk jaar
Deur schuur afstellen	Klemt bij nat weer	Gebouw	Klussen	2027-04-01		Testvrijwilliger
$plak$;

  -- ===================== HIERONDER NIETS VERANDEREN ===================
  ik             uuid;
  fouten         text[] := '{}';   -- alle fouten, per regel
  regel_fouten   text[];           -- de fouten van de regel waar we nu zijn
  regel          text;
  kolommen       text[];
  datumdelen     text[];
  nr             int := 0;         -- regelnummer (lege regels tellen niet mee)
  onbekende_plek       boolean := false;
  onbekende_werkgroep  boolean := false;

  v_titel        text;
  v_omschrijving text;
  v_plek_tekst   text;
  v_wg_tekst     text;
  v_datum_tekst  text;
  v_proj_tekst   text;
  v_pers_tekst   text;
  v_herh_tekst   text;
  v_herhaling    text;

  v_plek         bigint;
  v_plek_naam    text;
  v_standaard    bigint;
  v_werkgroep    bigint;
  v_wg_naam      text;
  v_datum        date;
  v_project      bigint;
  v_proj_actief  boolean;
  v_proj_naam    text;
  v_persoon      uuid;
  v_pers_naam    text;
  v_taak         bigint;
  aantal         int;
  wie            text;
begin
  -- ----- Wie voert dit uit? -----
  select u.id into ik
  from auth.users u
  join gebruikers g on g.id = u.id
  where lower(u.email) = lower(trim(mijn_email))
    and g.actief
    and g.rol in ('bestuur', 'coordinator');
  if ik is null then
    raise exception 'Er is NIETS ingevoerd. Vul bij STAP 1 je eigen e-mailadres in, zoals je inlogt in de app. Je moet in de app bestuur of coördinator zijn.';
  end if;

  -- ----- Regel voor regel -----
  foreach regel in array regexp_split_to_array(geplakt, E'\r?\n') loop
    continue when trim(regel) = '';
    nr := nr + 1;
    regel_fouten := '{}';

    -- Kolommen: gescheiden door een tab (uit Excel) of anders door ;
    if position(E'\t' in regel) > 0 then
      kolommen := string_to_array(regel, E'\t');
    else
      kolommen := string_to_array(regel, ';');
    end if;

    -- De regel met de kopjes overslaan
    continue when nr = 1 and lower(trim(kolommen[1])) = 'titel';

    -- Netjes maken: spaties en aanhalingstekens eromheen weg
    v_titel        := trim(both '"' from trim(coalesce(kolommen[1], '')));
    v_omschrijving := trim(both '"' from trim(coalesce(kolommen[2], '')));
    v_plek_tekst   := trim(both '"' from trim(coalesce(kolommen[3], '')));
    v_wg_tekst     := trim(both '"' from trim(coalesce(kolommen[4], '')));
    v_datum_tekst  := trim(both '"' from trim(coalesce(kolommen[5], '')));
    v_proj_tekst   := trim(both '"' from trim(coalesce(kolommen[6], '')));
    v_pers_tekst   := trim(both '"' from trim(coalesce(kolommen[7], '')));
    v_herh_tekst   := trim(both '"' from trim(coalesce(kolommen[8], '')));

    if array_length(kolommen, 1) > 8 then
      regel_fouten := regel_fouten || 'er staan meer dan 8 kolommen (staat er een tab of ; in een tekst?)'::text;
    end if;

    -- Titel
    if v_titel = '' then
      regel_fouten := regel_fouten || 'de titel is leeg'::text;
    end if;

    -- Plek (alleen plekken die meedoen)
    v_plek := null; v_plek_naam := null; v_standaard := null;
    if v_plek_tekst = '' then
      regel_fouten := regel_fouten || 'de plek is leeg'::text;
    else
      select p.id, p.naam, p.standaard_werkgroep into v_plek, v_plek_naam, v_standaard
      from plekken p
      where p.actief and lower(trim(p.naam)) = lower(v_plek_tekst);
      if v_plek is null then
        regel_fouten := regel_fouten || ('plek "' || v_plek_tekst || '" bestaat niet (of doet niet meer mee)');
        onbekende_plek := true;
      end if;
    end if;

    -- Werkgroep (leeg = de standaardwerkgroep van de plek, als die meedoet)
    v_werkgroep := null; v_wg_naam := null;
    if v_wg_tekst = '' then
      if v_plek is not null then
        select w.id, w.naam into v_werkgroep, v_wg_naam
        from werkgroepen w where w.actief and w.id = v_standaard;
        if v_werkgroep is null then
          regel_fouten := regel_fouten || ('de werkgroep is leeg en plek "' || v_plek_naam || '" heeft geen standaardwerkgroep: vul een werkgroep in');
        end if;
      end if;
    else
      select w.id, w.naam into v_werkgroep, v_wg_naam
      from werkgroepen w
      where w.actief and lower(trim(w.naam)) = lower(v_wg_tekst);
      if v_werkgroep is null then
        regel_fouten := regel_fouten || ('werkgroep "' || v_wg_tekst || '" bestaat niet (of doet niet meer mee)');
        onbekende_werkgroep := true;
      end if;
    end if;

    -- Datum: dag-maand-jaar (15-3-2027, 15/3/2027, 15.3.2027) of 2027-03-15
    v_datum := null;
    begin
      if v_datum_tekst ~ '^\d{1,2}[-/.]\d{1,2}[-/.]\d{4}$' then
        datumdelen := regexp_split_to_array(v_datum_tekst, '[-/.]');
        v_datum := make_date(datumdelen[3]::int, datumdelen[2]::int, datumdelen[1]::int);
      elsif v_datum_tekst ~ '^\d{4}-\d{1,2}-\d{1,2}$' then
        v_datum := v_datum_tekst::date;
      end if;
    exception when others then
      v_datum := null;   -- bijv. 31-2-2027: die dag bestaat niet
    end;
    if v_datum is null then
      if v_datum_tekst = '' then
        regel_fouten := regel_fouten || 'de datum (uiterlijk klaar op) is leeg'::text;
      else
        regel_fouten := regel_fouten || ('datum "' || v_datum_tekst || '" klopt niet: schrijf bijv. 15-3-2027');
      end if;
    end if;

    -- Persoon: dezelfde naam als de app laat zien (zie gebruikers_weergave
    -- in 03_rechten.sql): de voornaam, en bij een dubbele voornaam onder de
    -- mensen die meedoen de letter(s) erachter, bijv. "Piet P.".
    -- Hoofdletters, dubbele spaties en de punt aan het eind maken niet uit.
    v_persoon := null; v_pers_naam := null;
    if v_pers_tekst <> '' then
      with namen as (
        select g.id,
               g.voornaam
                 || case when exists (
                      select 1 from gebruikers ander
                      where ander.actief and ander.id <> g.id
                        and lower(trim(ander.voornaam)) = lower(trim(g.voornaam)))
                    then ' ' || trim(g.achternaam_letter) || '.' else '' end as naam
        from gebruikers g
        where g.actief
      )
      select count(*), (array_agg(id))[1], min(naam) into aantal, v_persoon, v_pers_naam
      from namen
      where lower(regexp_replace(rtrim(trim(naam), '.'), '\s+', ' ', 'g'))
          = lower(regexp_replace(rtrim(v_pers_tekst, '.'), '\s+', ' ', 'g'));

      if aantal = 0 then
        v_persoon := null;
        -- Bestaat de voornaam wel, maar meer dan één keer? Zeg dan welke namen er zijn.
        select string_agg(g.voornaam || ' ' || trim(g.achternaam_letter) || '.', ', ' order by g.achternaam_letter)
          into wie
        from gebruikers g
        where g.actief and lower(trim(g.voornaam)) = lower(v_pers_tekst);
        if wie is not null then
          regel_fouten := regel_fouten || ('er zijn meer mensen met de naam "' || v_pers_tekst || '": schrijf ' || wie);
        else
          regel_fouten := regel_fouten || ('niemand met de naam "' || v_pers_tekst || '" doet mee in de app');
        end if;
      elsif aantal > 1 then
        v_persoon := null;
        regel_fouten := regel_fouten || ('meer mensen heten "' || v_pers_tekst || '": laat Persoon leeg en wijs toe in de app');
      end if;
    end if;

    -- Herhaling: dezelfde woorden als in de app ("Elke maand"), of kort
    -- ("maand"). Hoofdletters en spaties maken niet uit. Leeg = niet herhalen.
    v_herhaling := case regexp_replace(
                          regexp_replace(lower(v_herh_tekst), '\s+', ' ', 'g'),
                          '^(elke|elk) ', '')
      when ''              then null
      when 'niet herhalen' then null
      when 'nee'           then null
      when 'week'          then 'week'
      when '2 weken'       then '2_weken'
      when 'twee weken'    then '2_weken'
      when 'maand'         then 'maand'
      when 'kwartaal'      then 'kwartaal'
      when 'half jaar'     then 'half_jaar'
      when 'halfjaar'      then 'half_jaar'
      when 'jaar'          then 'jaar'
      else 'ONBEKEND'
    end;
    if v_herhaling = 'ONBEKEND' then
      v_herhaling := null;
      regel_fouten := regel_fouten || ('herhaling "' || v_herh_tekst || '" kennen we niet: kies Niet herhalen, Elke week, Elke 2 weken, Elke maand, Elk kwartaal, Elk half jaar of Elk jaar');
    end if;

    -- Staat deze taak er al? (zelfde titel, plek en datum; vervallen taken tellen niet)
    if v_plek is not null and v_datum is not null and v_titel <> '' and exists (
      select 1 from taken t
      where t.status <> 'vervallen'
        and lower(trim(t.titel)) = lower(v_titel)
        and t.plek = v_plek
        and t.deadline = v_datum
    ) then
      regel_fouten := regel_fouten || 'deze taak staat er al (zelfde titel, plek en datum), of staat twee keer in je lijst'::text;
    end if;

    -- Project (pas als de rest klopt; bestaat het niet, dan maken we het aan)
    v_project := null; v_proj_naam := null;
    if v_proj_tekst <> '' and cardinality(regel_fouten) = 0 then
      if length(v_proj_tekst) > 60 then
        regel_fouten := regel_fouten || 'de naam van het project is langer dan 60 tekens'::text;
      else
        select p.id, p.actief, p.naam into v_project, v_proj_actief, v_proj_naam
        from projecten p where lower(trim(p.naam)) = lower(v_proj_tekst);
        if v_project is null then
          insert into projecten (naam) values (v_proj_tekst) returning id, naam into v_project, v_proj_naam;
          v_proj_naam := v_proj_naam || ' (nieuw)';
        elsif not v_proj_actief then
          regel_fouten := regel_fouten || ('project "' || v_proj_naam || '" is afgerond: zet het in de app weer open, of kies een ander project');
        end if;
      end if;
    end if;

    -- Fouten bij deze regel? Onthouden. Anders: de taak invoeren.
    if cardinality(regel_fouten) > 0 then
      fouten := fouten || ('Regel ' || nr || coalesce(' (' || nullif(v_titel, '') || ')', '') || ': '
                           || array_to_string(regel_fouten, '; ') || '.');
    else
      insert into taken (titel, omschrijving, plek, werkgroep, deadline, project, toegewezen_aan,
                         herhaling, aangemaakt_door)
      values (v_titel, nullif(v_omschrijving, ''), v_plek, v_werkgroep, v_datum, v_project, v_persoon,
              v_herhaling, ik)
      returning id into v_taak;
      insert into ingevoerd values
        -- Bij een nieuw project staat er bij de eerste taak "(nieuw)" achter
        (nr, v_taak, v_titel, v_plek_naam, v_wg_naam, v_datum, v_proj_naam, v_pers_naam,
         case v_herhaling when 'week' then 'Elke week' when '2_weken' then 'Elke 2 weken'
                          when 'maand' then 'Elke maand' when 'kwartaal' then 'Elk kwartaal'
                          when 'half_jaar' then 'Elk half jaar' when 'jaar' then 'Elk jaar' end);
    end if;
  end loop;

  -- ----- Klaar met lezen: alles goed, of alles terug? -----
  -- Niets gelezen (of alleen de kopjes)?
  if cardinality(fouten) = 0 and not exists (select 1 from ingevoerd) then
    raise exception 'Er is NIETS ingevoerd: bij STAP 2 staan geen regels.';
  end if;

  if cardinality(fouten) > 0 then
    if onbekende_plek then
      fouten := fouten || ('Plekken die meedoen: ' ||
        (select string_agg(naam, ', ' order by volgorde, naam) from plekken where actief) || '.');
    end if;
    if onbekende_werkgroep then
      fouten := fouten || ('Werkgroepen die meedoen: ' ||
        (select string_agg(naam, ', ' order by naam) from werkgroepen where actief) || '.');
    end if;
    -- Een fout = alles terugdraaien (ook nieuwe projecten)
    raise exception E'Er is NIETS ingevoerd. Verbeter deze regels en klik opnieuw op Run:\n%',
      array_to_string(fouten, E'\n');
  end if;
end
$sjabloon$;

-- Wat er is ingevoerd. Schrijf het eerste en het laatste taaknummer op.
select regel, taaknummer, titel, plek, werkgroep, uiterlijk_klaar_op, project, persoon, herhaling
from ingevoerd
order by regel;
