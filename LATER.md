# Later-lijst

Ideeën en wensen voor de app. CLAUDE.md en GESCHIEDENIS.md verwijzen hiernaar met
bijv. "later-lijst 36".

De nummers blijven altijd hetzelfde (elders staat bijv. "later-lijst 14").
Nieuwe punten krijgen het volgende vrije nummer en komen onder "Nog open".
Is een punt gebouwd, dan verhuist het naar "Gebouwd" met één regel; de
uitleg staat dan in GESCHIEDENIS.md.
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
en pakket L (kleine verbeteringen: punt 54 en 56) zijn gebouwd. Pakket J (meldingen en
taken: punt 40 t/m 43, 52 en 57) ook.

#### Pakket E: berichten aan mensen
Weekmail (ontwerp vastgesteld door eigenaar, 23 december 2026;
gebouwd en samengevoegd 23 december 2026, zie GESCHIEDENIS.md). Eén e-mail per week vervangt losse berichten en dekt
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
- **64.** Vervallen taken in de weekmail (`specs/weekmail.md`, 30 december 2026). Vervalt een
    taak op jouw naam, dan verdwijnt hij nu stil uit de mail. Een melder hoort het ook niet als
    de taak uit zijn melding vervalt. Idee: één regel met de reden. Raakt SQL en de weekmail.
- **65.** Twee kleine punten in de weekmail (`specs/weekmail.md`, 30 december 2026). (a) "Wie
    pakt dit op?" heeft geen maximum; idee: hooguit 15 regels, dan "en nog N andere". (b) Een
    beheerder zonder bestuursrol ziet via een proefmail van een ander meer dan in de app;
    idee: alleen een proefmail van jezelf, of zo laten en opschrijven.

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
Nieuwe, zesde functie (valt buiten de vijf functies in CLAUDE.md,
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

#### Pakket M: tegelijk werken aan taken
Raakt het taakformulier, Oppakken en de rechten van taken (`specs/taken.md`).
- **58.** Wijzigen kan iemands taak wegnemen (gevonden bij het schrijven van de spec,
    30 december 2026). Heeft het bestuur Wijzigen open en pakt een vrijwilliger de taak
    intussen op, dan zet Opslaan de oude naam of niemand terug, zonder waarschuwing.
    Idee: weigeren als de taak intussen veranderd is, met een duidelijke zin en de
    ingevulde tekst behouden. Meteen meenemen: twee mensen die precies tegelijk op Ik
    doe dit tikken (taak_oppakken zonder "for update").
- **66.** Tegelijk wijzigen op andere plekken (30 december 2026). (a) Twee beheerders wijzigen
    dezelfde persoon: het laatste telt, zonder waarschuwing. (b) Heeft iemand het taakformulier
    open terwijl een ander het project afrondt, dan komt er toch een open taak in het afgeronde
    project. Idee: dezelfde oplossing als bij punt 58.

#### Pakket N: verbeteringen aan het Overzicht
Raakt `rapportage.js` (`specs/overzicht.md`). Geen databasewijziging nodig.
- **59.** Terugkijken naar Vorig jaar en Vorig kwartaal (gevonden bij het schrijven van de
    spec, 30 december 2026): vanaf 1 januari begint Dit jaar opnieuw en kun je het oude jaar
    niet meer zien. Meteen meenemen: na een tik op een getal de lijst verversen, en de
    uitleg bij Komende 30 dagen (vandaag en de 29 dagen erna). Ook: de controlevraag onderaan
    bestand 22 telt bij Gereed en Vervallen één dag meer dan het scherm.

#### Pakket O: afdrukken voor een externe partij
Raakt alleen `afdrukken.js` (`specs/afdrukken.md`). Geen databasewijziging nodig.
- **60.** De naam van de melder niet op het A4'tje van een taak (gevonden bij het schrijven
    van de spec, 30 december 2026). Een externe ziet die naam in de app bewust niet, maar op
    het papier staat "Uit melding M45 van …". Idee: de naam altijd weglaten bij een taak; het
    nummer van de melding is genoeg om hem terug te vinden.
- **67.** Drie kleine punten bij afdrukken (`specs/afdrukken.md`, 30 december 2026). (a) Een
    extreem lange omschrijving valt onderaan het A4'tje weg; idee: een waarschuwing. (b) Staat
    de app langer dan een uur open, dan ontbreken de foto's op papier; idee: vóór het afdrukken
    een nieuwe link ophalen. (c) Afdrukken vanaf de iPhone-app op het beginscherm is nooit
    getest.

#### Pakket P: beheer van gebruikers
Raakt `beheer.js` (`specs/gebruikers-en-rechten.md`). Geen databasewijziging nodig.
- **61.** Drie waarschuwingen of verbeteringen in het beheerscherm (gevonden bij het schrijven
    van de spec, 30 december 2026). (a) Sluit je de app binnen een paar seconden na het
    toevoegen, dan gaat de welkomstmail ongemerkt niet weg. Idee: waarschuwen, of tonen dat hij
    nog niet verstuurd is. (b) Haal je iemand uit een werkgroep, dan houdt hij zijn open taken.
    Idee: zeggen hoeveel het er zijn. (c) Heeft niemand het vinkje e-mail bij gevaar, dan gaat
    er geen mail weg. Idee: een waarschuwing bovenaan Gebruikers.
- **68.** Waarschuwen als je een externe ook in een gewone werkgroep zet
    (`specs/externe-partijen.md`, 30 december 2026). Hij ziet dan ook de taken en namen van die
    werkgroep. Nu staat er alleen uitleg bij de rol Extern.

#### Pakket Q: openen zonder bereik
Raakt `inloggen.js` (`specs/inloggen.md`). Geen databasewijziging nodig. Advies: als eerste
oppakken, want het raakt vrijwilligers buiten op het park.
- **62.** Zonder bereik de app kunnen openen (gevonden bij het schrijven van de spec,
    30 december 2026). Heb je de app langer dan een uur niet gebruikt en is er geen bereik, dan
    blijft er minutenlang "Even geduld" staan, terwijl de lijst wel bewaard is.
    Idee: is er een bewaarde inlog en geen verbinding, dan na een paar seconden de bewaarde
    lijst tonen, met de zin die er al is. Eerst nakijken op een telefoon: app een uur dicht,
    vliegtuigstand aan, openen. Meteen meenemen: is iemand gestopt, dan de bewaarde lijst van
    het toestel halen.
- **69.** Na slecht bereik lukt versturen soms pas na een minuut of twee (`specs/meldingen.md`).
    De oorzaak is niet bekend. Eerst uitzoeken, bij voorkeur samen met punt 62, want het kan
    dezelfde oorzaak hebben.

#### Pakket R: back-up
Raakt `beheer.js` en de Edge Function beheer (`specs/back-up.md`).
- **63.** De datum van de laatste back-up pas opslaan als het bestand klaar is (gevonden bij het
    schrijven van de spec, 30 december 2026). Nu telt een mislukte back-up ook mee en blijft de
    waarschuwing 31 dagen weg. Meteen meenemen: kan de datum niet worden opgehaald, zeg dat dan
    in plaats van "nog geen back-up gemaakt".
- **70.** Zeker weten dat terugzetten werkt (`specs/back-up.md`, 30 december 2026). (a) Een
    automatische test van een geslaagde terugzetting; nu testen we vooral dat het geweigerd
    wordt. (b) Een automatische controle of elke tabel in de back-up zit. (c) Opnieuw een
    volledige hersteltest in DEV, met foto's en inlogaccounts; de laatste was 28 november 2026,
    vóór bestand 21 t/m 36. (d) Foto's die bij het terugzetten mislukken opnieuw kunnen
    proberen; nu moet dat met de hand in Supabase.

#### Pakket S: afschermen voor externen
Raakt de rechten in de database (`specs/externe-partijen.md` en `specs/projecten.md`).
- **71.** Twee dingen die nu alleen de app verbergt, ook in de database afschermen (30 december
    2026): alle projectnamen, en het nummer van wie een melding deed (niet de naam). Alleen wie
    technisch handig is, kan erbij. Tot dan: geen namen of vertrouwelijke zaken in een
    projectnaam.

#### Pakket T: leesbaar en bedienbaar voor iedereen
Raakt `stijl.css`, `hulp.js` en alle schermen (`specs/uiterlijk-en-hulp.md`). Geen
databasewijziging nodig.
- **72.** Drie punten (30 december 2026). (a) De knoppen rechtsboven, de regel waarmee je een
    kaartje opent en de getallen in het Overzicht zijn 44 pixels hoog; de Android-regel is 48.
    (b) De app proberen met een schermlezer (VoiceOver en TalkBack). (c) "Wat is er nieuw" per
    rol tonen; nu ziet iedereen ook de punten voor bestuur en beheer.

### Gebouwd
Details per punt in GESCHIEDENIS.md.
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
- **57.** Vervallen taak weer openen koppelt ook de melding weer.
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
