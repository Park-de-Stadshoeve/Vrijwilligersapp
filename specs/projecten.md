# Spec: projecten

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `app.js` (taakformulier, keuzelijst Project, naam wijzigen, afronden),
`beheer-lijsten.js` (beheerscherm, knop Projecten), `rapportage.js` (Overzicht)
**SQL:** 19 (tabel en rechten), 24 (cijfers voor het Overzicht), 27 (volgende keer zonder
project), 34 (beheerders, afronden pas als alles klaar is)

Hier staat hoe het nu werkt. De kolommen staan in DATABASE.md (8. projecten), de uitleg
voor gebruikers in HANDLEIDING.md en BEHEER.md, en hoe het zo gekomen is in
GESCHIEDENIS.md. Taken zelf staan in `specs/taken.md`.

## Waar is het voor
Taken bundelen die bij elkaar horen, bijvoorbeeld "Klusochtend 12 december" of "Nieuw
varkenshok". Zo zie je in één keer wat er voor dat project nog moet gebeuren.

## Hoe het werkt

### Wat een project is
- Een naam (hooguit 60 tekens) en of het loopt of is afgerond. Meer niet: geen datum, geen
  omschrijving en geen trekker.
- Een taak hoort bij hooguit één project; het hoeft niet. Een project mag taken van meer
  werkgroepen hebben.
- Een project verandert niet wie een taak mag zien of oppakken.
- Twee projecten met dezelfde naam kan niet, ook niet met andere hoofdletters.

### Een project maken en kiezen
- **In het taakformulier** (bestuur en coördinator): kies Geen, een lopend project of
  "+ Nieuw project". Een nieuw project is meteen gekozen.
- Bestaat de naam al en loopt dat project, dan kiest de app het bestaande project. Is het
  afgerond, dan vraagt de app om een andere naam.
- **In het beheerscherm** (beheerders): "+ Project toevoegen".
- Op het kaartje van de taak staat "📁" met de naam.

### Taken van een project bekijken
- **Keuzelijst Project** op Mijn taken en Alle taken. Eén keuze geldt voor allebei de
  schermen. Je ziet alle lopende projecten. Een afgerond project staat er alleen bij als er
  op dat scherm een taak van is, met "(afgerond)" erachter.
- Een externe ziet in de keuzelijst alleen projecten van taken die hij mag zien.
- **Beheerscherm:** per project het aantal taken en hoeveel er open zijn. Taken bekijken
  opent Alle taken met dat project gekozen.
- **Overzicht** (bestuur en coördinator): per project open, te laat, klaar ("5 van 8") en de
  datum van de laatste open taak. Vervallen taken tellen niet mee.

### Naam wijzigen, afronden en weer openen
- Bestuur en coördinator: kies het project in de keuzelijst; de knoppen staan eronder.
  Beheerders: via Wijzigen in het beheerscherm.
- **Afronden** kan pas als alle taken gereed of vervallen zijn. Anders zegt de app hoeveel
  taken nog open zijn. Een project zonder taken kan ook afgerond worden.
- Een afgerond project kun je niet meer kiezen bij een andere taak. De taken houden hun
  project.
- Wordt daarna een taak van dat project weer geopend, dan blijft het project afgerond. Wie
  dat wil, opent het zelf weer.

### Verwijderen
- Alleen in het beheerscherm, en alleen als er geen enkele taak bij hoort, ook geen gereed
  gemelde of vervallen taak. Anders: afronden.
- Elke actie heeft Ongedaan maken (6 seconden).

### Terugkerende taak
De volgende keer krijgt geen project, want een project is vaak één klusochtend.

## Wie mag wat
De database dwingt dit af, tenzij er iets anders staat. Een beheerder die geen bestuur is,
heeft bij taken gewoon de rechten van een vrijwilliger.

| Wat | Vrijwilliger | Extern | Beheerder | Bestuur en coördinator |
|---|---|---|---|---|
| Namen van projecten zien | alle | in de app alleen van taken die hij mag zien (zie Bekende gaten) | alle | alle |
| Project maken, naam wijzigen, afronden, weer openen | nee | nee | ja | ja |
| Project zonder taken verwijderen | nee | nee | ja | ja (in de app alleen via Ongedaan maken) |
| Taak aan een project koppelen | nee | nee | nee | ja |
| Cijfers per project in het Overzicht | nee | nee | nee | ja |

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Hooguit één project per taak, niet verplicht; een project groepeert alleen | november 2026 |
| Afgeronde projecten blijven bestaan, zodat oude taken hun project houden | november 2026 |
| De volgende keer van een terugkerende taak krijgt geen project | december 2026 |
| Alle lopende projecten in de keuzelijst, ook zonder taken (later-lijst 54) | december 2026 |
| Ook een beheerder zonder bestuursrol beheert projecten (later-lijst 55) | 23 december 2026 |
| Afronden pas als alle taken gereed of vervallen zijn, ook voor het bestuur | 24 december 2026 |
| Geen namen van mensen in een projectnaam | november 2026 |

## Acceptance criteria
"Hand" = zelf proberen op de testversie. Een getal is het nummer van de test in dat
bestand (`database/test_…`).

| Nr | Regel | Controle |
|---|---|---|
| PRO-1 | Een vrijwilliger ziet de projecten, maar kan ze niet maken, wijzigen of verwijderen | test_19: 1, 2 en 9, test_34: 6 en 7 |
| PRO-2 | Bestuur en coördinator maken projecten en ronden ze af | test_19: 3, test_34: 5 |
| PRO-3 | Een beheerder zonder bestuursrol kan dat ook, een gestopte beheerder niet | test_34: 1, 2, 3 en 8 |
| PRO-4 | Een lege naam of een naam die al bestaat, wordt geweigerd | test_19: 4 en 5 |
| PRO-5 | Het bestuur koppelt een taak aan een project | test_19: 6 |
| PRO-6 | Een vrijwilliger kan geen taak met een project maken | test_25: 5 |
| PRO-7 | Een project met taken kan niet verwijderd worden, een leeg project wel | test_19: 7 en 8, test_34: 3 en 4 |
| PRO-8 | Afronden kan niet zolang er een open taak bij hoort, en wel als alles gereed of vervallen is | test_34: 9 en 10 |
| PRO-9 | De volgende keer van een terugkerende taak heeft geen project | test_27: 5 |
| PRO-10 | De cijfers per project kloppen, en alleen bestuur en coördinator krijgen ze | test_24: 1 t/m 5 |
| PRO-11 | Een project dat al bestaat, wordt gekozen in plaats van dubbel gemaakt | Hand |
| PRO-12 | De keuzelijst toont alle lopende projecten; een externe ziet alleen projecten van taken die hij mag zien | Hand |
| PRO-13 | Taken bekijken opent Alle taken met alleen de taken van dat project | Hand |

## Bekende gaten
- **Projectnamen zijn niet afgeschermd voor externen** (later-lijst 71). De app verbergt de andere namen in de
  keuzelijst, maar de database stuurt ze wel naar het toestel. Wie technisch handig is, kan
  ze lezen. Daarom: geen namen van mensen en niets vertrouwelijks in een projectnaam.
- **Een afgerond project kan toch een open taak hebben:** na Weer openen van een taak (bewust
  zo), of als iemand het taakformulier al open had terwijl een ander het project afrondde
  (later-lijst 66).
  De database controleert alleen op het moment van afronden.
- **Afgeronde projecten zonder taken blijven staan** tot een beheerder ze verwijdert. Dat
  automatisch doen hoort bij het archiveren (later-lijst 9).
