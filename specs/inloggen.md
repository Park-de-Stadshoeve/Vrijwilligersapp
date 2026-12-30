# Spec: inloggen

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `inloggen.js` (schermen, wie ben ik, uitloggen), `instellingen.js` (welke database)
**SQL:** geen eigen bestand; 03 (wie niet is ingelogd, mag niets). De rest staat in het
dashboard van Supabase.

Hier staat hoe het nu werkt. De instellingen in Supabase en Brevo, en wat te doen bij storingen,
staan in BEHEER.md (Instellingen in Supabase voor inloggen). De uitleg voor gebruikers staat in
HANDLEIDING.md (Inloggen), en hoe het zo gekomen is in GESCHIEDENIS.md. Wie erin mag, staat in
`specs/gebruikers-en-rechten.md`.

## Waar is het voor
Elke vrijwilliger logt één keer in per toestel, zonder wachtwoord. Alleen wie door de beheerder
is toegevoegd, komt erin.

## Hoe het werkt

### In twee stappen
1. Je vult je e-mailadres in en krijgt een mail met een code van 6 cijfers.
2. Je typt de code over. Daarna open je de app voortaan zonder code.

- De code werkt één uur en één keer.
- De app maakt nooit zelf een account. Een onbekend adres krijgt geen code, maar de zin "Dit
  e-mailadres kennen we niet".
- Ga je even naar je mail en laadt de telefoon de app opnieuw, dan sta je weer op het scherm voor
  de code. Dat blijft een uur zo.
- Vraag je te snel een nieuwe code, dan ga je toch naar het scherm voor de code, met de uitleg
  dat de vorige mail nog geldt.
- Elke foutzin zegt wat er mis is en wat je moet doen.

### Daarna
- De app haalt je naam, rol en werkgroepen op en opent Mijn taken. Kwam je via een link uit een
  mail, dan opent hij die taak of melding.
- Ben je ingelogd maar niet (meer) bekend als gebruiker, dan staat er "Je account is nog niet
  klaar".
- Is er geen verbinding terwijl de inlog nog geldig is, dan start de app met wat er de vorige
  keer is bewaard.

### Uitloggen
Dat geldt alleen voor dit toestel. De inlog, je profiel en de bewaarde lijst gaan van het toestel
af, ook zonder bereik.

### Twee databases
Alleen op app.parkdestadshoeve.nl gebruikt de app de echte database. Op elk ander adres is het de
testdatabase, met een paarse balk en een gele strook.

## Wie mag wat

| Wat | Niet ingelogd | Ingelogd, niet bekend of gestopt | Ingelogd en actief |
|---|---|---|---|
| Een code aanvragen | alleen met een bekend adres | n.v.t. | n.v.t. |
| Gegevens zien | nee | nee | volgens rol en werkgroep |
| De algemene hulp over inloggen lezen | ja | ja | ja |

Supabase bewaakt de code, de database bewaakt de gegevens.

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Geen wachtwoord, en een code in plaats van een link: op de iPhone opent een link in Safari | november 2026 |
| Eén keer inloggen per toestel | november 2026 |
| Alleen vooraf toegevoegde adressen; zelf aanmelden staat uit | november 2026 |
| Mail via Brevo, want Supabase zelf verstuurt maar 2 mails per uur | november 2026 |
| Eigen adres app.parkdestadshoeve.nl | 25 november 2026 |

## Acceptance criteria
"Hand" = zelf proberen in DEV. Een getal is het nummer van de test in dat bestand
(`database/test_…`). Inloggen zelf is niet na te bootsen in een SQL-test.

| Nr | Regel | Controle |
|---|---|---|
| INL-1 | Met een bekend adres en de code uit de mail kom je op Mijn taken | Hand |
| INL-2 | Een onbekend adres krijgt geen code en geen account | Hand |
| INL-3 | Een foute of verlopen code geeft een duidelijke zin | Hand |
| INL-4 | Te snel een nieuwe code vragen brengt je naar het scherm voor de code | Hand |
| INL-5 | Sluit en open je de app terwijl je je mail opzoekt, dan sta je weer bij de code | Hand, op een iPhone |
| INL-6 | Na sluiten en later openen ben je nog ingelogd | Hand |
| INL-7 | Uitloggen werkt ook zonder bereik en laat geen lijst achter | Hand, in vliegtuigstand |
| INL-8 | Wie niet is ingelogd, kan geen gegevens lezen | test_03: 24, test_09: 4, test_28: 5 |
| INL-9 | De testversie gebruikt nooit de echte database | Hand: paarse balk, alleen testtaken |
| INL-10 | Zonder bereik opent de app met de bewaarde lijst, ook de volgende dag | **klopt nu niet**, zie hieronder |

## Bekende gaten
- **Zonder bereik kun je de app vaak niet openen** (later-lijst 62). Het bewijs dat je bent
  ingelogd, is steeds een uur geldig en wordt daarna via internet vernieuwd. Open je de app
  zonder bereik en is dat uur voorbij, dan blijft er minutenlang "Even geduld" staan, en
  geeft Supabase het op, dan komt het inlogscherm. De bewaarde lijst zie je niet. Je bent niet echt uitgelogd: met bereik
  werkt het weer. Stond de app nog open op de achtergrond, dan heb je er geen last van. Nagemeten
  op 30 december 2026 met een nep-inlog en het echte hulpbestand van Supabase (na 130 seconden
  was hij nog bezig); het inlogscherm daarna volgt uit de code. Nog niet op een telefoon bekeken.
- **Wie gestopt is, houdt de laatst bewaarde lijst op zijn toestel** (later-lijst 62). Hij komt
  de app niet meer in als er bereik is, maar de lijst gaat pas weg als hij op Uitloggen tikt.
- De Site URL in PROD staat misschien nog op localhost:3000 (open punt voor de eigenaar). Voor
  het inloggen met een code maakt dat niet uit.
- Brevo verstuurt gratis hooguit 300 mails per dag, samen met de weekmail. Is dat op, dan kan
  die dag niemand nieuw inloggen.
