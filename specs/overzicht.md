# Spec: overzicht

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `rapportage.js` (het scherm), `app.js` (geel balkje boven de lijst)
**SQL:** 22 (taken), 23 (datum bij Geen actie nodig, groepen bij "Hoe snel?"), 24
(projecten), 35 (de cijfers over meldingen; vervangt die uit 23)

Hier staat hoe het nu werkt. De uitleg voor gebruikers staat in HANDLEIDING.md en BEHEER.md,
en hoe het zo gekomen is in GESCHIEDENIS.md.

## Waar is het voor
Bestuur en coördinator zien in één scherm hoe het met het onderhoud gaat, bijvoorbeeld voor
de bestuursvergadering: wat ligt er, wat is te laat, wie moeten we nog vragen, en waar gaat
vaak iets kapot.

## Hoe het werkt

### Het scherm
- Knop Overzicht rechtsboven, alleen voor bestuur en coördinator.
- Alleen aantallen, geen namen van mensen.
- **Periode:** Afgelopen maand (vandaag en de 29 dagen ervoor), Dit kwartaal of Dit jaar
  (vanaf de eerste dag daarvan). Vandaag telt mee. Dagen zijn Nederlandse dagen.
- De database rekent alles uit. De cijfers worden niet op het toestel bewaard, dus zonder
  bereik werkt het scherm niet. Lukt één deel niet, dan zie je een foutmelding en geen half
  overzicht.

### Taken, per werkgroep
| Cijfer | Telt | Gaat over |
|---|---|---|
| Open | alle open taken, ook Later en zonder datum | nu |
| Te laat | open, en de datum is voorbij | nu |
| Komende 30 dagen | open, met een datum van vandaag t/m 29 dagen later | nu |
| Van niemand | hoeveel van die komende 30 dagen nog niemand doet | nu |
| Gereed | gereed gemeld, en nu nog steeds gereed | de periode |
| Vervallen | vervallen, en nu nog steeds vervallen | de periode |

- Van een terugkerende taak telt alleen de eerstvolgende keer.
- Een uitgezette werkgroep staat er alleen in als er iets te tellen is, met "(uit)".

### Meldingen
- **Nog nieuw:** nu, ook van vóór de periode. Er is geen taak van en er is niet gekozen voor
  Geen actie nodig.
- Alles hieronder gaat over meldingen die **in de periode gemeld** zijn:
  - **Gemeld:** hoeveel, en hoeveel daarvan gevaarlijk.
  - **Hoe snel gebeurde er iets mee:** van melden tot de eerste taak of Geen actie nodig.
  - **Hoe snel was het opgelost:** van melden tot de laatste taak gereed is. Meldingen met
    Geen actie nodig tellen hier niet mee.
  - **Per plek:** alleen plekken met een melding, de meeste bovenaan.
- "Hoe snel" staat in groepen (minder dan 1 dag, 1–3, 4–7, 8–14, 15–30, meer dan 30 dagen,
  nog niet), niet als gemiddelde. Een dag is 24 uur. Gevaarlijke meldingen staan ook apart.
- Een melding met meer taken telt één keer.

### Projecten
Per project: open, te laat, klaar ("5 van 8") en de datum van de laatste open taak. Dit gaat
over nu, niet over de periode. Vervallen taken tellen niet mee. Afgeronde projecten staan
dichtgeklapt onderaan.

### Op een getal tikken
- Een onderstreept getal opent Alle taken of Meldingen met de keuzes die erbij horen.
- Past de keuze niet in een keuzelijst (een periode, of alleen Nieuw), dan staat er een geel
  balkje boven de lijst. Dat gaat weg met "✕ Weghalen" of een tik op een menuknop.
- Niet aan te tikken: een 0, de tabellen "Hoe snel?", en een werkgroep of plek die uit staat.

## Wie mag wat
De database dwingt dit af. Wie geen bestuur of coördinator is, krijgt een weigering, ook als
iemand de knop zou omzeilen.

| Wat | Vrijwilliger | Extern | Beheerder zonder bestuursrol | Bestuur en coördinator |
|---|---|---|---|---|
| Overzicht zien | nee | nee | nee | ja |

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Alleen aantallen, geen namen | november 2026 |
| Tabellen en vakjes, geen grafieken en geen percentages | november 2026 |
| Hooguit 30 dagen vooruit | november 2026 |
| "Hoe snel" in groepen, geen gemiddelde | november 2026 |
| Meldingen per plek, niet per werkgroep: een melding heeft geen werkgroep | november 2026 |
| Wanneer een project is afgerond, wordt niet bewaard | november 2026 |
| Getallen zijn aan te tikken, behalve bij "Hoe snel?" (later-lijst 46) | 21 december 2026 |

## Acceptance criteria
"Hand" = zelf proberen op de testversie. Een getal is het nummer van de test in dat
bestand (`database/test_…`).

| Nr | Regel | Controle |
|---|---|---|
| OVZ-1 | Een vrijwilliger krijgt de cijfers niet, ook niet buiten de knop om | test_22: 5, test_23: 9, test_24: 5 |
| OVZ-2 | Taken worden per werkgroep goed geteld, nu en in de periode | test_22: 1, 2 en 7 |
| OVZ-3 | Een uitgezette werkgroep staat er alleen in als er iets te tellen is | test_22: 3 |
| OVZ-4 | Een periode die niet klopt, wordt geweigerd | test_22: 6, test_23: 10 |
| OVZ-5 | Gemeld telt alleen de periode, Nog nieuw telt alles | test_23: 1 en 2 |
| OVZ-6 | "Hoe snel" valt in de goede groep, ook precies op de grens | test_23: 3, 4 en 11 |
| OVZ-7 | De plekken en aantallen kloppen | test_23: 5 |
| OVZ-8 | De database onthoudt zelf wanneer Geen actie nodig is gekozen | test_23: 6 t/m 8 |
| OVZ-9 | Een melding met meer taken telt één keer, en is pas opgelost als alles gereed is | test_35: 13 |
| OVZ-10 | De cijfers per project kloppen, zonder vervallen taken | test_24: 1 t/m 4 |
| OVZ-11 | Een getal aantikken toont evenveel taken of meldingen als het getal | Hand |
| OVZ-12 | Het gele balkje gaat weg met Weghalen of een menuknop | Hand |
| OVZ-13 | Zonder bereik zie je een uitleg en Opnieuw proberen | Hand (vliegtuigstand) |

## Bekende gaten
- **Je kunt niet terugkijken naar een vorig jaar of kwartaal.** Vanaf 1 januari beginnen Dit
  jaar en Dit kwartaal opnieuw. De gegevens blijven wel bewaard (later-lijst 59).
- **Tik op een getal toont de lijst die al op het toestel stond.** De cijfers komen vers uit de
  database, maar de lijst wordt niet opnieuw opgehaald. Heeft iemand net iets veranderd, dan
  kan het aantal verschillen tot je op een menuknop tikt (later-lijst 59).
- **De uitleg op het scherm zit er één dag naast.** Er staat "vandaag of in de 30 dagen
  hierna"; geteld wordt vandaag en de 29 dagen erna (later-lijst 59).
- **De controlevraag onderaan bestand 22** (later-lijst 59) telt bij Gereed en Vervallen één dag meer dan het
  scherm. Verschilt het een beetje, dan kan dat daardoor komen.
- Meldingen die vóór bestand 23 op Geen actie nodig zijn gezet, staan bij "Hoe snel gebeurde er
  iets mee" onder Nog niet.
