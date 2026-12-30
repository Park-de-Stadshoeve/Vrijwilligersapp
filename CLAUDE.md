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
zet je op de later-lijst onderaan dit bestand.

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

## Stand van zaken
Werk deze sectie bij aan het eind van elke stap.

Klaar (inloggen, taken en meldingen werken met de database):
- Alle vijf de functies, verdeeld over: index.html (geraamte), stijl.css (uiterlijk),
  app.js (logica en praten met de database), instellingen.js (adres en publishable
  sleutel van Supabase) en inloggen.js (inloggen met code, uitloggen, profiel).
- Inloggen: signInWithOtp met shouldCreateUser: false, daarna verifyOtp met de code.
  Profiel (voornaam, rol, werkgroepen) uit de database, bewaard op het toestel voor
  slecht bereik. startApp(profiel) in app.js start de schermen. "?rol=bestuur" is weg.
  supabase-js 2.45.4 via jsdelivr, ook bewaard door de service worker.
  instellingen.js gekoppeld aan het testproject. Getest: niet-ingelogd wordt overal
  geweigerd (tabellen, acties, foto's); onbekend e-mailadres geeft de juiste melding.
  Mail via Brevo (eigen SMTP in het testproject, smtp-relay.brevo.com:587, SMTP-
  sleutel alleen in Supabase; instellingen in BEHEER.md). Mailtekst "Magic Link"
  aangepast: alleen de code ({{ .Token }}), geen link. Getest: inloggen met de
  code werkt (november 2026). Tijdelijke zin over de link uit inloggen.js weg;
  emailRedirectTo blijft als vangnet.
- Domein: DNS bij Digiworks (vaste contactpersoon bekend, naam staat niet in de
  repository), mail via Microsoft 365, SPF
  staat alleen Microsoft toe (Brevo heeft daar niets nodig). Stand 24 november
  2026, alles klaar bij Digiworks: CNAME app -> park-de-stadshoeve.github.io;
  Brevo-code, DKIM (brevo1/brevo2._domainkey) en _dmarc (p=none, rapporten naar
  info@): alles groen in Brevo. GitHub: parkdestadshoeve.nl geverifieerd in de
  organisatie (TXT _github-pages-challenge-park-de-stadshoeve; beschermt ook
  app.). Een tweede ingang app.parkdestadshoeve.nl is verwijderd (elk domein in
  GitHub heeft een eigen code; dat gaf verwarring). Eigen adres ingesteld (25
  november 2026): Custom domain in de repository (GitHub maakte bestand CNAME),
  Enforce HTTPS aan; oud adres en http sturen door (301). De app gebruikt
  relatieve paden, dus geen codewijziging nodig. gevaar-mail: standaard
  APP_ADRES nu het nieuwe adres (en Secret APP_ADRES). Supabase: Site URL en
  Redirect URLs naar het nieuwe adres. Getest op de telefoon (oude app weg,
  installeren, inloggen met code, taken, foto, melden): alles goed. Wie de app
  al had: eerst uitloggen, oude app verwijderen, opnieuw installeren. Afzender:
  gedeelde mailbox app@ (sinds december 2026; zie Volgende stappen 3).
- Menu onderaan: Mijn taken, Alle taken (heette eerst Werkgroep; intern nog
  "werkgroep"), Meldingen (sinds december 2026 drie knoppen; zie pakket C).
- Elke actie heeft "Ongedaan maken" (6 seconden).
- De status van een melding wordt afgeleid van de gekoppelde taak (taakId), niet
  apart opgeslagen.
- Plekken en werkgroepen komen uit de database (tabellen plekken en werkgroepen,
  alleen actief; plekken op volgorde) en staan in plekNamen, werkgroepBijPlek,
  alleWerkgroepen, plekNummer en werkgroepNummer (zetLijsten in app.js), ook
  bewaard op het toestel. Onderdelen nog niet in de app.
- Installeerbaar als app (PWA): manifest.json, iconen/ (logo in 180, 192, 512) en
  service-worker.js ("eerst internet, na 3 seconden de bewaarde kopie"). Alleen de
  app zelf wordt bewaard, nog geen taken of meldingen.
- Foto's worden op de telefoon verkleind (verkleinFoto in app.js: langste kant 1280,
  JPEG 80%) en verliezen daarbij alle verborgen gegevens, ook gps.
- Ontwerp van de database in gewone taal: DATABASE.md (zeven tabellen, wie mag wat,
  bewaren en verwijderen, besluiten). Eén rol per persoon; vinkje krijgt_gevaar_mail
  bepaalt wie de e-mail bij een gevaarlijke melding krijgt.
- SQL in de map database/: 01_tabellen.sql (tabellen, regels, rijbeveiliging aan,
  views meldingen_met_status en gebruikers_weergave) en 02_startgegevens.sql
  (werkgroepen en plekken). Beide uitgevoerd in het Supabase-testproject
  "vrijwilligersapp-test" (organisatie Park de Stadshoeve, Stockholm, Free, zonder
  GitHub-koppeling; alleen verzonnen gegevens). test_01_regels.sql: alles goed.
- 03_rechten.sql geschreven (regels per tabel, vaste acties taak_oppakken,
  taak_teruggeven, taak_gereed_melden, taak_heropenen, taak_foto_zetten,
  melding_status). Uitgevoerd in het testproject; test_03_rechten.sql (24 tests)
  en test_01_regels.sql: alles goed.
- 04_fotos.sql geschreven: afgesloten bucket "fotos" (JPEG, max 2 MB), pad
  <gebruiker-id>/<uuid>.jpg, zien via melding/taak, melding alleen met eigen foto,
  view fotos_zonder_koppeling (niet via de app). Uitgevoerd in het testproject;
  bucket gecontroleerd (niet openbaar); test_04_fotos.sql: alles goed. Uploaden
  en tijdelijke links pas te testen als de app gekoppeld is.
- Taken komen uit de database (haalTakenOp in app.js): twee vragen (taken met
  plekken(naam) en werkgroepen(naam), plus gebruikers_weergave voor namen), omgezet
  naar dezelfde vorm als vroeger. Na ophalen bewaard op het toestel
  (stadshoeve-taken, per gebruiker, gewist bij uitloggen); lukt ophalen niet binnen
  8 seconden, dan de bewaarde lijst met "Geen verbinding. Je ziet de lijst van …".
  De knoppen bij taken wijzigen nog alleen de kopie op het toestel; boven de lijst
  staat een TIJDELIJKE zin "Proefversie: … wordt nog niet bewaard" (app.js,
  toonLijst). Foto's bij taken nog niet uit de database. Voorbeeldtaken uit app.js
  verwijderd; testgegevens in database/voorbeeld_1_testvrijwilliger.sql en
  voorbeeld_2_taken.sql (alleen testproject). Beide uitgevoerd in het
  testproject en getest op de telefoon: bestuur ziet alles, Testvrijwilliger
  alleen Klussen, zonder verbinding de bewaarde lijst. Alles goed. (Let op bij
  voorbeeld_1: het adres precies kopiëren uit "select email from auth.users".)
- Knoppen bij taken bewaren in de database: pakTaakOp, geefTaakTerug, meldGereed,
  heropenTaak (app.js) roepen via vraagDatabase de vaste acties aan; pas na
  "gelukt" verandert het scherm. Ongedaan maken = tegenovergestelde actie
  (heropenen ongedaan geeft de oude foto_na_afloop mee). Fout P0001: tekst uit de
  database tonen en lijst opnieuw ophalen; geen bereik: "Er is niets veranderd";
  geen wachtrij. "Even geduld…" bij elke tik. Lijst opnieuw ophalen bij tik op
  Mijn taken of Werkgroep (ververs). Nog lokaal (TIJDELIJK, zin alleen voor
  bestuur): nieuwe taak, wijzigen. Getest op telefoon en computer, ook een conflict
  (twee keer gereed melden): alles goed. De telefoon hield na een push de oude
  versie (GitHub Pages laat bestanden 10 minuten bewaren); opgelost in
  service-worker.js met fetch(..., { cache: "no-cache" }); daarna aangevuld met
  automatisch laden van een nieuwe versie (zie verderop), getest op de telefoon.
- Toewijzen met de keuzelijst (bestuur) bewaart via nieuwe vaste actie
  taak_toewijzen (database/05_toewijzen.sql: alleen bestuur, taak open, persoon
  actief; omzetten van een opgepakte taak mag). In 05 ook een nieuwe tekst bij
  gereed melden zonder toegewezen persoon. Lijst personen (actief, met
  werkgroepen) komt uit gebruikers_weergave + lidmaatschappen, alleen voor
  bestuur; keuzelijst: Nog niemand, "Werkgroep X", "Anderen". Taken hebben nu
  toegewezenAanId; isMijnTaak vergelijkt het nummer. Melding: "Toegewezen aan
  Anna (was: Piet)". Voorbeeldlijst vrijwilligers en FRION weg uit app.js.
  05_toewijzen.sql uitgevoerd in het testproject; test_05_toewijzen.sql: alles
  goed. Getest op de telefoon: toewijzen werkt en de taak staat bij de
  Testvrijwilliger onder Mijn taken.
- Foto na afloop bij taken: verkleinde foto naar bucket "fotos" als
  <gebruiker-id>/<randomUUID>.jpg (stuurFotoNaarDatabase, 30 s wachttijd), dan
  koppelen met taak_foto_zetten. Bekijken via createSignedUrls (1 uur; app
  gebruikt een link 55 minuten), opgehaald na elke haalTakenOp. Geen link
  (geen bereik): "📷 Er is een foto. Die zie je als je weer bereik hebt."
  Foto's worden niet op het toestel bewaard (AVG). Upload mislukt: "De foto is
  niet verstuurd. De taak is wel gereed gemeld." Ongedaan maken koppelt de
  vorige foto weer. maakFotoKnop geeft nu de verkleinde foto (blob) door, niet
  een adres. Getest op telefoon en computer (versturen, zien door bestuur,
  foto in Storage, zonder bereik): alles goed.
- Taken aanmaken en wijzigen (bestuur) direct in de tabel taken (insert/update,
  regels uit 03_rechten.sql; geen vaste actie nodig): maakTaak, wijzigTaak,
  verwijderTaak (alleen voor Ongedaan maken na aanmaken), taakNaarRij zet namen om
  in nummers. Mislukt opslaan: formulier blijft staan. Update/delete die 0 rijen
  raakt geeft een eigen melding. Algemene hulp stuurNaarDatabase (wachttijd,
  foutmeldingen; 42501 = "Dit mag je niet doen"); vraagDatabase gebruikt hem.
  "Proefversie"-zin weg. "Maak taak" bij een melding TIJDELIJK uit (regel met //
  in maakMeldingKaart). Getest op telefoon en computer (aanmaken, toewijzen,
  wijzigen, plek uitzetten in Supabase): alles goed.
- Meldingen uit de database (stap 1 van 2): ophalen uit meldingen_met_status
  (status uit de database; vrijwilliger alleen eigen via eq gemeld_door, bestuur
  alles), mee in haalTakenOp en bewaard op het toestel (zonder foto's). Plekken
  worden nu allemaal opgehaald (ook niet-actief) voor plekNaamVan; alleen actieve
  worden knoppen. Melden: eerst foto (stuurFotoNaarDatabase, nu met eigen
  fouttekst), dan insert in meldingen; mislukt: formulier blijft staan, een al
  verstuurde foto wordt niet opnieuw verstuurd. Ongedaan maken = intrekken
  (trekMeldingIn, delete; mag zolang Nieuw). Foto bij melding via tijdelijke
  link. Getest op telefoon en computer (melden,
  intrekken, bestuur ziet alle meldingen, geen bereik): alles goed. Wel: na de
  vliegtuigstand duurde het ~2 minuten voordat opnieuw versturen lukte (oorzaak
  onzeker: telefoon of supabase-js die blijft hangen op het verversen van de
  inlog). Voorlopig alleen de tekst aangepast (MELDING_BEREIK_TIP: "wacht een
  minuut of twee"). In de eerste week van de proef navragen of vrijwilligers hier
  last van hebben; zo ja, verder uitzoeken. isVerbindingsFout herkent nu ook
  "Load failed" (Safari).
- Meldingen afhandelen (stap 2): "Maak taak" via vaste actie taak_uit_melding
  (database/06_meldingen.sql: alleen bestuur, melding nog Nieuw (for update),
  persoon actief; taak maken + koppelen in één keer; geeft taak-id terug).
  Ongedaan maken = taak verwijderen (melding vanzelf weer Nieuw door on delete
  set null). "Geen actie nodig" en "Weer openen" direct in meldingen (update met
  .is("taak", null); 0 rijen = al afgehandeld, lijst verversen). Taken halen de
  gekoppelde melding mee (embed melding:meldingen(id, foto, toelichting,
  gemeld_door)); de werkgroep ziet bij de taak foto, toelichting en naam van de
  melder (besluit: naam wél tonen, voor navragen). Plek van een melding die niet
  meer meedoet: formulier laat de plek leeg. AFHANDELEN_AAN weg.
  06_meldingen.sql uitgevoerd in het testproject; test_06_meldingen.sql: alles
  goed. Getest op de telefoon (Maak taak, taak met meldingsfoto, status bij de
  melder, Geen actie nodig): alles goed.
- Wakker houden: database/07_ping.sql (functie ping, geeft 'ok', ook voor anon)
  en .github/workflows/supabase-wakker-houden.yml (elke 3 dagen, plus met de hand;
  leest adres en sleutel uit instellingen.js). Mail bij mislukken naar de beheerder die de taak aanzette.
  GitHub zet de taak uit na 60 dagen zonder wijziging (uitleg in BEHEER.md).
  07 uitgevoerd in het testproject (select ping() = ok); taak met de hand
  gestart vanaf main: gelukt.
- Beheerscherm, in 4 stappen: (1) bekijken, (2) rol, werkgroepen en vinkjes
  wijzigen, (3) toevoegen via een Edge Function (geheime sleutel alleen bij
  Supabase, functie controleert is_beheerder), (4) laten stoppen (account en
  e-mailadres weg, voornaam blijft). Werkgroepen en plekken: zie verderop;
  onderdelen na de proef. Knop "Beheer" rechtsboven, alleen voor
  beheerders (geen vijfde menuknop).
  Stap 1 gebouwd: beheer.js (toonBeheer, haalGebruikersOp, toonGebruikersLijst),
  knop knop-beheer in index.html, zichtbaar via startApp. Lijst niet op het
  toestel bewaard (AVG); zonder bereik een melding met "Opnieuw proberen".
  Database ongewijzigd (regels uit 03 waren er al). Getest op de telefoon
  (beheerder ziet lijst, Testvrijwilliger geen knop, zonder bereik melding):
  alles goed.
  Stap 2 gebouwd: knop Wijzigen per actieve persoon, formulier (voornaam, letter,
  rol, werkgroepen aan/uit met ✓, Beheerder ja/nee, Mail bij gevaar ja/nee),
  Opslaan via vaste actie gebruiker_wijzigen (database/08_beheer.sql: alleen
  beheerder, alles in één keer, werkgroepen vervangen) en Ongedaan maken (oude
  waarden opnieuw opslaan). Trigger altijd_een_beheerder (security definer): na
  elke update van is_beheerder/actief of delete moet er een actieve beheerder
  zijn. Oude werkgroep (niet actief) blijft zichtbaar als iemand er nog in zit.
  Eigen wijziging: "Open de app opnieuw". test_08_beheer.sql (9 tests) lokaal
  gedraaid in een nagebootste Supabase (Postgres 16): alles goed; ook 01-06
  laden en hun tests geven geen FOUT. 08 uitgevoerd in het testproject;
  test_08: alles goed. Getest op de telefoon (wijzigen, Ongedaan maken,
  bewaker bij eigen vinkje, Testvrijwilliger ziet nieuwe werkgroep na
  opnieuw openen): alles goed.
  Stap 3 gebouwd: één Edge Function "beheer" (supabase/functions/beheer/index.ts,
  via het dashboard geplakt, geen CLI) met acties toevoegen (createUser met
  email_confirm, dan gebruikers + lidmaatschappen; mislukt = account weer weg),
  toevoegen_ongedaan (alleen < 10 min oud en zonder taken/meldingen) en
  email_wijzigen (updateUserById). Controleert zelf inlog (getUser) en
  is_beheerder; geheime sleutel uit Deno.env. Welkomstmail later toegevoegd
  (zie verderop). E-mailadres zien:
  database/09_email.sql (gebruiker_email, alleen beheerder). Formulier in
  beheer.js voor "nieuw" en "wijzigen"; bij wijzigen eerst e-mailadres, dan
  de rest; Ongedaan maken zet allebei terug. Getest: functie met nep-Supabase
  (12 gevallen), test_09 lokaal (4 tests), formulier in de browser: alles
  goed. 09 uitgevoerd, test_09 goed; functie "beheer" neergezet via het
  dashboard (Verify JWT aan). Getest op de telefoon (toevoegen, Ongedaan maken,
  inloggen met nieuw account, adres al in gebruik, e-mailadres wijzigen en
  inloggen met nieuw adres): alles goed.
  Stap 4 gebouwd: Edge Function "beheer" kreeg acties stoppen (niet jezelf;
  e-mailadres onthouden, rpc zet_gebruiker_stop, dan deleteUser; mislukt =
  terugzetten) en terugzetten (createUser met HETZELFDE id, dan rpc
  zet_gebruiker_terug; mislukt = account weer weg). database/10_stoppen.sql:
  zet_gebruiker_stop (open taken vrij, vinkjes uit, actief nee; rol en
  werkgroepen blijven; geeft taken en oude vinkjes terug) en zet_gebruiker_terug
  (actief ja, vinkjes, taken terug als nog open en vrij); alleen service_role.
  beheer.js: knop "Laten stoppen" (rood, onderaan Wijzigen, niet bij jezelf),
  melding "X is gestopt. N taken staan weer open." met Ongedaan maken; bij
  gestopten "Weer laten meedoen" (alleen e-mailadres; Ongedaan = weer stoppen).
  Getest: test_10 lokaal (7 tests), functie met nep-Supabase (6 gevallen),
  knoppen in de browser: alles goed. 10 uitgevoerd, test_10 goed; functie
  opnieuw geplakt. Getest op de telefoon (stoppen met vrijgegeven taak, account
  weg in Authentication, Ongedaan maken, Weer laten meedoen met inloggen,
  inloggen na stoppen geweigerd): alles goed. createUser met hetzelfde id
  werkt in Supabase. Beheerscherm voor gebruikers is klaar.
- Opmerking na afloop (later-lijst 14): database/11_opmerking.sql (kolommen
  opmerking (max 500) en opmerking_door in taken, regel: alleen bij gereed;
  vaste actie taak_opmerking_zetten, zelfde rechten als foto, leeg = weghalen;
  taak_heropenen maakt ook opmerking leeg). app.js: haalTakenOp haalt opmerking
  op; gereed kaartje toont "💬 Naam: tekst" en knop Opmerking toevoegen/wijzigen
  met tekstvak (maakOpmerkingDeel, slaOpmerkingOp, Ongedaan maken); Weer openen
  ongedaan zet foto én opmerking terug (meldGereed met derde parameter).
  Getest: test_11 lokaal (8 tests), 03/06/10 nog goed, kaartje in de browser.
  11 uitgevoerd, test_11 goed. Getest op de telefoon (toevoegen, verversen,
  wijzigen/weghalen met Ongedaan maken, Weer openen met Ongedaan maken,
  bestuur ziet en wijzigt): alles goed.
- Back-up, in 3 stappen: (a) gegevens en inlogaccounts, (b) foto's erbij,
  (c) knop "Back-up terugzetten" (alleen in een lege database; één keer testen
  door het testproject leeg te maken en terug te zetten).
  Stap (a) gebouwd: database/12_backup.sql (tabel back_ups: gemaakt_op,
  gemaakt_door; zien alleen beheerders; toevoegen alleen service_role). Edge
  Function "beheer" actie backup: alle tabellen uit BACKUP_TABELLEN (per 1000,
  gesorteerd) + accounts (listUsers: id, email), schrijft regel in back_ups,
  versie 1. beheer.js: onderaan beheerscherm "Back-up" met laatste datum en
  knop; waarschuwing bovenaan na 31 dagen; JSZip 3.10.1 van jsdelivr met
  integrity (alleen geladen bij de knop); zip met gegevens.json en LEESMIJ.txt.
  Getest: test_12 lokaal (4 tests), functie met nep-Supabase (2500 rijen,
  1200 accounts), download in de browser: alles goed. 12 uitgevoerd, test_12
  goed; functie opnieuw geplakt. Getest op een computer (waarschuwing, download,
  inhoud zip, Testvrijwilliger ziet niets): alles goed.
  Stap (b) gebouwd: actie backup geeft nu ook fotos (alle paden in bucket
  "fotos", via storage list per map, per 1000) en foto_links (createSignedUrls
  per 100, 1 uur geldig); BACKUP_VERSIE 2. beheer.js: haalFotosOp (4 tegelijk,
  2 pogingen per foto, voortgang onderaan), foto's in zip als fotos/<pad>
  (STORE), foto_links niet in gegevens.json; ontbrekende foto's in LEESMIJ.txt
  en waarschuwing. Getest: functie met nep-opslag (1502 foto's, map > 1000,
  losse foto), browser met 30 nepfoto's waarvan 1 kapot: alles goed. Functie
  opnieuw geplakt; getest op een computer met echte foto's (voortgang, mapjes,
  foto's openen, aantal klopt met Storage): alles goed.
  Stap (c) gebouwd: database/13_herstel.sql: herstel_backup(gegevens, hersteller)
  (alleen service_role; versie 1/2, eist werkgroepen en actieve beheerder;
  alleen als geen taken/meldingen en geen andere gebruikers; vervangt
  werkgroepen/plekken; insert met overriding system value via
  jsonb_populate_recordset; setval van alle tellers; geeft aantallen) en
  herstel_tijdelijke_gebruiker_weg. herstel_leegmaken.sql (testproject,
  VEILIGHEIDSSLOT-regel). Edge Function acties herstel_gegevens (rpc, dan
  createUser per account met oud id; eigen e-mailadres overgeslagen ->
  mijnOudeId), foto_upload_links (createSignedUploadUrl, alleen nette paden,
  "BESTAAT_AL") en herstel_afronden (tijdelijke gebruiker weg, eigen account
  opnieuw met oud id; daarna uitloggen). beheer.js: knop "Back-up terugzetten"
  onder Back-up, scherm met bestand kiezen, stappenlijst, foto's via
  uploadToSignedUrl (4 tegelijk, 2 pogingen). Getest lokaal: volledige
  rondgang (alles exact gelijk, nieuwe taak krijgt vrij nummer, tweede keer
  geweigerd), test_13 (5 tests), oude tests goed; functie met nep-Supabase;
  scherm in de browser met 29 foto's. 13 uitgevoerd, test_13 goed, functie
  geplakt, samengevoegd. Hersteltest: eerste poging gaf "Er ging iets mis bij de
  database" (waarschijnlijk pg_safeupdate: Supabase weigert DELETE zonder WHERE
  via PostgREST, ook binnen functies; lokaal niet nagebootst). Opgelost met
  "where true" en create or replace in 13_herstel.sql. LET OP voor later:
  delete/update in functies die via rpc lopen altijd met een where.
  13 opnieuw uitgevoerd. Hersteltest op het testproject geslaagd (verse
  back-up, foto's en database leeggemaakt, jezelf met de hand neergezet,
  terugzetten, uitloggen en inloggen, aantallen, foto's, Testvrijwilliger
  inloggen, nieuwe taak): alles goed. Back-up en terugzetten zijn klaar.
- Nieuwe versie automatisch laden: de PWA kwam terug van de achtergrond met de
  oude versie (alleen handmatig verversen hielp). app.js "NIEUWE VERSIE": bij
  start en bij elke visibilitychange (hooguit 1x per minuut) HEAD-verzoeken
  (no-cache) op VERSIE_BESTANDEN, kenmerk = ETag of last-modified/grootte;
  anders dan bij start -> op een rustig moment (Mijn taken, Werkgroep,
  Meldingen, Beheer, geen tekstvak open) service worker "haal-nieuwe-versie"
  (alle APP_BESTANDEN vers in de kopie), dan location.reload(); anders melding
  en opnieuw proberen in toonScherm. Ook registration.update() bij in beeld
  komen. Niet op het inlogscherm (ingelogdeGebruiker.id moet gevuld zijn).
  Getest in de browser met echte service worker (inlogscherm blijft staan,
  formulier geeft melding, terug op Mijn taken herlaadt met nieuwe bestanden in
  de kopie): alles goed. Getest op de telefoon (app op de achtergrond, wijziging
  in index.html, na ontgrendelen nieuwe versie geladen; met Melden open eerst
  de melding, herladen pas op Mijn taken): alles goed.
- E-mail bij een gevaarlijke melding (klaar en getest in het testproject): database/
  14_gevaar_mail.sql (tabel app_instellingen met gevaar_mail_adres, geen
  toegang via de app; kolom meldingen.gevaar_mail_verstuurd_op; trigger
  gevaarlijke_melding_mail na insert bij gevaarlijk -> net.http_post (pg_net)
  met alleen melding_id, fouten nooit naar de melding; functie
  er_is_iemand_voor_gevaar_mail). Edge Function gevaar-mail (Verify JWT uit):
  wacht 10 s (Ongedaan maken), leest de melding zelf, alleen gevaarlijk, < 60
  min oud en nog niet gemaild; legt verstuurd_op vast (update ... is null),
  mailt iedereen met krijgt_gevaar_mail via Brevo API (BREVO_API_KEY en
  AFZENDER_EMAIL als Secrets), tekst + HTML met veilig(), geen foto. app.js:
  GEVAAR_TIP in het formulier bij "Ja, gevaarlijk" ("Is het acuut gevaarlijk?
  Stuur een WhatsApp naar het bestuur."); na versturen "De coördinator krijgt
  een e-mail." alleen als er iemand met het vinkje is. Getest: test_14 lokaal
  met nagebootste pg_net (5 tests), oude tests goed, functie met nep-Supabase
  (6 gevallen), formulier in de browser. Samengevoegd; gele tip getest op de
  telefoon: goed. Ingesteld in het testproject (23 november 2026): pg_net aan,
  14 + adres, API-sleutel van Brevo (alleen permissie transactionele mail) en
  Secrets, functie neergezet. Valkuil: Supabase gaf de functie eerst het adres
  "smooth-endpoint" (naam pas na aanmaken aangepast) -> 404; opnieuw neergezet
  met de naam vooraf (staat nu in BEHEER.md). Lege test (200, "geen
  meldingnummer") en echte test met gevaarlijke melding: mail binnen. De
  pg_net-wachttijd van 5 s tegenover de 10 s wachten in de functie gaf geen
  probleem.
- Taken laten vervallen (later-lijst 7, besluit: niet verwijderen maar status
  "vervallen", knop "Laten vervallen"): database/15_vervallen.sql (status
  vervallen + vervallen_door/vervallen_op; regels gereed_alleen_als_toegewezen,
  gereed_gegevens_kloppen en opmerking-regel aangepast; taak_laten_vervallen
  alleen bestuur en alleen open, koppelt melding los -> Nieuw, geeft melding-id;
  taak_vervallen_terug voor wie de taak mag bewerken (ook vrijwilligers uit de
  werkgroep, besluit), maakt opmerking leeg, gestopte toegewezen persoon ->
  vrij, koppelt melding weer bij Ongedaan maken; taak_opmerking_zetten ook bij
  vervallen; verwijderen alleen nog bij open taken). app.js: rode knop onderaan
  Wijzigen met tekstvak voor reden (niet verplicht), Mijn taken zonder vervallen,
  onderaan Werkgroep dichtgeklapt "Vervallen (N)" met Weer openen en
  opmerking. Getest: test_15 lokaal (10 tests), 01-14 nog goed, browser.
  15 uitgevoerd, test_15 goed. Getest op de telefoon (laten vervallen met
  reden, Ongedaan maken, taak uit melding -> melding Nieuw, Testvrijwilliger
  opent weer en ziet geen knop Laten vervallen): alles goed.
- Werkgroepen en plekken in het beheerscherm: keuzeknoppen Gebruikers |
  Werkgroepen | Plekken bovenaan (beheerTab). Nieuw bestand beheer-lijsten.js
  (ook in index.html, APP_BESTANDEN en VERSIE_BESTANDEN): lijsten met
  Wijzigen, + Toevoegen, Uitzetten/Weer aanzetten (niet verwijderen), plekken
  met standaardwerkgroep en ▲/▼; dubbele naam geweigerd (ook hoofdletters);
  Ongedaan maken overal; na elke wijziging haalTakenOp op de achtergrond.
  database/16_lijsten_beheer.sql: werkgroep_gebruik (mensen, open taken,
  plekken; alleen beheerder; voor waarschuwing bij uitzetten) en
  plek_verplaatsen (nette nummers 10, 20, …, wissel met de eerstvolgende
  actieve buur). Getest: test_16 lokaal (6 tests), browser (omhoog, dubbel,
  toevoegen, uitzetten met waarschuwing, Ongedaan maken). 16 uitgevoerd,
  test_16 goed; getest op de telefoon (volgorde, plek toevoegen en uitzetten,
  werkgroep hernoemen, uitzetten met waarschuwing, Testvrijwilliger geen
  Beheer): alles goed. Onderdelen na de proef. Besluit: in de app blijft het
  woord "plekken" (niet "locaties").
  Daarna: volgorde van werkgroepen (database/17_werkgroep_volgorde.sql: kolom
  volgorde, mag leeg voor oude back-ups, begin = volgorde van het nummer;
  werkgroep_verplaatsen zoals bij plekken). app.js haalt werkgroepen op
  volgorde op; scherm Werkgroep zet ook de eigen werkgroepen van een
  vrijwilliger in die volgorde. beheer-lijsten.js: ▲/▼ bij werkgroepen
  (maakPijlen gedeeld met plekken), nieuwe werkgroep onderaan. Fout opgelost:
  plek met uitgezette standaardwerkgroep vulde die in bij "Maak taak" (opslaan
  mislukte); nu alleen een actieve werkgroep in werkgroepBijPlek. Getest:
  test_17 lokaal (5 tests), 13/16 goed, browser. 17 uitgevoerd, test_17
  goed; getest op de telefoon (volgorde overal, Maak taak met uitgezette
  standaardwerkgroep): alles goed.
  Daarna: na ▲/▼ blijft het verplaatste kaartje op dezelfde hoogte in beeld
  (houdInBeeld in beheer-lijsten.js, kaartjes hebben data-kaart, bijv.
  "plek-12"; zonder dit sprong de pagina naar boven tijdens "Laden…").
  Getest op de telefoon via de testversie: goed. Samengevoegd.
  Indeling beheerscherm (eigen wens, november 2026):
  (1) ▲ en ▼ als vierkante knoppen (56×48, aria-label Omhoog/Omlaag) naast
  Wijzigen op één regel (maakKnoppenRij, .knoppen-rij); (2) Back-up is een
  vierde keuzeknop (toonBackupScherm in beheer.js), waarschuwing bij een te
  oude back-up nu bovenaan Gebruikers, Werkgroepen en Plekken
  (maakBeheerBovenkant, laatsteBackupDatum); (3) keuzeknoppen blijven bovenaan
  staan (.beheer-tabs sticky, 2×2 op de telefoon, 4 naast elkaar vanaf 560 px;
  --kopbalk-hoogte gemeten met ResizeObserver in beheer-lijsten.js). Getest in
  de browser met nep-database (telefoon- en laptopbreedte) en op de telefoon
  via de testversie: goed. Samengevoegd.
- Knop "+ Nieuwe taak" beter vindbaar (later-lijst 18, november 2026): ook
  bovenaan Mijn taken (alleen magAllesZien), en op Mijn taken en Werkgroep
  blijft hij bij het scrollen bovenaan staan (maakNieuweTaakKnop in app.js,
  .vaste-knop in stijl.css). openNieuweTaak(terugScherm): na opslaan of
  annuleren terug naar het scherm waar je begon; vanuit Werkgroep is de
  bekeken werkgroep alvast ingevuld, vanuit Mijn taken niet. Meten van
  --kopbalk-hoogte verhuisd van beheer-lijsten.js naar app.js. HANDLEIDING.md
  bijgewerkt (alleen het bestuursdeel, staat niet in het deelbare document).
  Getest in de browser (proefpagina, telefoonbreedte): knop blijft onder de
  kopbalk, terug naar Mijn taken, vrijwilliger ziet geen knop. Getest op de
  telefoon via de testversie: goed. Samengevoegd. In de proef nog navragen of
  het bestuur de knop nu vindt.
- Menu "Werkgroep" hernoemd naar "Alle taken" (eigen wens, november 2026):
  knop in index.html, titel in toonWerkgroep, HANDLEIDING.md, BEHEER.md en
  commentaar. Intern blijft het scherm "werkgroep" (data-scherm, huidigScherm,
  hulp.js). Ook het deelbare Claude-document met de handleiding is bijgewerkt.
  Getest op de telefoon via de testversie: goed. Samengevoegd.
- Projecten (later-lijst 11, eigen wens, november 2026; vóór de proef). Besluiten:
  hooguit één project per taak, niet verplicht; een project groepeert alleen,
  wie wat ziet blijft per werkgroep; bestuur en coördinator maken projecten in
  het taakformulier (+ Nieuw project); afronden = actief nee. Drie stappen:
  (1) database + formulier + regel op het kaartje, (2) filter op Mijn taken en
  Alle taken + afronden, (3) back-up en terugzetten met projecten. VOLGORDE
  PROD: pas na stap 3 19_projecten.sql in PROD, en pas daarna de app naar main
  (de app vraagt de tabel projecten op; zonder die tabel laadt hij geen taken).
  Stap 1 gebouwd (branch projecten): database/19_projecten.sql (tabel projecten
  id/naam/actief, unieke naam zonder hoofdletters/spaties, kolom taken.project
  met references, regels: zien is_actief, aanmaken/wijzigen/verwijderen
  is_bestuur, grants) en test_19_projecten.sql (9 tests, niet lokaal gedraaid:
  geen Postgres op deze computer). app.js: projecten mee in haalTakenOp
  (lijsten.projecten, ook afgeronde), taak.projectId, projectNaam(), taakNaarRij
  met project, maakProjectVeld (keuzeknoppen Geen/lopende/afgerond als het de
  taak z'n project is, + Nieuw project met tekstvak), voegProjectToe (dubbele
  naam = bestaande kiezen; Ongedaan = verwijderProject), "Maak taak" zet het
  project er met een update achteraan; kaartje "📁 naam". Getest in de browser
  met nep-database (nieuw project, dubbele naam, Ongedaan maken, wijzigen naar
  Geen en Ongedaan, afgerond project in Wijzigen). 19 en test_19 in DEV:
  goed; getest op de telefoon via de testversie: goed.
  Stap 2 gebouwd (branch projecten): keuzelijst "Project" bovenaan Mijn taken
  en Alle taken (maakProjectFilter, filterOpProject, gekozenProjectId geldt
  voor beide schermen en ook voor Vervallen); alleen projecten die op dat
  scherm voorkomen, afgeronde met "(afgerond)"; geen lijst als er geen taken
  met project zijn. Bestuur: onder de lijst "Project afronden" / "Project weer
  openen" (zetProjectLopend, update actief, Ongedaan maken, melding noemt het
  aantal open taken). Geen databasewijziging (regels uit 19). HANDLEIDING.md:
  bullet Project bij Handig om te weten en "Project klaar?" bij het bestuur.
  Het deelbare Claude-document heeft de bullet Project ook (sinds projecten in
  PROD staan). Getest in de browser met nep-database (filter op beide schermen,
  afronden met Ongedaan, vrijwilliger ziet geen knop). Getest op de telefoon
  via de testversie: goed.
  Stap 3 gebouwd (branch projecten): Edge Function beheer: projecten in
  BACKUP_TABELLEN, BACKUP_VERSIE 3. database/20_herstel_projecten.sql
  (create or replace herstel_backup: versie 1/2/3, delete projecten, insert
  projecten vóór taken met coalesce(…,'[]') voor oude back-ups, setval,
  aantal projecten in het antwoord) en test_20 (4 tests, verandert niets).
  herstel_leegmaken.sql haalt ook projecten weg. beheer.js: stappenlijst bij
  terugzetten noemt het aantal projecten. BEHEER.md (wat zit erin, 01 t/m 20)
  en LEESMIJ.md bijgewerkt. In DEV: 20 uitgevoerd, functie beheer opnieuw
  geplakt, back-up versie 3 gemaakt, hersteltest geslaagd (28 november 2026;
  leegmaken, jezelf neerzetten, terugzetten, uitloggen en inloggen, taken met
  project, foto's, gebruikers). Valkuilen bij de hersteltest: na
  herstel_leegmaken.sql besta je niet meer (stap 6 niet vergeten); twee keer
  snel een code aanvragen geeft "te veel codes" en de app ging dan niet terug
  naar het codescherm (verbetering voorgesteld).
  PROD (volgorde): (1) 19 + 20 in PROD: gedaan, (2) functie beheer in PROD
  opnieuw plakken: gedaan, (3) branch projecten samengevoegd met main, (4) verse
  back-up van PROD: gemaakt, (5) deelbaar Claude-document: bullet Project
  bij Handig om te weten: gedaan. App in PROD gecontroleerd (taken, project
  kiezen, filter, afronden): goed. Projecten zijn klaar (28 november 2026).
- Inloggen en terugzetten robuuster (na de hersteltest, november 2026; branch
  inlog-en-herstel): (1) inloggen.js: bij "te veel codes" (isTeVeelCodes,
  status 429 / rate_limit) toch naar het codescherm met de zin "Er is net al
  een code naar je gestuurd …" (toonCodeScherm kreeg een melding); codescherm
  zegt "De mail kan een minuut duren". (2) Edge Function beheer, afronden:
  eerst tijdelijke gebruiker en werkgroepen onthouden; mislukt deleteUser of
  createUser met het oude nummer, dan zetTijdelijkAccountTerug (inlogaccount
  met hetzelfde nummer, gebruiker, werkgroepen) en melding "Afronden is niet
  gelukt. Je tijdelijke account is teruggezet." (3) beheer.js: rondHerstelAf
  apart, oud nummer op het toestel (stadshoeve-herstel-afronden) tot afronden
  lukt; knop "Afronden opnieuw proberen" onder de stappen, ook na opnieuw
  inloggen op het terugzetscherm. HANDLEIDING.md en deelbaar document: "tik
  niet meteen nog een keer"; BEHEER.md: melding bij afronden en "na leegmaken
  besta je niet meer". Getest in de browser met nep-Supabase (te veel codes,
  onbekend adres, afronden mislukt, opnieuw proberen na herladen). De
  noodstap in de functie zelf is niet te testen zonder een echte fout. Functie
  beheer in DEV geplakt, getest via de testversie: goed. Samengevoegd. Functie
  beheer ook in PROD geplakt (28 november 2026). Klaar.
- Foutmelding bij een inlogmail die niet verstuurd kan worden (23 december 2026;
  branch inlogmail-fout). Aanleiding: een gebruiker kreeg "Error sending magic
  link email". Oorzaak volgens de Auth-log van PROD: "lookup smtp-relay.brevo.com
  ... no such host", een tijdelijke storing; ongeveer een uur later werkte het
  weer zonder wijziging. vertaalFout in inloggen.js geeft nu een gewone zin ("Dat
  ligt niet aan jou. Probeer het over een kwartier opnieuw ..."). BEHEER.md:
  uitleg bij "no such host". Geen databasewijziging. Getest in de
  browser met een nagebootste fout (375 px); andere foutzinnen ongewijzigd.
  Uit dezelfde logregel, nog te controleren door de eigenaar: de Site URL in
  PROD lijkt nog localhost:3000.
- Regio van de database (23 december 2026; branch privacy-londen): PROD staat in
  Londen (eu-west-2), niet in Frankfurt (bevestigd door eigenaar in Supabase);
  DEV staat volgens het internetadres in Stockholm (eu-north-1). Londen ligt
  buiten de EU, dus wijkt af van het uitgangspunt "dataopslag in de EU"; het mag
  wel (adequaatheidsbesluit van de Europese Commissie, geldig tot 27 december
  2031). Privacytekst in HANDLEIDING.md aangepast. Een regio is niet te
  wijzigen. NOG OPEN: besluit van eigenaar en bestuur: in Londen blijven of
  verhuizen naar een nieuw project in Frankfurt (via back-up en terugzetten).
- Welkomstmail (later-lijst 13): Edge Function beheer
  actie welkomstmail ({ gebruikerId }; zoekt zelf voornaam, actief en
  e-mailadres op; maakWelkomstmail tekst + HTML met veilig(); stuurViaBrevo
  zoals in gevaar-mail; Secrets BREVO_API_KEY, AFZENDER_EMAIL, APP_ADRES,
  gelden voor alle functies). beheer.js: bij toevoegen keuze "Welkomstmail
  sturen?" (standaard Ja); bij Wijzigen knop "✉ Welkomstmail sturen" (ook als
  uitnodiging voor wie er al in staat). planWelkomstmail: mail pas na
  MELDING_DUUR + 0,5 s, zodat Ongedaan maken hem tegenhoudt (bij toevoegen
  houdt Ongedaan maken ook de mail tegen); welkomstmailOnderweg voorkomt
  dubbele mail bij twee tikken. Geen databasewijziging. Getest in de browser
  met nagebootste functie (toevoegen met/zonder mail, Ongedaan, knop, twee
  tikken) en de mailtekst als voorbeeld (ook naam met < >). Niet lokaal te
  draaien: geen Deno. Functie in DEV geplakt, getest via de testversie
  (toevoegen met mail, Ongedaan maken, knop bij Wijzigen, inloggen via de
  mail): alles goed. De link in de mail komt uit Secret APP_ADRES (DEV =
  testadres, PROD = app.parkdestadshoeve.nl of leeg). Functie in PROD
  plakken vóór het samenvoegen (anders "Onbekende actie"). Samengevoegd.
  Functie beheer in PROD geplakt en getest (welkomstmail aan jezelf, link
  naar app.parkdestadshoeve.nl): alles goed (november 2026). Klaar.
- Veel taken tegelijk invoeren (later-lijst 19, optie a;
  database/sjabloon_taken_invoeren.sql (STAP 1 e-mailadres
  van bestuur/coördinator = aangemaakt_door, want in de SQL Editor is
  auth.uid() leeg; STAP 2 regels uit Excel tussen $plak$, tab of ; als
  scheiding, kopjesregel mag mee; kolommen Titel, Omschrijving, Plek,
  Werkgroep (leeg = standaardwerkgroep plek), Uiterlijk klaar op (d-m-jjjj of
  jjjj-mm-dd, verplicht), Project (nieuw = aanmaken, afgerond = fout), Persoon
  (zelfde naam als gebruikers_weergave: voornaam, bij dubbele voornaam met
  letter; dubbel = fout met de mogelijke namen); dubbele taak = zelfde titel,
  plek en datum (niet vervallen) = fout; alle fouten per regel in één
  melding, één fout = niets ingevoerd (raise in één do-blok); uitkomst in
  tijdelijke tabel ingevoerd). database/sjabloon_taken_terugdraaien.sql
  (eerste en laatste taaknummer, alleen taken met dezelfde aangemaakt_op als
  de eerste, alleen als allemaal open en zonder melding; daarna lege
  projecten weg). Mag in DEV en PROD (geen test_/voorbeeld_-bestand).
  BEHEER.md "Veel taken tegelijk invoeren" en LEESMIJ.md. Niet lokaal
  getest (geen Postgres). Getest in DEV (zonder e-mailadres, voorbeelden
  met nieuw project en herhaling, twee keer Run, foutentest met vier
  fouten, taken in de testversie, terugdraaien): alles goed. Samengevoegd.
  Excel-sjabloon database/sjabloon_taken.xlsx (gemaakt met Excel via
  PowerShell/COM: geen echte Python op deze computer): blad Taken (7 kopjes
  met opmerking, 3 verzonnen voorbeelden, gele invulvakken A2:G500, tekst
  als tekst, datum als d-m-jjjj; keuzelijsten plek/werkgroep met
  waarschuwing, niet verbod), Uitleg en Lijsten (plekken en werkgroepen uit
  02_startgegevens; aanpassen als de app anders is). Werkwijze: ingevulde
  kopie in intern/ (gitignored); eigenaar vraagt Claude "zet
  intern/X.xlsx om naar SQL" -> Claude leest het bestand (Excel COM, .Text
  per cel) en schrijft intern/X.sql = sjabloon_taken_invoeren.sql met de
  regels bij STAP 2 (tab-gescheiden, kopjes mee) en het e-mailadres bij
  STAP 1 alleen als de eigenaar het noemt (anders laten staan; nooit in
  GitHub). Tabs of Enters in een cel eerst melden.
  Kolom Herhaling erbij (na samenvoegen van main met 21): achtste kolom in
  SQL-sjabloon (Elke week … Elk jaar of kort "maand"; leeg/Niet herhalen =
  null; onbekend = fout; ook in de uitkomst) en Excel (kolom H, keuzelijst
  Lijsten!C2:C8 met verbod, voorbeelden Elk half jaar / Elk jaar). Terugkerende
  taak maar één keer invoeren, met de eerste datum.
- Terugkerende taken (later-lijst 1; besluiten eigenaar
  november 2026: volgende keer pas bij gereed melden, vanaf de oude datum,
  vaste keuzes, nieuwe taak op niemands naam): database/21_herhaling.sql
  (kolommen herhaling (week, 2_weken, maand, kwartaal, half_jaar, jaar; null =
  niet) en volgende_taak (references taken, on delete set null);
  herhaling_stap, volgende_datum (oude datum + n keer de stap, eerste na
  vandaag; telkens vanaf de oude datum); taak_gereed_melden (for update) maakt
  bij herhaling de volgende taak (zelfde titel, omschrijving, plek, onderdeel,
  werkgroep, project alleen als actief, herhaling; aangemaakt_door = die van
  de oude taak) en zet volgende_taak; taak_heropenen haalt de volgende weg als
  open, vrij en zonder melding, anders blijft hij en wordt herhaling van de
  heropende taak leeg; vervallen stopt de reeks vanzelf) en
  test_21_herhaling.sql (10 tests, niet lokaal gedraaid: geen Postgres).
  Back-up ongewijzigd (select * en jsonb_populate_recordset(null::taken)
  nemen de kolommen mee; zelfverwijzing in één insert mag). app.js:
  HERHALING_TEKST, keuze "Herhalen?" in het taakformulier (nieuw, uit
  melding, wijzigen; bij Maak taak met project in de update achteraf),
  taakNaarRij, haalTakenOp (herhaling), kaartje "🔁 Elke maand" bij open
  taken, na gereed melden / weer openen bij herhaling haalTakenOp.
  HANDLEIDING.md: bullet bij Handig om te weten (ook in het deelbare
  document zetten) en bij het bestuur; BEHEER.md "Terugkerende taken".
  Getest in de browser met nagebootste database (formulier, rij naar de
  database, wijzigen, kaartje, gereed melden met volgende keer, Ongedaan
  maken, gewone taak). VOLGORDE: 21 + test_21 in DEV, testversie, dan 21 in
  PROD, dan pas samenvoegen (de app vraagt de kolom herhaling op). Daarna in
  het sjabloon voor veel taken een kolom Herhaling (branch sjabloon-taken).
  21 uitgevoerd in DEV, test_21 (10 tests): alles goed. Getest op de
  telefoon via de testversie (formulier, gereed melden met volgende keer,
  Ongedaan maken, wijzigen, Testvrijwilliger): alles goed. 21 in PROD
  uitgevoerd. Samengevoegd.
- Rapportage (later-lijst 2, eigen wens, november 2026). Besluiten: scherm
  in de app (vooral op de computer), knop "Overzicht" rechtsboven voor
  bestuur en coördinator (magAllesZien; ook zonder beheerder-vinkje), geen
  namen, alleen aantallen; periode Afgelopen maand (laatste 30 dagen) /
  Dit kwartaal / Dit jaar; tabellen en vakjes, geen grafieken; niet op het
  toestel bewaard. Drie stappen: (1) taken per werkgroep, (2) meldingen
  (kolom geen_actie_op nodig voor de afhandeltijd; liefst vóór 12 december
  zodat de proef meetelt), (3) projecten.
  Stap 1 gebouwd (branch rapportage): database/22_rapportage.sql
  (vandaag_in_nederland; rapportage_taken(van, tot): alleen is_bestuur,
  per werkgroep open en te_laat (nu), gereed en vervallen in de periode in
  Nederlandse tijd; uitgezette werkgroep alleen als er iets te tellen is;
  controlevraag onderaan voor de SQL Editor) en test_22 (6 tests, niet
  lokaal gedraaid: geen Postgres). rapportage.js (toonOverzicht, periode
  met maakKeuzeVeld, vakjes Open/Te laat/Gereed, tabel met Totaal, ⚠ bij
  te laat, "(uit)"; oud antwoord genegeerd bij snel wisselen). index.html
  knop-overzicht en script, APP_BESTANDEN, VERSIE_BESTANDEN, rustig
  moment, hulp.js (kopje Overzicht bij het bestuur). stijl.css: kopbalk
  mag op twee regels (vier knoppen op 375 px), afdrukken zonder menu.
  HANDLEIDING.md (### Overzicht, alleen bestuursdeel), BEHEER.md, LEESMIJ.md.
  Getest in de browser met nep-database (telefoon en laptop, wisselen van
  periode, geen bereik, vrijwilliger geen knop en geweigerd, Hulp).
  Aangevuld vóór DEV (eigen wens): vooruitkijken. Besluiten: vaste termijn
  "Komende 30 dagen" (niet verder: van een terugkerende taak staat alleen
  de eerstvolgende keer in de database), met "Van niemand" (toegewezen_aan
  leeg); taken zonder datum alleen bij Open. rapportage_taken geeft ook
  binnenkort en binnenkort_vrij (deadline vandaag t/m vandaag + 29, open).
  Scherm: vier vakjes (2x2 op de telefoon, 4 naast elkaar vanaf 560 px),
  twee tabellen "Nu en de komende 30 dagen" en "In de periode"
  (maakOverzichtTabel, .overzicht-schuif: alleen de tabel schuift als hij
  niet past). test_22 nu 7 tests. Getest in de browser (telefoon en
  laptop). 22 + test_22 in DEV: 7 goed. Testversie op de telefoon: goed
  (overzicht, Van niemand na toewijzen, periode, Testvrijwilliger geen
  knop). 22 in PROD uitgevoerd. Samengevoegd (november 2026). Stap 1
  klaar.
  Stap 2 gebouwd (branch rapportage-meldingen). Besluiten: reactietijd én
  oplostijd, in groepen (eigen wens: geen gemiddelde of mediaan): minder
  dan 1 dag, 1–3, 4–7, 8–14, 15–30, meer dan 30 dagen, nog niet; kolommen
  Alle meldingen en Gevaarlijk; per plek (niet per werkgroep: een melding
  heeft geen werkgroep). database/23_rapportage_meldingen.sql: kolom
  meldingen.geen_actie_op; trigger melding_geen_actie_tijd (before update:
  reden leeg -> leeg, net gekozen -> now(), anders oude waarde; niet bij
  insert, zodat terugzetten de oude datums houdt); snelheid_groep(uren)
  -> 1..7 (7 = nog niet); rapportage_meldingen(van, tot): alleen
  is_bestuur, nog_nieuw (nu), gemeld in de periode, reactie (taak
  .aangemaakt_op of geen_actie_op) en opgelost (gereed_gemeld_op; Geen
  actie nodig telt niet mee) als lijst van 7 groepen met alle/gevaarlijk
  (namen in de lijst groepen), plekken (meeste bovenaan). test_23 (11
  tests, meldingen in 2001 zodat echte gegevens niet meetellen; niet lokaal
  gedraaid). rapportage.js: twee vragen tegelijk (vraagOverzichtCijfers),
  maakTakenDeel en maakMeldingenDeel, vakjes Nog nieuw (⚠) en Gemeld in
  periode, tabellen "Hoe snel gebeurde er iets mee?" en "Hoe snel was het
  opgelost?" (maakSnelheidTabel, met Totaal), tabel per plek;
  maakOverzichtTabel kreeg eersteKop en totaal mag null. LET OP: alle
  scripts delen één naamruimte; een functienaam die al in app.js staat
  (bijv. leesbareTijd) overschrijft elkaar. Back-up ongewijzigd (select * en
  jsonb_populate_recordset). De app zelf leest geen_actie_op niet.
  HANDLEIDING.md, BEHEER.md, DATABASE.md, LEESMIJ.md. Getest in de browser
  met nep-database (telefoon en laptop, lege periode, geen bereik,
  vrijwilliger). 23 + test_23 in DEV: 11 goed. Testversie op de
  telefoon: goed. 23 in PROD uitgevoerd. Samengevoegd (november 2026).
  Stap 2 klaar.
  Stap 3 gebouwd (branch rapportage-projecten). Besluiten: lopende
  projecten in een tabel, afgeronde dichtgeklapt (knop "Afgeronde
  projecten (N)"); kolommen Open, Te laat, Klaar ("5 van 8") en Laatste
  datum (laatste open taak); geen percentage of balkje; geldt voor nu,
  niet voor de periode; vervallen taken tellen niet mee. Wanneer een
  project is afgerond, wordt niet bewaard (niet nodig). database/
  24_rapportage_projecten.sql: rapportage_projecten() (geen periode,
  alleen is_bestuur; per project taken, gereed, open, te_laat,
  laatste_datum; ook projecten zonder taken) en test_24 (5 tests, niet
  lokaal gedraaid). rapportage.js: derde vraag tegelijk
  (vraagOverzichtCijfers(actie, gegevens), projecten met {}),
  maakProjectenDeel, maakProjectTabel, korteDatum ("12 dec 2026").
  stijl.css: getallen in de tabellen op één regel (white-space: nowrap).
  HANDLEIDING.md, BEHEER.md, LEESMIJ.md. Getest in de browser met
  nep-database (telefoon: past op 375 px, open- en dichtklappen, geen
  projecten). 24 + test_24 in DEV: goed. Testversie op de telefoon: goed.
  24 in PROD uitgevoerd. Samengevoegd (november 2026). Rapportage klaar
  (alle drie de stappen). In de proef navragen welke cijfers het bestuur
  echt gebruikt.
- Vrijwilligers maken zelf een taak (later-lijst 21; besluiten eigenaar
  december 2026: vóór de proef, eigen werkgroep, op eigen naam of op
  niemands naam, op elk kaartje "Gemaakt door …", na aanmaken alleen
  Ongedaan maken; wijzigen en laten vervallen blijft bestuur). Branch
  vrijwilliger-taak. database/25_vrijwilliger_taak.sql: regel "aanmaken:
  eigen werkgroep" (is_actief, werkgroep in mijn_werkgroepen en actief,
  toegewezen_aan leeg of jezelf, aangemaakt_door = jezelf, aangemaakt_op
  nu, status open, geen project/herhaling/volgende_taak/foto/opmerking/
  vervallen) en "verwijderen: eigen nieuwe taak" (eigen, open, < 10
  minuten). De regels voor het bestuur blijven. test_25 (15 tests, niet
  lokaal gedraaid: geen Postgres). aangemaakt_door bestond al (01).
  app.js: werkgroepenVoorNieuweTaak (bestuur alle, anderen eigen actieve);
  knop "+ Nieuwe taak" voor iedereen met zo'n werkgroep; openNieuweTaak
  vult bij één werkgroep die werkgroep in en zet "Ik" als standaard;
  toonTaakFormulier voor vrijwilligers zonder project, herhaling en
  persoonkeuzelijst, met "Wie doet het?" Ik / Nog niemand; haalTakenOp
  haalt aangemaakt_door op (aangemaaktDoor), kaartje "Gemaakt door …";
  melding "Je vindt hem onder Alle taken" bij Nog niemand. hulp.js:
  taak-formulier -> "Zelf een taak maken". HANDLEIDING.md (### Zelf een
  taak maken, en een bullet bij het bestuur), BEHEER.md, DATABASE.md,
  database/LEESMIJ.md. Getest in de browser met nep-database (vrijwilliger
  met één en twee werkgroepen, Ik en Nog niemand, Ongedaan maken, bestuur
  heeft het hele formulier, geen werkgroep = geen knop). Bij de test op de
  telefoon (Testvrijwilliger, twee werkgroepen): taak gemaakt vanuit Mijn
  taken leek weg onder Alle taken (stond onder de andere werkgroepknop).
  Opgelost: slaTaakOp zet gekozenWerkgroep altijd op de werkgroep van de
  taak (behalve als "Alles" gekozen is). 25 + test_25 in DEV: goed.
  Testversie op de telefoon: goed. 25 in PROD uitgevoerd. Samengevoegd
  (december 2026). Deelbaar Claude-document bijgewerkt (Zelf een taak
  maken, Gemaakt door, inleiding, datum). Geen mail aan de testers
  (besluit eigenaar 14 december 2026: wijst zich vanzelf).
- Taaknummer zichtbaar (later-lijst 23, eigen wens, december 2026; branch
  taaknummer). Besluit: vorm "T123" (T + kolom id; geen databasewijziging).
  app.js: taakNummer(taak); op het kaartje in de titel, bijv. "T17: Hooi
  bestellen" (eigen wens: één regel, geen aparte regel erboven), kop "Taak T123 wijzigen", melding "Taak
  T123 aangemaakt" (ook bij Maak taak) en "Taak T123: …" op het
  meldingenkaartje. HANDLEIDING.md: bullet Taaknummer bij Handig om te
  weten (ook in het deelbare document zetten). Getest in de browser met
  nep-database (kaartje, Wijzigen, aanmaken). Testversie op de telefoon:
  goed. Samengevoegd (december 2026). Deelbaar document: bullet
  Taaknummer bij Handig om te weten gezet. Klaar.
- Foto bij een nieuwe taak (eigen wens, december 2026; niet verplicht;
  "voor"-situatie of waar materialen liggen; branch taak-foto). Besluiten:
  wie de taak mag maken, mag er een foto bij doen (ook vrijwilligers bij hun
  eigen taak); vervangen of weghalen via Wijzigen (alleen bestuur); gaat
  niet mee naar de volgende keer bij een terugkerende taak; niet bij een
  taak uit een melding (die heeft de meldingsfoto al). In de app: "Foto bij
  de taak". database/26_foto_bij_taak.sql: kolom taken.foto_vooraf; regel
  "aanmaken: eigen werkgroep" opnieuw met (foto_vooraf leeg of
  is_eigen_foto); storage-regel "fotos: zien" opnieuw met foto_vooraf;
  fotos_zonder_koppeling opnieuw met foto_vooraf. Herhaling (21) neemt de
  kolom niet mee (kolommen met naam); back-up/terugzetten vanzelf.
  test_26 (7 tests, niet lokaal gedraaid: geen Postgres). app.js:
  geenTaakFoto, maakTaakFotoVeld (foto, "📷 Foto toevoegen"/"Andere foto",
  "Foto weghalen") onder Omschrijving; slaTaakOp stuurt een nieuwe foto
  eerst naar de fotomap (mislukt: "De taak is niet opgeslagen…", formulier
  blijft, al verstuurde foto niet opnieuw); taakNaarRij foto_vooraf;
  haalTakenOp fotoVoorafPad; haalFotoLinksOp; kaartje "Foto bij de taak"
  (zonder bereik een zin); wijzigTaak Ongedaan maken zet de oude foto
  terug. HANDLEIDING.md (Zelf een taak maken stap 2; bestuursdeel bullet
  Foto bij de taak), BEHEER.md, DATABASE.md, database/LEESMIJ.md. Getest in
  de browser met nep-database (vrijwilliger en bestuur maken taak met foto,
  link na opnieuw ophalen, weghalen en Ongedaan maken, Wijzigen toont foto,
  versturen mislukt, geen fotoveld bij Maak taak). 26 + test_26 in DEV: 7
  goed. Testversie op de telefoon: goed. 26 in PROD uitgevoerd.
  Samengevoegd (december 2026). Deelbaar document: stap 2 van Zelf een
  taak maken aangevuld. Klaar.
- Fout link in de gevaar-mail (later-lijst 31, gemeld in de proef, december
  2026): de knop "Open de app" opende niet de app. Oorzaak: Secret
  APP_ADRES in PROD had een verkeerde waarde (Digest begon met 6a7d70b6,
  geen bekend adres). Opnieuw gezet op https://app.parkdestadshoeve.nl/
  (Digest begint met dee0d8d4); getest met een welkomstmail aan jezelf:
  link klopt. Geen codewijziging. BEHEER.md: controle via de Digest.
- Gevaar-mail opent de app op de melding (later-lijst 33, eigen wens,
  december 2026; branch gevaar-link). Functie gevaar-mail: link =
  APP_ADRES + ?melding=<id> (new URL; ongeldig adres = mail toch, met
  APP_ADRES). app.js: meldingUitLink uit de adresbalk (direct weggehaald
  met history.replaceState), startApp opent dan toonMeldingUitLink:
  Meldingen, kaartje (data-melding) in beeld en 4 s oplichten (.oplichten
  in stijl.css); niet in de lijst = melding "Die melding staat niet in je
  lijst…". Service worker vond de app al met ?…(ignoreSearch). Geen
  databasewijziging. HANDLEIDING.md (bestuursdeel, Meldingen afhandelen),
  BEHEER.md. Getest in de browser met nep-database (bestuur: melding
  onderaan in beeld en opgelicht, adres schoon; vrijwilliger zonder die
  melding: tekst; zonder link: Mijn taken). Niet lokaal te draaien: geen
  Deno. Functie gevaar-mail in DEV geplakt; getest via de testversie met
  een gevaarlijke melding (link opent de app op die melding): goed.
  Samengevoegd. Functie gevaar-mail in PROD geplakt (december 2026). Klaar.
- Huisstijl (later-lijst 24, pakket D, december 2026; branch huisstijl).
  Besluiten eigenaar: hoofdkleur blauw uit het logo (variant A), kip blijft
  het icoon (groter), woordlogo op het inlogscherm, geen eigen lettertype.
  stijl.css: --groen heet nu --hoofdkleur (#0b6aa3, 5,8 : 1 met wit; het
  logoblauw #1c7fb6 haalt 4,5 net niet); --logo-groen (streep onder de
  kopbalk) en --logo-oranje (streep boven de actieve menuknop), alleen als
  versiering; hulp-tabel kopjes lichtblauw. theme_color in manifest.json en
  index.html. iconen/: 180/192/512 opnieuw gemaakt uit logo-origineel.png
  (kip 80% van de hoogte), nieuw icoon-512-rond.png (62%, maskable) en
  woordlogo.jpg (999x174, uit SharePoint van de stichting). inloggen.js:
  maakWoordlogo bovenaan elk inlogscherm (wit vlak, .woordlogo).
  service-worker.js: twee nieuwe bestanden in APP_BESTANDEN. BEHEER.md
  (iconen, kleuren). Status open blijft blauw en gereed groen (met tekst).
  Getest in de browser (inlogscherm, Mijn taken, Melden, telefoonbreedte):
  goed. Daarna (eigen wens): streep per tabblad (optie B: kopbalk en knoppen
  blijven blauw; alleen de streep onder de kopbalk en boven de actieve
  menuknop, 6px, --tab-kleur: Alle taken groen, Melden en Meldingen oranje,
  de rest lichtblauw #a0b8e0; markeerMenu zet body data-tab) en kip vóór de
  titel op elk scherm (optie C: .kop-titel met .kop-kip, icoon-192.png in
  een wit rondje van 44px). Afgewezen: hele kopbalk per tabblad (oranje
  wordt bruin, hoofdknop niet meer herkenbaar) en woordlogo-strook op elk
  scherm (kost ruimte). Getest in de browser (telefoonbreedte, alle
  tabbladen, inlogscherm): goed. Bij de test op de telefoon: Uitloggen
  bleef op hetzelfde scherm (vermoedelijk hing signOut bij Supabase; de
  code was niet veranderd). Opgelost in inloggen.js: "Even geduld…" op de
  knop, signOut({ scope: "local" }) met hooguit 4 s wachten, daarna zelf
  de sleutels sb-…-auth-token uit localStorage halen en herladen. Getest
  in de browser met een nagebootst hangend signOut: na 4 s uitgelogd.
  Testversie op de telefoon (huisstijl, streep per tabblad, kip, uitloggen
  en weer inloggen): alles goed (12 december 2026). Samengevoegd (12
  december 2026). Geen mail aan de testers over het icoon
  (besluit eigenaar 14 december 2026).
  Daarna toch een kleur per tabblad (eigen wens, december 2026; branch
  tabkleuren). Gekozen uit varianten A-F: F = witte kopbalk met brede band
  (8px) in de logokleur, titel en knoppen rechtsboven in een donkere tint,
  grote knoppen en gekozen keuzeknop in de echte logokleur met tekst in een
  heel donkere tint van dezelfde kleur (geen zwart: eigenaar vond dat niet
  mooi). Mijn taken blauw (#5898d0/#0b6aa3/#06223a), Alle taken groen
  (#98c058/#3d6b1f/#1f3d0c), Melden en Meldingen oranje (#f8a840/#a35400/
  #5a2d00), Hulp, Overzicht, Beheer en inloggen zand (#d8d2c4/#5e584c/
  #3b372f; neutraal, niet uit het logo; ook .hulp-venster). Alles >= 5,3 : 1.
  stijl.css: --hoofdkleur, --tab-kleur en --logo-* vervangen door --band,
  --titel, --knop, --knop-tekst per body[data-tab]; knop-vervallen witte
  tekst; testversie: paarse kopbalk met witte tekst en knoppen. theme_color
  en theme-color nu wit. Menu onderaan blijft wit met streep (--band).
  Getest in de browser (telefoonbreedte: Mijn taken, Alle taken, Melden met
  keuzeknoppen, Overzicht, Hulp, inloggen, testversie): goed. Testversie
  op de telefoon: alles goed (12 december 2026). Samengevoegd (12
  december 2026).
- Melden en Meldingen samen (later-lijst 29, pakket C, december 2026;
  branch meldingen-scherm). Besluiten eigenaar: zelfde opzet als Alle
  taken met "+ Nieuwe taak"; knop opent het formulier, niet meteen de
  camera; één tik extra is goed (melden = 4 tikken plus de foto); na
  versturen of Annuleren terug naar Meldingen; nu, tijdens de proef.
  index.html: menuknop Melden weg (drie knoppen). app.js: toonMeldingen
  begint met vaste knop "+ Nieuwe melding" (.vaste-knop) die toonMelden
  opent (intern heet het formulier nog "melden"); formulier kreeg
  Annuleren (maakt het leeg) en markeerMenu("meldingen"); na versturen
  zetMeldingInBeeld (ook gebruikt door de link uit de gevaar-mail): de
  nieuwe melding in beeld en 4 s opgelicht. Weg via het menu = ingevuld
  blijft bewaard. Wie wat ziet is ongewijzigd (bestuur alles, vrijwilliger
  eigen meldingen). hulp.js: Meldingen toont "Een gebrek melden" (met
  "Wat gebeurt er met je melding?"). HANDLEIDING.md (drie knoppen, stap
  1 van melden), BEHEER.md (kleurentabel). Geen databasewijziging.
  Getest in de browser met nep-database (telefoonbreedte; vrijwilliger:
  knop, formulier, versturen met oplichten, Annuleren, bewaren via menu,
  Hulp; bestuur: alle meldingen met knop). Testversie op de telefoon:
  goed. Samengevoegd (december 2026). Deelbaar document bijgewerkt (drie
  knoppen, stap 1 van melden). Geen mail aan de testers (besluit 14 december 2026).
- Takenlijst overzichtelijker (pakket A: punten 26, 27, 28, 30, 34, en
  daarmee 6; december 2026; branch takenlijst). Besluiten eigenaar:
  kleinere kaartjes alleen op Alle taken (Mijn taken blijft volledig, zodat
  gereed melden 3 tikken blijft); gereed taken dichtgeklapt, geen
  keuzelijst Open/Gereed; zoekvak en keuzelijsten Werkgroep en Project
  altijd zichtbaar, compact, alleen als er iets te kiezen is; zoekvak ook
  op Meldingen; meldingnummer ook in de gevaar-mail. Drie stappen op één
  branch, één testronde op de telefoon.
  Stap 1 gebouwd (26 en 34): app.js: haalTakenOp haalt gereed_gemeld_op
  (gereedOp); toonLijst toont open taken en daaronder dichtgeklapt
  "Gereed (N)" (nieuwste eerst); maakDichtgeklaptDeel gedeeld met
  "Vervallen (N)"; net gereed gemelde taak blijft op zijn plek (netGereed)
  tot een tik in het menu, zodat je er een foto of opmerking bij kunt
  zetten; gereed en vervallen kaartjes grijs (.taak-klaar, tekst blijft).
  meldingNummer ("M45"): titel meldingenkaartje "M45: Stal", bij een taak
  uit een melding "Melding M45 van …", "Melding M45 verstuurd". Functie
  gevaar-mail: onderwerp "Gevaarlijke melding M45: Stal" en regel
  "Melding: M45" (opnieuw plakken in DEV en PROD vóór samenvoegen; geen
  probleem als dat later gebeurt: dan alleen zonder nummer).
  HANDLEIDING.md (Gereed onderaan, bullet Taaknummer met M45; ook in het
  deelbare document), BEHEER.md. Getest in de browser met nep-database
  (telefoonbreedte: Gereed (N) dicht en open, volgorde, net gereed blijft
  staan, na menutik naar Gereed, M-nummers, Alle taken).
  Daarna (eigen wens): op een open taakkaartje staan twee knoppen naast
  elkaar (Teruggeven / Ik doe dit / Wijzigen links, ✓ Gereed melden rechts,
  iets breder; .taak-knoppen in stijl.css). Eén knop blijft over de hele
  breedte. Getest in de browser op 375 px (vrijwilliger en bestuur): past
  op één regel, 56 px hoog.
  Stap 2 gebouwd (27 en 28): app.js "ZOEKEN EN FILTEREN": zoekvak
  (maakZoekvak, type search) op Mijn taken en Alle taken (zoekTaken, geldt
  voor allebei) en op Meldingen (zoekMeldingen); zoeken op de telefoon,
  zonder hoofdletters en accenten (maakZoekbaar); taken: titel,
  omschrijving, "T17"/"17"; meldingen: plek, toelichting, melder,
  "M45"/"45". Tijdens het typen wordt alleen de lijst opnieuw getekend
  (tekenLijst per scherm, lijst in een eigen vak), zodat het toetsenbord
  blijft. Zoeken klapt Gereed en Vervallen open (kopje in plaats van
  knop). Tik op een menuknop = zoekvak leeg; keuzelijsten blijven.
  Filterrij (maakFilterRij, .filter-rij): Werkgroep en Project naast
  elkaar. Alle taken: werkgroepknoppen vervangen door keuzelijst
  ("Alles" heet "Alle werkgroepen"), alleen bij meer dan één keuze. Mijn
  taken: Werkgroep alleen als je taken bij meer dan één werkgroep horen
  (gekozenWerkgroepMijn). Project afronden is een losse knop onder de rij
  (maakProjectAfrondKnop). Geen nieuwe versie laden terwijl je typt
  (isRustigMoment). HANDLEIDING.md: bullets Zoeken en Werkgroep en
  Project (ook in het deelbare document). Getest in de browser met
  nep-database (375 px; typen houdt toetsenbord, Café/cafe, T17/17, t3 in
  Gereed, niets gevonden, filters naast elkaar, project + zoeken, bestuur
  met afrondknop, meldingen M205/203/naam/tekst).
  Stap 3 gebouwd (30): app.js "KLEINE KAARTJES": op Alle taken (ook
  Gereed en Vervallen) maakKleinKaartje: titel als knop met ▸
  (maakKaartKop, h2 > button, aria-expanded), één regel "📍 plek ·
  datum · werkgroep · wie" (wie erbij, eigen keuze: anders moet je
  elk kaartje openen om een vrije taak te vinden) en "⚠ Te laat". Tik
  op het kaartje = groot (maakTaakKaart(taak, true), titel met ▾ klapt
  weer in); alleen dat kaartje wordt vervangen. openKaarten onthoudt wat
  open staat (ook na een knop), leeg na een menutik. toonLijst,
  maakDichtgeklaptDeel en maakVervallenDeel kregen parameter maakKaart.
  Mijn taken blijft groot. HANDLEIDING.md: Een klus oppakken (ook in het
  deelbare document). Getest in de browser met nep-database (375 px:
  klein, te laat, openen, gereed melden houdt hem open, dichtklappen,
  menutik, bestuur met keuzelijst in open kaartje, Mijn taken groot).
  Na de eerste testronde op de telefoon (eigen wensen, december 2026):
  keuzelijsten staan altijd, ook bij één keuze ("Alle …"; besluit:
  uniform uiterlijk, vervangt "alleen als er iets te kiezen is");
  vrijwilliger heeft op Alle taken ook "Alle werkgroepen" (= eigen
  werkgroepen samen); nieuwe keuzelijst Plek op Mijn taken en Alle taken
  (gekozenPlekTaken, geldt voor allebei) en op Meldingen
  (gekozenPlekMeldingen), met alleen plekken die op het scherm voorkomen,
  in parkvolgorde (maakPlekFilter, filterOpPlek); keuzelijst Gevaarlijk op
  Meldingen (alleenGevaarlijk), voor iedereen; filterrij twee per regel
  (grid; Plek op de tweede regel); "Andere foto" en "Foto weghalen" naast
  elkaar in het taakformulier (.foto-knoppen). Antwoord op een vraag: een
  vrijwilliger ziet niet alle taken, alleen die van de eigen werkgroepen
  (later-lijst 22). HANDLEIDING.md: bullet "Kiezen wat je ziet" (vervangt
  Werkgroep en Project). Getest in de browser met nep-database (375 px,
  vrijwilliger en bestuur, plek, gevaarlijk, keuze blijft na menutik,
  fotoknoppen even breed).
  Daarna (eigen wens): keuzelijst "Datum" op Mijn taken en Alle
  taken (gekozenUiterlijk, geldt voor allebei; UITERLIJK_KEUZES: Alle datums,
  Vandaag, Deze week (t/m zondag), Komende 2 weken (vandaag + 14), Deze
  maand, Zonder datum). Toont taken met datum op of vóór de grens, dus ook te
  late; zonder datum valt weg, behalve bij "Zonder datum" (filterOpUiterlijk,
  laatsteDagVoor, lokaleDatum: datum van de telefoon). Titel: eerst
  "Uiterlijk klaar", op wens eigenaar "Datum" (korter). Lege lijst
  met een filter aan: "Geen taken met deze keuze". Getest in de browser met
  nep-database (alle keuzes, zonder datum, keuze blijft op Mijn taken,
  vrijwilliger, 2x2 op 375 px).
  Testversie op de telefoon: alles goed. Samengevoegd (13 december 2026).
  Functie gevaar-mail (M-nummer) opnieuw geplakt in DEV en PROD (13
  december 2026). Deelbaar document
  bijgewerkt (13 december 2026: Een klus oppakken, Gereed, Taaknummer met
  M45, Zoeken, Kiezen wat je ziet).

- Nu of Later, en terugkerende taak zonder project (pakket B: punten 32 en
  25; december 2026; branch pakket-b). Besluiten eigenaar: 32 optie (a),
  nieuwe taak standaard op Later, ook vrijwilligers mogen Nu of Later
  kiezen, Later-taken dichtgeklapt op Mijn taken én Alle taken; 25 optie
  (a), de volgende keer krijgt nooit een project. Eigen keuzes (gemeld):
  bij Later is de datum niet verplicht (nieuwe taak begint zonder datum;
  Nu kiezen vult datum over 2 weken in); taak uit een melding standaard
  Nu; in de database is de standaard Nu (bestaande taken, Excel-sjabloon,
  taak_uit_melding). database/27_later.sql: kolom taken.later (boolean,
  not null, default false); taak_gereed_melden opnieuw (volgende keer
  zonder project, met dezelfde later). Regel "aanmaken: eigen werkgroep"
  (26) laat later vrij, dus geen wijziging. test_27_later.sql (6 tests,
  niet lokaal gedraaid: geen Postgres); test_21 test 1 aangepast (geen
  project meer). Back-up ongewijzigd (select * en
  jsonb_populate_recordset). app.js: formulier "Wanneer? (Nu = heeft prioriteit, Later = als er
  tijd is)" Nu/Later voor iedereen, datumlabel "(niet verplicht)" bij
  Later; taakNaarRij, haalTakenOp (later), wijzigTaak (Ongedaan maken zet
  later terug), maakTaakUitMelding (later in de update achteraf);
  toonLijst: open taken op Nu, daaronder dichtgeklapt "Later (N)"
  (laterOpen, op datum) en "Gereed (N)"; na aanmaken op Later klapt Later
  open. HANDLEIDING.md (Zelf een taak maken stap 4, zin onder Gereed,
  bestuur: Nu of Later? en project bij herhaling; ook in het deelbare
  document zetten), BEHEER.md ("Nu of Later", Terugkerende taken),
  DATABASE.md, database/LEESMIJ.md. Getest in de browser met
  nep-database (375 px: vrijwilliger Later dicht/open, formulier standaard
  Later zonder datum, Nu vult datum, opslaan op Later; bestuur Wijzigen
  Later -> Nu en Ongedaan maken, Maak taak standaard Nu). VOLGORDE: 27 +
  test_27 (en test_21) in DEV, testversie op de telefoon, 27 in PROD, dan
  pas samenvoegen (de app vraagt de kolom later op). 27 + test_27 en
  test_21 in DEV: alles goed (13 december 2026). Testversie op de
  telefoon: alles goed. 27 in PROD uitgevoerd. Samengevoegd (13
  december 2026). Deelbaar document bijgewerkt (13 december 2026: Zelf
  een taak maken stap 4, zin over Later onder Gereed).

- E-mailadressen kopiëren (later-lijst 35, december 2026; branch
  email-lijst). Besluit eigenaar: knop in het beheerscherm in plaats van
  mail vanuit de app; kiezen uit Iedereen of één werkgroep.
  database/28_email_lijst.sql: email_lijst(werkgroep_id) (security
  definer, alleen is_beheerder, adressen uit auth.users van actieve
  gebruikers, kleine letters, zonder dubbele, op alfabet) en test_28 (5
  tests, niet lokaal gedraaid: geen Postgres). beheer.js: onderaan
  Gebruikers "Mail aan iedereen" (maakEmailLijstDeel, keuzelijst Aan wie?,
  knop "📋 E-mailadressen kopiëren", kopieerEmailAdressen: klembord met
  "; ", melding "N adressen gekopieerd. Plak ze in BCC, niet in Aan.";
  weigert het klembord, dan een tekstvak). Niets bewaard. BEHEER.md,
  database/LEESMIJ.md. Getest in de browser met nep-database (375 px:
  iedereen, één werkgroep, lege werkgroep, klembord geweigerd).
  VOLGORDE: 28 + test_28 in DEV, testversie, 28 in PROD, dan samenvoegen.
  28 + test_28 in DEV: alles goed. Testversie: goed (na een storing bij
  GitHub Pages waarbij bestanden leeg aankwamen; opnieuw neerzetten hielp).
  28 in PROD uitgevoerd. Samengevoegd (13 december 2026). Publicatie
  van main mislukte drie keer (storing bij GitHub Pages); op 14 december
  2026 opnieuw gestart via Actions > Re-run all jobs: live en
  gecontroleerd (knop aanwezig, geen lege bestanden). Klaar.

- Vrijwilligers zien alle taken en externe partijen (later-lijst 22 en 10,
  december 2026; branch externen, gemaakt vanaf email-lijst, dus eerst die
  samenvoegen). Besluiten eigenaar: vrijwilligers zien de hele taak.
  Eerste ontwerp (tabel externe_partijen, taak "voor een partij",
  "Iedereen van Frion") is vóór DEV vervangen door een eenvoudiger
  ontwerp (besluit eigenaar 14 december 2026): een externe partij is een
  gewone werkgroep; rol extern = ziet alleen de taken van de eigen
  werkgroep(en) en op eigen naam, en mag verder precies hetzelfde als een
  vrijwilliger (ook zelf een taak maken); vrijwilligers zien de taken van
  Frion wel maar pakken ze niet op (niet hun werkgroep); geen vinkje
  "extern" bij een werkgroep. database/29_externen.sql (opnieuw
  geschreven): rol extern in gebruikers_rol_check, regel
  extern_geen_vinkjes, is_extern(), zien-regel taken "iedereen,
  externen alleen eigen werkgroep" (not is_extern of toegewezen aan jou
  of eigen werkgroep), gebruikers_weergave (externe: zichzelf, bestuur,
  collega's uit dezelfde werkgroep, en wie bij een eigen taak staat),
  gebruiker_wijzigen (zelfde 7 parameters, rol extern mag, vinkjes uit bij
  extern, jezelf niet extern). Oppakken, gereed melden, taak maken:
  ongewijzigd (kijken al naar mijn_werkgroepen). Geen nieuwe tabel,
  back-up blijft versie 3. test_29 (14 tests, niet lokaal gedraaid: geen
  Postgres). Edge Function beheer: rol extern mag bij toevoegen, vinkjes
  uit. beheer.js: rol Extern (niet voor jezelf) met uitleg, vragen
  Beheerder en Mail bij gevaar verborgen bij extern. app.js: isExtern;
  Alle taken voor vrijwilligers "Mijn werkgroepen" (standaard), Alle
  werkgroepen en elke werkgroep; externe alleen Alles en de eigen
  werkgroep(en); magZelfOppakken kijkt naar toegewezenAanId; externen zien
  niet wie een melding deed. DATABASE.md, BEHEER.md (Externe partijen),
  HANDLEIDING.md (Wie ziet wat?, privacy, bestuur: Taak voor een externe
  partij), database/LEESMIJ.md. VOLGORDE: 29 + test_29 in DEV, functie
  beheer in DEV plakken, testversie, 29 in PROD, functie beheer in PROD
  plakken, dan samenvoegen. Deelbaar document: "Wie ziet wat?" en
  privacy bijwerken. Getest in de browser met nep-database (375 px:
  externe ziet alleen Frion en eigen taken, Ik doe dit, formulier alleen
  Frion, geen melder; vrijwilliger ziet Frion zonder Ik doe dit;
  beheerformulier Extern zonder vinkjes). 29 + test_29 in DEV: alles
  goed. Functie beheer in DEV geplakt. Testversie op de telefoon
  (vrijwilliger ziet alle werkgroepen, externe in werkgroep Frion): alles
  goed (14 december 2026). 29 in PROD uitgevoerd, functie beheer in PROD
  geplakt. Samengevoegd (14 december 2026). Deelbaar document bijgewerkt
  (Wie ziet wat?, privacy: voornaam en externe partijen, datum). Geen
  mail aan de testers: de veranderingen wijzen zich vanzelf (besluit
  eigenaar 14 december 2026). Klaar.

- Veld "Letter(s) van de achternaam" duidelijker (later-lijst 48, december
  2026; branch letter-veld). beheer.js: kopje "Eerste letter(s) van de
  achternaam (niet de hele achternaam)", vakje maxLength 3, foutzinnen
  noemen het veld (foutmelding blijft onderaan, zoals bij de andere
  velden; besluit eigenaar). BEHEER.md bijgewerkt. Geen databasewijziging.
  Getest in de browser met nep-database (375 px: kopje op twee regels,
  "Pietersen" wordt "Pie", leeg vakje geeft de nieuwe foutzin). Samengevoegd
  zonder testversie (besluit eigenaar: klein, alleen beheerscherm; 19
  december 2026). Klaar.

- Meldingen en taken, kleine punten (later-lijst 41, 42, 43 uit pakket J
  en 44 uit pakket G; december 2026; branch meldingen-projecten). Geen
  databasewijziging.
  41: op Meldingen staan Gereed en Geen actie nodig dichtgeklapt onderaan,
  elk onder een eigen kopje "Gereed (N)" en "Geen actie nodig (N)" (eigen
  wens; maakAfgehandeldDeel(status, lijst), afgehandeldOpen per status;
  nieuwste eerst; zoeken klapt open; geen open meldingen = "Er staan geen
  meldingen open."). 42: reden verplicht bij Laten vervallen (besluit eigenaar 19
  december 2026, draait "niet verplicht" om; alleen in de app gecontroleerd,
  taak_laten_vervallen accepteert nog null). 43: op het meldingenkaartje
  knop "➜ Bekijk taak T17: titel" (openTaakOpAlleTaken: Werkgroep = die van
  de taak of Alles, Project/Plek/Datum/zoekvak leeg, Later/Gereed/Vervallen
  open, kaartje groot, in beeld en opgelicht); op het taakkaartje "➜ Bekijk
  melding M45" als de melding in je lijst staat (openMeldingOpScherm, ook
  gebruikt door de link uit de gevaar-mail: filters uit, juiste kopje open).
  maakLinkKnop (.link-knop, 48 px hoog, onderstreept), zetKaartInBeeld;
  kaartjes hebben data-taak. Regel "Melding M45 van …" staat nu ook bij een
  melding zonder foto. 44: naast "Project afronden" de knop "Naam wijzigen"
  (besluit eigenaar: knop, niet tikken op de naam; maakProjectAfrondKnop
  geeft nu een rij met twee knoppen, of het tekstvak met Annuleren/Opslaan
  als projectNaamBezig; wijzigProjectNaam: update in projecten, regels uit
  19, dubbele naam ook met andere hoofdletters geweigerd, Ongedaan maken =
  oude naam; menutik sluit het tekstvak). HANDLEIDING.md (Wat gebeurt er
  met je melding?, Niet meer nodig?, Meldingen afhandelen, Tikfout in de
  naam?), BEHEER.md (Laten vervallen). Getest in de browser met
  nep-database (375 px: Gereed en Geen actie nodig apart dicht/open,
  zoeken, Bekijk taak met filters aan, terug naar melding, afgehandelde
  melding, reden leeg geweigerd en met reden verstuurd, vrijwilliger zonder
  knop bij andermans melding; naam wijzigen, Ongedaan maken, dubbele en
  lege naam). Samengevoegd zonder testversie (besluit eigenaar, 19
  december 2026). Deelbaar document bijgewerkt (alinea over Gereed/Geen
  actie nodig en Bekijk taak onder "Wat gebeurt er met je melding?").

- Versienummer en "Wat is er nieuw" (eigen wens, 19 december 2026; branch
  versie). Besluit eigenaar: versie = datum van samenvoegen naar main.
  app.js: APP_VERSIE bovenaan; index.html: p#hulp-versie boven de knoppen
  van het Hulp-venster; hulp.js vult "Versie … · Wat er nieuw is, staat
  onder Hele handleiding." (bij Hele handleiding alleen het nummer);
  stijl.css .hulp-versie. HANDLEIDING.md: "## Wat is er nieuw" vóór
  Privacy, versies 12, 13, 14 en 19 december 2026 (uit de samenvoegingen
  in GitHub), en bij "Vragen of iets werkt niet?" de versie noemen.
  BEHEER.md: "Versienummer en Wat is er nieuw". Geen databasewijziging.
  Getest in de browser (375 px: nummer onderaan Hulp, Hele handleiding
  met Wat is er nieuw, vrijwilliger zonder bestuursdeel, uitleg-commentaar
  niet zichtbaar). Samengevoegd zonder testversie (besluit eigenaar, 19
  december 2026). Deelbaar document: Wat is er nieuw (zonder
  bestuur/beheer) en de zin over de versie bij Vragen.

- Overzicht klikbaar (later-lijst 46, pakket K, december 2026; branch
  overzicht-klikbaar). Besluit (advies, door eigenaar overgenomen):
  alleen de tabel "Taken nu en de komende 30 dagen" (ook de regel
  Totaal); getallen > 0 zijn knoppen (.overzicht-getal-knop, 44 px);
  uitgezette werkgroepen niet. rapportage.js: maakOverzichtTabel en
  maakTabelRegel kregen bijTik/tik, openTakenVanuitOverzicht zet de
  keuzes (zoekvak, Project en Plek leeg, Later open) en opent Alle taken.
  app.js: Datum kreeg "Te laat" (datum voorbij) en "Komende 30 dagen
  (niet te laat)" (vandaag t/m +29, zelfde als binnenkort in
  22_rapportage); nieuwe keuzelijst "Wie" alleen op Alle taken
  (gekozenWie: "", "niemand" of nummer; filterOpWie, maakWieFilter;
  mensen met een taak op het scherm). Ook bedoeld voor punt 45. Geen
  databasewijziging. HANDLEIDING.md (Kiezen wat je ziet; Overzicht).
  Getest in de browser met nep-database (375 px: alle 12 getallen tonen
  evenveel open taken als het getal, filterrij met Wie, persoon kiezen,
  Mijn taken zonder Wie, vrijwilliger zonder Overzicht met Wie).
  Bij de testversie (eigen wens): alle tabellen klikbaar, behalve "Hoe
  snel?" (besluit eigenaar: app zou uren moeten narekenen). Vakjes,
  Projecten (Open, Te laat, Klaar: Project gekozen, Klaar klapt Gereed
  open), Taken in de periode en Meldingen per plek. Periode past niet in
  een keuzelijst: geel balkje boven de lijst (overzichtFilter in app.js:
  scherm, soort gereed/vervallen/gemeld/nieuw, van, tot;
  filterOpOverzicht, maakOverzichtBalk, knop "✕ Weghalen"; weg bij een
  menutik, Bekijk taak/melding). Datum in de periode = datum op de
  telefoon (zelfde als Nederlandse tijd in de database). rapportage.js:
  maakGetalKnop, maakOverzichtVakje(…, tik), bijTik krijgt de hele regel,
  "5 van 8" klikbaar via klaar_aantal, openMeldingenVanuitOverzicht.
  Getest in de browser met nep-database (alle 32 getallen tonen evenveel
  taken/meldingen, gereed buiten de periode valt weg, Weghalen, menutik).
  Eerste deel getest op de testversie; uitbreiding samengevoegd zonder
  nieuwe testversie (besluit eigenaar, 21 december 2026). Versie 21
  december 2026. Deelbaar document: Kiezen wat je ziet (Te laat, Wie) en
  Wat is er nieuw.

- Afdrukken (later-lijst 45, pakket K, december 2026; branch afdrukken).
  Feedback bestuurslid: "Meldingen, taken en lijsten moeten kunnen worden
  geprint (fysiek of PDF)". Besluiten eigenaar 22 december 2026: twee
  stappen, (1) één taak of melding op één A4, (2) een lijst als tabel
  (zonder foto's); knop alleen voor bestuur en coördinator (magAllesZien);
  op het A4'tje alles van de taak of melding, met foto's, plus ruimte voor
  aantekeningen van de uitvoerder.
  Stap 1 gebouwd: nieuw bestand afdrukken.js (in index.html,
  APP_BESTANDEN en VERSIE_BESTANDEN): maakAfdrukKnop ("🖨 Afdrukken",
  .link-knop, onderaan het grote taakkaartje en het meldingenkaartje),
  drukTaakAf en drukMeldingAf bouwen section#afdruk (kopregel, titel,
  gegevens als dl, omschrijving/toelichting/opmerking, foto's naast
  elkaar met bijschrift, vak "Aantekeningen van de uitvoerder" met lijntjes
  en "Gedaan op / Door", voetregel met printdatum en "Lever dit formulier
  in bij de coördinator onderhoud als de klus klaar is" (besluit eigenaar
  22 december 2026; eerst "Gooi dit papier weg"));
  toonAfdruk zet body.afdruk-bezig, wacht hooguit 5 s op de foto's, dan
  window.print(); afterprint ruimt op. Foto's via geldigeFotoLink; zonder
  link "Foto niet beschikbaar (geen bereik)". stijl.css "AFDRUKKEN":
  @page A4 met 12 mm rand, #afdruk 186 x 250 mm (flex, overflow hidden;
  op het scherm onzichtbaar buiten beeld om te meten). Foto's 80/65/50 mm
  hoog bij 1/2/3 foto's. Aantekeningen: kopje, 10 lijntjes van 8 mm
  (div.afdruk-lijn; krimpt tot minstens 3) en "Gedaan op", samen één
  omlijnd vak. Past het niet (scrollHeight > clientHeight), dan zet
  toonAfdruk data-krap 1..5: foto's 45/35/25 mm, 10pt, als laatste geen
  lijntjes. Paginanummers: niet zelf (browser, Kop- en voetteksten).
  hulp.js: kopje "Een taak of melding afdrukken" bij Mijn taken, Alle
  taken en Meldingen (bestuur). HANDLEIDING.md (bestuursdeel) en
  BEHEER.md. Geen databasewijziging. Testversie (eerste ronde): afdruk
  ging naar 2 pagina's (voetregel op pagina 2) door de gele strook
  "TESTVERSIE" (body::before) plus kop- en voetteksten; zonder foto was het
  vak voor aantekeningen te groot. Opgelost (strook niet op papier, 250 mm,
  hooguit 10 regels, meten en verkleinen). Getest met Edge headless naar
  PDF, met kop- en voetteksten en strook aan (taak met 3 foto's; lege taak;
  foto zonder link; gevaarlijke melding; heel lange omschrijving met 2 en
  met 3 foto's): telkens één A4 met voetregel. Nog niet getest: afdrukken
  vanaf de telefoon (iPhone-app op het beginscherm kan window.print
  beperken; vooral bedoeld voor de computer). Samengevoegd (22 december
  2026). Versie 22 december 2026. Deelbaar document: alleen de datum
  (afdrukken is alleen voor het bestuur). Stap 1 klaar.
  Stap 2 gebouwd (branch afdrukken-lijst; besluiten eigenaar 22 december
  2026, alle drie volgens advies): knop "🖨 Lijst afdrukken" onderaan
  Alle taken en Meldingen (maakLijstAfdrukKnop, alleen magAllesZien en
  alleen als er iets in de lijst staat), niet op Mijn taken. Afdruk = de
  lijst op het scherm na alle keuzes en het zoekwoord. Taken: kopjes Nu en
  Later, Gereed en Vervallen alleen als open (of zoeken; net gereed
  gemelde ook); kolommen Nr, Taak, Plek, Werkgroep (weg bij één gekozen
  werkgroep), Wie, Uiterlijk klaar (met ⚠ te laat), lege kolom "Klaar ✓ /
  opmerking". Geen kolom Nu/Later (eigen keuze, gemeld: de kopjes zeggen
  dat al). Meldingen: Open, Gereed en Geen actie nodig alleen als open;
  kolommen Nr, Gemeld op, Plek, Gevaarlijk, Toelichting, Gemeld door,
  Status, Taak. Bovenaan printdatum en "Gekozen: …" (afdrukKeuzesTaken,
  afdrukKeuzesMeldingen, ook het gele balkje uit het Overzicht), onderaan
  de zin over inleveren. section#afdruk-lijst, op het scherm display none;
  A4 dwars via een tijdelijk style-element met @page (toonLijstAfdruk;
  ruimAfdrukOp haalt het weg), thead herhaalt op elke bladzijde, regels
  niet doormidden. HANDLEIDING.md: kopje heet nu "Afdrukken" (hulp.js
  aangepast), BEHEER.md idem. Geen databasewijziging. Getest met Edge
  headless naar PDF (45 taken: 3 bladzijden dwars met kopjes;
  met keuzes: 1 bladzijde zonder kolom Werkgroep; 20 meldingen met
  Gereed open: 2 bladzijden); stap 1 nog staand op één A4. Samengevoegd
  (22 december 2026; versie blijft 22 december 2026, regel erbij in Wat
  is er nieuw). Deelbaar document: niets nieuw voor vrijwilligers, datum
  stond al op 22 december. Later-lijst 45 klaar.

- Kleine meldingenkaartjes (later-lijst 52, pakket J, eigen wens: "we
  moeten veel scrollen", december 2026; branch meldingen-klein). Besluiten
  eigenaar 22 december 2026 (alle drie volgens advies): zelfde opzet als
  Alle taken; klein kaartje = titel "M45: Stal ▸" als knop, regel "datum ·
  melder · status", begin van de toelichting op één regel (.kaart-kort,
  met …), "⚠ Gevaarlijk"; voor iedereen; ook Nieuw-meldingen klein (Maak
  taak = één tik extra). app.js "KLEINE MELDINGENKAARTJES": openMeldingen,
  maakKaartVoorMeldingen, maakKleinMeldingKaartje; maakMeldingKaart(melding,
  inklapbaar) met titel ▾ die weer klein maakt; maakKaartKop krijgt nu de
  titeltekst (gedeeld met taken). Groot open na versturen, via Bekijk
  melding en de link uit de gevaar-mail (openMeldingOpScherm); menutik =
  alles weer klein. Geen databasewijziging. HANDLEIDING.md (Wat gebeurt er
  met je melding?, Meldingen afhandelen). Getest in de browser met
  nep-database (375 px: bestuur klein/open/dicht, Geen actie nodig in open
  kaartje, menutik, Bekijk melding vanaf T5; vrijwilliger met Geen actie
  nodig open). Samengevoegd (22 december 2026; versie blijft 22 december
  2026, regel erbij in Wat is er nieuw). Deelbaar document: Wat gebeurt er
  met je melding? en Wat is er nieuw (Versie 22 december 2026).

- Handleiding per rol (later-lijst 39, pakket I, december 2026; branch
  handleiding-per-rol). Besluiten eigenaar 23 december 2026: bestuur en
  coördinator één deel; alles alleen in de app via Hulp; het deelbare
  Claude-document wordt niet meer bijgehouden. HANDLEIDING.md: nieuw "Voor
  de beheerder" (mensen, laten stoppen, mail aan iedereen, werkgroepen en
  plekken, externe partij, back-up; geen techniek, dat blijft in
  BEHEER.md) en "Voor externe partijen"; "Wie ziet wat?" is een eigen
  kopje (niet voor externen). hulp.js: HULP_DELEN (kopje + wie het ziet,
  ook bij Hele handleiding), HULP_VOOR_BEHEERDER per knop in het
  beheerscherm (beheerTab), HULP_ALTIJD is nu een lijst; plakVetAanElkaar:
  vette tekst over twee regels werd fout getoond (bestond al). Bestuur én
  beheerder = beide delen. "Wat is er nieuw" wordt niet per rol gefilterd
  (er staat (bestuur) of (beheer) achter). Geen databasewijziging. Getest in
  de browser met nep-database (375 px: vrijwilliger, extern, bestuur,
  vrijwilliger+beheerder, bestuur+beheerder; per scherm en Hele
  handleiding). Samengevoegd zonder testversie (besluit eigenaar,
  23 december 2026). Versie 23 december 2026. Klaar.

- Weekmail (pakket E, ontwerp in de later-lijst; december 2026; branch
  weekmail). Stap 1 gebouwd: vinkje "Krijgt weekmail".
  database/30_weekmail.sql: kolom gebruikers.krijgt_weekmail (not null,
  default true); trigger weekmail_standaard (before insert, leeg -> ja,
  zodat een back-up van vóór dit bestand teruggezet kan worden);
  gebruiker_wijzigen opnieuw met achtste parameter krijgt_wekelijkse_mail
  (default null = laten zoals het was, dus een oudere app blijft werken;
  de versie met 7 parameters is weg). Stoppen verandert het vinkje niet.
  test_30 (8 tests, niet lokaal gedraaid: geen Postgres). Edge Function
  beheer: toevoegen neemt krijgtWeekmail mee. beheer.js: keuze "Krijgt
  weekmail?" (standaard Ja, ook bij Extern), kaartje toont alleen "✉
  Krijgt geen weekmail" als het uit staat. BEHEER.md, DATABASE.md,
  LEESMIJ.md. Getest in de browser met nep-database (375 px: uitzetten,
  Ongedaan maken, extern, toevoegen met Nee). Volgorde in het formulier
  (wens eigenaar): rol, beheerder, werkgroepen, weekmail, mail bij gevaar
  (bij alle vragen staat Nee vooraan, ook Welkomstmail). Er gaat nog geen mail weg.
  VOLGORDE: 30 + test_30 in DEV, functie beheer in DEV plakken,
  testversie; PROD pas na stap 3 (30, 31, functies beheer en weekmail, dan samenvoegen).
  Stap 1 goedgekeurd op de testversie (eigenaar). Stap 2 gebouwd: de mail
  zelf, alleen als proefmail. database/31_weekmail_inhoud.sql: kolommen
  taken.overgedragen_van/_op (mogen leeg, dus oude back-ups goed) met
  trigger taak_overdracht (alleen als iemand anders de taak weghaalt;
  Ongedaan maken binnen een minuut wist het; alleen de laatste keer);
  weekmail_naam (gebruikers_weergave is leeg zonder ingelogde persoon),
  weekmail_taak en weekmail_gegevens(persoon, dagen default 7), alleen
  service_role. test_31 (14 tests). Edge Function weekmail (nieuw, Verify
  JWT uit, controleert zelf is_beheerder): actie proef, mail altijd naar
  het adres van de vrager; maakDelen -> tekst en HTML uit één lijst.
  beheer.js: "Weekmail bekijken" onderaan Gebruikers (Weekmail van …,
  Proefmail naar mezelf); roepBeheerFunctieAan kreeg parameter functie.
  Eigen keuzes: eigen meldingen met een taak staan alleen bij "Jouw
  meldingen"; omschrijving hooguit 200 tekens. Getest: SQL 01 t/m 31 en de
  tests in een echte Postgres in de browser (PGlite, met nagebootste
  auth/storage): 30 en 31 goed; de mail gemaakt met die gegevens (vol,
  leeg, extern); knop met nep-database. Bij die ronde: test_03 geeft 4x
  FOUT omdat hij nog de oude regel verwacht (vrijwilligers zien sinds 29
  alle taken); niet aangepast. Versturen via Brevo nog niet getest.
  Gevonden (opgelost in 33, zie onder): gevaar-mail zegt altijd "Gemeld door:
  iemand", want gebruikers_weergave is leeg voor de Edge Function.
  Gevonden (opgelost in 33, zie onder): een back-up van vóór 27_later.sql (13
  december 2026) is niet terug te zetten (bevestigd in de test), want taken.later mag niet leeg
  zijn. Nieuwere back-ups hebben hier geen last van. Zelfde oplossing
  mogelijk als bij krijgt_weekmail (trigger bij insert).
  Stap 2 goedgekeurd (proefmail in DEV, eigenaar 23 december 2026).
  Stap 3 gebouwd: afmelden en automatisch versturen.
  database/32_weekmail_versturen.sql: tabel weekmail_verzending (code,
  laatste_week; geen toegang via de app, niet in de back-up);
  weekmail_voorkeur(code, wil_weekmail) ook voor anon; weekmail_code,
  weekmail_ronde(geheim), weekmail_begin (zet de week vast vóór het
  versturen, dus nooit twee), weekmail_mislukt, alleen service_role;
  start_weekmail(nu_meteen) controleert zelf donderdag 8-12 uur Nederlandse
  tijd (pg_cron kent geen zomertijd). weekmail_adres (afgeleid van
  gevaar_mail_adres) en weekmail_geheim in app_instellingen, door het bestand
  zelf ingevuld. test_32 (12 tests). Edge Function weekmail: actie "ronde"
  (EdgeRuntime.waitUntil, één voor één, fout bij één persoon houdt de rest
  niet tegen); afmeldlink onderaan de mail, in een proefmail die van de
  beheerder zelf. afmelden.html: los van app.js, code achter # (gaat niet mee
  naar GitHub), knop Afmelden en daarna Ongedaan maken; niet in
  APP_BESTANDEN (heeft toch bereik nodig). HANDLEIDING.md (Handig om te
  weten, beheerder, privacy, Wat is er nieuw onder 23 december), BEHEER.md
  (Weekmail), DATABASE.md, LEESMIJ.md. Getest in PGlite (32 twee keer,
  test_31 en test_32) en de functie zelf met nagebootste Brevo (ronde, twee
  keer, mislukt en opnieuw, verbinding weg, zonder geheim, proefmail);
  afmeldpagina in de browser (375 px, geen bereik, foute code). Nog niet
  getest: pg_net, pg_cron en de link vanuit een echte mail.
  VOLGORDE: DEV: 32 + test_32, functie weekmail opnieuw plakken, testversie,
  start_weekmail(true), afmelden vanuit de mail. PROD: 30, 31, 32, functies
  beheer (opnieuw) en weekmail (nieuw, Verify JWT uit), samenvoegen (datum
  APP_VERSIE en Wat is er nieuw nakijken), en pas daarna pg_cron aan en
  cron.schedule.
  Stap 3 in DEV getest door de eigenaar: goed (23 december 2026). 32 staat
  al in PROD (per ongeluk vóór 30 en 31; geeft geen problemen, want hij
  gebruikt die pas bij het versturen).
  Twee oudere fouten opgelost: database/33_oude_fouten.sql (trigger
  later_standaard op taken: leeg -> Nu; weekmail_naam ook voor
  service_role) en test_33 (4 tests); functie gevaar-mail zoekt de naam
  met rpc weekmail_naam (lukt dat niet: mail toch weg, met "iemand").
  BEHEER.md: stappenplan terugzetten zei nog 01 t/m 20, nu 33, en noemt de
  functie weekmail. Getest in PGlite (herstel_backup met een oude back-up
  van versie 1 en 3: vóór 33 mislukt, erna goed; test_21, 25, 27, 30
  t/m 33) en de functie met nagebootste database en Brevo.
  VOLGORDE: DEV: 33 + test_33, functie gevaar-mail plakken, gevaarlijke
  melding doen. PROD: 30, 31, 33, functies beheer, gevaar-mail en weekmail,
  samenvoegen, dan pg_cron.
  Alles in DEV goed. In PROD uitgevoerd en geplakt (eigenaar, 23 december
  2026): SQL 30 t/m 33, functies beheer, gevaar-mail en weekmail.
  Samengevoegd met main (23 december 2026). Supabase heeft bij een functie
  geen tabblad Details meer, maar Overview, Logs, Code en Settings;
  BEHEER.md aangepast. Automatisch versturen
  staat AAN in PROD (eigenaar, 24 december 2026 's avonds: pg_cron en
  cron.schedule; cron.job toont weekmail, active = true). Eerste weekmail:
  donderdag 31 december 2026 rond 8 uur. Dan nakijken: Edge Functions >
  weekmail > Logs ("N van N verstuurd").

- Pakket L, kleine verbeteringen (later-lijst 54 en 56, feedback bestuurslid,
  23 december 2026; branch pakket-l). Geen databasewijziging.
  56: stijl.css: html, body { overscroll-behavior-y: contain; }, zodat omlaag
  trekken bovenaan op Android de pagina niet meer ververst (de app startte dan
  opnieuw en het formulier was leeg). Verversen kan met een tik in het menu.
  54: maakPlekFilter begint met plekNamen (alle actieve plekken), plus
  uitgezette plekken die op het scherm voorkomen; maakProjectFilter begint met
  alle lopende projecten, plus afgeronde die op het scherm voorkomen. Een
  externe ziet alleen projecten van de eigen taken (eigen keuze, gemeld).
  Gevolg: het bestuur kan ook een project zonder taken kiezen en afronden of
  de naam wijzigen. HANDLEIDING.md (Kiezen wat je ziet, Wat is er nieuw).
  Getest in de browser met nep-database (375 px: Mijn taken, Alle taken en
  Meldingen, nieuwe plek, uitgezette plek met en zonder taken, leeg project,
  extern). Het gebaar zelf is op een computer niet te testen. Testversie door
  eigenaar goedgekeurd; samengevoegd (23 december 2026). Punt 56
  bevestigd (24 december 2026): het formulier werkt nu goed. De ingevulde tekst
  tijdelijk op het toestel bewaren is dus niet nodig. Pakket L is klaar.

- Vanuit de weekmail naar een taak of melding (later-lijst 53, pakket E, 24
  december 2026; branch weekmail-links). Besluit eigenaar: met een zin over de
  iPhone onderaan de mail (een link kan daar geen app op het beginscherm openen;
  dat bepaalt Apple. Getest door de eigenaar, 24 december 2026: de link opent
  in Safari, dus de zin blijft). Edge Function weekmail: de titel van
  elke taak en melding is een link (maakAppLink: APP_ADRES + ?taak=17 of
  ?melding=45; ongeldig adres = mail zonder links), ook in de tekstversie; de
  regels voor het bestuur niet (aantallen). app.js: taakUitLink en
  toonTaakUitLink (Alle taken, kaartje open via openTaakOpAlleTaken). Het nummer
  blijft in de adresbalk tot je bent ingelogd (startApp haalt het weg): laadt de
  telefoon de pagina opnieuw terwijl je de code zoekt, dan weet de app het nog.
  Geldt ook voor de link uit de gevaar-mail. HANDLEIDING.md, BEHEER.md. Geen
  databasewijziging. Getest in de browser met nep-database (375 px: Nu, Later,
  gereed, vervallen, extern, onbekend nummer, meldingen; nummer blijft op het
  inlogscherm) en de mailopmaak met verzonnen gegevens. Testversie en
  proefmail door eigenaar goedgekeurd; samengevoegd (24 december 2026). Versie 24
  december 2026. Functie weekmail in PROD geplakt; links in de proefmail werken
  (eigenaar, 24 december 2026). Android getest
  (teruggemeld 30 december 2026): de link opent in de app. De zin over de iPhone
  onderaan de mail klopt dus en blijft zoals hij is.
  Volglinks: Brevo vervangt alle links door sendibt3.com (gezien in PROD, 24
  december 2026). Uitzetten kan alleen bij Enterprise; de eigenaar heeft
  Anonymous email tracking aangezet (24 december 2026; DEV en PROD hebben
  samen één Brevo-account). Zin in de privacytekst
  (HANDLEIDING.md) en uitleg in BEHEER.md (Weekmail). Advies: niet overstappen
  naar een andere maildienst (bijv. Mailjet), tenzij mensen de links niet
  vertrouwen of mails in de spam komen. LET OP: plak geen links uit een echte
  mail in een chat; de afmeldlink heeft een persoonlijke code.

- Projecten in het beheerscherm (later-lijst 55, pakket G, 24 december 2026;
  branch projecten-beheer). database/34_projecten_beheer.sql: regels op
  projecten voor aanmaken, wijzigen en verwijderen nu is_bestuur of
  is_beheerder; trigger project_afronden: afronden kan pas als alle taken
  gereed of vervallen zijn (besluit eigenaar 24 december 2026; geldt ook voor de
  knop op Mijn taken en Alle taken, tekst afrondenKanNiet in app.js; een taak
  daarna weer openen laat het project afgerond); test_34 (10 tests). beheer-lijsten.js: vijfde knop Projecten
  (toonProjectenLijst; lopend en afgerond, op alfabet, met aantal taken via
  taken(status)), zelfde formulier als werkgroepen en plekken (LIJST_SOORTEN),
  maakProjectKnoppen (afronden, weer openen, verwijderen; met taken staat er
  waarom het niet kan), verwijderProjectBeheer (23503 = er is intussen een taak
  aan gekoppeld; Ongedaan maken maakt het project opnieuw aan, met een nieuw
  nummer). stijl.css: .beheer-tabs drie per rij op de telefoon, vijf vanaf
  640 px. hulp.js en HANDLEIDING.md (Projecten beheren), BEHEER.md, DATABASE.md,
  LEESMIJ.md. De knoppen op Alle taken en in het taakformulier blijven.
  Op het kaartje naast Wijzigen "Taken bekijken" (bekijkProjectTaken, eigen wens): Alle
  taken met dat project en alle werkgroepen; zonder open taken staan Gereed en
  Vervallen open.
  Gevonden op de testversie: een nieuw project stond niet in het taakformulier
  zolang haalTakenOp nog bezig was (of als het op een ander toestel was gemaakt).
  Opgelost: neemLijstenOver (beheer-lijsten.js, ook voor plekken en werkgroepen)
  en verversProjecten (app.js) bij het openen van het taakformulier. Getest in
  PGlite (34 twee keer; test_19, 20, 24, 25 en 34 goed; vóór 34 geweigerd) en in de
  browser met nep-database (375 en 700 px: toevoegen, dubbele naam, wijzigen,
  afronden, weer openen, verwijderen, telkens Ongedaan maken; werkgroepen en
  plekken werken nog). Testversie door
  eigenaar goedgekeurd; 34 in PROD uitgevoerd (controle klopt). Samengevoegd (24
  december 2026; versie blijft 24 december 2026). Klaar.

- Meer taken uit één melding (later-lijst 40, pakket J, 30 december 2026; branch
  meer-taken). Besluiten eigenaar 30 december 2026: hooguit 3 taken; melding pas
  Gereed als alle taken gereed zijn (vervallen telt niet mee); een extra taak kan
  altijd, ook na Gereed (dan weer open). database/35_meer_taken.sql: de eerste
  taak blijft in meldingen.taak, extra taken in de nieuwe kolom
  taken.extra_melding. Bewust ZONDER references: een tweede verwijzing tussen
  taken en meldingen maakt de vraag melding:meldingen(...) van de oude app
  dubbelzinnig en dan laadt die geen taken. Triggers melding_volgende_taak
  (eerste taak weg = extra taak schuift door, dus taak leeg = nog geen enkele
  taak) en melding_weg_taken_los; taken_van_melding (alleen intern);
  melding_status, meldingen_met_status (plus aantal_taken, aantal_gereed),
  overzicht taken_met_melding (security_invoker); taak_uit_melding met achtste
  parameter al_gemaakt (default 0; klopt het aantal niet, dan geweigerd);
  taak_laten_vervallen, taak_vervallen_terug, rapportage_meldingen (reactie =
  eerste taak, opgelost = laatste gereed) en weekmail_gegevens ("1 van 2 taken
  klaar") opnieuw; vrijwilliger mag extra_melding niet zelf vullen. Back-up en
  Edge Functions ongewijzigd. test_35 (18 tests). app.js: takenVanMelding,
  meldingStatusTekst, werkMeldingStatusBij, knop "+ Nog een taak" (titel leeg,
  zin "Bij melding M45 hoort al: …"), taakId en vindTaak weg, koppeling uit
  taken_met_melding in plaats van de embed. afdrukken.js: één regel per taak.
  Getest: PGlite (35 twee keer; test_35 goed; oudere tests vóór en na 35 gelijk;
  back-up terugzetten nieuw en oud) en in de browser met nep-database (375 px).
  Daarna (eigen wens, 30 december 2026): op Meldingen vier groepen: "Nieuw (N)"
  altijd open bovenaan, daaronder dichtgeklapt "Taak loopt (N)" (Taak gemaakt en
  Toegewezen, gevaarlijk eerst), Gereed en Geen actie nodig (meldingGroep,
  maakMeldingGroep, meldingGroepOpen). Na Maak taak klapt Taak loopt open.
  Lijst afdrukken volgt dezelfde groepen.
  DEV: alles goed volgens de eigenaar. 35 in PROD uitgevoerd. Samengevoegd (30
  december 2026). Versie 30 december 2026.

- Vervallen taak weer openen koppelt de melding weer (later-lijst 57, 30 december
  2026; branch weer-koppelen). database/36_weer_koppelen.sql: kolom
  taken.vervallen_melding (zonder references, zie 35), taak_laten_vervallen
  onthoudt de melding, taak_vervallen_terug koppelt hem weer, ook voor de
  werkgroep; melding_id van de app telt alleen bij het bestuur. Blijft los bij
  Geen actie nodig, bij al 3 taken, en bij taken die vóór 36 vervielen. Geen
  wijziging in app.js. test_36 (7 tests). Getest in PGlite (36 twee keer; test_36,
  test_35 en de oudere tests). VOLGORDE: 36 + test_36 in DEV, dan 36 in PROD, dan
  samenvoegen (alleen tekst in de handleidingen).

- Gebruikershandleiding voor de proef met Klussen: HANDLEIDING.md (installeren,
  inloggen met code, taken, melden, handig om te weten). Het deelbare
  Claude-document met dezelfde tekst wordt sinds 23 december 2026 niet meer
  bijgewerkt. Gaat uit van het adres app.parkdestadshoeve.nl en de code uit de
  mail (Brevo) en zegt dat de coördinator een e-mail krijgt bij gevaar: dat
  klopt nu allemaal (november 2026).
- Laptopscherm (feedback bestuur, november 2026): foto's hooguit 60% van de
  schermhoogte (.foto in stijl.css); app hooguit 720 px breed in het midden
  (--app-breedte). Kopbalk en menu in kleur over de hele breedte (bewust),
  inhoud in lijn met de kolom. Telefoon ongewijzigd. Getest op de laptop: goed.
- Knop "Hulp" (later-lijst 16): rechtsboven op elk scherm,
  ook bij het inloggen. hulp.js opent een dialog (venster bovenop, formulier
  blijft staan) met het stuk uit HANDLEIDING.md bij het scherm
  (HULP_PER_SCHERM, HULP_VOOR_BESTUUR alleen voor magAllesZien, altijd
  "Handig om te weten"); knoppen Hele handleiding en Sluiten. Eigen kleine
  omzetting van Markdown (kopjes, vet, lijsten, tabellen; alles via
  textContent). Handleiding: kopjes ### bij Taken en meldingen, nieuw deel
  "Voor het bestuur" (Taken maken en wijzigen, Meldingen afhandelen; ook de
  knop + Nieuwe taak, zie punt 18), alleen in de app, niet in het deelbare
  document. hulp.js en HANDLEIDING.md in APP_BESTANDEN en VERSIE_BESTANDEN;
  geen nieuwe versie laden terwijl de hulp open is. Knoppen bovenin smaller
  (padding 8px) zodat Hulp/Beheer/Uitloggen op 375 px passen. Getest in de
  browser (alle schermen, vrijwilliger ziet geen bestuursdeel, kopie in de
  service worker). Getest op de telefoon via de testversie (alle schermen,
  bestuur en vrijwilliger, formulier blijft staan, vliegtuigstand,
  kopbalk): alles goed. Samengevoegd.
- Testversie-workflow (november 2026): faalde met "No artifacts named
  github-pages" (timingprobleem bij GitHub, ook met v5). Opgelost met twee
  jobs (inpakken, dan publiceren met needs), upload-pages-artifact@v5 en
  deploy-pages@v5. Kopie in testversie/ en in Vrijwilligersapp-test gelijk.
  Let op: de branch typ je in het tekstvak; de keuzelijst "Use workflow
  from" blijft main (die toont alleen branches van Vrijwilligersapp-test).

Besluiten (november 2026):
- Frion valt voorlopig buiten de app (zie later-lijst). Vervangen in december
  2026: externe partijen zijn werkgroepen met rol extern (later-lijst 10).
- Inloggen met een code uit de mail in plaats van een link (iPhone-probleem).
- Alleen vooraf toegevoegde e-mailadressen kunnen inloggen.
- Voorlopig de ingebouwde mail van Supabase; eigen e-maildienst (Brevo) vóór de
  proef met Klussen.
- Foto's: 12 maanden in de app. Wie een melding of taak mag zien, mag ook de foto
  zien. De werkgroep van een taak ziet ook de melding waar die taak uit komt.
- Iemand stopt: account en e-mailadres direct weg; voornaam blijft bij taken en
  meldingen, ook in het archief op SharePoint.
- Plekken hebben twee lagen: plek en onderdeel (bijv. Hummelhoeve > Nestschommel).
  Het onderdeel is niet verplicht bij melden en bij taken.
- Beheerder is geen rol maar een vinkje (is_beheerder); alleen beheerders gebruiken
  het beheerscherm. Advies: twee beheerders.
- Bij een dubbele voornaam toont de app "Piet P." (kolom achternaam_letter).
  Bij een tussenvoegsel 1 tot 3 tekens, bijv. "Piet vdP." (punt blijft; besluit
  november 2026). Veld in het beheerscherm: "Letter(s) van de achternaam", met
  voorbeeld eronder. Getest op de telefoon: goed.
- Hosting: de app-bestanden blijven op GitHub Pages (gratis, automatisch publiceren,
  makkelijk terugdraaien), met het eigen adres app.parkdestadshoeve.nl. Digiworks
  zet alleen de DNS-regels; het hostingpakket daar wordt niet voor de app gebruikt.
  Geen automatische FTP-upload naar Digiworks (dan staat het FTP-wachtwoord van de
  hele website in GitHub). Het adres staat vast vóór de proef met Klussen, omdat
  de geïnstalleerde app en de inlog aan het adres vastzitten.
  Na het omzetten: eigen domein instellen in GitHub (repo) en domein verifiëren
  (organisatie), Site URL en Redirect URLs in Supabase aanpassen, BEHEER.md bijwerken.

- Taken worden niet verwijderd maar "vervallen". Laten vervallen alleen door
  bestuur en coördinator. Vrijwilligers kunnen niet laten vervallen: is een taak
  al gedaan of niet meer nodig, dan melden ze hem gereed met een opmerking.
  Weer openen van een vervallen taak mag wel door de werkgroep.
- Back-up: maandelijks door een beheerder via het beheerscherm, op een computer,
  naar een afgeschermde map op de SharePoint van de stichting (alleen bestuur en
  beheerders; toegang is geregeld). Laatste 3 bewaren. Foto's gaan mee (hele
  database moet herstelbaar zijn), elke maand alle foto's. Geen automatische
  back-up via GitHub (dan databasewachtwoord en persoonsgegevens bij GitHub).

Gebruikstest: geen aparte test vooraf (de test met het bestuur is voor nu genoeg).
In de eerste week van de proef meekijken bij 2–3 vrijwilligers van Klussen.

Besluit van het bestuur (november 2026): de proef is goedgekeurd. Proef van 8
weken met werkgroep Klussen en het bestuur (samen ongeveer 8 mensen). Start op
zaterdag 12 december 2026, de eerstvolgende klusochtend. De verwerkersovereenkomsten
(Supabase, Brevo) regelt de eigenaar van dit project zelf.

Besluit eigenaar (23 december 2026): de app wordt in gebruik genomen; het is geen
proef meer. In HANDLEIDING.md (en dus in Hulp) staat het woord "proef" niet meer;
de rest van de app en de mails noemden het al niet. Waar in dit bestand nog "na de
proef" of "in de proef navragen" staat, lees: na of tijdens het eerste gebruik.

Besluit DEV en PROD (november 2026): er komt een nieuw, schoon Supabase-project
voor echt gebruik (PROD). Het testproject "vrijwilligersapp-test" blijft bestaan
als DEV: nieuwe functies en nieuwe SQL eerst daar uitproberen, daarna pas in PROD.
In PROD alleen de SQL-bestanden 01 t/m 36 (en de sjabloon_-bestanden voor
het invoeren van taken), nooit test_-, voorbeeld_- of
herstel_leegmaken-bestanden. De DEV-versie van de app draait op
https://park-de-stadshoeve.github.io/Vrijwilligersapp-test/ (aparte openbare
repository Vrijwilligersapp-test met alleen een workflow die een branch naar keuze
uit Vrijwilligersapp ophaalt en via GitHub Actions op Pages zet; kopie in
testversie/testversie-neerzetten.yml; geen geheime sleutels). instellingen.js
kiest per adres: app.parkdestadshoeve.nl = PROD, elk ander adres = DEV
(IS_TESTVERSIE). Testversie: paarse balk, gele strook "TESTVERSIE", naam "TEST
Stadshoeve". Wakker houden pingt PROD en DEV (matrix). Werkwijze: branch ->
testversie -> main.

Volgende stappen (vóór 12 december):
1. PROD-project "vrijwilligersapp" (november 2026, organisatie Park de
   Stadshoeve, Londen, Free): KLAAR. pg_net, SQL 01 t/m 17 en gevaar_mail_adres
   gedaan, controle gelijk aan testproject; Edge Functions beheer en
   gevaar-mail met Secrets (eigen Brevo-sleutels voor PROD), inloginstellingen,
   Brevo SMTP en mailtekst gedaan; eigenaar als beheerder (bestuur, Klussen en
   Tuinen) met de hand toegevoegd; instellingen.js PROD_ ingevuld (valkuil:
   adres uit "Data API" heeft /rest/v1/ erachter, dat mag niet). Testproject:
   Site URL en Redirect URLs alleen nog het testadres. Eerste inlog in PROD gaf
   "De app kan niet bij de database": nieuwe Supabase-projecten geven geen
   tabelrechten (GRANT) meer aan authenticated; opgelost met
   database/18_tabelrechten.sql (ook TRUNCATE weg voor authenticated),
   uitgevoerd in test en PROD (37/84), testversie werkt nog. Getest in PROD
   (26 november 2026): inloggen met code, Beheer (gebruikers, werkgroepen,
   plekken nagelopen), gevaarlijke melding met mail en knop naar de app, wakker
   houden (ping PROD en ping DEV groen). Testmelding, foto en
   .emptyFolderPlaceholder (maakt Supabase bij verwijderen in Storage) weg;
   eerste back-up van PROD gemaakt. PROD is klaar.
2. DEV-versie: klaar (25 november 2026). Repository Vrijwilligersapp-test
   aangemaakt, Pages via GitHub Actions, workflow gedraaid met main. Gecontroleerd:
   testadres toont paarse balk en strook, naam TEST Stadshoeve, geen CNAME;
   app.parkdestadshoeve.nl zonder strook; na het omzetten praat de echte app
   met PROD en de testversie met DEV (gecontroleerd in de browser). Testproject:
   Site URL en Redirect URLs alleen het testadres; Secret APP_ADRES naar het
   testadres (gecontroleerd via de Digest, SHA-256 van de waarde).
3. Afzenderadres app@ (gedeelde mailbox): KLAAR (4 december 2026). Afzender
   app@parkdestadshoeve.nl in Brevo, SMTP Settings en Secret AFZENDER_EMAIL,
   in DEV en PROD; afzendernaam overal "Park de Stadshoeve - vrijwilligers
   app" (functies beheer en gevaar-mail opnieuw geplakt in DEV en PROD).
   Onderweg: alle mails "Unverified" in Outlook (dkim d=sendinblue.com,
   dmarc=fail), want Brevo zei "Not authenticated": Brevo eist zijn eigen
   adres in de DMARC-regel. Digiworks heeft _dmarc gezet op "v=DMARC1;
   p=none; rua=mailto:rua@dmarc.brevo.com,mailto:info@parkdestadshoeve.nl";
   Brevo daarna Authenticated (branded subdomain overgeslagen, niet nodig).
   Getest in DEV en PROD (inlogcode, welkomstmail; gevaar-mail in DEV): geen
   "Unverified" meer. Mailbox app@ wordt gelezen door de eigenaar; de
   secretaris krijgt ook toegang.
4. Verwerkersovereenkomsten Supabase en Brevo: KLAAR (27 november 2026). Bij
   beide is de DPA onderdeel van de gebruiksvoorwaarden (Supabase: DPA "forms
   part of" de Terms, acceptatie = ondertekening SCC's; Brevo: Appendix 3 van
   de Terms of Use). Beide accounts staan op naam van de stichting. Opgeslagen
   als PDF op SharePoint (afgeschermde map): Supabase DPA (versie 1 augustus
   2026), subprocessorlijst en Terms; Brevo Terms of Use met DPA (versie 1
   oktober 2025). Microsoft 365 valt onder het bestaande contract; GitHub Pages
   en jsDelivr zien alleen IP-adressen (noemen in de privacytekst). Nog
   aanbevolen, niet nodig voor de start: verwerkingsregister van één pagina en
   een zin in de bestuursnotulen.
5. In PROD: twee beheerders (eigenaar en secretaris), plekken nagelopen,
   bestuur en werkgroep Klussen toegevoegd via het beheerscherm (27 november
   2026); coördinator onderhoud toegewezen en vinkje "Mail bij gevaar" gezet bij
   de ontvangers; verse back-up gemaakt met de echte accounts. Privacytekst
   in HANDLEIDING.md (kopje Privacy; contact info@, dat wordt gelezen), door
   eigenaar goedgekeurd; ook in het deelbare Claude-document gezet.
6. Uitnodiging met handleiding een paar dagen vóór 12 december; op de
   klusochtend helpen met installeren. Eerste week meekijken bij 2–3 mensen.
   Uitnodigingen aan de testers verstuurd (4 december 2026).

Eerder gedaan (voor de proef met Klussen):
0. Alle vijf de functies werken met de database (november 2026).
2. Database en inloggen koppelen. Daarbij:
   - één tabel gebruikers met per persoon een rol en werkgroepen;
   - rechten afdwingen in de database;
   - rechten en bewaartermijnen volgens DATABASE.md;
   - e-mail aan de coördinator bij een gevaarlijke melding (klaar en getest in
     het testproject, november 2026; voor de proef AFZENDER_EMAIL naar app@);
   - beheerscherm voor gebruikers, werkgroepen, plekken en onderdelen (alleen voor
     beheerders); gebruikers klaar en getest (november 2026), werkgroepen en
     plekken klaar en getest (november 2026), onderdelen na de proef;
   - eigen e-maildienst voor de inlogcodes (de ingebouwde mail van Supabase stuurt
     maar 2 berichten per uur en alleen naar beheerders); Brevo klaar en getest
     in het testproject (november 2026); DMARC staat (p=none); voor de proef
     nog een algemeen afzenderadres (app@) in plaats van een eigen adres;
   - voorkomen dat het gratis Supabase-project na een week stilte op pauze gaat
     (klaar en getest, november 2026);
   - maandelijkse back-up (de gratis versie maakt er geen); klaar en getest,
     inclusief terugzetten (november 2026).

## Later-lijst
De nummers blijven altijd hetzelfde (elders staat bijv. "later-lijst 14").
Nieuwe punten krijgen het volgende vrije nummer en komen onder "Nog open".
Is een punt gebouwd, dan verhuist het naar "Gebouwd" met één regel; de
uitleg staat dan in de Stand van zaken.
Pakketjes: elk open punt staat in een pakket (#### Pakket X). Bij ELK nieuw
punt kies je meteen een pakket: het pakket dat dezelfde schermen of
tabellen raakt, of anders een nieuw pakket met de volgende vrije letter.
Zeg de eigenaar in welk pakket het staat en waarom; is een ander pakket
ook logisch, noem dat dan. Letters blijven, net als nummers, altijd
hetzelfde (een gebouwd pakket wordt niet opnieuw gebruikt). Is een pakket
helemaal gebouwd, dan gaat het kopje weg en staat er bij "Nog open" één
zin over (bijv. "Pakket D (huisstijl) is gebouwd").

### Nog open
Ingedeeld in pakketjes: punten die samen gebouwd en in één testronde
getest worden (één branch per pakket). Pakket A (takenlijst), pakket B
(Nu/Later en terugkerende taken), pakket C (menu), pakket D
(huisstijl), pakket I (handleidingen), pakket K (printen en overzichten)
en pakket L (kleine verbeteringen: punt 54 en 56) zijn gebouwd.

#### Pakket E: berichten aan mensen
Weekmail (ontwerp vastgesteld door eigenaar, 23 december 2026;
gebouwd en samengevoegd 23 december 2026, zie Stand van zaken). Eén e-mail per week vervangt losse berichten en dekt
punt 4, 12, 49, 50 en 51. Punt 8 (push bij gevaar) blijft een apart punt.
Besluiten:
- Elke donderdagochtend, aan iedereen die actief is en het vinkje "Krijgt
  weekmail" heeft (standaard aan, ook voor externen). Ook als er niets te
  melden is: dan met die opmerking erin.
- Inhoud, op volgorde: (1) Jouw taken: te laat en komende 2 weken; zonder
  datum kort; plus een regel als jouw taak aan iemand anders is gegeven
  (punt 12). (2) Wie pakt dit op? Alle open taken van niemand, van te laat
  t/m 2 weken vooruit: eigen werkgroepen uitgebreid, andere werkgroepen
  één korte regel per taak; taken zonder datum ook, altijd kort. (3) Jouw
  meldingen: Taak gemaakt, Gereed, Geen actie nodig (met reden) in de
  afgelopen week. (4) Door jou aangemaakt en nu gereed (wie, opmerking).
  (5) Overige gereed gemelde taken van je werkgroepen. (6) Alleen bestuur
  en coördinator: aantal nieuwe meldingen (en de oudste) en aantal taken te
  laat.
- Geen dubbele regels: een gereed gemelde taak staat één keer in de mail
  (eerst 3, dan 4, dan 5); wat je zelf gereed meldde niet. Deel 4 en 5
  hooguit 15 regels, dan "en nog N andere".
- Externen zien niets van andere werkgroepen en niet wie een melding deed
  (zelfde regels als 29_externen.sql). Geen foto's in de mail.
- Afmelden: link onderaan elke mail, zonder inloggen, met een knop om te
  bevestigen (mailprogramma's openen links soms zelf). De beheerder kan
  het vinkje aan- en uitzetten in het beheerscherm. De gevaar-mail staat
  hier los van.
Techniek: Edge Function "weekmail" via Brevo, gestart door pg_cron in
Supabase (niet via GitHub: die zet vaste taken na 60 dagen zonder wijziging
uit). Per persoon per week hooguit één mail. De afmeldpagina is een los
bestand in de app: Supabase toont geen webpagina's vanuit een Edge Function.
Gratis Brevo: 300 mails per dag, samen met de inlogcodes.
Stappen (branch weekmail): (1) vinkje "Krijgt weekmail" in database en
beheerscherm, (2) de mail zelf, met een proefmail aan jezelf in DEV, (3)
afmelden, automatisch versturen op donderdag, handleidingen en PROD.
Nog open in dit pakket:
- **8.** Pushbericht op de telefoon bij een gevaarlijke melding, als extra naast de e-mail
   (niet in plaats van: op de iPhone alleen als de app op het beginscherm staat,
   en minder betrouwbaar dan e-mail). Weer op de lijst gezet (december 2026),
   nadat het eerst vervallen was; WhatsApp en sms (punt 5) blijven vervallen.

#### Pakket F: uitbreiden naar andere werkgroepen en externen (na de proef)
Geen pakket om in één keer te bouwen: per punt een besluit van het
bestuur (deels privacy). Volgorde hangt af van welke werkgroep na
Klussen meedoet.
- **15.** Onderdelen van plekken in de app (bijv. Hummelhoeve > Nestschommel): kiezen bij
    melden en bij taken, tonen op kaartjes, beheren per plek in het beheerscherm.
    De database is er al op voorbereid (tabel onderdelen, kolommen bij taken en
    meldingen), dus later toevoegen kost geen ombouw. Bewust uitgesteld (november
    2026): voor de proef met Klussen weinig nut (vooral handig bij speeltoestellen,
    dus Avontuurlijk spelen), het maakt melden langer, en het bestuur moet de lijst
    met onderdelen bedenken en bijhouden. In de proef letten op meldingen waarbij
    navragen nodig was ("welke schommel?"). Eerder doen als meldingen vaak
    onduidelijk blijken, of als Avontuurlijk spelen direct na Klussen meedoet.
- **17.** Vrijwilligerslijst (eigen wens, november 2026): nieuwe functie waarin
    vrijwilligers elkaars naam, contactgegevens enz. kunnen vinden. Let op: botst
    met "voornaam is genoeg" (AVG). Alleen met toestemming: ieder kiest zelf wat
    zichtbaar is (bijv. telefoonnummer ja/nee). Vooraf privacyafweging en besluit
    van het bestuur.

#### Pakket G: beheer en bewaren
Punt 9 moet af vóór december 2027 (eerste foto's 12 maanden oud);
advies: voorjaar 2027. Punt 20 en 37 pas als er vraag naar is (37 bij voorkeur
samen met of na punt 9: allebei foto's, back-up en bewaren).
- **9.** Exporteren en archiveren van taken en meldingen die meer dan 12 maanden geleden
   zijn afgesloten, met foto's en voornamen, naar SharePoint van de stichting (ter
   naslag), inclusief de opmerking na afloop en de vervallen taken. Daarna uit de app verwijderen. Nodig vóór de eerste foto's 12 maanden
   oud zijn: foto's worden pas verwijderd nadat ze zijn geëxporteerd.
   Ook afgeronde projecten zonder taken in de app weghalen (uit punt 44).
- **20.** Feedback over de app (eigen wens, november 2026): vrijwilligers kunnen in
    de app aan de beheerder laten weten dat iets niet werkt, of een idee voor
    een verbetering doorgeven. Besluiten (eigenaar, november 2026): komt
    binnen als e-mail aan de beheerders (iedereen met is_beheerder; via
    Brevo, zoals de gevaar-mail); een schermafdruk of foto mag mee; de naam
    van de afzender gaat mee; de foto gaat als tijdelijke link mee (niet als
    bijlage), zoals bij taken en meldingen. Let op: vrije tekst en
    schermafdrukken kunnen persoonsgegevens bevatten; in de mail blijft het
    zo lang als de mailbox het bewaart. Voor nu (november 2026): alleen een
    zin in HANDLEIDING.md bij Handig om te weten ("Werkt iets niet of heb je
    een idee? Mail naar info@"). In de proef kijken of dat genoeg is.
- **37.** Meerdere foto's bij een taak of melding (eigen wens, december
    2026). Aanleiding: de papieren checklist van de speeltuincontrole is 3
    A4'tjes, dus 3 foto's. Nu heeft een taak één foto bij gereed melden en
    één foto bij de taak, en een melding één foto; een nieuwe foto vervangt
    de oude. Werk: nieuwe tabel voor foto's (koppeling met taak of melding,
    soort, volgorde) met rechten, storage-regel "fotos: zien" en
    fotos_zonder_koppeling aanpassen, back-up en terugzetten (nieuwe
    BACKUP_VERSIE), schermen (toevoegen, weghalen, bekijken), Ongedaan
    maken, en later het archiveren (punt 9). Let op: de app verkleint foto's
    tot 1280 px; een volle A4 met kleine tekst is dan slecht leesbaar.
    Eventueel een keuze "document" met minder verkleinen (grotere bestanden,
    meer opslag). Voor nu (zonder bouwen): de ingevulde lijst met een
    scan-app als één PDF naar SharePoint, en bij gereed melden een
    opmerking; of drie terugkerende taken (blad 1, 2 en 3). Vervalt
    grotendeels voor de speeltuin als punt 36 (checklist in de app) er komt.

#### Pakket H: speeltuincontrole
Nieuwe, zesde functie (valt buiten de vijf functies bovenaan dit bestand,
dus eerst een besluit van de eigenaar). Groot: nieuwe tabellen, nieuw scherm
en een export. Hangt samen met punt 15 (onderdelen van plekken, pakket F)
en punt 1 (terugkerende taken).
- **36.** Speeltuincontrole met checklist in de app (eigen wens, december
    2026). Nu: maandelijkse controle met een papieren checklist. Wens: de
    vrijwilliger vinkt tijdens de controle in de app af en maakt bij een
    gebrek meteen een melding vanuit de checklist, zodat de koppeling blijft
    tussen constatering, melding, taak en gereedmelding. De ingevulde
    checklist wordt per maand bewaard en is te exporteren (bijv. PDF) om te
    delen met de gemeente of een andere inspectie. Nog bepalen: de punten
    op de checklist (per speeltoestel? dan eerst punt 15, onderdelen), wie
    de controle doet (werkgroep Avontuurlijk spelen?), per punt alleen
    goed/niet goed of ook een toelichting en foto, wie de checklist mag
    aanpassen (beheerscherm), hoe lang de controles bewaard blijven (wettelijk
    logboek speeltoestellen: navragen bij de gemeente welke eisen gelden),
    en hoe de export eruit moet zien. Werk: tabellen voor checklist-punten,
    controles en antwoorden; melding krijgt een koppeling naar het
    checklist-punt; scherm om af te vinken (ook bij slecht bereik); export.
    Mogelijke kleine eerste stap: een terugkerende taak "Speeltuincontrole"
    (elke maand) met de papieren lijst als foto bij gereed melden.

#### Pakket J: meldingen en taken
Suggesties van een bestuurslid (december 2026). Raakt het scherm
Meldingen, het taakformulier en de koppeling melding-taak (tabellen
meldingen en taken, taak_uit_melding, meldingen_met_status). De
punten 40-43 zijn gebouwd; punt 57 is gebouwd op branch weer-koppelen, nog uit te voeren in DEV en
PROD (zie Stand van zaken).
- **57.** Vervallen taak weer openen: ook de melding weer koppelen.

### Gebouwd
Details per punt in de Stand van zaken.
- **1.** Terugkerende taken (wens van het bestuur).
- **2.** Rapportage voor het bestuur (knop "Overzicht"). In de proef navragen
   welke cijfers het bestuur echt gebruikt.
- **7.** Taken verwijderen: gebouwd als "Laten vervallen".
- **11.** Projecten: taken bundelen en filteren op project.
- **13.** Welkomstmail bij toevoegen in het beheerscherm.
- **14.** Opmerking bij gereed melden.
- **16.** Handleiding in de app: gebouwd als knop "Hulp". In de proef letten op
    waar vrijwilligers vastlopen.
- **18.** Knop "+ Nieuwe taak" beter vindbaar. In de proef navragen of het
    bestuur hem vindt.
- **19.** Veel taken tegelijk invoeren: gebouwd als optie (a), SQL-sjabloon en
    Excel-sjabloon voor de SQL Editor.
- **21.** Vrijwilligers maken zelf een taak (eigen werkgroep, op eigen naam of
    op niemands naam).
- **23.** Taaknummer zichtbaar in de app, als "T123: titel".
- **24.** Huisstijl: kleur per tabblad uit het logo (zand voor hulp en beheer), kip in de kopbalk,
    woordlogo op het inlogscherm.
- **31.** Fout: link in de gevaar-mail opende niet de app (Secret APP_ADRES in
    PROD verkeerd; opnieuw gezet, geen codewijziging).
- **29.** Melden en Meldingen samen onder één menuknop "Meldingen", met
    knop "+ Nieuwe melding".
- **33.** Gevaar-mail opent de app op de melding (?melding=123).
- **26.** Gereed gemelde taken grijs en dichtgeklapt onder "Gereed (N)".
- **27.** Zoeken op taaknaam, omschrijving of nummer (ook op Meldingen).
- **28.** Filters met keuzelijsten: Werkgroep, Project, Plek en Datum (taken),
    Plek en Gevaarlijk (meldingen); geen Open/Gereed (Gereed staat onderaan).
- **30.** Kleinere taakkaartjes op Alle taken (tik = open).
- **34.** Meldingnummer zichtbaar in de app, als "M123".
- **6.** Filters op de schermen: gebouwd via punt 27 en 28.
- **32.** Nu of Later bij een taak (Later-taken dichtgeklapt onder "Later (N)").
- **25.** Terugkerende taak: de volgende keer krijgt geen project meer.
- **22.** Vrijwilligers zien alle taken (oppakken alleen bij de eigen werkgroep).
- **10.** Externe partijen (Frion, een klusbedrijf) als werkgroep met rol extern;
    externen zien alleen de taken van hun eigen werkgroep.
- **35.** E-mailadressen kopiëren in het beheerscherm (Iedereen of één werkgroep,
    plakken in BCC). Mail vanuit de app zelf alleen als dit niet genoeg blijkt.
- **48.** Veld "Letter(s) van de achternaam" duidelijker (kopje, hooguit 3
    tekens, foutmelding noemt het veld).
- **41.** Afgehandelde meldingen dichtgeklapt onderaan Meldingen, onder
    "Gereed (N)" en "Geen actie nodig (N)".
- **42.** Reden verplicht bij "Laten vervallen" (alleen in de app).
- **43.** Van een melding naar de taak tikken en terug ("Bekijk taak",
    "Bekijk melding").
- **44.** Projectnaam wijzigen (knop "Naam wijzigen" naast "Project afronden").
- **45.** Afdrukken: één taak of melding op één A4, en een lijst als tabel
    ("Lijst afdrukken" op Alle taken en Meldingen).
- **46.** Overzicht klikbaar: tik op een getal opent Alle taken of Meldingen met
    die keuzes (nieuw: Datum "Te laat" en "Komende 30 dagen (niet te laat)",
    keuzelijst Wie, geel balkje voor een periode); niet bij "Hoe snel?".
- **52.** Kleine meldingenkaartjes op Meldingen (tik = open), net als Alle taken.
- **39.** Handleiding per rol in de app (Hulp): vrijwilliger, bestuur en
    coördinator, beheerder, extern.
- **54.** Alle actieve plekken en lopende projecten in de keuzelijsten Plek en
    Project, ook zonder taken of meldingen.
- **56.** Omlaag trekken ververst de app niet meer op Android (ingevuld
    formulier raakte kwijt).
- **53.** Vanuit de weekmail direct naar een taak of melding (?taak=17,
    ?melding=45).
- **55.** Projecten beheren in het beheerscherm (knop "Projecten"), ook door een
    beheerder zonder bestuursrol.
- **40.** Meer taken uit één melding (hooguit 3; pas Gereed als alle taken gereed
    zijn), en op Meldingen de groepen Nieuw en Taak loopt.
- **4, 12, 49, 50, 51.** Losse berichten over taken en meldingen: gebouwd als één
    weekmail op donderdagochtend. In het gebruik navragen of iemand toch een
    los bericht mist.

### Vervallen
Besloten om niet te bouwen. De nummers worden niet opnieuw gebruikt.
- **5.** WhatsApp of sms bij een gevaarlijke melding (besluit eigenaar
   december 2026: niet doen; push staat als punt 8 in pakket E).
- **3.** Geschiedenis per taak: wie wat wanneer deed (besluit eigenaar
   december 2026: niet doen).
- **47.** Sorteren: zelf de volgorde van een lijst kiezen (besluit eigenaar
   22 december 2026: niet doen; filteren is voldoende).
- **38.** Getal op het app-icoon bij nieuwe taken (besluit eigenaar
   23 december 2026: niet doen).
