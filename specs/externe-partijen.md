# Spec: externe partijen

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `app.js` (wat een externe ziet), `beheer.js` (rol Extern), `hulp.js` (eigen uitleg),
`supabase/functions/beheer/` (toevoegen)
**SQL:** 29 (rol extern, wie ziet welke taak en welke namen), 30 (nieuwste versie van gebruiker
wijzigen), 35 (melding via een extra taak)

Hier staat hoe het nu werkt. De handelingen staan in BEHEER.md (Externe partijen) en
HANDLEIDING.md (Een externe partij toevoegen), en hoe het zo gekomen is in GESCHIEDENIS.md. Wat
voor elke gebruiker geldt, staat in `specs/gebruikers-en-rechten.md`; oppakken en gereed melden
in `specs/taken.md`.

## Waar is het voor
Mensen van buiten, zoals begeleiders van Frion of een klusbedrijf, doen hun taken in dezelfde
app. Ze zien niet meer van het park en de vrijwilligers dan ze daarvoor nodig hebben.

## Hoe het werkt

### Een partij is een werkgroep
- Een externe partij is een gewone werkgroep, bijvoorbeeld "Frion". Er is geen aparte lijst met
  partijen.
- Elke medewerker heeft een eigen login, met de rol extern en de werkgroep van de partij.
  Cliënten van Frion loggen niet in.
- Een taak voor een partij is een taak in die werkgroep. Laat je hem op "Nog niemand", dan pakt
  een medewerker hem op.
- Bij Maak taak vult de app de standaard werkgroep van de plek in. Moet een partij het doen, dan
  kies je die zelf.

### Wat een externe ziet
- **Taken:** alleen van de eigen werkgroep(en), en taken op eigen naam.
- **Meldingen:** de eigen meldingen. Bij een taak uit een melding ook de foto en de toelichting,
  maar niet wie het meldde.
- **Namen:** zichzelf, collega's uit de eigen werkgroep, bestuur en coördinator, en wie bij een
  taak staat die hij mag zien.
- **Projecten:** in de keuzelijst alleen die van de eigen taken.
- **Weekmail:** ja, met alleen de eigen taken en werkgroep.
- **Hulp:** een eigen stuk, "Voor externe partijen".

### Wat een externe mag
Hetzelfde als een vrijwilliger: Ik doe dit, Teruggeven, gereed melden met foto en opmerking, weer
openen, zelf een taak maken voor de eigen werkgroep, en een gebrek melden. Een externe is nooit
beheerder en krijgt nooit de e-mail bij gevaar.

### Andersom
Vrijwilligers zien de taken van een partij wel, maar kunnen ze niet oppakken: het is niet hun
werkgroep. Het bestuur ziet en doet alles.

## Wie mag wat
De database dwingt dit af, tenzij er iets anders staat.

| Wat | Vrijwilliger | Extern | Bestuur en coördinator |
|---|---|---|---|
| Taken van alle werkgroepen zien | ja | nee | ja |
| Taak van de eigen werkgroep oppakken en gereed melden | ja | ja | ja |
| Taak van een andere werkgroep oppakken | nee | nee | ja |
| Zelf een taak maken | eigen werkgroep | eigen werkgroep | ja |
| Alle namen zien | ja | nee | ja |
| Zien wie een melding deed | bij taken die hij ziet | nee (alleen verborgen in de app) | ja |
| Alle projectnamen zien | ja | nee (alleen verborgen in de app) | ja |

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Een externe partij is een gewone werkgroep; medewerkers krijgen de rol extern | 14 december 2026 |
| Een externe mag hetzelfde als een vrijwilliger, maar ziet alleen het eigen werk | 14 december 2026 |
| Vrijwilligers zien de taken van een partij wel, maar pakken ze niet op | 14 december 2026 |
| Een externe ziet niet wie een melding deed | december 2026 |
| Geen namen van cliënten in de app en geen cliënten op foto's | december 2026 |

## Acceptance criteria
"Hand" = zelf proberen in DEV. Een getal is het nummer van de test in dat bestand
(`database/test_…`).

| Nr | Regel | Controle |
|---|---|---|
| EXT-1 | Een externe ziet alleen taken van de eigen werkgroep en op eigen naam, niet die van een andere partij | test_29: 3 en 4 |
| EXT-2 | Een externe pakt alleen taken van de eigen werkgroep op | test_29: 5 en 6 |
| EXT-3 | Een externe meldt een taak van een collega gereed | test_29: 7 |
| EXT-4 | Een externe maakt alleen een taak voor de eigen werkgroep | test_29: 8 en 9 |
| EXT-5 | Een externe ziet alleen meldingen van zichzelf of bij een taak die hij ziet | test_29: 10, test_35: 6 |
| EXT-6 | Een externe ziet alleen de namen die hij nodig heeft; een vrijwilliger ziet ze allemaal | test_29: 11 en 12 |
| EXT-7 | Een externe is nooit beheerder, ook niet buiten het beheerscherm om | test_29: 13 en 14 |
| EXT-8 | Een vrijwilliger ziet taken van een partij, maar kan ze niet oppakken | test_29: 1 en 2 |
| EXT-9 | In de weekmail van een externe staan geen vrije taken van andere werkgroepen | test_31: 10 |
| EXT-10 | Een externe ziet in de app niet wie een melding deed, en alleen projecten van eigen taken | Hand |
| EXT-11 | Een externe ziet bij Hulp het eigen stuk en niet "Wie ziet wat?" | Hand |
| EXT-12 | Een externe ziet geen foto bij een taak van een andere werkgroep | test_26: 8 |

## Bekende gaten
- **Zit een externe ook in een gewone werkgroep, dan ziet hij ook die taken en namen** (later-lijst 68). Het
  beheerscherm geeft uitleg bij de rol Extern, maar houdt het niet tegen.
- **Op het A4'tje van een taak staat de naam van de melder** (later-lijst 60). Geef je dat aan een
  externe, dan ziet hij die naam toch.
- **Wie de melder is en alle projectnamen zijn alleen in de app verborgen** (later-lijst 71). Technisch gaan het
  nummer van de melder en de projectnamen wel naar het toestel. De naam zelf geeft de database
  alleen als de externe die al mocht zien.
- Alle namen van werkgroepen en plekken zijn voor een externe zichtbaar. Dat is nodig om te
  kunnen melden.
