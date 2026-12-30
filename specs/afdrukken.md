# Spec: afdrukken

**Bijgewerkt:** 30 december 2026
**Code:** `afdrukken.js`, `stijl.css` (kopje AFDRUKKEN)
**SQL:** geen

Hier staat hoe het nu werkt. De uitleg voor gebruikers staat in HANDLEIDING.md en BEHEER.md,
en hoe het zo gekomen is in GESCHIEDENIS.md. Het Overzicht heeft geen eigen knop; dat druk je
af met de printknop van de browser (`specs/overzicht.md`).

## Waar is het voor
Bestuur en coördinator geven een klus op papier mee aan de uitvoerder, of nemen een lijst mee
naar een vergadering of klusochtend.

## Hoe het werkt

### Eén taak of melding op één A4
- Knop "🖨 Afdrukken" onderaan het geopende kaartje van een taak of melding.
- Op het papier staan alle gegevens, de omschrijving of toelichting, de opmerking en alle
  foto's. Een leeg gegeven wordt overgeslagen.
- Bij een melding met meer taken staat er één regel per taak. Vervallen taken staan er niet bij.
- Onderaan staan een vak "Aantekeningen van de uitvoerder", "Gedaan op / Door", de printdatum
  en de zin "Lever dit formulier in bij de coördinator onderhoud als de klus klaar is."
- Het past op één A4 staand. Is er te veel, dan maakt de app het in stappen kleiner: eerst
  minder lijntjes, dan lagere foto's, dan kleinere letters, en als laatste geen lijntjes.
- De app wacht hooguit 5 seconden op de foto's. Is er geen link naar de foto, dan staat er
  "Foto niet beschikbaar".

### Een lijst als tabel
- Knop "🖨 Lijst afdrukken" onderaan Alle taken en Meldingen, niet op Mijn taken. Staat er
  niets in de lijst, dan is er geen knop.
- Je krijgt de lijst met de keuzes en het zoekwoord van dat moment. Bovenaan het papier staat
  wat je koos. A4 dwars, zonder foto's.
- **Taken:** eerst Nu, dan Later. Later komt altijd mee, ook als het dichtgeklapt is. Gereed en
  Vervallen alleen als je ze hebt opengeklapt of als je zoekt.
- **Meldingen:** eerst Nieuw. Taak loopt, Gereed en Geen actie nodig alleen als je ze hebt
  opengeklapt of als je zoekt.
- De takenlijst heeft een lege kolom "Klaar ✓ / opmerking". De kolom Werkgroep vervalt als er
  één werkgroep gekozen is.
- Een lange lijst loopt door op meer bladzijden, met de kopjes van de tabel op elke bladzijde.

### Voor allebei
- Het afdrukvenster van de browser opent. Daar kies je een printer of Opslaan als PDF.
- De app bewaart en verstuurt niets.
- Een papier verandert niets in de app. Iemand meldt de taak daarna zelf gereed.

## Wie mag wat
Dit regelt alleen de app: de knop is er niet voor anderen. De database hoeft hier niets te
bewaken, want op het papier staat alleen wat de gebruiker al op het scherm mag zien.

| Wat | Vrijwilliger | Extern | Bestuur en coördinator |
|---|---|---|---|
| Een taak, melding of lijst afdrukken | nee | nee | ja |

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Alleen bestuur en coördinator krijgen de knoppen | 22 december 2026 |
| Eén taak of melding: alles erop, met foto's en ruimte voor aantekeningen | 22 december 2026 |
| "Lever dit formulier in bij de coördinator onderhoud" (in plaats van weggooien) | 22 december 2026 |
| De lijst volgt wat je op het scherm hebt gekozen, zonder foto's, niet op Mijn taken | 22 december 2026 |

## Acceptance criteria
Afdrukken gebeurt in de browser, dus er zijn geen SQL-tests. "Hand" = zelf proberen op de
testversie, het makkelijkst met Opslaan als PDF.

| Nr | Regel | Controle |
|---|---|---|
| AFD-1 | Een vrijwilliger en een externe zien geen afdrukknop | Hand |
| AFD-2 | Een taak met drie foto's en een lange omschrijving past op één A4, met de zin over inleveren onderaan | Hand |
| AFD-3 | Een melding met drie taken toont één regel per taak | Hand |
| AFD-4 | De lijst op papier heeft dezelfde keuzes als het scherm, en die staan bovenaan | Hand |
| AFD-5 | Gereed en Vervallen staan alleen op papier als ze open staan of als je zoekt | Hand |
| AFD-6 | Een lange lijst heeft op elke bladzijde kopjes, en geen regel die doormidden is | Hand |
| AFD-7 | Na afdrukken of annuleren werkt de app gewoon verder | Hand |
| AFD-8 | Zonder bereik staat er "Foto niet beschikbaar" en de rest klopt | Hand (vliegtuigstand) |

## Bekende gaten
- **Op papier staat wie een gebrek meldde, ook als het papier naar een externe gaat.** In de app
  ziet een externe die naam bewust niet. Op het A4'tje van een taak staat "Uit melding M45 van
  …" (later-lijst 60). Tot dan: streep de naam door voor je het papier meegeeft.
- **Een extreem lange omschrijving kan onderaan wegvallen** (later-lijst 67). Een omschrijving heeft geen
  maximum. Past het na alle stappen nog niet, dan valt de onderkant weg, zonder waarschuwing.
- **"Foto niet beschikbaar (geen bereik)"** (later-lijst 67) kan ook verschijnen als de app langer dan een uur
  open stond: de link naar de foto is dan verlopen. Tik op een menuknop en probeer het opnieuw.
- **Afdrukken vanaf de iPhone-app op het beginscherm is niet getest** (later-lijst 67). Het is vooral bedoeld voor
  de computer.
- Ingeleverde papieren vallen buiten de app. De coördinator gooit ze zelf op tijd weg (BEHEER.md).
