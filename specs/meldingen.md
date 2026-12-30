# Spec: meldingen

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `app.js` (melden, scherm Meldingen, afhandelen), `afdrukken.js`,
`supabase/functions/gevaar-mail/`
**SQL:** 01 (tabel), 03 (rechten), 14 (gevaar-mail), 23 (datum bij Geen actie nodig),
35 (meer taken), 36 (weer koppelen)

Hier staat hoe het nu werkt. De kolommen staan in DATABASE.md (7. meldingen), de uitleg
voor gebruikers in HANDLEIDING.md en hoe het zo gekomen is in GESCHIEDENIS.md.

## Waar is het voor
Iedereen die op het park iets kapot of gevaarlijk ziet, geeft dat in een paar tikken
door. Het bestuur en de coördinator maken er een taak van, of leggen uit waarom er niets
gebeurt. De melder kan volgen wat ermee gebeurt.

## Hoe het werkt

### Melden
1. Meldingen > **+ Nieuwe melding**.
2. Foto (verplicht) en plek (verplicht, keuzeknoppen).
3. Toelichting (niet verplicht) en gevaarlijk ja/nee (standaard nee).
4. **Melding versturen**. Je komt terug op Meldingen, met de nieuwe melding open in beeld.

- Bij "Ja, gevaarlijk" staat er een tip: is het acuut, stuur een WhatsApp naar het bestuur.
- **Ongedaan maken** (6 seconden) trekt de melding in.
- Lukt het versturen niet, dan blijft het formulier ingevuld. Een foto die al verstuurd
  was, gaat niet nog een keer. Er is geen wachtrij: je tikt zelf opnieuw.
- **Annuleren** maakt het formulier leeg. Weggaan via het menu bewaart wat je invulde.

### Status
De status wordt nooit opgeslagen, maar elke keer afgeleid uit de taken.

| Status | Wanneer |
|---|---|
| Nieuw | geen taak en geen besluit |
| Taak gemaakt | er is een open taak, maar nog van niemand |
| Toegewezen | minstens één open taak staat op iemands naam |
| Gereed | alle taken zijn gereed |
| Geen actie nodig | het bestuur besloot dat er niets hoeft te gebeuren, met een reden |

Zijn er meer taken en is het nog niet klaar, dan staat erbij "1 van 2 taken klaar".

### Het scherm Meldingen
- Bestuur en coördinator zien alle meldingen, anderen alleen hun eigen meldingen.
- Kleine kaartjes: nummer en plek ("M45: Stal"), datum, melder, status, begin van de
  toelichting en "⚠ Gevaarlijk". Tik = open.
- Groepen: **Nieuw** altijd open bovenaan, daaronder dichtgeklapt **Taak loopt** (Taak
  gemaakt en Toegewezen), **Gereed** en **Geen actie nodig**.
- Volgorde: bij Nieuw en Taak loopt eerst de gevaarlijke, daarna de nieuwste. Bij de
  andere twee de nieuwste eerst.
- Zoeken op plek, toelichting, melder of nummer (klapt alles open). Keuzelijsten Plek en
  Gevaarlijk.
- Vanaf een melding naar de taak en terug: **Bekijk taak** en **Bekijk melding**.

### Afhandelen (bestuur en coördinator)
- **Maak taak:** het taakformulier is ingevuld met titel en omschrijving (uit de
  toelichting), plek, werkgroep (hoort bij de plek), Nu, en een deadline: gevaarlijk =
  morgen, anders over 14 dagen. De taak toont de foto van de melding.
- **+ Nog een taak:** hooguit 3 taken per melding, ook als hij al Gereed is (dan gaat hij
  weer open). De titel is dan leeg.
- **Geen actie nodig:** alleen als er geen taak is. De reden is verplicht en de melder
  ziet hem. **Weer openen** maakt de melding weer Nieuw.
- **Taak vervalt:** hij gaat los van de melding. Was het de enige taak, dan is de melding
  weer Nieuw. Wordt de taak weer geopend, dan hoort hij weer bij de melding, behalve als
  die intussen al 3 taken heeft of op Geen actie nodig staat.
- **Afdrukken:** één melding op één A4, of de lijst als tabel.

### E-mail bij gevaar
- Na een gevaarlijke melding krijgt iedereen met het vinkje "Mail bij gevaar" een
  e-mail: nummer, plek, toelichting, naam van de melder en tijd. Geen foto.
- De mail wacht 10 seconden, zodat Ongedaan maken hem nog tegenhoudt. Per melding gaat
  er hooguit één ronde uit, en niet voor meldingen ouder dan een uur.
- De link in de mail opent de app op die melding.
- Mislukt de mail, dan is de melding gewoon bewaard.

## Wie mag wat
De database dwingt dit af, tenzij er iets anders staat.

| Wat | Vrijwilliger | Extern | Bestuur en coördinator |
|---|---|---|---|
| Melden, op eigen naam met eigen foto | ja | ja | ja |
| Eigen melding intrekken (in de app alleen via Ongedaan maken) | zolang hij Nieuw is | zolang hij Nieuw is | altijd |
| Meldingen lezen | eigen, en alle meldingen waar een taak bij hoort | eigen, en bij taken die hij of zij mag zien | alle |
| Zien wie het meldde (bij een taak) | ja | nee (dit verbergt alleen de app, niet de database) | ja |
| Taak maken, Geen actie nodig, Weer openen | nee | nee | ja |

De foto bij een melding mag je zien als je de melding mag zien.

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Foto en plek zijn verplicht, toelichting niet | november 2026 |
| De werkgroep van een taak ziet de melding, ook de naam van de melder (voor navragen) | november 2026 |
| Geen foto in de gevaar-mail: in een mailbox blijft hij voor altijd staan | november 2026 |
| Melden kost hooguit 4 tikken plus de foto | december 2026 |
| Externen zien niet wie een melding deed | 14 december 2026 |
| Kleine kaartjes voor iedereen | 22 december 2026 |
| Hooguit 3 taken per melding, Gereed pas als alle taken gereed zijn | 30 december 2026 |
| Geen onderdeel van een plek kiezen (later-lijst 15) | november 2026 |

## Acceptance criteria
"Hand" = zelf proberen op de testversie. Een getal is het nummer van de test in dat
bestand (`database/test_…`).

| Nr | Regel | Controle |
|---|---|---|
| MEL-1 | Zonder foto kun je niet melden | test_01: 6 |
| MEL-2 | Zonder plek kun je niet melden; de app zegt wat er mist | Hand |
| MEL-3 | Je kunt niet melden op naam van een ander | test_03: 17 |
| MEL-4 | Je kunt alleen een eigen foto bij een melding zetten | test_04: 7 en 8 |
| MEL-5 | Zonder bereik blijft alles in het formulier staan | Hand (vliegtuigstand) |
| MEL-6 | De melder kan intrekken zolang de melding Nieuw is, daarna niet meer | test_03: 18 en 19 |
| MEL-7 | De werkgroep van de taak ziet de melding | test_06: 4 |
| MEL-8 | Een externe ziet alleen meldingen bij taken die hij of zij mag zien | test_29: 10, test_35: 6 |
| MEL-9 | De status klopt met de taken | test_01: 11 en 12, test_35: 8, 12 en 14 |
| MEL-10 | Alleen bestuur en coördinator maken een taak van een melding | test_06: 1, test_35: 4 en 5 |
| MEL-11 | Alleen bestuur en coördinator kiezen Geen actie nodig | **geen test** |
| MEL-12 | Geen actie nodig kan niet zonder reden, en niet samen met een taak | test_06: 6 en 7, test_01: 7 |
| MEL-13 | Een vierde taak wordt geweigerd | test_35: 3 |
| MEL-14 | Handelen twee mensen tegelijk af, dan ontstaat er geen dubbele taak | test_35: 2 |
| MEL-15 | Vervalt de laatste taak, dan is de melding weer Nieuw | test_15: 6, test_35: 17 |
| MEL-16 | Een vervallen taak weer openen koppelt de melding weer, met hooguit 3 taken | test_36: 2, 5 en 6 |
| MEL-17 | Alleen een gevaarlijke melding geeft een seintje voor de mail | test_14: 2 en 3 |
| MEL-18 | Binnen 6 seconden Ongedaan maken: er gaat geen gevaar-mail | Hand |
| MEL-19 | De link in de gevaar-mail opent de app op die melding | Hand |

## Bekende gaten
- **MEL-11 heeft geen test.** De regel staat wel in de database (03, "afhandelen:
  bestuur").
- **test_03 (1, 2, 4 en 6) en test_04 (1 en 3) zijn verouderd:** ze verwachten nog dat een vrijwilliger
  alleen taken, meldingen en foto's van de eigen werkgroep ziet. Sinds SQL 29 is dat
  bewust ruimer.
- Na slecht bereik kan het een minuut of twee duren voordat versturen weer lukt. De
  oorzaak is niet bekend; de app zegt het erbij.
