# Spec: taken

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `app.js` (Mijn taken, Alle taken, kaartjes, taakformulier)
**SQL:** 01 (tabel), 03 (rechten, oppakken, teruggeven, foto), 05 (toewijzen), 11 en 15
(opmerking, vervallen), 21 en 27 (herhaling, Nu of Later), 25 en 26 (vrijwilliger maakt
taak, foto bij de taak), 29 (externen), 35 en 36 (koppeling met meldingen)

Hier staat hoe het nu werkt. De kolommen staan in DATABASE.md (6. taken), de uitleg voor
gebruikers in HANDLEIDING.md en hoe het zo gekomen is in GESCHIEDENIS.md. Een taak uit een
melding staat in `specs/meldingen.md`. Projecten, afdrukken, weekmail en externe partijen
krijgen een eigen spec.

## Waar is het voor
Iedereen ziet welk werk er is, wie het doet en wat er klaar is. Vrijwilligers kiezen zelf
wat ze oppakken; het bestuur en de coördinator plannen en verdelen.

## Hoe het werkt

### De drie statussen
| Status | Betekent | Hoe kom je er |
|---|---|---|
| Open | moet nog gebeuren, van iemand of van niemand | nieuwe taak, of Weer openen |
| Gereed | klaar | Gereed melden; kan alleen als de taak op iemands naam staat |
| Vervallen | niet meer nodig | Laten vervallen; kan alleen bij een open taak |

Van Gereed naar Vervallen gaat dus via Weer openen. Een taak wordt nooit verwijderd,
behalve bij Ongedaan maken direct na het aanmaken.

### Twee schermen
- **Mijn taken** (startscherm): taken op jouw naam, met grote kaartjes, zodat je meteen op
  Gereed melden kunt tikken. Vervallen taken staan hier niet.
- **Alle taken:** kleine kaartjes; tik = open. Een vrijwilliger begint bij "Mijn
  werkgroepen", het bestuur bij "Alle werkgroepen".
- **Volgorde:** eerst de open taken voor Nu, vroegste datum bovenaan en zonder datum
  onderaan. Daaronder dichtgeklapt: **Later**, **Gereed** en (op Alle taken) **Vervallen**.
- Een taak die je net gereed meldde, blijft op zijn plek staan tot je op een menuknop
  tikt. Zo kun je er nog een foto of opmerking bij zetten.
- **Zoeken** op titel, omschrijving of nummer (T17); dit klapt alles open. Een menuknop
  maakt het zoekvak leeg.
- **Keuzelijsten:** Werkgroep, Project, Plek en Datum, en op Alle taken ook Wie. Die
  blijven staan.
- "⚠ Te laat" staat bij een open taak waarvan de datum voorbij is.

### Oppakken en toewijzen
- **Ik doe dit:** een vrije taak van je eigen werkgroep komt op jouw naam.
- **Teruggeven:** je eigen open taak is weer van niemand.
- **Toegewezen aan** (bestuur en coördinator): een keuzelijst met iedereen die meedoet, de
  leden van de werkgroep bovenaan. Een taak heeft hooguit één persoon.

### Gereed melden
- Eén tik. Daarna kan er één foto na afloop en één opmerking (hooguit 500 tekens) bij;
  allebei niet verplicht en later te wijzigen of weg te halen.
- **Weer openen** haalt ook de foto en de opmerking weg. Ongedaan maken zet ze terug.

### Een taak maken en wijzigen
- Verplicht: titel, plek en werkgroep. Kies je een plek, dan vult de app de werkgroep van
  die plek in, als die nog leeg was.
- **Nu of Later:** een nieuwe taak staat op Later, dan is een datum niet verplicht. Bij Nu
  is een datum verplicht; de app vult over 14 dagen in. Een taak uit een melding staat op Nu.
- Niet verplicht: omschrijving en één foto bij de taak.
- **Vrijwilliger en extern:** alleen voor een eigen werkgroep, op eigen naam of op niemands
  naam, zonder project of herhaling. Daarna alleen direct Ongedaan maken, niet wijzigen.
- **Bestuur en coördinator:** ook project, herhaling en elke persoon. Wijzigen kan bij een
  open taak.
- Op elk kaartje staat "Gemaakt door …".

### Terugkerende taak
- Keuzes: elke week, 2 weken, maand, kwartaal, half jaar of jaar.
- Bij gereed melden staat de volgende keer meteen klaar: zelfde titel, omschrijving, plek,
  werkgroep en Nu/Later. Op niemands naam, zonder project en zonder foto.
- **Nieuwe datum:** gerekend vanaf de oude datum, de eerste die na vandaag ligt. Had de taak
  geen datum, dan vanaf vandaag.
- **Weer openen** haalt de volgende keer weg. Is die al opgepakt of gereed, dan blijft hij
  staan en herhaalt de heropende taak niet meer.
- **Stoppen:** laten vervallen, of Niet herhalen kiezen.

### Laten vervallen
- Via Wijzigen, helemaal onderaan. Een reden is verplicht en staat op het kaartje.
- **Weer openen** mag ook de werkgroep. Doet de persoon van wie de taak was niet meer mee,
  dan is de taak weer van niemand.

### Slecht bereik en vergissingen
- Zonder bereik zie je de bewaarde lijst, met de tijd erbij. Foto's zie je dan niet.
- Een knop werkt dan niet: "Er is niets veranderd". Er is geen wachtrij.
- Het scherm verandert pas als de database "gelukt" zegt. Elke actie heeft Ongedaan maken
  (6 seconden).

## Wie mag wat
De database dwingt dit af, tenzij er iets anders staat.

| Wat | Vrijwilliger | Extern | Bestuur en coördinator |
|---|---|---|---|
| Taken zien, met foto's en opmerkingen | alle | eigen werkgroepen en op eigen naam | alle |
| Oppakken | eigen werkgroepen | eigen werkgroepen | alle |
| Teruggeven | eigen taak | eigen taak | via Toegewezen aan |
| Toewijzen aan een ander | nee | nee | ja |
| Gereed melden, Weer openen, foto na afloop, opmerking | eigen werkgroepen en op eigen naam | eigen werkgroepen en op eigen naam | alle |
| Taak maken | eigen werkgroepen | eigen werkgroepen | alle |
| Nieuwe taak weghalen (in de app alleen via Ongedaan maken) | eigen taak, binnen 10 minuten | eigen taak, binnen 10 minuten | zolang hij open is |
| Wijzigen, Laten vervallen | nee | nee | ja |

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Eén persoon per taak; alleen een toegewezen taak kan gereed | november 2026 |
| Niet verwijderen maar laten vervallen; weer openen mag ook de werkgroep | november 2026 |
| Volgende keer pas klaarzetten bij gereed melden, vanaf de oude datum, op niemands naam | november 2026 |
| Vrijwilligers maken zelf taken, alleen voor de eigen werkgroep | december 2026 |
| Foto bij de taak gaat niet mee naar de volgende keer | december 2026 |
| Nieuwe taak staat standaard op Later; de volgende keer krijgt geen project | december 2026 |
| Vrijwilligers zien alle taken, oppakken alleen bij de eigen werkgroep | december 2026 |
| Mijn taken houdt grote kaartjes: gereed melden kost hooguit 3 tikken | december 2026 |
| Reden is verplicht bij laten vervallen | 19 december 2026 |
| Geen geschiedenis per taak, geen sorteren (later-lijst 3 en 47) | december 2026 |

## Acceptance criteria
"Hand" = zelf proberen op de testversie. Een getal is het nummer van de test in dat
bestand (`database/test_…`).

| Nr | Regel | Controle |
|---|---|---|
| TAK-1 | Een vrijwilliger ziet alle taken, een externe alleen de eigen werkgroepen en eigen naam | test_29: 1, 3 en 4 |
| TAK-2 | Oppakken kan alleen bij een eigen werkgroep | test_03: 9 en 10, test_29: 2, 5 en 6 |
| TAK-3 | Een taak die al van een ander is, kun je niet oppakken | **geen test** |
| TAK-4 | Je kunt alleen je eigen taak teruggeven | test_03: 16 (alleen dat het lukt) |
| TAK-5 | Alleen bestuur en coördinator wijzen toe, en alleen aan wie nog meedoet | test_05: 1 t/m 4 |
| TAK-6 | Een taak van niemand kan niet gereed gemeld worden | test_05: 5 |
| TAK-7 | De hele werkgroep kan gereed melden; een andere werkgroep kan niet heropenen | test_03: 12 en 14, test_29: 7 |
| TAK-8 | Een opmerking kan alleen bij gereed of vervallen, hooguit 500 tekens, niet door een andere werkgroep | test_11: 1 t/m 6 en 8 |
| TAK-9 | Weer openen maakt de opmerking leeg | test_11: 7 |
| TAK-10 | Een vrijwilliger maakt alleen een taak voor een eigen werkgroep, op eigen of niemands naam, zonder project of herhaling | test_25: 1 t/m 9 |
| TAK-11 | Een externe maakt alleen een taak voor de eigen werkgroep | test_29: 8 en 9 |
| TAK-12 | Een vrijwilliger kan een taak niet wijzigen, en alleen een eigen nieuwe taak weghalen | test_03: 8, test_25: 11 t/m 14, test_27: 3 |
| TAK-13 | Bij een nieuwe taak kan een vrijwilliger alleen een eigen foto zetten | test_26: 1 en 2 |
| TAK-14 | Bij gereed melden staat de volgende keer klaar, op niemands naam, zonder project en foto | test_21: 1, 4 en 5, test_26: 7, test_27: 5 en 6 |
| TAK-15 | De nieuwe datum ligt na vandaag en houdt het ritme | test_21: 3 en 10 |
| TAK-16 | Weer openen haalt de volgende keer weg, behalve als iemand die al oppakte | test_21: 2 en 6 |
| TAK-17 | Alleen bestuur en coördinator laten vervallen, en alleen een open taak | test_15: 1, 2, 3 en 8 |
| TAK-18 | De werkgroep kan een vervallen taak weer openen, een andere werkgroep niet | test_15: 4, 5 en 10 |
| TAK-19 | Een gereed gemelde taak kan niet verwijderd worden | test_15: 9 |
| TAK-20 | Zonder titel, plek of werkgroep, of bij Nu zonder datum, zegt de app wat er mist | Hand |
| TAK-21 | Gereed melden kost hooguit 3 tikken, plus de foto | Hand |
| TAK-22 | Zonder bereik zie je de bewaarde lijst en verandert een knop niets | Hand (vliegtuigstand) |
| TAK-23 | Ongedaan maken zet ook de foto en de opmerking terug | Hand |

## Bekende gaten
- **Wijzigen kan iemands taak wegnemen.** Heeft het bestuur het formulier Wijzigen open en
  pakt een vrijwilliger de taak intussen op, dan zet Opslaan de oude naam (of niemand)
  terug, zonder waarschuwing. Ook als twee bestuursleden tegelijk wijzigen, wint de
  laatste.
- **Precies tegelijk oppakken:** tikken twee mensen in hetzelfde ogenblik op Ik doe dit, dan
  kan de tweede de eerste ongemerkt vervangen. De kans is klein.
- **TAK-3 heeft geen test**, en bij TAK-4 is niet getest dat andermans taak teruggeven
  geweigerd wordt. De regels staan wel in de database (03).
- **Alleen de app controleert** de reden bij laten vervallen en de datum bij Nu. De database
  laat ze leeg toe.
- **Verouderde tests:** test_03 (1, 2, 4 en 6) en test_26 (5) verwachten nog dat je alleen
  taken van je eigen werkgroep ziet. Sinds SQL 29 is dat bewust ruimer.
