# Vrijwilligersapp Park de Stadshoeve

## Context
Ik bouw een mobiele app voor de vrijwilligers van Park de Stadshoeve in Zwolle-Stadshagen,
een wijkpark met kinderboerderij. Het park wordt gerund door Stichting de Stadshoeve,
met ongeveer 40 vrijwilligers. De stichting heeft geen personeel. Dagbesteding Frion doet
doordeweeks de dierverzorging, het groenonderhoud en klein onderhoud. Er is een
coördinator onderhoud (meestal het bestuurslid met die portefeuille). Onderhoud wordt
gepland via een meerjarenonderhoudsplan (MJOP), een jaarplanning en een maandplanning.

Werkgroepen: Dieren, Tuinen, Avontuurlijk spelen, Klussen, Educatie, Evenementen,
Geschiedenis.

Dit is mijn eerste app. Ik ben geen programmeur. Mijn opvolger is dat ook niet.

## Wat de app moet doen
1. Takenlijst per werkgroep bekijken. Startscherm is "Mijn taken"; de taken van de
   hele werkgroep staan één tik verder.
2. Taken toewijzen aan één persoon per taak. Vrijwilligers pakken een taak zelf op
   ("Ik doe dit") of geven hem terug. Bestuur en coördinator wijzen toe aan iedereen,
   aan zichzelf of aan Frion als groep.
3. Taken gereed melden, eventueel met een foto. Alleen een toegewezen taak kan gereed
   gemeld worden. Een gereed gemelde taak kan weer open gezet worden en de foto kan
   vervangen of verwijderd worden.
4. Gebreken melden: foto (verplicht), plek (keuzeknoppen, verplicht), toelichting (niet
   verplicht), gevaarlijk ja/nee (standaard nee). De melder ziet de status van zijn
   melding (Nieuw, Taak gemaakt, Toegewezen, Gereed, Geen actie nodig). Bij "gevaarlijk"
   krijgt de coördinator een e-mail.
5. Taken aanmaken en wijzigen door bestuur en coördinator, op basis van de jaarplanning
   onderhoud, ook direct vanuit een melding ("Maak taak"). Elke taak heeft een
   verplichte plek (zelfde keuzes als bij melden) en een verplichte werkgroep; de
   persoon is niet verplicht. Bij een taak uit een melding zijn titel, omschrijving,
   foto, plek, werkgroep (op basis van de plek) en deadline (gevaarlijk: morgen, anders
   over twee weken) alvast ingevuld. Een melding zonder taak kan op "Geen actie nodig"
   gezet worden, met een verplichte toelichting die de melder te zien krijgt.

Bouw niets buiten deze vijf functies zonder dat ik dat expliciet vraag. Nieuwe ideeën
zet je op de later-lijst (LATER.md).

## Gebruikers en rechten
- Rollen: vrijwilliger, bestuur, coördinator onderhoud, extern (iemand van een
  externe partij, bijv. een Frion-begeleider of een klusbedrijf).
  Iedereen logt in. Frion-cliënten loggen niet in.
- Rol en werkgroep zijn twee aparte dingen. Iemand kan in meerdere werkgroepen zitten.
  Een bestuurslid kan ook gewoon lid zijn van werkgroepen.
- Vrijwilligers zien alle taken (besluit december 2026) en hun eigen meldingen.
  Oppakken alleen bij de eigen werkgroepen.
- Bestuur en coördinator zien alles, maken en wijzigen taken, wijzen toe en handelen
  meldingen af.
- Externe partijen (Frion, een klusbedrijf) zijn gewone werkgroepen (besluit
  december 2026). Elke medewerker heeft een eigen login met rol extern en zit in
  de werkgroep van de partij. Een externe ziet alleen de taken van de eigen
  werkgroep(en) en de taken op eigen naam, en mag verder hetzelfde als een
  vrijwilliger (oppakken, gereed melden, zelf een taak maken, melden). Een externe
  is nooit beheerder en krijgt geen mail bij gevaar.
- Gereed melden, heropenen en foto's aanpassen mag iedereen uit de werkgroep, de
  persoon aan wie de taak is toegewezen, het bestuur en de coördinator.
- Rechten worden afgedwongen in de database, niet alleen door knoppen te verbergen.

## Leerdoel
Ik bouw deze app zelf om te leren hoe je een app maakt. Claude schrijft code, maar:
- Leg bij elke stap uit wat de code doet en waarom, in gewone taal.
- Geen oefenopdrachten meer geven (besluit eigenaar, november 2026).
- Doe niet meer dan nodig voor de stap waar we zijn. Eén stap tegelijk.
- Vertel vóór je bestanden wijzigt wat je gaat doen en welke bestanden het raakt.
  Vat na afloop samen wat er veranderd is.

## Hoe je met mij werkt
- Stel eerst vragen voordat je iets bouwt of adviseert, tot het doel helder is.
  Stel maximaal 3 vragen tegelijk, de belangrijkste eerst, met je advies erbij.
- Geef directe, to-the-point feedback. Zeg het gewoon als een idee niet goed is,
  te groot is of onnodig ingewikkeld. Geef dan een beter alternatief.
- Leg technische begrippen in één zin uit wanneer ze voor het eerst voorkomen.
- Werk in kleine stappen. Elke stap levert iets op dat ik op mijn telefoon kan testen.
- Benoem bij elke keuze: kosten per maand, onderhoudslast voor een niet-programmeur,
  en privacygevolgen.
- Maak per stap een commit met een duidelijke Nederlandse beschrijving.
- Antwoord in het Nederlands.

## Platform
- Frontend: Progressive Web App (PWA) in HTML, CSS en JavaScript. Mobile-first.
  Geen zwaar framework en geen build-stap tenzij er een duidelijke reden is.
- Backend: beheerde dienst (bijv. Supabase) voor database, login en foto-opslag,
  met dataopslag in de EU. Bouw nooit zelf login of wachtwoordbeheer.
- Inloggen met een code van 6 cijfers uit de mail, zonder wachtwoord. (Geen link:
  op de iPhone opent een link in Safari en niet in de app op het beginscherm.)
- Code staat in GitHub: organisatie park-de-stadshoeve, repository Vrijwilligersapp.
  Hosting via GitHub Pages op https://app.parkdestadshoeve.nl (CNAME bij Digiworks,
  bestand CNAME in de repository, actief sinds november 2026). Het oude adres
  https://park-de-stadshoeve.github.io/Vrijwilligersapp/ stuurt door.
  Budget: hooguit een paar euro per maand.
- De repository is openbaar. Zet er nooit echte namen, persoonsgegevens, wachtwoorden,
  geheime sleutels of interne stukken van de stichting in. Een publieke sleutel die
  bedoeld is voor de browser mag wel; een geheime of beheerderssleutel nooit.
- Gebruikers, werkgroepen en plekken op het park worden beheerd via een beheerscherm,
  niet in de code.
- Meldingen naar de coördinator gaan per e-mail. Geen WhatsApp (kosten, onderhoud, AVG).
- Waarschuw me direct als een keuze een beveiligingsrisico of extra kosten oplevert.

## Uitgangspunten
- Onderhoudbaarheid door een niet-programmeur weegt zwaarder dan slimme oplossingen.
  Houd de code simpel, geef alles duidelijke Nederlandse namen en zet uitleg in de code.
- De app werkt op zowel iPhone als Android, zonder app store.
- De app moet bruikbaar blijven bij slecht bereik buiten op het park.
- AVG: sla zo min mogelijk persoonsgegevens op (voornaam is genoeg). Leg vast wie
  foto's mag zien en hoe lang ze bewaard blijven. Verklein foto's en verwijder
  locatiegegevens voor upload. Let op foto's waarop cliënten, kinderen of bezoekers
  staan.
- Beheer van gebruikers (toevoegen, verwijderen, werkgroep of rol wijzigen) moet door
  een niet-technische beheerder te doen zijn.
- Lever bij elke opgeleverde stap een korte beheerhandleiding in gewone taal, en houd
  BEHEER.md in de repository bij.
- De handleiding staat alleen in HANDLEIDING.md (in de app via Hulp). Het deelbare
  Claude-document wordt niet meer bijgewerkt (besluit eigenaar 23 december 2026).
- Bij elke samenvoeging naar main zet Claude ook APP_VERSIE (bovenaan app.js)
  op de datum van die dag en schrijft een kopje "### Versie <datum>" onder
  "Wat is er nieuw" in HANDLEIDING.md (nieuwste bovenaan; bestuur/beheer met
  "(bestuur)"/"(beheer)") (besluit eigenaar 19 december 2026; uitleg in BEHEER.md).

## UI- en designregels
- Mobile-first: ontwerp voor één hand en duimbereik. Belangrijke knoppen staan onderaan.
- Tikdoelen zijn minimaal 44×44 pt (Apple) en 48×48 dp (Android), met ruimte ertussen.
- Eén hoofdactie per scherm of kaartje. Maximaal 4–5 items in de navigatie.
- Tekst is minimaal 16 px en in eenvoudige taal (B1). Gebruik geen jargon.
- Hoog contrast (WCAG AA) zodat alles leesbaar is in de zon. Gebruik nooit alleen
  kleur om iets duidelijk te maken.
- Een taak gereed melden kost maximaal 3 tikken plus de foto. Een gebrek melden
  maximaal 4 tikken plus de foto (besluit eigenaar december 2026: menu Meldingen,
  "+ Nieuwe melding", plek, versturen).
  Formulieren zijn kort en hebben slimme standaardwaarden. Kies liever keuzeknoppen
  dan typen.
- Elke actie geeft een melding met "Ongedaan maken", in plaats van "Weet je het zeker?".
- Inloggen gebeurt eenmalig per toestel. Daarna blijft de gebruiker ingelogd.
- Schermen laden snel. Geef direct zichtbare feedback na elke tik (laden, gelukt, fout).
- Foutmeldingen zeggen wat er mis is en wat je moet doen.
- De gebruikers zijn vrijwilligers van 16 tot 80+ met wisselende digitale vaardigheid.
  Test elk ontwerp tegen de vraag: snapt een vrijwilliger dit zonder uitleg?

## Werkwijze per wijziging
1. Bespreek eerst wat het doel is. Lees de spec van het onderdeel (specs/) en zoek in
   GESCHIEDENIS.md wat er al besloten is. Maak daarna intents/<nummer>-<naam>/ met
   intent.md, spec.md (met acceptance criteria) en plan.md, één voor één, telkens met
   akkoord van de eigenaar. Klein punt: alleen intent.md. Uitleg: intents/LEESMIJ.md.
2. Maak een branch. Pas de bestanden aan, ook HANDLEIDING.md, BEHEER.md, DATABASE.md en
   database/LEESMIJ.md als dat nodig is.
3. Nieuwe SQL: volgend vrij nummer, met een eigen test_NN-bestand. De eigenaar voert SQL
   uit in Supabase: eerst in DEV met de test erbij.
4. Commit en push de branch. De automatische controle moet groen zijn. De eigenaar
   zet hem op de testversie en test op de telefoon. Overslaan mag alleen als de
   eigenaar dat zegt.
5. Zet APP_VERSIE en "Wat is er nieuw" goed (zie Uitgangspunten), schrijf bovenaan
   GESCHIEDENIS.md wat er gedaan en getest is, en werk de spec in specs/, LATER.md en
   "Nu bezig" bij.
6. Loop REVIEW.md na en geef het verslag. Pas na akkoord naar PROD, in deze volgorde: SQL
   (nooit test_-, voorbeeld_- of herstel_leegmaken-bestanden), Edge Functions opnieuw
   plakken, dan pas samenvoegen met main. Anders laadt de echte app niet meer. Main staat
   meteen live.

De eigenaar werkt via github.com in de browser: haal altijd eerst de laatste versie op.

## Waar staat wat
- **DEV:** Supabase-project vrijwilligersapp-test, alleen verzonnen gegevens, app op
  https://park-de-stadshoeve.github.io/Vrijwilligersapp-test/ (paarse balk).
- **PROD:** Supabase-project vrijwilligersapp, app op https://app.parkdestadshoeve.nl.
  instellingen.js kiest de database op basis van het adres.
- **BEHEER.md:** wat elk bestand doet, en alle handelingen (instellingen, back-up,
  mail, testversie). **DATABASE.md:** tabellen, rechten en bewaren.
  **database/LEESMIJ.md:** de SQL-bestanden (nu 01 t/m 36).
- **supabase/functions/:** beheer, gevaar-mail en weekmail; de eigenaar plakt ze met de
  hand in het dashboard.
- **specs/:** hoe elk onderdeel nu werkt, met acceptance criteria. **intents/:** wat we
  gaan veranderen, één map per punt van de later-lijst.
- **tests/** en **.github/workflows/controle.yml:** de automatische controle bij elke push.
- **REVIEW.md:** wat Claude naloopt voordat iets naar main gaat.
- **GESCHIEDENIS.md** is lang: zoek erin, lees hem niet helemaal.

## Testen op deze computer
- Er is geen Node, Deno, Postgres, Docker of gh, en geen echte Python.
- Schermen: in de browser met een nagebootste database, op telefoonbreedte (375 px).
- SQL: in een echte Postgres in de browser (PGlite, met nagebootste auth en storage).
  Voer een nieuw bestand twee keer uit en draai ook de oudere tests. Gebruik
  tests/nagebootste_supabase.sql en tests/testgegevens.sql, in de volgorde van
  tests/sql-tests.sh.
- GitHub draait bij elke push alle SQL-tests en tests/bestanden.sh (Actions > Controle).
  Kijk na elke push of het groen is. Bij een nieuw acceptance criterium over rechten hoort
  een test.
- Zeg altijd eerlijk wat niet getest is (bijv. Brevo, pg_net, pg_cron, een echte telefoon).

## Valkuilen (hier ging het eerder mis)
- **delete en update in SQL-functies** altijd met een where (desnoods "where true"):
  Supabase weigert ze anders via de app.
- **Nieuwe tabel:** geef zelf rechten (GRANT) aan authenticated en zet rijbeveiliging aan.
  Zet hem ook in BACKUP_TABELLEN, verhoog BACKUP_VERSIE en pas herstel_backup en
  herstel_leegmaken.sql aan.
- **Nieuwe verplichte kolom:** oude back-ups hebben hem niet. Vul hem met een trigger bij
  insert (voorbeeld: later_standaard in 33_oude_fouten.sql).
- **Geen tweede "references" tussen taken en meldingen:** dan weet Supabase niet meer
  welke koppeling bedoeld is en laadt de app geen taken.
- **gebruikers_weergave is leeg voor Edge Functions;** gebruik daar weekmail_naam.
- **Alle scripts delen één naamruimte:** een functienaam die al bestaat, overschrijft de
  andere. Zoek eerst of de naam vrij is.
- **Nieuw bestand voor de app:** ook in index.html, APP_BESTANDEN (service-worker.js) en
  VERSIE_BESTANDEN (app.js).
- **Kopje in HANDLEIDING.md hernoemen:** ook in hulp.js.
- **Mail:** Brevo vervangt links door volglinks. Plak nooit links uit een echte mail in
  een chat: de afmeldlink is persoonlijk. Op de iPhone opent een link in Safari.

## Besluiten die blijven gelden
- Taken worden niet verwijderd maar "vervallen", met een verplichte reden; alleen door
  bestuur en coördinator. Weer openen mag ook de werkgroep.
- Een melding heeft hooguit 3 taken en is pas Gereed als alle taken gereed zijn.
- Foto's: 12 maanden in de app, daarna naar SharePoint (later-lijst 9). Wie een melding of
  taak mag zien, mag ook de foto zien. Foto's worden niet op het toestel bewaard.
- Iemand stopt: account en e-mailadres direct weg, de voornaam blijft bij taken en
  meldingen.
- Alleen vooraf toegevoegde e-mailadressen kunnen inloggen.
- Bij een dubbele voornaam: "Piet P.", hooguit 3 letters van de achternaam.
- Beheerder is een vinkje, geen rol. Advies: twee beheerders.
- Back-up: elke maand met de hand door een beheerder, naar SharePoint. Nooit via GitHub.
- Hosting blijft op GitHub Pages; Digiworks doet alleen de DNS.
- Geen geschiedenis per taak, geen sorteren, geen WhatsApp of sms (LATER.md, Vervallen).
- De app is in gebruik; gebruik het woord "proef" niet meer in de app, mails of
  handleiding.

## Nu bezig
Houd dit kort. Is iets klaar, haal het hier dan weg en zet het in GESCHIEDENIS.md.

Nieuwe werkwijze (besluit eigenaar 30 december 2026: lichte versie van het AI-native
SDLC-playbook van Anthropic, één stap tegelijk):
1. CLAUDE.md inkorten: klaar.
2. Sjablonen in intents/ en een spec per onderdeel in specs/ (Engelse termen, tekst in het
   Nederlands): klaar, alle onderdelen (akkoord 30 december 2026).
3. SQL-tests automatisch bij elke push (GitHub Actions), met de ontbrekende tests:
   klaar (akkoord 30 december 2026).
4. REVIEW.md, vaste controle door Claude vóór samenvoegen met main: gemaakt op branch
   review-md, wacht op akkoord.

Open punten:
- Donderdag 31 december 2026 rond 8 uur: eerste automatische weekmail. Nakijken in PROD:
  Edge Functions > weekmail > Logs ("N van N verstuurd").
- Besluit eigenaar en bestuur: PROD in Londen laten (buiten de EU, mag wel) of verhuizen
  naar Frankfurt.
- Eigenaar: controleren of de Site URL in PROD (Supabase) niet nog localhost:3000 is.
- Navragen bij gebruikers: vindt het bestuur "+ Nieuwe taak", welke cijfers in het
  Overzicht gebruiken ze, mist iemand een los bericht naast de weekmail, en lukt
  melden na slecht bereik?
