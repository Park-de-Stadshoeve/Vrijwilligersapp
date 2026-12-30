# Controle vóór samenvoegen met main

Main staat meteen live. Daarom loopt Claude deze lijst na voordat een branch met main wordt
samengevoegd. GitHub test bij elke push al de SQL en een paar lijstjes (BEHEER.md,
"Automatische controle"). Hier staat wat GitHub niet ziet.

**Voor de eigenaar:** vraag "loop REVIEW.md na" als Claude het niet uit zichzelf doet. Je
krijgt een kort verslag en beslist daarna zelf of het naar main mag.

## Hoe Claude dit doet
1. Haal de laatste versie op en bekijk alles wat anders is dan op main:
   `git diff origin/main...HEAD`. Lees de wijziging zelf, niet alleen de samenvatting.
2. Kies hieronder wat van toepassing is. Deel A geldt altijd.
3. Controleer elk punt echt. Kan dat niet, schrijf dan "niet gecontroleerd" en waarom.
4. Los fouten op in dezelfde branch, push, en loop de geraakte punten opnieuw na.
5. Geef het verslag (onderaan) en wacht op akkoord. Voeg nooit samen zonder akkoord.

## A. Altijd
- [ ] **Controle op GitHub is groen** voor de laatste commit van de branch.
- [ ] **Niets geheims of persoonlijks.** De repository is openbaar, ook oude commits. Geen
      echte namen, e-mailadressen, geheime sleutels, afmeldlinks of interne stukken. Zoek met
      het commando onder "Zoeken naar geheimen", en kijk zelf naar namen en schermafdrukken.
- [ ] **Alleen wat is afgesproken.** Vergelijk met de intent of de vraag van de eigenaar.
      Iets extra's gaat eruit, of naar LATER.md.
- [ ] **Alle acceptance criteria zijn nagelopen**, met een test of op de telefoon.
- [ ] **Geen vergeten bestanden:** alles is gecommit, en er zit niets bij wat er niet hoort.
- [ ] **Documenten kloppen:** de spec in specs/, GESCHIEDENIS.md (gedaan en getest), LATER.md
      en "Nu bezig" in CLAUDE.md. BEHEER.md en DATABASE.md als er iets voor de beheerder
      of de database verandert.

## B. Als de app verandert (html, css, js)
- [ ] **De eigenaar heeft de testversie op de telefoon geprobeerd**, of zelf gezegd dat het
      mag worden overgeslagen.
- [ ] **Bekeken op 375 pixels breed**, voor elke rol die er iets van merkt: vrijwilliger,
      extern, bestuur, beheerder.
- [ ] **UI-regels uit CLAUDE.md:** knoppen minstens 48 hoog, tekst minstens 16, niet alleen
      kleur, eenvoudige woorden, Ongedaan maken waar het kan.
- [ ] **Het gaat ook goed als het misgaat:** geen bereik, een lege lijst, twee keer tikken, of
      iemand anders die intussen hetzelfde wijzigt.
- [ ] **Tekst van gebruikers** komt met textContent op het scherm, niet met innerHTML.
      Anders kan iemand via een titel of toelichting code laten uitvoeren.
- [ ] **Functienamen zijn nieuw:** alle scripts delen één naamruimte.
- [ ] **APP_VERSIE en "Wat is er nieuw"** hebben de datum van vandaag, en HANDLEIDING.md
      beschrijft wat er nu anders is. Verandert de app niet, dan blijft de datum staan.

## C. Als de database verandert (database/)
- [ ] **Een nieuw nummer en een eigen test.** Een SQL-bestand dat al in PROD staat, wordt niet
      meer aangepast.
- [ ] **De test probeert ook wat niet mag**, per rol, ook voor extern en voor wie gestopt is.
- [ ] **Rechten staan in de database**, niet alleen in de app. Nieuwe tabel: rijbeveiliging en
      GRANT. Functie met een nieuwe naam: `revoke` van
      public en anon.
- [ ] **De valkuilen uit CLAUDE.md** zijn nagelopen, vooral: where bij delete en update, en de
      back-up bij een nieuwe tabel of verplichte kolom.
- [ ] **Uitgevoerd in DEV**, met de test erbij, en daar goed.
- [ ] **Uitgevoerd in PROD, vóór het samenvoegen.** Vraag dit aan de eigenaar; Claude kan het
      niet zien. Zonder deze stap laadt de echte app misschien niet meer.

## D. Als een Edge Function verandert (supabase/functions/)
- [ ] **De functie controleert zelf wie hem aanroept**, of kan geen kwaad als iedereen dat doet.
      Zo werkt gevaar-mail: die leest alles zelf na en mailt hooguit één keer per melding.
- [ ] **Geheime sleutels** komen uit Secrets en staan niet in de code of in een foutmelding.
- [ ] **Opnieuw geplakt** in DEV en geprobeerd, en daarna in PROD, vóór het samenvoegen. Vraag
      dit aan de eigenaar.

## E. Privacy en kosten
Alleen als er een gegeven, foto, mail of dienst bij komt.
- [ ] Is dit gegeven echt nodig, wie ziet het, en hoe lang blijft het bewaard?
- [ ] Staat het goed in het kopje Privacy in HANDLEIDING.md, en in DATABASE.md?
- [ ] De eigenaar weet wat het kost, en of er gegevens buiten de EU komen.

## Zoeken naar geheimen
Dit zoekt in alles wat de branch toevoegt, ook in tussentijdse commits. Geen uitkomst is goed.
Het vindt geen namen: die moet Claude zelf zien.

```bash
git log -p origin/main..HEAD | grep -E '^\+' \
  | grep -nE 'sb_secret_[A-Za-z0-9]|xkeysib-[A-Za-z0-9]|eyJ[A-Za-z0-9_-]{20}|BEGIN [A-Z ]*PRIVATE KEY|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}' \
  | grep -vE '(info|app)@parkdestadshoeve\.nl|noreply@anthropic\.com|@voorbeeld\.(nl|invalid)'
```

Staat er toch een echte sleutel in, ook in een oude commit? Dan is weghalen niet genoeg: de
eigenaar maakt meteen een nieuwe sleutel in Supabase of Brevo.

## Na het samenvoegen
- [ ] De controle op main is groen en https://app.parkdestadshoeve.nl opent.
- [ ] Veranderde de app: de eigenaar opent hem op de telefoon en ziet het nieuwe versienummer
      onderaan de Hulp.
- [ ] Gaat het mis? Zet main terug met `git revert -m 1 <nummer van de samenvoeging>`. Dat
      haalt de code terug, maar niet de SQL.

## Verslag
Kort, in deze vorm:

- **Oordeel:** mag naar main, of nog niet.
- **Eerst oplossen:** wat fout is, met bestand en regel, en wat een gebruiker ervan merkt.
- **Mag later:** kleine punten, met een voorstel voor LATER.md.
- **Niet gecontroleerd:** wat Claude niet kon zien, zoals een echte telefoon, mail of PROD.
- **Jij moet nog:** bijvoorbeeld SQL in PROD, functie plakken of testen op de telefoon.

Noem alleen echte problemen. Niets gevonden is ook een goede uitkomst.
