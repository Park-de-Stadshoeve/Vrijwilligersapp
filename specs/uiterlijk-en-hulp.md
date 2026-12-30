# Spec: uiterlijk en hulp

**Bijgewerkt:** 30 december 2026
**Code:** `index.html` (geraamte), `stijl.css` (kleuren en maten), `app.js` (menu, meldingen
onderaan, bewaarde lijst, nieuwe versie), `hulp.js` met `HANDLEIDING.md` (hulp),
`service-worker.js` (kopie op de telefoon), `manifest.json` en `iconen/`
**SQL:** geen

Hier staat hoe het nu werkt. De regels voor nieuwe schermen staan in CLAUDE.md (UI- en
designregels). Teksten, kleuren en het logo aanpassen staat in BEHEER.md, en hoe het zo gekomen
is in GESCHIEDENIS.md.

## Waar is het voor
Iemand van 80 die weinig met een telefoon doet, snapt de app zonder uitleg, ook buiten in de zon
en met slecht bereik. Lukt het toch niet, dan staat de uitleg één tik verder.

## Hoe het werkt

### Het scherm
- Onderaan staan drie knoppen: Mijn taken (het startscherm), Alle taken en Meldingen.
- Rechtsboven staan Hulp en Uitloggen, voor bestuur en coördinator ook Overzicht, en voor
  beheerders ook Beheer.
- Elk tabblad heeft een eigen kleur uit het logo: Mijn taken blauw, Alle taken groen, Meldingen
  oranje, de rest zand. De titel zegt altijd ook waar je bent.
- Op een laptop staat de app als een kolom in het midden.
- Omlaag trekken ververst de pagina niet. De lijst bijwerken doe je met een tik in het menu.

### Na een tik
- Onderaan verschijnt 6 seconden een melding, waar het kan met Ongedaan maken. De app vraagt
  nooit "Weet je het zeker?".
- Lukt iets niet, dan staat er wat er mis is, en dat er niets veranderd is.

### Slecht bereik
- De telefoon bewaart een kopie van de app. Komt er binnen 3 seconden niets binnen, dan opent
  die kopie.
- Lukt het ophalen van taken niet binnen 8 seconden, dan zie je de bewaarde lijst van taken en
  meldingen, met de tijd erboven. Foto's worden niet bewaard.
- Iets veranderen kan alleen met bereik. De app bewaart geen acties voor later.

### Hulp
- De knop Hulp opent een venster over het scherm heen, ook bij het inloggen. Een half ingevuld
  formulier blijft staan.
- Je ziet het stuk van HANDLEIDING.md dat bij het scherm hoort. Onderaan staan Hele handleiding
  en het versienummer.
- De delen voor bestuur, beheerder en externe partijen zie je alleen als ze voor jou zijn. Dat
  is om het overzichtelijk te houden; de tekst zelf is openbaar.

### Installeren en nieuwe versie
- De app zet je via Safari (iPhone) of Chrome (Android) op het beginscherm, zonder app store.
- Komt de app in beeld en is er een nieuwe versie, dan laadt hij die vanzelf. Ben je iets aan het
  invullen, dan wacht hij tot je klaar bent.
- Het versienummer is de datum waarop de versie op main kwam. Wat er nieuw is, staat in de
  handleiding.

## Wie mag wat
Iedereen ziet hetzelfde uiterlijk. Alleen de knoppen Overzicht en Beheer en de delen van de
hulp hangen af van rol en vinkje. Dat is alleen in de app geregeld; de gegevens erachter bewaakt
de database.

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| De handleiding staat alleen nog in de app, per rol | 23 december 2026 |
| Bij elke nieuwe versie van de app: datum aanpassen en "Wat is er nieuw" bijwerken | 19 december 2026 |
| Kleur per tabblad uit het logo (later-lijst 24) | december 2026 |
| Drie knoppen in het menu; melden begint op Meldingen | december 2026 |
| Omlaag trekken ververst niet meer (later-lijst 56) | december 2026 |
| Foto's worden niet op het toestel bewaard | november 2026 |

## Acceptance criteria
"Hand" = zelf proberen in DEV, op een telefoon of op 375 pixels breed. Voor dit onderdeel zijn er
geen automatische tests.

| Nr | Regel | Controle |
|---|---|---|
| UIT-1 | Tekst in de app is minstens 16 pixels, invoervelden 18 (anders zoomt de iPhone in) | stijl.css nagekeken, 30 december 2026 |
| UIT-2 | Titels en knoppen halen een contrast van minstens 4,5 : 1, in alle vier de kleuren | nagerekend op 30 december 2026: 5,3 t/m 7,9 |
| UIT-3 | Knoppen zijn minstens 48 pixels hoog | stijl.css nagekeken: klopt, behalve hieronder |
| UIT-4 | Alles past op 375 pixels breed, ook met vier knoppen rechtsboven | Hand |
| UIT-5 | Kleur is nooit de enige aanwijzing: er staat altijd tekst of een teken bij | Hand |
| UIT-6 | Elke tik geeft direct een zichtbare reactie | Hand |
| UIT-7 | Zonder bereik zie je de bewaarde lijst met de tijd erbij | Hand, in vliegtuigstand; zie ook INL-10 |
| UIT-8 | Elk scherm toont het goede stuk hulp, en alleen de delen die voor jou zijn | Hand, per rol |
| UIT-9 | Elk kopje waar hulp.js naar zoekt, bestaat in HANDLEIDING.md | nagekeken op 30 december 2026: klopt |
| UIT-10 | Een nieuwe versie laadt vanzelf, maar niet terwijl je iets invult | Hand |
| UIT-11 | Elk script uit index.html staat ook in APP_BESTANDEN en VERSIE_BESTANDEN | nagekeken op 30 december 2026: klopt |

## Bekende gaten
- **UIT-7 geldt niet altijd.** Heb je de app langer dan een uur niet gebruikt, dan komt hij zonder
  bereik niet voorbij het inloggen (`specs/inloggen.md`, later-lijst 62).
- **Sommige knoppen zijn 44 pixels hoog in plaats van 48:** die rechtsboven, de regel waarmee je
  een kaartje opent en de getallen in het Overzicht. Dat voldoet aan de regel van Apple, niet aan
  die van Android.
- **UIT-9 en UIT-11 worden niet vanzelf gecontroleerd.** Vergeet iemand een kopje of een bestand,
  dan ontbreekt er stil een stuk hulp, of werkt de app niet zonder bereik. Dit is makkelijk mee
  te nemen bij stap 3 (tests automatisch).
- "Wat is er nieuw" is niet per rol gefilterd; er staat (bestuur) of (beheer) achter.
- Er is geen test met een schermlezer bekend.
