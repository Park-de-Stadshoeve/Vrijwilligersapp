# Spec: weekmail

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `supabase/functions/weekmail/` (tekst en versturen), `afmelden.html`, `beheer.js`
(vinkje en proefmail), `app.js` (openen via een link)
**SQL:** 30 (vinkje), 31 (overdracht onthouden, namen), 32 (versturen en afmelden), 35 (wat er
in de mail komt; vervangt die uit 31)

Hier staat hoe het nu werkt. Instellen, aan- en uitzetten en storingen staan in BEHEER.md
(Weekmail), en hoe het zo gekomen is in GESCHIEDENIS.md. De e-mail bij gevaar is iets anders:
die staat in `specs/meldingen.md`.

## Waar is het voor
Iedereen weet één keer per week wat er van hem verwacht wordt, welke taken nog iemand zoeken en
wat er met zijn meldingen gebeurde, ook wie de app weinig opent.

## Hoe het werkt

### Wanneer en aan wie
- Elke donderdag om 8 uur 's ochtends (Nederlandse tijd). Mislukt het bij iemand, dan volgt om
  9, 10 en 11 uur een nieuwe poging.
- Aan iedereen die meedoet en "Krijgt weekmail?" op Ja heeft. Dat staat standaard op Ja, ook
  voor externen.
- Hooguit één mail per persoon per week. Is niet zeker of een mail weg is, dan stuurt de app hem
  niet nog een keer: liever een keer geen mail dan twee.
- Ook als er niets te melden is, gaat er een mail weg, met die zin erin.

### Wat erin staat
| Deel | Inhoud |
|---|---|
| Jouw taken | te laat, de komende 2 weken en zonder datum; ook taken die een ander van jou overnam of weghaalde |
| Wie pakt dit op? | taken van niemand, te laat t/m 2 weken vooruit of zonder datum; eigen werkgroepen uitgebreid, andere kort |
| Jouw meldingen | taak gemaakt, gereed of geen actie nodig (met reden), in de afgelopen 7 dagen |
| Door jou gemaakt en nu gereed | wie het deed, met de opmerking, in de afgelopen 7 dagen |
| Gereed in je werkgroep | de andere gereed gemelde taken van je werkgroepen, in de afgelopen 7 dagen |
| Voor het bestuur | aantal nieuwe meldingen, hoeveel gevaarlijk en de oudste, en aantal taken te laat |

- Een gereed gemelde taak staat er één keer in. Wat je zelf gereed meldde, staat er niet in.
- De twee delen met gereed gemelde taken tonen elk hooguit 15 taken, daarna "en nog N andere".
- Een leeg deel staat er niet in.
- Er staan geen foto's in, en niet wie een melding deed.

### Links
- De titel van een taak of melding is een link die de app op dat kaartje opent. In de link staat
  alleen het nummer. Je ziet het kaartje pas na het inloggen, en alleen als je het mag zien.
- Op de iPhone opent een link in Safari. Daarom staat in de mail dat je ook kunt zoeken op het
  nummer.

### Afmelden
- Onderaan elke mail staat Afmelden. Dat opent een pagina met één knop, zonder inloggen. Daarna
  kan Ongedaan maken.
- De link zelf meldt nog niet af, want sommige mailprogramma's openen links vanzelf.
- De code in de link kan alleen de weekmail van die persoon aan- of uitzetten.
- Een beheerder kan het vinkje ook zelf zetten.

### Proefmail
Een beheerder kan het overzicht van iemand naar zichzelf sturen. De mail gaat altijd naar het
eigen adres van de beheerder; de persoon zelf krijgt niets.

## Wie mag wat
De database en de Edge Function dwingen dit af.

| Wat | Vrijwilliger | Extern | Bestuur en coördinator | Beheerder |
|---|---|---|---|---|
| Weekmail krijgen | ja | ja | ja, met het deel Voor het bestuur | volgens de eigen rol |
| Taken van andere werkgroepen in de mail | ja | nee, behalve op eigen naam | ja | volgens de eigen rol |
| Eigen weekmail uitzetten | via de mail | via de mail | via de mail | ja |
| Vinkje van een ander wijzigen, proefmail sturen | nee | nee | nee | ja |
| De echte weekmail starten via de app | nee | nee | nee | nee |

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Eén mail per week vervangt losse berichten (later-lijst 4, 12, 49, 50 en 51) | 23 december 2026 |
| Donderdagochtend, standaard aan, ook voor externen en ook als er niets is | 23 december 2026 |
| Geen foto's, en niet wie een melding deed | 23 december 2026 |
| Afmelden zonder inloggen, met een knop om te bevestigen | 23 december 2026 |
| Titels zijn links, met een zin over de iPhone (later-lijst 53) | 24 december 2026 |

## Acceptance criteria
"Hand" = zelf proberen in DEV. Een getal is het nummer van de test in dat bestand
(`database/test_…`). Brevo en het vanzelf starten zijn niet na te bootsen in een test.

| Nr | Regel | Controle |
|---|---|---|
| WEE-1 | Een nieuwe persoon krijgt de weekmail; alleen een beheerder wijzigt het vinkje van een ander | test_30: 1, 2, 4 en 6 |
| WEE-2 | Een externe kan de weekmail krijgen | test_30: 5 |
| WEE-3 | Eigen taken en taken van niemand kloppen | test_31: 1 t/m 3 |
| WEE-4 | Eigen meldingen kloppen, ook met meer taken uit één melding | test_31: 4, test_35: 9 |
| WEE-5 | Gereed gemelde taken staan er één keer in | test_31: 5 en 6, test_35: 9 |
| WEE-6 | Neemt een ander jouw taak over, dan staat dat erin; niet na Ongedaan maken | test_31: 7, 11 en 12 |
| WEE-7 | Alleen bestuur en coördinator krijgen het bestuursdeel | test_31: 8 en 9 |
| WEE-8 | Een externe krijgt geen vrije taken van andere werkgroepen | test_31: 10 |
| WEE-9 | Via de app kan niemand het overzicht van een ander opvragen, de codes zien of de mails starten | test_31: 13, test_32: 11 en 12 |
| WEE-10 | Hooguit één mail per week; na een mislukking een nieuwe poging | test_32: 3 t/m 6 |
| WEE-11 | Wie is afgemeld of gestopt, krijgt niets | test_32: 1 en 7, test_31: 14 |
| WEE-12 | Afmelden en ongedaan maken werkt zonder inloggen, een verzonnen code doet niets | test_32: 8 t/m 10 |
| WEE-13 | Zonder het geheime woord start er niets | test_32: 2 |
| WEE-14 | De mail ziet er goed uit en een titel opent het goede kaartje | Hand (proefmail) |
| WEE-15 | Een proefmail gaat alleen naar de beheerder die op de knop tikte | Hand |
| WEE-16 | Donderdag om 8 uur gaat de mail vanzelf weg | alleen in PROD: Logs van de Edge Function |

## Bekende gaten
- **WEE-16 is nog niet bewezen.** De eerste automatische weekmail is op donderdag 31 december
  2026.
- **Vervalt een taak die op jouw naam staat, dan staat dat niet in de mail** (later-lijst 64). Je ziet de taak
  alleen niet meer. Hetzelfde geldt voor een melder als de taak uit zijn melding vervalt.
- **Een beheerder zonder bestuursrol kan via een proefmail meer zien dan in de app** (later-lijst 65): de
  meldingen van die persoon, en bij een bestuurslid de aantallen voor het bestuur.
- **De lijst "Wie pakt dit op?" heeft geen maximum** (later-lijst 65). Staan er veel taken zonder datum en zonder
  naam open, dan wordt de mail lang.
- Een doorgestuurde weekmail bevat de persoonlijke afmeldlink. Een ander kan daarmee alleen de
  weekmail uitzetten.
- Brevo verstuurt gratis hooguit 300 mails per dag, samen met de inlogcodes.
