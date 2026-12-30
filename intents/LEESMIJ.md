# Intents en specs: hoe werkt het?

| Map | Vraag die het beantwoordt |
|---|---|
| `specs/` | Hoe werkt de app **nu**? Eén bestand per onderdeel. |
| `intents/` | Wat gaan we **veranderen**, en waarom? Eén map per punt van de later-lijst. |
| `GESCHIEDENIS.md` | Hoe is het **gegaan**? |

## Van idee tot klaar
1. **Idee** komt op de later-lijst (`LATER.md`), met een nummer.
2. **intent.md**: gaan we het doen, dan maakt Claude `intents/<nummer>-<naam>/` (kopie van
   `SJABLOON`) en stelt vragen. De eigenaar keurt de intent goed.
3. **spec.md**: hoe gaat het werken, met de acceptance criteria. De eigenaar keurt goed.
4. **plan.md**: welke bestanden, welke volgorde, welke risico's. Pas na akkoord bouwt Claude.
5. **Testen**: elk acceptance criterium wordt gecontroleerd, met een test of op de telefoon.
6. **Klaar**: Claude werkt het bestand in `specs/` bij, en LATER.md en GESCHIEDENIS.md.
   De map in `intents/` blijft staan en verandert daarna niet meer.

**Klein punt** (één scherm, geen wijziging in database of rechten)? Dan is alleen
`intent.md` genoeg, met de acceptance criteria erin.

## Afspraken
- Kopjes zoals intent, spec en acceptance criteria zijn Engels, de tekst is Nederlands (B1).
- Akkoord geeft de eigenaar in het gesprek met Claude. Claude zet de datum bij "Status".
- **Deze bestanden zijn openbaar.** Geen namen, e-mailadressen, geheime sleutels of
  interne stukken van de stichting. Die horen in `intern/`.
