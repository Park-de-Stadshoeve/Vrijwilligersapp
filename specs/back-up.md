# Spec: back-up

**Bijgewerkt:** 30 december 2026 (SQL 01 t/m 36)
**Code:** `beheer.js` (scherm Back-up en Back-up terugzetten), `supabase/functions/beheer/`
(gegevens en foto's ophalen en terugzetten)
**SQL:** 12 (onthouden wanneer), 13 (hulpactie bij het afronden), 20 (terugzetten; vervangt die
uit 13), 33 (back-ups van vóór Nu of Later)

Hier staat hoe het nu werkt. De stappen om een back-up te maken of terug te zetten staan in
BEHEER.md (Back-up, en Back-up terugzetten), en hoe het zo gekomen is in GESCHIEDENIS.md.

## Waar is het voor
De gratis versie van Supabase maakt zelf geen back-ups. Raakt het project kwijt of kapot, dan
kan de beheerder alles terugzetten zoals het was bij de laatste back-up, zonder programmeur.

## Hoe het werkt

### Maken
- Een beheerder tikt bij Beheer > Back-up op Back-up downloaden. Dat geeft één zip-bestand.
- Dat doet hij elke maand op een computer. Hij zet het bestand op de afgeschermde map op
  SharePoint, bewaart daar de laatste drie en haalt het uit zijn Downloads.
- Is de laatste back-up ouder dan 31 dagen, dan staat er een waarschuwing bovenaan Gebruikers,
  Werkgroepen, Plekken en Projecten.
- Lukt een foto na twee pogingen niet, dan zegt de app dat er foto's ontbreken. In LEESMIJ.txt in
  het zip-bestand staat welke.

### Wat erin zit
| Wel | Niet |
|---|---|
| werkgroepen, plekken, onderdelen, projecten | de code van de app (die staat op GitHub) |
| gebruikers, met rol, vinkjes en werkgroepen | de Edge Functions en hun geheime sleutels |
| taken en meldingen, met hun koppeling | de instellingen van Supabase en Brevo |
| inlogaccounts (nummer en e-mailadres) | de afmeldcodes van de weekmail (die komen vanzelf nieuw) |
| alle foto's | |

Het bestand bevat dus persoonsgegevens. Er staat geen wachtwoord op.

### Terugzetten
- Alleen voor een ramp, in een nieuw, leeg project: geen taken, geen meldingen, en de beheerder
  is de enige gebruiker. Het kan niet ongedaan gemaakt worden; daarom deze voorwaarde.
- Het gaat in drie delen: gegevens en inlogaccounts, foto's, en afronden. Bij afronden krijgt de
  beheerder zijn eigen account uit de back-up terug en logt hij opnieuw in.
- Nummers blijven gelijk: T17 blijft T17. Nieuwe taken tellen door na het hoogste nummer.
- Oude back-ups (versie 1 en 2) blijven bruikbaar. Nu is het versie 3.
- Alles van na de back-up is weg, en iedereen moet één keer opnieuw inloggen.

## Wie mag wat
De database en de Edge Function dwingen dit af.

| Wat | Vrijwilliger | Extern | Bestuur en coördinator | Beheerder |
|---|---|---|---|---|
| Zien wanneer de laatste back-up was | nee | nee | nee | ja |
| Back-up downloaden | nee | nee | nee | ja |
| Terugzetten in een leeg project | nee | nee | nee | ja |
| Terugzetten als er al gegevens zijn | nee | nee | nee | nee |

## Besluiten die gelden
| Besluit | Datum |
|---|---|
| Elke maand met de hand door een beheerder, naar SharePoint; de laatste drie bewaren | november 2026 |
| Nooit via GitHub: dan staan wachtwoord en persoonsgegevens daar | november 2026 |
| Foto's gaan altijd allemaal mee | november 2026 |
| Terugzetten kan alleen in een lege database | november 2026 |
| Eén keer per jaar oefenen in DEV | november 2026 |

## Acceptance criteria
"Hand" = zelf proberen in DEV. Een getal is het nummer van de test in dat bestand
(`database/test_…`). De hersteltest is het oefenen uit BEHEER.md.

| Nr | Regel | Controle |
|---|---|---|
| BAC-1 | Alleen een beheerder ziet wanneer er back-ups zijn gemaakt, en niemand past dat aan | test_12: 1 t/m 4 |
| BAC-2 | Terugzetten in een database met gegevens wordt geweigerd | test_13: 3, test_20: 1 |
| BAC-3 | Een verkeerd, onvolledig of onbekend bestand wordt geweigerd | test_13: 4 en 5, test_20: 2 |
| BAC-4 | De app kan de database-actie voor terugzetten niet zelf aanroepen | test_13: 1 en 2, test_20: 3 |
| BAC-5 | Een taak uit een back-up van vóór Nu of Later komt op Nu | test_33: 1 en 2 |
| BAC-6 | Een back-up van vóór de weekmail krijgt het vinkje weekmail op Ja | test_30: 8 |
| BAC-7 | Wie geen beheerder is, krijgt van de Edge Function een weigering | alleen in de code gelezen |
| BAC-8 | Het zip-bestand bevat alle gegevens en foto's; ontbrekende foto's worden genoemd | Hand, op een computer |
| BAC-9 | Na terugzetten kloppen aantallen, nummers, koppelingen, foto's en inloggen | Hand: de hersteltest |
| BAC-10 | Na 31 dagen staat er een waarschuwing | Hand |

## Bekende gaten
- **Een mislukte back-up telt toch als gemaakt** (later-lijst 63). De database schrijft de datum
  op vóórdat de foto's zijn opgehaald en het zip-bestand klaar is. Gaat het daarna mis, dan staat
  er toch "Laatste back-up: vandaag" en blijft de waarschuwing 31 dagen weg. Kijk dus altijd of
  het bestand echt in Downloads staat.
- **Kan de app de datum niet ophalen, dan staat er "nog geen back-up gemaakt"** (later-lijst 63).
  Dat kan ook gewoon slecht bereik zijn.
- **De laatste volledige hersteltest was op 28 november 2026** (later-lijst 70). Daarna kwamen er kolommen bij
  (bestand 21 t/m 36). Terugzetten van de gegevens is daarna wel nagebootst, maar niet meer in
  het echt met foto's en inlogaccounts. Er is geen SQL-test van een geslaagde terugzetting.
- **Lukken er bij het terugzetten foto's niet, dan moet dat met de hand** via Supabase > Storage (later-lijst 70).
- Van een taak of melding die per ongeluk weg is, kun je niet los iets terugzetten.
- Nieuwe tabel? Dan ook in BACKUP_TABELLEN en in de actie voor terugzetten zetten (CLAUDE.md,
  Valkuilen). Niets waarschuwt als je dat vergeet (later-lijst 70).
