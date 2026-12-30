# Spec: gebruikers en rechten

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `beheer.js` (gebruikers), `beheer-lijsten.js` (werkgroepen en plekken),
`supabase/functions/beheer/` (inlogaccounts en welkomstmail), `inloggen.js` en `app.js`
(welke knoppen iemand ziet)
**SQL:** 01 (tabellen), 03 en 18 (rechten), 08 (altijd een beheerder), 09 en 28
(e-mailadressen), 10 (stoppen en terugkomen), 16 en 17 (werkgroepen en plekken), 29 (rol
extern, wie ziet welke taak), 30 (nieuwste versie van gebruiker wijzigen)

Hier staat hoe het nu werkt. De volledige rechtentabel staat in DATABASE.md, de handelingen in
BEHEER.md (Beheerscherm) en HANDLEIDING.md (Voor de beheerder), en hoe het zo gekomen is in
GESCHIEDENIS.md. Inloggen, externe partijen en de back-up krijgen een eigen spec. Projecten
staan in `specs/projecten.md`.

## Waar is het voor
Een niet-technische beheerder regelt zelf wie meedoet en wat iemand mag. Niemand ziet of doet
meer dan nodig is, ook niet buiten de knoppen van de app om.

## Hoe het werkt

### Rol, werkgroep en vinkjes
Dat zijn drie losse dingen:
- **Rol** (precies één): vrijwilliger, bestuur, coördinator onderhoud of extern. Bestuur en
  coördinator mogen hetzelfde.
- **Werkgroepen** (geen, één of meer): bepalen welke taken een vrijwilliger mag oppakken en
  gereed melden.
- **Vinkjes:** beheerder, e-mail bij gevaar en weekmail. Een beheerder zonder bestuursrol mag
  het beheerscherm gebruiken, maar in de rest van de app niet meer dan een vrijwilliger.

Een externe is nooit beheerder en krijgt nooit de e-mail bij gevaar.

### Wat bewaren we van iemand
Voornaam, 1 tot 3 letters van de achternaam, rol, werkgroepen en vinkjes. Het e-mailadres staat
alleen bij het inlogaccount. De letters zie je in de app pas als twee mensen die meedoen
dezelfde voornaam hebben ("Piet P."); in het beheerscherm staan ze er altijd bij.

### Toevoegen
- E-mailadres, voornaam, letter(s) en rol zijn verplicht. Standaard: vrijwilliger, weekmail aan,
  welkomstmail aan, andere vinkjes uit.
- De persoon kan meteen inloggen. Lukt een deel niet, dan wordt er niets bewaard.
- Ongedaan maken kan tot 10 minuten na het toevoegen, zolang iemand nog geen taken of meldingen
  heeft.
- De welkomstmail gaat pas weg als de knop Ongedaan maken weg is. Hij kan later opnieuw via
  Wijzigen.

### Wijzigen
- Alles is te wijzigen, met Ongedaan maken. Naam, rol, vinkjes en werkgroepen worden in één keer
  bewaard; een ander e-mailadres gaat apart, en als eerste.
- Wat iemand mag, verandert direct. De knoppen op zijn telefoon pas als hij de app opnieuw opent.
- Er blijft altijd minstens één beheerder die meedoet.

### Stoppen en terugkomen
- Bij stoppen gaan het inlogaccount en het e-mailadres meteen weg, komen de open taken vrij en
  gaan de vinkjes beheerder en e-mail bij gevaar uit. De naam blijft bij oude taken en meldingen.
- Ongedaan maken zet alles terug, behalve een taak die een ander intussen heeft opgepakt.
- Later terugkomen kan met alleen een e-mailadres. Rol, werkgroepen, weekmail en geschiedenis
  zijn er dan nog; de andere vinkjes staan uit.
- Jezelf laten stoppen kan niet.

### Werkgroepen en plekken
- Toevoegen, naam wijzigen, volgorde wijzigen, uitzetten en weer aanzetten. Een plek kan een
  standaard werkgroep hebben.
- Verwijderen kan niet, alleen Ongedaan maken direct na het toevoegen.
- Bij het uitzetten van een werkgroep zegt de app hoeveel mensen, open taken en plekken er nog
  aan hangen. Die verhuizen niet vanzelf.

### E-mailadressen kopiëren
De beheerder kopieert de adressen van iedereen die meedoet, of van één werkgroep, om in BCC te
plakken. De app bewaart die lijst niet.

## Wie mag wat
De database en de Edge Function dwingen dit af, tenzij er iets anders staat. Taken, meldingen en
projecten staan in hun eigen spec.

| Wat | Vrijwilliger | Extern | Bestuur en coördinator | Beheerder |
|---|---|---|---|---|
| Eigen rol en vinkjes zien | ja | ja | ja | ja |
| Rol en vinkjes van anderen zien | nee | nee | nee | ja |
| Namen zien | van iedereen | bestuur, eigen werkgroep, en wie bij een eigen taak staat | van iedereen | volgens de eigen rol; in het beheerscherm iedereen |
| Zien wie in welke werkgroep zit | alleen zichzelf | alleen zichzelf | ja | ja |
| E-mailadressen zien | nee | nee | nee | ja |
| Mensen toevoegen, wijzigen, laten stoppen | nee | nee | nee | ja |
| Werkgroepen en plekken beheren | nee | nee | nee | ja |

Wie niet is ingelogd, ziet niets. Wie gestopt is, ziet hooguit zijn eigen gegevens.

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Beheerder is een vinkje, geen rol; advies: twee beheerders | november 2026 |
| Alleen vooraf toegevoegde e-mailadressen kunnen inloggen | november 2026 |
| Wie stopt: account en e-mailadres direct weg, voornaam blijft | november 2026 |
| Dubbele voornaam: "Piet P.", hooguit 3 letters | november 2026 |
| Vrijwilligers zien alle taken; oppakken alleen bij de eigen werkgroepen | december 2026 |
| Een externe partij is een gewone werkgroep, met de rol extern | december 2026 |

## Acceptance criteria
"Hand" = zelf proberen in DEV. Een getal is het nummer van de test in dat bestand
(`database/test_…`). De Edge Function "beheer" is niet na te bootsen in een SQL-test.

| Nr | Regel | Controle |
|---|---|---|
| GEB-1 | Alleen een beheerder wijzigt gebruikers via de vaste actie; bestuur en vrijwilliger niet | test_08: 1 t/m 3 |
| GEB-2 | Niemand anders dan een beheerder wijzigt de tabel gebruikers of lidmaatschappen rechtstreeks, ook niet de eigen rij | **geen test** |
| GEB-3 | Lege naam, onbekende rol of onbekende persoon wordt geweigerd | test_08: 4, 5 en 9 |
| GEB-4 | Er blijft altijd een beheerder, ook bij laten stoppen | test_08: 6 en 7, test_10: 7 |
| GEB-5 | Een externe heeft nooit het vinkje beheerder of e-mail bij gevaar, en je maakt jezelf niet extern | test_29: 13 en 14, test_30: 5 |
| GEB-6 | Een ander ziet alleen namen, geen rollen of vinkjes; een externe ziet minder namen | test_03: 20 en 21, test_29: 11 en 12 |
| GEB-7 | Een dubbele voornaam krijgt de letter(s) erbij | test_01: 10 |
| GEB-8 | Alleen een beheerder ziet e-mailadressen, en in de lijst staat niemand die gestopt is | test_09: 1 t/m 4, test_28: 1 t/m 5 |
| GEB-9 | Stoppen maakt open taken vrij en zet de vinkjes uit; gereed gemelde taken houden de naam | test_10: 2 en 3 |
| GEB-10 | Terugzetten geeft taken terug, behalve wat een ander heeft; de weekmailkeuze blijft | test_10: 4 en 5, test_30: 7 |
| GEB-11 | De app kan stoppen en terugzetten niet rechtstreeks aanroepen | test_10: 1 en 6 |
| GEB-12 | Wie gestopt is, kan niets meer, ook als zijn telefoon nog ingelogd is | deels: test_34: 8, test_25: 9 |
| GEB-13 | Alleen een beheerder beheert werkgroepen en plekken | test_03: 22 en 23, test_16: 5 en 6, test_17: 4 |
| GEB-14 | De volgorde wijzigen werkt, ook met een uitgezette werkgroep ertussen | test_16: 2 t/m 4, test_17: 2 en 3 |
| GEB-15 | Toevoegen: de persoon kan inloggen; Ongedaan maken haalt hem weg en stuurt geen welkomstmail | Hand |
| GEB-16 | Een ander e-mailadres werkt bij de volgende keer inloggen; een adres dat al bestaat, wordt geweigerd | Hand |
| GEB-17 | Na laten stoppen lukt inloggen niet meer; na Ongedaan maken wel | Hand |
| GEB-18 | Wie geen beheerder is, ziet geen knop Beheer en krijgt van de Edge Function een weigering | Hand (de knop); de weigering is alleen in de code gelezen |

## Bekende gaten
- **GEB-2 heeft geen test.** De regel staat er wel (03_rechten.sql). Het is de belangrijkste
  regel van dit onderdeel: zonder die regel kan iemand zichzelf beheerder maken. De test hoort
  bij stap 3 (tests automatisch), net als een volledige test voor GEB-12.
- **test_03 (1, 2, 4 en 6) is verouderd** sinds SQL 29. De nummers hierboven kloppen nog.
- **De welkomstmail kan ongemerkt wegblijven** (later-lijst 61). De app wacht een paar seconden
  met versturen. Sluit je hem in die tijd, dan gaat er geen mail weg.
- **Haal je iemand uit een werkgroep, dan houdt hij zijn open taken** (later-lijst 61). De app
  zegt dat niet.
- **Niemand met het vinkje e-mail bij gevaar kan ook** (later-lijst 61). Dan gaat er geen mail
  weg, en de app waarschuwt daar niet voor. De melding staat wel in de app.
- Wijzigen twee beheerders tegelijk dezelfde persoon, dan geldt wat het laatst is opgeslagen.
- In de laatste drie back-ups staat het e-mailadres van iemand die gestopt is nog wel.
