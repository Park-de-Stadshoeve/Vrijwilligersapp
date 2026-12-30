# Beheerhandleiding Vrijwilligersapp

Deze handleiding is voor de beheerder van de app. Je hoeft geen programmeur te zijn.
Stand: inloggen en alles rond taken werkt met de database (Supabase): bekijken,
"Ik doe dit", "Teruggeven", "Gereed melden", "Weer openen", toewijzen met de
keuzelijst, nieuwe taak, wijzigen en de foto na afloop. In de keuzelijst staan eerst
de leden van de werkgroep van de taak, dan alle anderen; wie gestopt is staat er
niet in. Plekken en werkgroepen komen ook uit de database.
Meldingen werken ook met de database: melden met foto, en op "Meldingen" de status
(vrijwilligers zien alleen hun eigen meldingen, bestuur alle). "Ongedaan maken" na
het melden trekt de melding in. Bestuur handelt meldingen af op het scherm Meldingen:
- **Maak taak**: het taakformulier is alvast ingevuld (deadline morgen bij gevaarlijk,
  anders over twee weken). Taak en melding worden in één keer gekoppeld. Bij de taak
  ziet de werkgroep de foto, de toelichting en wie het meldde.
- **+ Nog een taak** (`database/35_meer_taken.sql`): hooguit 3 taken per melding.
  De melding is pas Gereed als alle taken gereed zijn; een vervallen taak telt niet
  mee. Toevoegen kan ook als de melding al Gereed is (hij gaat dan weer open).
  Krijgt iemand "Iemand anders heeft net iets veranderd aan de taken van deze
  melding"? Dan was een ander bestuurslid net eerder. Tik op Meldingen en kijk wat
  er al is.
- **Geen actie nodig**: met een verplichte toelichting, die de melder te zien krijgt.
  Met **Weer openen** zet je hem terug op "Nieuw".
De e-mail bij een gevaarlijke melding komt later (daarvoor is eerst de e-maildienst
nodig).

Lukt een knop niet, dan staat onderaan wat er mis is. Bijvoorbeeld "Iemand anders
heeft deze taak al opgepakt" (de app haalt dan de nieuwste lijst op) of "Geen
verbinding. Er is niets veranderd." De app onthoudt een mislukte tik niet: probeer
het opnieuw als je bereik hebt. Bij een tik op "Mijn taken" of "Alle taken" haalt de
app de nieuwste taken op.

## Waar staat de app?
- **Code:** GitHub, organisatie `park-de-stadshoeve`, repository `Vrijwilligersapp`.
- **Online:** https://app.parkdestadshoeve.nl (het oude adres
  park-de-stadshoeve.github.io/Vrijwilligersapp stuurt hier vanzelf naartoe).
- **Wat is nodig voor dit adres?**
  - Het domein parkdestadshoeve.nl blijft betaald bij Digiworks.
  - Bij Digiworks staat de DNS-regel `app` CNAME `park-de-stadshoeve.github.io`
    en de TXT-regel `_github-pages-challenge-park-de-stadshoeve` (bewijs voor
    GitHub dat het domein van ons is). Haal die nooit weg.
  - In de repository staat het bestand `CNAME` met `app.parkdestadshoeve.nl`.
    Niet verwijderen of wijzigen.
  - GitHub > repository > **Settings** > **Pages**: **Custom domain** =
    `app.parkdestadshoeve.nl`, **Enforce HTTPS** aan.
- **Werkt de app niet meer op dit adres?** Kijk eerst bij GitHub > repository >
  **Settings** > **Pages** of daar een fout staat. Daarna bij Digiworks of de
  regels er nog staan.
- **Database:** Supabase. Er zijn twee projecten:
  - **PROD** = `vrijwilligersapp` (de echte app, echte gegevens).
  - **DEV** = `vrijwilligersapp-test` (alleen verzonnen gegevens, om uit te proberen).
  Welke de app gebruikt, hangt af van het adres (zie `instellingen.js`):
  app.parkdestadshoeve.nl = PROD, elk ander adres = DEV.

## Testversie (DEV)
Nieuwe dingen probeer je eerst uit in de testversie, zodat de vrijwilligers er geen
last van hebben.

- **Adres:** https://park-de-stadshoeve.github.io/Vrijwilligersapp-test/
- **Herken je hem?** Paarse balk bovenaan en een gele strook "TESTVERSIE – alleen
  testgegevens". Op het beginscherm heet hij "TEST Stadshoeve".
- **Database:** altijd het testproject `vrijwilligersapp-test`. Inloggen doe je met
  een account dat in het testproject staat.
- **Waar komt hij vandaan?** Uit de repository `Vrijwilligersapp-test` (organisatie
  `park-de-stadshoeve`). Daarin staat alleen een automatische taak die de code uit
  `Vrijwilligersapp` ophaalt. Een kopie van die taak staat hier in
  `testversie/testversie-neerzetten.yml`.

**Een nieuwe versie testen:**
1. Maak de wijziging op een branch (zijspoor) in `Vrijwilligersapp`, niet op `main`.
2. Nieuwe SQL? Voer die eerst uit in het testproject.
3. Ga naar GitHub > `Vrijwilligersapp-test` > tabblad **Actions** > **Testversie
   neerzetten** > **Run workflow**, vul de naam van de branch in en klik op de groene
   knop. Na een minuut of twee staat hij online.
4. Test op de telefoon (op het testadres).
5. Goed? Voeg de branch samen met `main` (dan staat hij in de echte app) en voer
   nieuwe SQL ook uit in het PROD-project. Daarna mag je de testversie weer op
   `main` zetten (stap 3 met `main`).

**Eenmalig opzetten** (al gedaan als de testversie werkt):
1. Maak in de organisatie een nieuwe repository `Vrijwilligersapp-test`, **Public**
   (GitHub Pages is alleen gratis bij openbare repositories; er staat niets geheims in).
2. Maak daarin het bestand `.github/workflows/testversie-neerzetten.yml` met de inhoud
   van `testversie/testversie-neerzetten.yml` uit deze repository.
3. `Vrijwilligersapp-test` > **Settings** > **Pages** > bij **Source** kies
   **GitHub Actions**. Geen Custom domain invullen.
4. Start de taak (zie hierboven, met `main`).
5. Supabase > testproject > **Authentication** > **URL Configuration**: zet de
   **Site URL** op het testadres en voeg het testadres toe bij **Redirect URLs**.
6. Supabase > testproject > **Edge Functions** > **Secrets**: zet `APP_ADRES` op het
   testadres (dan wijst de knop in de gevaar-mail uit het testproject naar de
   testversie).

## Welk bestand doet wat?
| Bestand | Wat staat erin | Wanneer pas je het aan? |
|---|---|---|
| `index.html` | Het geraamte: kopbalk, middenruimte, menu onderaan | Zelden |
| `stijl.css` | Het uiterlijk: kleuren, groottes, knoppen | Kleur of tekstgrootte veranderen |
| `app.js` | De logica, taken ophalen uit de database, de voorbeeldmeldingen | Plekken, werkgroepen, termijnen |
| `instellingen.js` | Adres en publieke sleutel van beide databases (PROD en DEV) | Bij een ander Supabase-project |
| `testversie/` | Kopie van de automatische taak voor de repository `Vrijwilligersapp-test` | Zelden; daarna ook daar aanpassen |
| `beheer-lijsten.js` | Het beheerscherm, deel werkgroepen, plekken en projecten | Zelden |
| `beheer.js` | Het beheerscherm (knop "Beheer", alleen voor beheerders) | Zelden |
| `rapportage.js` | Scherm "Overzicht" met cijfers (knop "Overzicht", alleen bestuur en coördinator) | Als er cijfers bij moeten |
| `inloggen.js` | Inlogscherm met code uit de mail, uitloggen, "wie ben ik" | Zelden |
| `afdrukken.js` | Knoppen "Afdrukken" (één taak of melding op één A4) en "Lijst afdrukken" (lijst als tabel); alleen bestuur en coördinator | Als er iets anders op het papier moet |
| `hulp.js` | Knop "Hulp": welk stuk uit `HANDLEIDING.md` bij welk scherm hoort | Als je een kopje in de handleiding hernoemt |
| `HANDLEIDING.md` | Handleiding voor iedereen, met delen per rol; de app toont hem bij "Hulp" | Als er iets in de app verandert |
| `CLAUDE.md` | Afspraken en werkwijze voor Claude, valkuilen en wat er nu loopt | Als er afspraken veranderen |
| `REVIEW.md` | Wat Claude naloopt voordat een wijziging naar main gaat | Als er iets misging dat de lijst had moeten vangen |
| `GESCHIEDENIS.md` | Wat er gebouwd, besloten en getest is, per onderdeel | Na elke wijziging (doet Claude) |
| `LATER.md` | De later-lijst: ideeën, wat gebouwd is en wat vervallen is | Bij een nieuw idee |
| `specs/` | Hoe elk onderdeel van de app nu werkt, met de acceptance criteria | Na elke wijziging (doet Claude) |
| `intents/` | Wat we gaan veranderen, één map per punt (uitleg in `intents/LEESMIJ.md`) | Bij een nieuw punt |
| `DATABASE.md` | Ontwerp van de database: welke gegevens, wie mag wat | Als de opbouw of de rechten veranderen |
| `database/` | De SQL-bestanden die de database opbouwen (uitleg in `database/LEESMIJ.md`) | Alleen bij het opzetten van een nieuwe database |
| `manifest.json` | Naam, icoon en kleur van de app op het beginscherm | Andere naam of kleur |
| `service-worker.js` | Bewaart de app op de telefoon voor slecht bereik | Als je een bestand toevoegt |
| `iconen/` | Het app-icoon (de kip) in drie maten (180, 192 en 512 pixels), een ronde variant voor Android (`icoon-512-rond.png`) en het woordlogo voor het inlogscherm (`woordlogo.jpg`) | Nieuw logo |
| `supabase/functions/gevaar-mail/` | Edge Function: e-mail bij een gevaarlijke melding (draait bij Supabase) | Zelden; daarna opnieuw plakken bij Supabase |
| `supabase/functions/beheer/` | Edge Function: iemand toevoegen, e-mailadres wijzigen, welkomstmail, back-up (draait bij Supabase) | Zelden; daarna opnieuw plakken bij Supabase |
| `afmelden.html` | Pagina die opent als je in de weekmail op Afmelden tikt (staat los van de app) | Tekst van de afmeldpagina |
| `supabase/functions/weekmail/` | Edge Function: het weekoverzicht per e-mail (draait bij Supabase) | Tekst van de weekmail; daarna opnieuw plakken bij Supabase |
| `.github/workflows/` | Automatische taken van GitHub: databases wakker houden, en de controle bij elke push | Zelden |
| `tests/` | Wat de automatische controle doet, met een nagebootste database. Nooit uitvoeren in Supabase | Zelden |

## De app op het beginscherm zetten
Vertel vrijwilligers dit bij de start. Het hoeft maar één keer per telefoon.
- **iPhone (Safari):** open de link, tik op het deelknopje (vierkantje met pijl
  omhoog), kies **Zet op beginscherm** en tik op **Voeg toe**.
  Dit werkt alleen in Safari, niet in Chrome op de iPhone.
- **Android (Chrome):** open de link, tik op de drie puntjes rechtsboven en kies
  **App installeren** of **Toevoegen aan startscherm**.

Daarna staat er een icoon met de kip en de naam "Stadshoeve" op het beginscherm.

## Inloggen
Iedereen logt één keer per toestel in. Daarna blijft de app ingelogd, tot je op
**Uitloggen** (rechtsboven) tikt.
1. Vul je e-mailadres in en tik op **Stuur mij een code**.
2. Je krijgt een mail met een code van 6 cijfers. Typ die over in de app.

Waarom een code en geen link? Op de iPhone opent een link in de mail in Safari, niet in
de app op het beginscherm. Je zou dan in de app niet ingelogd zijn. Een code werkt overal.

Alleen e-mailadressen die de beheerder heeft toegevoegd kunnen inloggen.

## Instellingen in Supabase voor inloggen
Eenmalig, bij een nieuw project:
- **Authentication** > **Sign In / Providers**: **Allow new users to sign up** uit.
  Bij **Email**: **Email OTP Length** = 6 en **Email OTP Expiration** = `3600` (één
  uur; zo staat het in de mail).
- **Authentication** > **URL Configuration**: **Site URL** en bij **Redirect URLs**:
  `https://app.parkdestadshoeve.nl/`
- **Mail via Brevo** (de ingebouwde mail van Supabase stuurt maar 2 mails per uur):
  1. Brevo > je naam rechtsboven > **Senders, Domains & Dedicated IPs**: bij
     **Domains** staat parkdestadshoeve.nl met groene vinkjes; bij **Senders** staat
     het afzenderadres `app@parkdestadshoeve.nl` als "Verified" (From name
     `Park de Stadshoeve - vrijwilligers app`).
     Staat er bij het domein "Not authenticated", dan ondertekent Brevo met zijn
     eigen domein en zet Outlook "Unverified" bij elke mail. Klik op
     **Authenticate domain** (branded subdomain mag je overslaan) en kijk welke
     DNS-regel fout staat. Brevo eist zijn eigen adres in de DMARC-regel. De
     regel `_dmarc` bij Digiworks hoort te zijn:
     `v=DMARC1; p=none; rua=mailto:rua@dmarc.brevo.com,mailto:info@parkdestadshoeve.nl`
  2. Brevo > je naam rechtsboven > **SMTP & API** > tabblad **SMTP**: noteer de
     **Login** (eindigt op `@smtp-brevo.com`) en klik op **Generate a new SMTP key**
     (naam `supabase-inlog`). De sleutel begint met `xsmtpsib-` en is **geheim**:
     plak hem alleen in stap 3. Een sleutel die met `xkeysib-` begint is de verkeerde
     soort.
  3. Supabase > **Authentication** > **Emails** > **SMTP Settings**: **Enable Custom
     SMTP** aan. Sender email = het afzenderadres uit stap 1, Sender name =
     `Park de Stadshoeve - vrijwilligers app`, Host = `smtp-relay.brevo.com`,
     Port = `587`, Username = de
     Login uit stap 2, Password = de sleutel. **Save**.
  4. Melding "De mail met de code kon niet worden verstuurd" (bij Supabase heet dit
     "Error sending magic link email")? Kijk in Supabase > **Logs** > **Auth** en zoek
     in de foutregel het stukje achter `"error"`.
     `no such host` = Supabase kon Brevo even niet vinden: een tijdelijke storing.
     Wacht een kwartier en vraag een code aan voor jezelf. Blijft het zo, herstart
     dan het project (**Project Settings** > **General** > **Restart project**).
     `535 Authentication failed` = Username of sleutel klopt niet: maak een nieuwe
     sleutel, plak opnieuw zonder spaties, en verwijder de oude in Brevo.
- **Mail met code:** Supabase > **Authentication** > **Emails** > **Templates** >
  **Magic Link**. Onderwerp: `Je inlogcode voor de app van Park de Stadshoeve`.
  Tekst (vervang alles):
  ```html
  <h2>Je inlogcode</h2>
  <p>Hallo,</p>
  <p>Vul deze code in de app in:</p>
  <p style="font-size:32px; font-weight:bold; letter-spacing:6px;">{{ .Token }}</p>
  <p>De code werkt één uur en maar één keer.</p>
  <p>Heb je niet geprobeerd in te loggen? Dan kun je deze mail negeren.</p>
  <p>Groet,<br>Park de Stadshoeve</p>
  ```
  `{{ .Token }}` wordt de code van 6 cijfers. Zet er geen link in: op de iPhone opent
  die in Safari en niet in de app.

## Het beheerscherm
Wie het vinkje beheerder heeft (`is_beheerder` in de tabel gebruikers), ziet rechtsboven
de knop **Beheer**. Bovenaan staan vijf keuzeknoppen: **Gebruikers**, **Werkgroepen**,
**Plekken**, **Projecten** en **Back-up**. Die blijven staan als je naar beneden scrollt, zodat je
altijd ziet waar je bent en meteen kunt wisselen. Onder **Gebruikers** staan alle
gebruikers: naam, rol, werkgroepen en de vinkjes "Beheerder" en "Krijgt mail bij
gevaar". Bij wie de weekmail uit staat, zie je "Krijgt geen weekmail". Wie gestopt
is, staat onderaan.

- Terug naar de app: tik op een knop in het menu onderaan.
- Het beheerscherm werkt alleen met bereik. De lijst wordt (expres) niet op de
  telefoon bewaard.
- Zie je de knop niet, terwijl je wel beheerder bent? Log uit en weer in.
- **Iemand toevoegen:** tik op **+ Iemand toevoegen**. Vul het e-mailadres, de
  voornaam en de eerste letter(s) van de achternaam in (niet de hele
  achternaam), kies rol en werkgroepen en tik op **Toevoegen**. Bij een
  achternaam met tussenvoegsel mag je tot 3 letters invullen, bijvoorbeeld
  **vdP** voor van der Pol; meer passen er niet in het vakje. De letters zie je alleen als
  twee mensen dezelfde voornaam hebben ("Piet vdP."). Vergist? Tik meteen op **Ongedaan maken** (kan tot 10 minuten
  na het toevoegen, zolang de persoon nog niets heeft gedaan).
  Bij **Welkomstmail sturen?** staat standaard **Ja**: de persoon krijgt een mail
  met het adres van de app en uitleg over installeren en inloggen. De mail gaat
  pas na een paar seconden weg; tik je op **Ongedaan maken**, dan gaat er niets.
  Kies **Nee** als je het liever zelf laat weten.
- **Welkomstmail (opnieuw) sturen:** tik op **Wijzigen** bij de persoon en dan op
  **✉ Welkomstmail sturen**. Handig als uitnodiging voor iemand die al in de app
  staat, of als iemand de mail kwijt is. De mail gaat naar het opgeslagen
  e-mailadres (sla een nieuw adres dus eerst op). Na een paar seconden gaat hij
  weg; tot dan kun je **Ongedaan maken**.
  - Afzender is `AFZENDER_EMAIL` bij de Secrets in Supabase, dezelfde als bij de
    e-mail bij gevaar.
  - De tekst van de mail staat in `supabase/functions/beheer/index.ts` (zoek
    op `maakWelkomstmail`). Na een wijziging de functie opnieuw plakken.
  - Komt de mail niet aan? Laat de persoon in de map ongewenste mail kijken.
    Kijk anders bij Brevo > **Transactional** > **Logs**.
- **Iemand wijzigen:** tik op **Wijzigen** bij de persoon. Je kunt het e-mailadres,
  de voornaam, de letter van de achternaam, de rol, de werkgroepen en de
  vinkjes aanpassen. Tik op **Opslaan**. Vergist? Tik meteen op **Ongedaan maken**.
- **Weekmail aan of uit:** bij toevoegen en wijzigen staat **Krijgt weekmail?**,
  standaard op **Ja** (ook voor externen). Wil iemand de weekmail niet, kies dan
  **Nee**. De e-mail bij gevaar staat hier los van. Stopt iemand en doet hij of zij
  later weer mee, dan geldt de oude keuze nog. (Het vinkje staat in
  `database/30_weekmail.sql`. Zie "Weekmail" hieronder.)
- **Ander e-mailadres:** de persoon blijft ingelogd. Bij de volgende keer inloggen
  gebruikt hij of zij het nieuwe adres.
- **Na een wijziging van rol of werkgroep:** vraag de persoon de app helemaal af te
  sluiten en opnieuw te openen (of uit en weer in te loggen). Wat iemand mag, klopt
  meteen; de knoppen en schermen passen zich pas na opnieuw openen aan. Een nieuwe
  naam staat ook bij oude taken en meldingen.
- **Er blijft altijd minstens één beheerder.** Wil je je eigen vinkje uitzetten, maak
  dan eerst iemand anders beheerder. Advies: zorg voor twee beheerders.
- **Iemand laten stoppen:** tik op **Wijzigen** bij de persoon en helemaal onderaan
  op **Laten stoppen**. Dan gebeurt dit:
  - open taken op naam van de persoon staan weer open voor de werkgroep;
  - de vinkjes "Beheerder" en "Mail bij gevaar" gaan uit;
  - het inlogaccount en het e-mailadres worden verwijderd: inloggen kan niet meer;
  - de voornaam blijft bij oude taken en meldingen staan.
  Vergist? Tik meteen op **Ongedaan maken**: alles komt terug, ook de taken.
  Jezelf laten stoppen kan niet; vraag dat aan een andere beheerder.
- **Iemand weer laten meedoen:** onderaan de lijst staat wie gestopt is. Tik op
  **Weer laten meedoen** en vul het e-mailadres in. De persoon krijgt dezelfde naam
  en zijn of haar oude taken en meldingen terug. Rol en werkgroepen staan zoals
  vroeger; pas ze aan met **Wijzigen**. De vinkjes staan uit.
- **Mail aan iedereen (e-mailadressen kopiëren):** helemaal onderaan **Gebruikers**
  staat **Mail aan iedereen**. Kies bij **Aan wie?** voor **Iedereen** of één
  werkgroep en tik op **📋 E-mailadressen kopiëren**. De adressen van iedereen die
  meedoet (niet van wie gestopt is) staan dan op het klembord, gescheiden door `;`.
  Maak in Outlook een mail vanuit **app@**, en plak de adressen in **BCC**, niet in
  **Aan**: dan ziet niemand de adressen van de anderen (privacy). Lukt kopiëren
  niet vanzelf (sommige telefoons staan het niet toe), dan verschijnen de adressen
  in een vak; kopieer ze daaruit. Dit werkt het makkelijkst op een computer. De
  adressen komen uit de vaste actie `email_lijst` (`database/28_email_lijst.sql`,
  alleen voor beheerders) en worden nergens bewaard.
- **Foutmelding "Er ging iets mis" of "Geen verbinding" bij toevoegen, terwijl je
  wel bereik hebt?** Kijk dan of de Edge Function "beheer" bij Supabase staat (zie
  hieronder).

## E-mail bij een gevaarlijke melding
Meldt iemand iets als "gevaarlijk", dan krijgt iedereen met het vinkje **Krijgt mail
bij gevaar** (beheerscherm > Wijzigen) binnen een halve minuut een e-mail. Daarin
staan het meldingnummer (bijv. M45, ook in het onderwerp), de plek, de toelichting,
wie het meldde en wanneer, met een knop naar de app.
De knop opent de app meteen op die melding (het meldingnummer staat in de link,
bijv. `?melding=123`; verder niets). Opent de telefoon de link in een browser
in plaats van in de app, dan moet je daar eerst inloggen.
De foto staat er niet in (die zie je in de app, onder Meldingen). In het
meldformulier staat bij "Ja, gevaarlijk": "Is het acuut gevaarlijk? Stuur een
WhatsApp naar het bestuur." De mail is dus niet voor acute nood.

- **Wie krijgt de mail?** Iedereen die meedoet en het vinkje heeft. Zet het vinkje
  bij minstens één persoon aan (de coördinator), liefst bij twee.
- **Geen mail gekregen?** Kijk in Supabase > **Edge Functions** > **gevaar-mail** >
  **Logs**. Daar staat per melding hoeveel mails er verstuurd zijn, of wat er mis
  ging. De melding zelf staat altijd in de app.
- **Staat er "Gemeld door: iemand"?** Dan kon de functie de voornaam niet opzoeken.
  Voer `database/33_oude_fouten.sql` (nog een keer) uit.
- **Per melding gaat er hooguit één mail.** Wie binnen 6 seconden op Ongedaan maken
  tikt, veroorzaakt geen mail.

**Eén keer instellen** (pas als het domein bij Brevo is goedgekeurd):
1. Supabase > **Database** > **Extensions**: zoek `pg_net` en zet hem aan.
2. Voer `database/14_gevaar_mail.sql` uit.
3. Voer daarna dit uit, met het eerste stuk van je Supabase-adres (zie
   `instellingen.js`) in plaats van `<project>`:
   ```sql
   insert into app_instellingen (naam, waarde)
   values ('gevaar_mail_adres', 'https://<project>.supabase.co/functions/v1/gevaar-mail');
   ```
4. Voer `database/test_14_gevaar_mail.sql` uit: overal "goed".
5. Brevo > je naam rechtsboven > **SMTP & API** > tabblad **API Keys** > **Generate
   a new API key**, naam "gevaar-mail". Zet alleen de permissie voor
   transactionele mails (versturen) aan, de rest uit. De sleutel begint met
   `xkeysib-` (een andere soort dan voor de inlogmail). Kopieer de sleutel. Hij is **geheim**: plak
   hem alleen in stap 6, nergens anders.
6. Supabase > **Edge Functions** > **Secrets** (of Settings): voeg toe:
   - `BREVO_API_KEY` = de sleutel uit stap 5
   - `AFZENDER_EMAIL` = `app@parkdestadshoeve.nl` (gedeelde mailbox)
   - `APP_ADRES` = `https://app.parkdestadshoeve.nl/` (de knop "Open de app" in de mail)

   Controleren zonder de waarde te zien: de kolom **Digest** is een controlecode.
   Bij het juiste adres `https://app.parkdestadshoeve.nl/` begint die met
   `dee0d8d4`. Iets anders? Dan de waarde opnieuw invullen en testen met een
   welkomstmail aan jezelf (Beheer > jezelf > Wijzigen > Welkomstmail sturen).
7. Zet de Edge Function neer, net als bij "beheer", maar met de naam `gevaar-mail`
   en de code uit `supabase/functions/gevaar-mail/index.ts`. Vul de naam in **vóór**
   je op **Deploy** tikt: Supabase verzint anders zelf een adres (bijv.
   `smooth-endpoint`) en dat verandert niet meer als je de naam later aanpast.
   Controleer bij **Overview** of **Settings**: de **Endpoint URL** eindigt op
   `/functions/v1/gevaar-mail`. Klopt dat niet, zet de functie dan opnieuw neer en
   verwijder de verkeerde.
8. Zet bij **gevaar-mail** > **Settings** het vinkje **Verify JWT** **uit**. De
   database roept deze functie aan zonder inlog. Dat is veilig: de functie leest
   alles zelf uit de database en mailt alleen over echte, nieuwe gevaarlijke
   meldingen, hooguit één keer.

## Weekmail
Eén keer per week een overzicht per e-mail voor iedereen met **Krijgt weekmail?** op
**Ja**: eigen taken, taken van niemand, wat er met de eigen meldingen gebeurde en wat
er gereed is gemeld. Bestuur en coördinator zien ook hoeveel meldingen wachten en
hoeveel taken te laat zijn. Er staan geen foto's in.

**Wanneer?** Elke donderdag om 8 uur 's ochtends. Lukt het bij iemand niet, dan
probeert de app het om 9, 10 en 11 uur nog een keer. Niemand krijgt er twee in één
week. Ook als er niets te melden is, gaat er een mail weg, met die zin erin.

- **Afmelden:** onderaan elke mail staat **Afmelden**. Dat opent een pagina met één
  knop; inloggen hoeft niet. Daarna staat **Krijgt weekmail?** van die persoon op
  **Nee**. Weer aanmelden: **Ongedaan maken** op die pagina, of jij zet het op **Ja**.
  In de link staat een persoonlijke code. Wie een weekmail doorstuurt, stuurt die
  code mee: een ander kan dan de weekmail uitzetten, maar verder niets.
- **Tikken op een taak of melding** in de mail opent de app op dat kaartje. In de
  link staat alleen het nummer, bijv. `?taak=17` of `?melding=45`. Je ziet het
  kaartje pas na het inloggen, en alleen als je het mag zien. Op de iPhone opent
  de link in Safari en niet in de app op het beginscherm; dat bepaalt Apple. Daarom
  staat onderaan de mail dat je ook kunt zoeken op het nummer.
- **Vreemde links in de mails** (met `sendibt3.com` erin): dat is normaal. Brevo
  vervangt elke link door een eigen link, telt de tik en stuurt je door naar de
  app. Dat geldt voor alle mails die de app via Brevo stuurt. Helemaal uitzetten
  kan niet met een gratis account. Wel staat **Anonymous email tracking** aan
  (sinds 24 december 2026): Brevo > je naam rechtsboven > **Settings** >
  **Automations** > **Transactional emails** > **Tracking**. Laat dat aan staan,
  want in de privacytekst staat dat er geen naam bij de tellingen staat. DEV en
  PROD gebruiken hetzelfde Brevo-account, dus het geldt voor allebei. Maak je
  ooit een nieuw Brevo-account, zet het daar dan ook aan.
- **Proefmail:** Beheer > **Gebruikers** > helemaal onderaan **Weekmail bekijken**.
  Kies van wie je het overzicht wilt zien en tik op **✉ Proefmail naar mezelf**. De
  mail gaat altijd naar je eigen adres; de persoon zelf krijgt niets. De afmeldlink
  in een proefmail is die van **jezelf**.
- **Tekst aanpassen:** `supabase/functions/weekmail/index.ts`, tussen "BEGIN OPMAAK"
  en "EINDE OPMAAK". Daarna de functie opnieuw plakken.
- **Welke taken erin komen:** de functie `weekmail_gegevens` in
  `database/35_meer_taken.sql`. Die verving de eerste versie uit bestand 31. Voer `31`
  daarom niet opnieuw uit. Toch gebeurd? Voer daarna `35` en dan `36` opnieuw uit.

**Eén keer instellen** (DEV en PROD; stap 5 alleen in PROD):
1. Voer `database/31_weekmail_inhoud.sql` en daarna
   `database/32_weekmail_versturen.sql` uit (na 30). Onderaan zie je een adres dat
   eindigt op `/functions/v1/weekmail`. Is het vakje leeg? Dan is de e-mail bij gevaar
   nog niet ingesteld: doe dat eerst en voer 32 nog een keer uit.
2. Supabase > **Edge Functions** > **Deploy a new function** > **Via Editor**. Vul
   **eerst** de naam `weekmail` in, plak alles uit
   `supabase/functions/weekmail/index.ts` en klik op **Deploy**. Controleer bij
   **Overview** of **Settings**: de **Endpoint URL** eindigt op `/functions/v1/weekmail`. Staat de
   functie er al, plak dan de nieuwe code erin.
3. Zet bij **Settings** het vinkje **Verify JWT** **uit**. Dat is veilig: de functie
   controleert zelf of je een ingelogde beheerder bent, of dat de database hem
   aanroept (met een geheim woord dat alleen de database kent).
4. Controleer dat de app met `afmelden.html` online staat. Anders werkt de afmeldlink
   niet.
5. **Aanzetten (alleen PROD, als laatste):** Supabase > **Database** > **Extensions** >
   zoek `pg_cron` en zet hem aan. Voer daarna uit in de SQL Editor:
   `select cron.schedule('weekmail', '0 6-10 * * 4', 'select public.start_weekmail()');`
   Vanaf de eerstvolgende donderdag gaat de mail vanzelf weg.

De Secrets zijn dezelfde als bij de e-mail bij gevaar; daar hoef je niets voor te doen.

**In DEV** zet je hem niet aan, anders krijgen testpersonen elke week mail. Testen doe
je met `select start_weekmail(true);`. Dan gaat de mail meteen naar **iedereen in DEV**
met de weekmail op Ja. Nog een keer testen in dezelfde week? Voer eerst uit:
`update weekmail_verzending set laatste_week = null where true;`

**Uitzetten voor iedereen:** `select cron.unschedule('weekmail');`

**Geen mail gekregen op donderdag?**
1. `select jobname, schedule, active from cron.job;` geeft een regel `weekmail` met
   `active` = true? Zo niet: stap 5 hierboven.
2. Kijk bij **Edge Functions** > **weekmail** > **Logs**. Daar staat bijvoorbeeld
   "Weekmail: 38 van 40 verstuurd". Kijk bij 8 uur; om 9, 10 en 11 uur staat er
   normaal "0 van 0 verstuurd", want dan heeft iedereen hem al.
3. Kijk in Brevo bij **Transactional** > **Logs** of de mail is aangekomen. Gratis
   Brevo verstuurt hooguit 300 mails per dag, samen met de inlogcodes.

**Na het terugzetten van een back-up** krijgt iedereen een nieuwe afmeldcode. Alleen de
afmeldlinks in oude mails werken dan niet meer. Is het een nieuw Supabase-project, doe
dan ook alle stappen hierboven.

## Back-up (één keer per maand)
De gratis versie van Supabase maakt zelf geen back-ups. Daarom maakt een beheerder
elke maand een back-up en zet die op de SharePoint van de stichting.

**Zo maak je een back-up:**
1. Open de app op een **computer** (niet op de telefoon) en log in als beheerder.
2. Tik op **Beheer** en kies bovenaan **Back-up**.
3. Klik op **💾 Back-up downloaden**. Onderaan zie je "Foto's ophalen: 37 van 120".
   Laat het scherm open tot er "Back-up gedownload" staat. Met veel foto's kan dat
   een paar minuten duren. Daarna staat er een bestand
   `stadshoeve-backup-JJJJ-MM-DD.zip` in je map Downloads (na een jaar ongeveer
   150 à 300 MB).
4. Zet dat bestand in de **afgeschermde map op SharePoint** (alleen bestuur en
   beheerders kunnen erbij).
5. Verwijder in die map de oudste back-up, zodat er **3** overblijven.
6. Verwijder het bestand uit je map **Downloads** (en uit de prullenbak).

Onder **Back-up** zie je wanneer de laatste back-up is gemaakt. Is dat meer dan 31
dagen geleden, dan staat er een waarschuwing bovenaan Gebruikers, Werkgroepen en
Plekken. Tip: zet ook een maandelijkse
herinnering in je agenda.

**Wat zit erin?** Alle gegevens van de app (werkgroepen, plekken, gebruikers,
projecten, taken, meldingen), de inlogaccounts (e-mailadressen) en alle foto's (map
`fotos`). Het bestand bevat dus persoonsgegevens: zet het nooit op GitHub, in een
mail of op een gedeelde plek. Sinds de projecten (november 2026) is het een back-up
van versie 3; oudere back-ups (versie 1 en 2) kun je nog steeds terugzetten. Bij een
back-up van vóór 13 december 2026 komen alle taken op **Nu** te staan
(`33_oude_fouten.sql` regelt dat).

**Melding "… foto('s) ontbreken"?** Dan lukte het ophalen van een paar foto's niet,
meestal door slecht internet. In `LEESMIJ.txt` in het zip-bestand staat welke.
Maak de back-up opnieuw met goed internet en gooi de onvolledige weg.

**Lukt het niet?** Kijk of de nieuwste versie van de Edge Function **beheer** bij
Supabase staat (zie hieronder) en of `database/12_backup.sql` is uitgevoerd.

## Back-up terugzetten (bij een ramp)
Alleen nodig als het Supabase-project weg, kapot of leeg is. Je zet de laatste
back-up dan terug in een **nieuw, leeg project**. Bij een kleine vergissing (één
verkeerde taak) zet je **geen** back-up terug: dan verlies je alles van na de
back-up. Herstel zo'n vergissing met de hand.

Terugzetten kan niet ongedaan gemaakt worden. Daarom werkt het alleen als er nog
geen taken en meldingen zijn, en jij de enige gebruiker bent.

**Stappenplan (op een computer):**
1. Maak bij Supabase een nieuw project (regio Frankfurt, Free). Let op: kies de
   regio zelf en controleer hem meteen bij **Project Settings**. Je kunt hem later
   niet meer wijzigen. (Het huidige echte project staat in Londen.)
2. Voer in de SQL Editor de bestanden `01` tot en met `36` uit de map `database` uit,
   in volgorde (zie `database/LEESMIJ.md`). Niet de test- en voorbeeldbestanden.
   Zet vóór `14` eerst `pg_net` aan (zie "E-mail bij een gevaarlijke melding").
   Vergeet `18` niet: zonder dat bestand kan na het inloggen niemand bij de
   tabellen ("De app kan niet bij de database"). Onderaan moet 37 en 84 staan.
3. Zet de Edge Functions **beheer**, **gevaar-mail** en **weekmail** neer (zie ook
   "Weekmail"), met het adres in
   `app_instellingen` en de Secrets (zie "Edge Function beheer" en "E-mail bij een
   gevaarlijke melding"). Die staan niet in de back-up.
4. Stel inloggen in zoals bij "Instellingen in Supabase voor inloggen".
5. Zet in `instellingen.js` bij `PROD_ADRES` en `PROD_SLEUTEL` het adres en de
   publieke sleutel van het nieuwe project en zet die wijziging op `main`.
   Het adres is de **Project URL** (`https://<Project ID>.supabase.co`), **zonder**
   `/rest/v1/` erachter. (Het scherm Data API toont het met `/rest/v1/`; dat geeft
   een app die niet bij de database kan.)
6. Zet jezelf met de hand neer (zie "Iemand toevoegen zonder beheerscherm"), met
   **jouw eigen e-mailadres**, rol `bestuur` en `is_beheerder` op `true`.
7. Open de app, log in en ga naar **Beheer** > **Back-up** > **♻️ Back-up terugzetten**.
8. Klik op **📁 Kies het back-upbestand**, kies de nieuwste back-up van SharePoint en
   klik op **Terugzetten**. Je ziet de stappen voorbijkomen: gegevens, foto's,
   afronden. Laat het scherm open tot er "Klaar!" staat.
9. Klik op **Uitloggen** en log opnieuw in. Je bent nu weer "jezelf" uit de back-up.
10. Controleer: taken, meldingen, foto's, de lijst in het beheerscherm.
11. Laat iedereen weten dat de app weer werkt. Iedereen moet één keer opnieuw
    inloggen. Alles wat na de back-up is gedaan, is weg.

**Meldingen tijdens het terugzetten:**
- "Terugzetten kan alleen in een lege database": er staan al taken, meldingen of
  andere gebruikers in. Er is niets veranderd.
- "Deze inlogaccounts konden niet terug": laat die personen in het beheerscherm
  stoppen en daarna weer meedoen.
- "Afronden is niet gelukt. Je tijdelijke account is teruggezet": de gegevens en
  foto's staan er al; alleen je eigen account is nog niet omgezet. Klik op
  **Afronden opnieuw proberen**. Werkt die knop niet, log dan uit, log opnieuw in
  en ga naar **Beheer** > **Back-up** > **♻️ Back-up terugzetten**: daar staat de
  knop ook. Lukt het steeds niet, kijk dan bij **Edge Functions** > **beheer** >
  **Logs**.
- "Deze foto's konden niet terug": nog een keer op Terugzetten klikken werkt dan niet
  meer (de database is niet meer leeg). Zet de foto's met de hand terug via
  Supabase > Storage > fotos, in het mapje met dezelfde naam als in het zip-bestand.

**Oefenen op het testproject** (doe dit één keer, en daarna eens per jaar):
1. Maak een verse back-up (en bewaar die goed).
2. Supabase > **Storage** > **fotos**: alle mapjes selecteren en verwijderen.
3. Open `database/herstel_leegmaken.sql`, controleer dat je in het **testproject**
   zit, haal de regel met `VEILIGHEIDSSLOT` weg en voer het uit.
4. Ga verder bij stap 6 van het stappenplan hierboven. Let op: na stap 3 besta je
   niet meer en ben je uitgelogd (ook je eigen account is weg). Dat hoort zo;
   met stap 6 zet je jezelf weer neer.

## Edge Function "beheer" (bij Supabase)
Toevoegen, e-mailadressen wijzigen, laten stoppen, weer laten meedoen, de back-up
en de welkomstmail gaan via een klein programma dat bij Supabase draait: de Edge Function **beheer**. De code staat in
`supabase/functions/beheer/index.ts`. Er staat geen geheime sleutel in: die geeft
Supabase zelf aan de functie. Voor de welkomstmail gebruikt hij de Secrets
`BREVO_API_KEY`, `AFZENDER_EMAIL` en `APP_ADRES`, dezelfde als de functie
"gevaar-mail" (Secrets gelden voor alle functies in een project, dus je hoeft
niets extra in te stellen).

**Eerste keer neerzetten (of na een wijziging in het bestand):**
1. Open het bestand `supabase/functions/beheer/index.ts` op GitHub en klik op het
   kopieer-icoon (**Copy raw file**).
2. Supabase > je project > **Edge Functions** > **Deploy a new function** >
   **Via Editor**. (Bij een wijziging: open de functie **beheer** > **Code**.)
3. Haal de voorbeeldcode weg en plak de gekopieerde code.
4. Naam van de functie: `beheer` (precies zo, kleine letters).
5. Klik op **Deploy function**. Na een halve minuut staat hij klaar.

Laat "Verify JWT" (controle van de inlog) aan staan. Krijg je bij toevoegen toch de
melding "Invalid JWT" of "Unauthorized"? Zet het dan bij **beheer** > **Settings** uit.
Dat is veilig, want de functie controleert zelf of je ingelogd en beheerder bent.

**Werkt het niet?** Supabase > **Edge Functions** > **beheer** > **Logs** laat
zien wat er mis ging.

## Iemand toevoegen zonder beheerscherm (noodgeval)
Alleen nodig als het beheerscherm niet werkt, of om jezelf neer te zetten voor het
terugzetten van een back-up (zet dan `is_beheerder` op `true` in plaats van `false`).

1. Supabase > **Authentication** > **Users** > **Add user** > **Create new user**.
   Vul het e-mailadres in, kies een willekeurig lang wachtwoord (dat wordt nooit
   gebruikt, je hoeft het niet te bewaren) en zet **Auto Confirm User** aan.
2. **SQL Editor** > **New query**, vul de vier dingen tussen < > in en klik op **Run**:
   ```sql
   insert into gebruikers (id, voornaam, achternaam_letter, rol, is_beheerder)
   select id, '<Voornaam>', '<eerste letter achternaam>', '<vrijwilliger, bestuur of coordinator>', false
   from auth.users where email = '<e-mailadres>';

   insert into lidmaatschappen (gebruiker, werkgroep)
   select u.id, w.id from auth.users u, werkgroepen w
   where u.email = '<e-mailadres>' and w.naam in ('Klussen');
   ```
   Meerdere werkgroepen? Zet ze tussen de haakjes: `('Klussen', 'Tuinen')`.
3. Laat de persoon inloggen. Ziet hij of zij "Je account is nog niet klaar", dan is
   stap 2 niet gelukt.

Zet deze SQL met echte namen en adressen **nooit** in GitHub.

## Een taak laten vervallen (in plaats van verwijderen)
Is een taak niet meer nodig, of per ongeluk aangemaakt? Dan gooi je hem niet weg,
maar laat je hem **vervallen**. Zo blijft zichtbaar wat er gepland was en waarom het
niet doorging (ook later in het archief).

- **Wie?** Alleen bestuur en coördinator, en alleen bij een **open** taak. Een gereed
  gemelde taak zet je eerst weer open.
- **Hoe?** Tik bij de taak op **✏ Wijzigen**, helemaal onderaan op **Laten
  vervallen**, vul in waarom (verplicht sinds december 2026; alleen de app
  controleert dit, de database niet) en tik nog een keer op
  **Laten vervallen**. Vergist? Tik meteen op **Ongedaan maken**.
- **Komt de taak uit een melding?** Dan staat de melding daarna weer op "Nieuw". Je
  kunt er opnieuw een taak van maken of hem op "Geen actie nodig" zetten. Heeft de
  melding nog andere taken, dan volgt de status alleen nog die taken. Open je de
  taak later weer, dan hoort hij ook weer bij de melding
  (`database/36_weer_koppelen.sql`). Dat gebeurt niet als de melding op "Geen actie
  nodig" staat of al 3 taken heeft, en niet bij taken die al vervallen waren voordat
  bestand 36 was uitgevoerd.
- **Waar staan vervallen taken?** Onderaan **Alle taken**, onder het kopje
  "Vervallen". Tik erop om ze te zien. Iedereen uit de werkgroep ziet ze, en kan een
  vervallen taak met **↺ Weer openen** terughalen. Stond de taak op naam van iemand
  die intussen gestopt is, dan is hij daarna weer vrij.
- **Echt verwijderen** kan niet meer (alleen vlak na het aanmaken, met Ongedaan
  maken).

## Taken die vrijwilligers zelf maken
Vrijwilligers kunnen zelf een taak maken met **+ Nieuwe taak** (bovenaan **Mijn
taken** en **Alle taken**). De database (`database/25_vrijwilliger_taak.sql`) houdt
dat beperkt:

- alleen voor een **eigen werkgroep** die meedoet;
- op **eigen naam** of op **niemands naam** (niet op naam van een ander);
- **zonder project en zonder herhaling**;
- **wijzigen of laten vervallen** kan een vrijwilliger niet. Alleen meteen
  **Ongedaan maken** (de database staat weghalen toe tot 10 minuten na het maken).

Op elke taak staat **Gemaakt door …**, zodat het bestuur ziet waar een taak vandaan
komt. Klopt een taak niet, of staat hij er dubbel? Wijzig hem of laat hem vervallen,
zoals bij elke andere taak.

**Weer uitzetten?** Voer in de SQL Editor van Supabase uit:
`drop policy "aanmaken: eigen werkgroep" on taken;` De knop staat dan nog wel in de
app, maar opslaan geeft "Dit mag je niet doen". Vraag daarna om de knop ook uit de app
te halen.

## Veel taken tegelijk invoeren (bijv. de jaarplanning)
Voor bestuur of coördinator die een lijst taken in één keer in de app wil zetten.
Het gaat via de SQL Editor van Supabase, niet via de app. Er komt niets in GitHub:
je echte lijst plak je alleen in Supabase.

1. Download `database/sjabloon_taken.xlsx` en sla een **kopie** op in de map
   `intern/` van de repository (bijv. `intern/jaarplanning_2027.xlsx`). Die map
   gaat nooit naar GitHub. Vul op het blad **Taken** je taken in (de drie
   voorbeelden weghalen). Het blad **Uitleg** zegt wat waar moet; bij Plek en
   Werkgroep is er een keuzelijst (blad **Lijsten**, pas die aan als de app
   andere plekken heeft). De kolommen, in deze volgorde:
   **Titel | Omschrijving | Plek | Werkgroep | Uiterlijk klaar op | Project | Persoon | Herhaling**
   - Verplicht: Titel, Plek en Uiterlijk klaar op (bijv. 15-3-2027).
   - Werkgroep leeg = de standaardwerkgroep van de plek.
   - Project leeg = geen project. Een nieuw project wordt vanzelf aangemaakt.
   - Persoon leeg = vrij om op te pakken. Schrijf de naam zoals de app hem laat
     zien: de voornaam, en bij twee mensen met dezelfde voornaam met de letter(s)
     erachter, bijv. **Piet P.**
   - Herhaling leeg = niet herhalen. Anders zoals in de app, bijv. **Elke maand**
     (zie "Terugkerende taken"). Zet een terugkerende taak er maar **één keer** in,
     met de eerste datum: na gereed melden zet de app zelf de volgende keer klaar.
   - Geen Enter in een cel.
   **Met Claude (makkelijkst):** vraag "Zet intern/jaarplanning_2027.xlsx om naar
   SQL". Claude maakt dan het ingevulde sjabloon in `intern/` (bijv.
   `intern/jaarplanning_2027.sql`). Ga verder bij stap 3 en plak dat bestand; stap 4
   en 5 heeft Claude al gedaan (controleer wel het e-mailadres bij STAP 1).
   **Zonder Claude:** volg stap 2 tot en met 6.
2. Open `database/sjabloon_taken_invoeren.sql` op GitHub en kopieer de inhoud.
3. Supabase > **testproject** (eerst proberen!) > **SQL Editor** > **New query**.
   Plak het sjabloon.
4. **STAP 1:** vul je eigen e-mailadres in (waarmee je inlogt in de app).
5. **STAP 2:** haal de voorbeeldregels weg. Selecteer in Excel de regels (de regel
   met de kopjes mag mee), kopieer, en plak ze tussen de twee regels met `$plak$`.
6. Klik op **Run**.
   - **Gelukt:** onderaan staat een tabel met de ingevoerde taken. Schrijf het
     eerste en het laatste **taaknummer** op.
   - **Fout:** de melding zegt per regel wat er mis is (bijv. een plek die niet
     bestaat, een datum die niet klopt, of "deze taak staat er al"). Er is dan
     **niets** ingevoerd. Verbeter de regels in Excel en probeer het opnieuw.
7. Klopt het in het testproject? Doe stap 3 tot en met 6 dan in het echte
   project (PROD). Kijk daarna in de app onder **Alle taken**.

**Vergist?** Open `database/sjabloon_taken_terugdraaien.sql`, vul het eerste en
het laatste taaknummer in en klik op **Run**. Dat lukt alleen zolang er nog niets
met de taken is gedaan (niet gereed gemeld, niet vervallen). Is er al iets mee
gedaan, dan gebeurt er niets; laat die taken dan in de app vervallen.

Twee keer per ongeluk op Run? Geen probleem: de tweede keer zegt het sjabloon dat de
taken er al staan, en voert niets in.

## Terugkerende taken
In het taakformulier kiest bestuur of coördinator bij **Herhalen?** hoe vaak een
taak terugkomt: elke week, elke 2 weken, elke maand, elk kwartaal, elk half jaar
of elk jaar. Op het kaartje staat dan bijvoorbeeld "🔁 Elke maand".

- **Gereed melden:** de database zet meteen de volgende keer klaar, met dezelfde
  titel, omschrijving, plek, werkgroep en dezelfde keuze Nu/Later, op niemands
  naam, en **zonder project** (sinds `27_later.sql`: een project hoort vaak bij
  één klusochtend; kies zo nodig een project via **Wijzigen**).
  De datum is de oude datum plus één keer de herhaling, dus het ritme blijft
  vast. Is die datum al voorbij (heel laat gereed gemeld), dan wordt het de
  eerstvolgende datum in hetzelfde ritme.
- **Weer openen of Ongedaan maken:** de volgende keer gaat weer weg, als nog
  niemand hem heeft opgepakt. Had iemand hem al opgepakt, dan blijft hij staan
  en herhaalt de heropende taak zelf niet meer (anders krijg je twee reeksen).
- **Stoppen:** laat de taak vervallen, of kies **Niet herhalen** bij **Wijzigen**.
- De regels staan in `database/21_herhaling.sql` en `database/27_later.sql`
  (nieuwste `taak_gereed_melden`); verder in 21 de functies
  `taak_heropenen` en `volgende_datum`. De keuzes in de app staan in `app.js`
  (`HERHALING_TEKST`). Een keuze erbij? Op beide plekken aanpassen.

## Nu of Later
Elke taak is **Nu** (aan de beurt) of **Later** (als er tijd is, de "backlog").
Kolom `later` in taken (`database/27_later.sql`).

- In het taakformulier staat **Wanneer?** standaard op **Later**; dan is de datum
  niet verplicht. Kies je **Nu**, dan vult de app een datum over twee weken in.
- Een taak uit een melding staat standaard op **Nu**.
- Iedereen die een taak mag maken, mag Nu of Later kiezen (ook vrijwilligers).
  Wijzigen kan alleen het bestuur en de coördinator, via **Wijzigen**.
- In de lijsten staan Later-taken onderaan, dichtgeklapt onder **Later (N)**, op
  Mijn taken en Alle taken.
- Taken die al bestonden, taken uit het Excel-sjabloon en taken uit een melding
  zijn **Nu** (standaard in de database).
- Een terugkerende taak houdt bij de volgende keer dezelfde keuze.

## Overzicht met cijfers (bestuur en coördinator)
Bestuur en coördinator zien rechtsboven de knop **Overzicht**. Daar staan per
werkgroep: hoeveel taken er nu open staan, hoeveel daarvan te laat zijn, hoeveel
er in de komende 30 dagen klaar moeten zijn (en hoeveel daarvan nog van niemand
zijn), en hoeveel er in de gekozen periode gereed of vervallen zijn. Periode: **Afgelopen
maand** (laatste 30 dagen), **Dit kwartaal** of **Dit jaar**. Er staan geen namen
in, alleen aantallen. De cijfers worden niet op het toestel bewaard; zonder
bereik werkt het scherm niet.

- De database rekent de cijfers uit: `database/22_rapportage.sql` (functie
  `rapportage_taken`). Die controleert zelf of je bestuur of coördinator bent.
  Een beheerder die geen bestuurslid is, ziet de knop dus niet.
- Kloppen de cijfers? Onderaan `22_rapportage.sql` staat een controlevraag
  (bij "CONTROLE") die je los in de SQL Editor kunt draaien.
- Een werkgroep die uit staat, staat er alleen in als hij nog taken heeft
  (met "(uit)" erachter).
- Komende 30 dagen: van een terugkerende taak staat alleen de eerstvolgende keer
  in de database (de keer daarna ontstaat pas bij gereed melden). Daarom kijkt
  het overzicht niet verder vooruit; verder zou te weinig taken laten zien.
  Taken zonder datum tellen alleen bij Open.
- Meldingen: hoeveel er nu nog Nieuw zijn, hoeveel er in de periode gemeld
  zijn, hoe snel er gereageerd is (taak gemaakt of Geen actie nodig) en hoe
  snel ze opgelost zijn (taak gereed), apart voor gevaarlijke meldingen, en per
  plek. De cijfers komen uit `database/35_meer_taken.sql` (functie
  `rapportage_meldingen`; die verving de eerste versie uit bestand 23).
- Hoe snel staat in groepen: minder dan 1 dag, 1–3 dagen, 4–7 dagen, 8–14
  dagen, 15–30 dagen, meer dan 30 dagen en nog niet (een dag = 24 uur na
  melden). Bij "opgelost" tellen meldingen met Geen actie nodig niet mee.
  Andere groepen? Laat daar een nieuw SQL-bestand voor maken. Voer `23` **niet**
  opnieuw uit: dat zet een oude telling terug, die bij een melding met meer taken
  alleen de eerste taak ziet. Toch gebeurd? Voer daarna `35` en dan `36` opnieuw uit.
- Wanneer "Geen actie nodig" is gekozen, schrijft de database zelf op (kolom
  geen_actie_op, sinds bestand 23). Meldingen die al eerder zo waren
  afgehandeld, staan bij de reactie onder "Nog niet".
- Projecten: per project open, te laat, klaar ("5 van 8") en de datum van de
  laatste open taak; lopende projecten in een tabel, afgeronde dichtgeklapt.
  Vervallen taken tellen niet mee. De periode geldt hier niet. De cijfers komen
  uit `database/24_rapportage_projecten.sql` (functie `rapportage_projecten`,
  met een controlevraag onderaan).
- Het scherm staat in `rapportage.js`.

## Opmerking bij een gereed gemelde taak
Bij een taak die gereed is gemeld, staat de knop **💬 Opmerking toevoegen**. Daar kan
de vrijwilliger kort opschrijven wat er gedaan is of nog nodig is (hooguit 500
tekens, niet verplicht). Wie de taak ziet, ziet ook de opmerking, met de naam van wie
hem schreef. Wijzigen of weghalen kan via **💬 Opmerking wijzigen** (vak leeg maken
en opslaan). Bij **Weer openen** verdwijnt de opmerking, net als de foto;
**Ongedaan maken** zet hem terug. Vraag vrijwilligers geen namen van bezoekers of
andere persoonsgegevens in de opmerking te zetten.

## Afdrukken
Bestuur en coördinator zien onderaan het grote kaartje van een taak of melding
de knop **🖨 Afdrukken**. Die zet alles van die taak of melding op één A4:
gegevens, omschrijving, opmerking, alle foto's, en onderaan een vak met hooguit
10 lijntjes voor aantekeningen van de uitvoerder ("Gedaan op / Door"). Het
afdrukvenster van de browser opent; daar kies je een printer of **Opslaan als PDF**.

- De code staat in `afdrukken.js`; het uiterlijk van het A4'tje in `stijl.css`
  (kopje "AFDRUKKEN"). Er wordt niets bewaard of verstuurd.
- Het A4'tje is 250 mm hoog (A4 heeft 273 mm binnen de rand). De rest is
  ruimte voor de kop- en voetteksten van de browser en voor Amerikaans papier.
- Past het niet? Dan maakt de app het vóór het afdrukken zelf kleiner, in
  stappen: eerst minder lijntjes (minstens 3), dan lagere foto's, dan kleinere
  letters, en als laatste geen lijntjes meer. De voetregel ("Lever dit
  formulier in…") staat er altijd op.
- De gele strook "TESTVERSIE" komt niet op papier.
- Foto's komen via dezelfde tijdelijke links als in de app. Zonder bereik staat
  er "Foto niet beschikbaar".
- Privacy: op het papier staan voornamen (en soms een foto). Onderaan staat
  "Lever dit formulier in bij de coördinator onderhoud als de klus klaar is".
  De coördinator bewaart de ingeleverde formulieren niet langer dan nodig
  en gooit ze daarna weg (versnipperen of papiercontainer met slot).

**Een lijst als tabel** (stap 2). Onderaan Alle taken en Meldingen staat voor
bestuur en coördinator **🖨 Lijst afdrukken**. Die drukt precies de lijst af
die op het scherm staat (met de gekozen keuzes en het zoekwoord), als tabel
op A4 dwars, zonder foto's en knoppen.

- Takenlijst: kopjes Nu en Later, en Gereed en Vervallen alleen als die op
  het scherm open staan. Kolommen Nr, Taak, Plek, Werkgroep (niet als er één
  werkgroep gekozen is), Wie, Uiterlijk klaar (met "⚠ te laat") en een lege
  kolom "Klaar ✓ / opmerking" om op te schrijven.
- Meldingenlijst: Nieuw, en Taak loopt, Gereed en Geen actie nodig alleen als die open
  staan. Kolommen Nr, Gemeld op, Plek, Gevaarlijk, Toelichting, Gemeld door,
  Status en Taak.
- Bovenaan staan de printdatum en de gekozen keuzes; onderaan dezelfde zin
  over inleveren als bij één taak. Een lange lijst loopt door op meer
  bladzijden; de kopjes van de tabel komen dan op elke bladzijde terug.
  Paginanummers zet de browser eronder (Kop- en voetteksten aan).
- A4 dwars zet `afdrukken.js` alleen tijdens het afdrukken aan (een stukje
  stijl met `@page`); één taak blijft staand.

## Werken bij slecht bereik
De telefoon bewaart een kopie van de app. Is er bereik, dan haalt de app altijd eerst
de nieuwste versie op. Is er na 3 seconden nog niets, dan opent de bewaarde kopie.
Je hoeft na een wijziging dus niets bij te houden of op te hogen.
Na een wijziging in GitHub duurt het een minuut of twee voordat GitHub de nieuwe
versie online heeft. Daarna laadt de app de nieuwe versie vanzelf, de volgende keer
dat iemand de app weer voor zich haalt (ook als hij nog op de achtergrond openstond).
Is iemand op dat moment iets aan het invullen, dan verschijnt "Er is een nieuwe
versie van de app. Die wordt geladen als je klaar bent", en gebeurt het zodra die
persoon weer op Mijn taken, Alle taken, Meldingen of Beheer is. Na het laden staat de
app op Mijn taken. Zie je de nieuwe versie na een paar minuten nog niet? Sluit de app
helemaal af en open hem opnieuw.
- **Nieuw bestand toegevoegd** (bijvoorbeeld een extra plaatje)? Zet de naam erbij in
  de lijst `APP_BESTANDEN` in `service-worker.js`.
- **Logo vervangen?** Vervang de bestanden in `iconen/` door nieuwe met precies
  dezelfde naam en maat. `icoon-180.png`, `icoon-192.png` en `icoon-512.png`: de kip
  vult ongeveer 80% van de hoogte, op wit. `icoon-512-rond.png`: hetzelfde, maar de
  kip kleiner (ongeveer 60%), want Android knipt er soms een rondje uit.
  `woordlogo.jpg`: het brede logo met tekst, voor het inlogscherm. Het origineel
  staat op de SharePoint van de stichting (Gedeelde documenten, "Logo de Stadshoeve").
  Op telefoons waar de app al staat, verandert het icoon soms pas na verwijderen en
  opnieuw op het beginscherm zetten.
- **Taken bij slecht bereik:** na elke keer ophalen bewaart de telefoon de takenlijst.
  Lukt ophalen niet binnen 8 seconden, dan zie je de bewaarde lijst, met bovenaan
  "Geen verbinding. Je ziet de lijst van 14:32." Bij uitloggen wordt die lijst gewist.
  Je meldingen worden ook bewaard, zonder de foto's.
  Let op: heb je de app langer dan een uur niet gebruikt, dan kom je zonder bereik niet voorbij
  het inloggen (later-lijst 62).

## Testtaken in het testproject
In `database/` staan twee voorbeeldbestanden, **alleen voor het testproject**:
- `voorbeeld_1_testvrijwilliger.sql`: maakt van een tweede e-mailadres een
  "Testvrijwilliger" in Klussen. Zo kun je zien wat een gewone vrijwilliger ziet.
- `voorbeeld_2_taken.sql`: zet elf verzonnen taken in de database.
Uitleg staat bovenin elk bestand.
- **Supabase-hulpbestand:** `inloggen.js` gebruikt een vaste versie (2.45.4) van
  internet. Die staat in `index.html` én in `service-worker.js`. Bij een nieuwe
  versie op beide plekken aanpassen.

## Plekken en werkgroepen (in het beheerscherm)
Tik op **Beheer** en kies bovenaan **Werkgroepen** of **Plekken**.

- **Toevoegen:** tik op **+ Werkgroep toevoegen** of **+ Plek toevoegen**, vul de naam
  in (bij een plek ook de standaard werkgroep) en tik op **Toevoegen**. Een nieuwe
  plek komt onderaan; zet hem met **▲** (omhoog) op de goede plek (bijvoorbeeld boven
  "Overig").
- **Naam of standaard werkgroep wijzigen:** tik op **Wijzigen**. Een nieuwe naam staat
  ook bij oude taken en meldingen.
- **Volgorde** van plekken en werkgroepen (zo staan de knoppen bij Melden, bij taken
  en op het scherm Alle taken): tik op **▲** (omhoog) of **▼** (omlaag), naast
  **Wijzigen**. Het kaartje blijft in beeld, dus je kunt meteen nog eens tikken. Een nieuwe
  werkgroep komt ook onderaan.
- **Niet meer gebruiken:** tik op **Wijzigen** en helemaal onderaan op **Uitzetten**.
  De werkgroep of plek verdwijnt uit de keuzes; oude taken en meldingen houden de
  naam. Bij een werkgroep zie je hoeveel mensen er nog in zitten, hoeveel open
  taken er zijn en welke plekken hem als standaard hebben. Zet die mensen en plekken
  daarna over (beheerscherm > Gebruikers of Plekken > Wijzigen) en geef de open
  taken een andere werkgroep (taak > Wijzigen) of laat ze vervallen. Tot die tijd
  zien de leden de werkgroep nog bij Alle taken en kunnen ze lopende taken afmaken;
  nieuwe taken kunnen niet meer in die werkgroep. Een plek met een uitgezette
  werkgroep als standaard krijgt bij "Maak taak" geen werkgroep ingevuld.
- **Weer gebruiken:** onder "Uitgezet" > **Wijzigen** > **Weer aanzetten**.
- **Verwijderen** kan niet, omdat taken, meldingen en mensen eraan vastzitten.
- Vergist? Tik meteen op **Ongedaan maken**.
- Vrijwilligers zien een nieuwe plek of werkgroep de volgende keer dat hun lijst
  wordt ververst (bij een tik op Mijn taken of Alle taken).
- **Onderdelen** (bijv. Hummelhoeve > Nestschommel) zitten nog niet in de app.

## Projecten (in het beheerscherm)
Tik op **Beheer** en kies bovenaan **Projecten**. Je ziet eerst de lopende en
daaronder de afgeronde projecten, op alfabet, met het aantal taken (ook gereed en
vervallen).

- **Toevoegen:** **+ Project toevoegen**. Twee projecten met dezelfde naam kan niet.
- **Taken bekijken:** de knop naast **Wijzigen** opent Alle taken met dat project gekozen.
- **Naam wijzigen, afronden of weer openen:** tik op **Wijzigen**.
- **Afronden** kan pas als alle taken van het project gereed of vervallen zijn.
  De database bewaakt dit, ook voor het bestuur. Wordt daarna een taak weer
  geopend, dan blijft het project afgerond; open het zo nodig zelf weer.
- **Verwijderen:** **Wijzigen** > **Verwijderen**. Dat kan alleen als er geen enkele
  taak bij het project hoort, ook geen gereed gemelde of vervallen taak. Anders:
  afronden. De database bewaakt dit ook.
- Vergist? Tik meteen op **Ongedaan maken**.
- **Wie mag dit?** Elke beheerder, en bestuur en coördinator
  (`database/34_projecten_beheer.sql`). Bestuur en coördinator kunnen het ook
  zonder beheerscherm: **+ Nieuw project** in het taakformulier, en **Naam
  wijzigen** en **Project afronden** op Mijn taken en Alle taken.
- Krijgt een beheerder "Dit mag je niet doen"? Dan is `34_projecten_beheer.sql`
  nog niet uitgevoerd.

## Externe partijen (bijv. Frion, een klusbedrijf)
Een externe partij is een organisatie van buiten die taken doet op het park. In de
app is zo'n partij gewoon een **werkgroep** (bijv. werkgroep "Frion"). Elke medewerker
krijgt een eigen login met de rol **Extern**.

Iemand met rol Extern mag hetzelfde als een vrijwilliger (Ik doe dit, teruggeven,
gereed melden met foto en opmerking, zelf een taak maken voor de eigen werkgroep, een
gebrek melden), met twee verschillen:
- Hij of zij ziet **alleen** de taken van de eigen werkgroep en de taken op eigen
  naam. Geen taken van andere werkgroepen.
- Hij of zij ziet alleen de namen van collega's uit de eigen werkgroep, van het
  bestuur, en van wie er bij een eigen taak staat. Niet wie een melding deed.

**Partij toevoegen:** Beheer > **Werkgroepen** > **+ Werkgroep toevoegen**, bijv. "Frion".

**Iemand van een partij toevoegen:** Beheer > Gebruikers > **+ Iemand toevoegen**,
rol **Extern**, en zet bij Werkgroepen een vinkje bij de werkgroep van de partij.
Zet een externe **niet** in een gewone werkgroep (zoals Klussen): dan ziet hij of
zij ook die taken. Een externe kan geen beheerder zijn en krijgt geen mail bij gevaar.

**Taak voor een partij:** maak de taak in de werkgroep van de partij. Wijs hem toe
aan iemand van die partij, of laat hem op "Nog niemand": dan pakt een medewerker hem
zelf op. Let op bij **Maak taak** vanuit een melding: de app vult de standaardwerkgroep
van de plek in; kies zelf de werkgroep van de partij.

**Vrijwilligers en taken van een partij:** vrijwilligers zien ze wel (op Alle taken),
maar kunnen ze niet oppakken: het is niet hun werkgroep.

**Privacy:** maak eerst afspraken met de partij: alleen voornaam en e-mailadres van
hun begeleiders of medewerkers in de app, geen namen van cliënten, geen cliënten op
foto's.

## Knop "Hulp" en de handleiding
Rechtsboven staat op elk scherm de knop **Hulp**, ook bij het inloggen. Die
opent een venster met het stuk uit `HANDLEIDING.md` dat bij dat scherm hoort.
Onderaan staan **Hele handleiding** en **Sluiten**. Een half ingevuld formulier
blijft gewoon staan.

- **Tekst aanpassen:** verander `HANDLEIDING.md` (op github.com: potlood-icoon).
  De app laat de nieuwe tekst vanzelf zien. Er is geen apart
  document meer om te mailen of te printen (sinds december 2026).
- **Kopjes niet zomaar veranderen.** De app zoekt per scherm een kopje op
  (regels die beginnen met `##` of `###`). Hernoem je een kopje, verander het
  dan ook bovenaan `hulp.js` (zoek op de oude tekst van het kopje).
  Vergeet je dat, dan ontbreekt dat stuk in de hulp (de rest werkt wel).
- **Wie ziet wat?** Iedereen ziet alleen wat bij hem of haar past, ook bij "Hele
  handleiding": **Voor het bestuur** (bestuur en coördinator), **Voor de
  beheerder** (wie beheerder is), **Voor externe partijen** (rol Extern) en
  **Wie ziet wat?** (iedereen behalve externen). Dit staat in `HULP_DELEN`
  bovenaan `hulp.js`. Het is niet geheim: het bestand is openbaar op GitHub.
- **Opmaak:** de app kent alleen kopjes (`##`, `###`), **vet** (`**tekst**`),
  lijstjes (`1.` of `-`), tabellen (`| a | b |`) en lege regels tussen
  alinea's. Links en plaatjes werken niet.
- **Beheerscherm:** daar toont de hulp het stuk uit **Voor de beheerder** dat bij
  de gekozen knop hoort (Gebruikers, Werkgroepen, Plekken, Back-up). De techniek
  (Supabase, GitHub, terugzetten) staat alleen hier in BEHEER.md. Verandert er
  iets in het beheerscherm, pas dan beide aan.

## Versienummer en "Wat is er nieuw"
Onderaan het venster van **Hulp** staat het versienummer, bijvoorbeeld
"Versie 19 december 2026". Het nummer is de datum waarop de nieuwe versie
naar main ging. Meldt iemand een probleem, vraag dan welke versie hij of zij
ziet. Staat er een oudere datum dan de nieuwste, dan heeft de telefoon de
nieuwe versie nog niet: app helemaal afsluiten en opnieuw openen.

Bij **elke** samenvoeging naar main:
1. In `app.js` bovenaan `APP_VERSIE` op de datum van vandaag zetten.
2. In `HANDLEIDING.md` onder **Wat is er nieuw** bovenaan een kopje
   `### Versie <datum>` met in gewone taal wat er nieuw is. Wat alleen voor
   het bestuur of de beheerder is: "(bestuur)" of "(beheer)" erachter.

Er zijn twee versies op één dag? Dan blijft de datum gelijk en komen de
nieuwe regels onder hetzelfde kopje.

## Veelvoorkomende aanpassingen (in `app.js`)
- **Standaard deadline bij een melding:** `DAGEN_GEVAARLIJK` en `DAGEN_NORMAAL`.
- **Hoe lang "Ongedaan maken" zichtbaar is:** `MELDING_DUUR` (in milliseconden).
- **Grootte van foto's:** `FOTO_MAX_PIXELS` (langste kant, nu 1280) en
  `FOTO_KWALITEIT` (nu 0.8 = 80%). Groter = scherper, maar trager uploaden en
  meer opslagruimte nodig.

## Foto's en privacy
Elke foto wordt op de telefoon zelf verkleind, voordat hij verder gaat. Daarbij gaan
alle verborgen gegevens eruit, ook de plek waar de foto is gemaakt (gps), het merk
telefoon en de datum. Een foto van een paar MB wordt zo ongeveer 150–300 kB.
Let op: wat er óp de foto staat blijft natuurlijk wel staan. Daarom staat bij elke
fotoknop: "Fotografeer alleen het werk, geen mensen."

Foto bij de taak (bij het aanmaken, niet verplicht; `database/26_foto_bij_taak.sql`):
- Zelfde fotomap en zelfde regels: wie de taak mag zien, mag ook de foto zien.
  Bewaren: 12 maanden, net als de andere foto's.
- Wie de taak maakt, mag er een foto bij doen (ook een vrijwilliger, alleen een
  eigen foto). Vervangen of weghalen kan alleen het bestuur, via **Wijzigen**.
- Lukt het versturen niet, dan wordt de taak niet opgeslagen en blijft het
  formulier staan. Probeer het opnieuw als je bereik hebt.
- Bij een terugkerende taak gaat de foto niet mee naar de volgende keer.
- Bij **Ongedaan maken** na het aanmaken blijft de foto in de fotomap staan.
  Die komt na 7 dagen vanzelf in het overzicht van foto's om op te ruimen.

Foto's na afloop (bij taken):
- Ze staan in de afgesloten fotomap `fotos` in Supabase (Storage). Er is geen
  openbare link. Wie de taak mag zien, mag ook de foto zien.
- De app vraagt per foto een tijdelijke link aan die na een uur verloopt. Zonder
  bereik zie je bij de taak: "Er is een foto. Die zie je als je weer bereik hebt."
  Foto's worden niet op de telefoon bewaard.
- Lukt het versturen niet (slecht bereik), dan zegt de app dat. De taak blijft
  gereed gemeld; probeer de foto later opnieuw.
- Een vervangen of verwijderde foto blijft in de fotomap staan (voor "Ongedaan
  maken"). Ruim die maandelijks op: zie "Foto's opruimen" in `database/LEESMIJ.md`.

## Kleuren aanpassen (in `stijl.css`)
Alle kleuren staan bovenaan bij `:root`. Houd voldoende contrast, zodat alles buiten in
de zon leesbaar blijft.

Elk tabblad heeft een eigen kleur uit het logo van de Stadshoeve (december 2026):

| Scherm | Kleur |
|---|---|
| Mijn taken | blauw |
| Alle taken | groen |
| Meldingen (en het formulier Gebrek melden) | oranje |
| Hulp, Overzicht, Beheer, inloggen | zand (neutraal, geen werkscherm) |

De kopbalk is wit, met daaronder een brede band in de kleur van het tabblad. Per
tabblad zijn er vier kleuren (in `stijl.css`, onder "KLEUR PER TABBLAD"; zand staat
bovenaan bij `:root`):
- `--band`: de band onder de kopbalk en de streep boven de menuknop.
- `--titel`: de titel en de knoppen rechtsboven, op wit.
- `--knop`: de grote knoppen en de gekozen keuzeknop.
- `--knop-tekst`: de tekst op die knoppen. Geen zwart, maar een heel donkere tint van
  dezelfde kleur (bijvoorbeeld donkergroen op groen).

app.js zet de naam van het scherm op de pagina (`markeerMenu`); daarmee kiest
`stijl.css` de kleuren. Een formulier krijgt de kleur van het scherm waar je vandaan
kwam. Rood blijft rood (Laten vervallen, Laten stoppen, Te laat).

Kleur veranderen? Controleer het contrast, bijvoorbeeld op
webaim.org/resources/contrastchecker: `--titel` op wit en `--knop-tekst` op `--knop`
moeten minstens 4,5 : 1 halen. De kleur van de balk bovenin de telefoon is wit
(`theme_color` in `manifest.json`, `theme-color` in `index.html`). De testversie
houdt altijd een paarse kopbalk met witte tekst.

De kip vóór de titel in de kopbalk is `iconen/icoon-192.png` in een rondje
(`index.html` en `.kop-kip` in `stijl.css`).

## Supabase wakker houden
Een gratis Supabase-project gaat op pauze na een week zonder activiteit. Daarom roept
GitHub elke 3 dagen beide databases aan, PROD en DEV (de taak "Supabase wakker
houden").

- **Werkt het?** GitHub > tabblad **Actions** > **Supabase wakker houden**. Groen
  vinkje = gelukt. Klik erop: je ziet "ping PROD" en "ping DEV" apart.
- **Zelf starten:** op dezelfde plek op **Run workflow** klikken.
- **Mail "Run failed"?** Kijk in Supabase of het project op pauze staat ("Paused").
  Zo ja: klik op **Restore project** en wacht een paar minuten. Start daarna de
  taak met de hand.
- **Mail "scheduled workflow will be disabled"?** GitHub zet de taak uit als er
  60 dagen niets aan de code is veranderd. Ga naar **Actions** > **Supabase wakker
  houden** en klik op **Enable workflow**.
- **Wie krijgt de mails?** Degene die de taak het laatst heeft aangezet of aangepast.
  Nieuwe beheerder? Laat die de taak één keer uitzetten (**...** > **Disable
  workflow**) en weer aanzetten. Dan gaan de mails naar hem of haar.
- **Ander Supabase-project**? De taak leest de adressen uit `instellingen.js`
  (`PROD_...` en `DEV_...`), dus die gaat vanzelf mee. Voer wel `database/07_ping.sql` uit in
  het nieuwe project.

## Automatische controle
Bij elke wijziging die op GitHub komt, bouwt GitHub een lege database op, met alle
SQL-bestanden, en draait alle SQL-tests. Ook kijkt het of de lijstjes met bestanden en de
kopjes van de hulp nog kloppen. Er zijn geen echte gegevens bij: er is geen verbinding met
Supabase. Het kost niets.

- **Is het goed?** GitHub > tabblad **Actions** > **Controle**. Groen vinkje = goed. Je ziet
  het vinkje ook naast de laatste wijziging van een branch.
- **Rood kruisje?** Klik erop, en dan op **SQL-tests** of **Lijstjes in de code**. Zoek de
  regel met **FOUT**: daar staat welke test het is, wat er had moeten gebeuren en wat er
  gebeurde. Geef die regel aan Claude. Voeg de branch pas samen met main als het groen is.
- **Mail "Run failed: Controle"?** Dat is hetzelfde kruisje. De mail gaat naar degene die de
  wijziging op GitHub zette.
- **Zelf starten:** op dezelfde plek op **Run workflow** klikken.
- **Wat het niet doet:** het houdt samenvoegen niet tegen, het test geen schermen, geen
  Edge Functions en geen mail, en het kijkt niet of DEV en PROD dezelfde SQL hebben.
  Voer nieuwe SQL dus nog steeds eerst uit in DEV, met de test erbij.

## Iets ging mis?
- **Pagina leeg na een wijziging?** Meestal een vergeten komma of haakje. Open het
  bestand in GitHub, klik op **History** en zet een eerdere versie terug.
- **Wijziging niet zichtbaar?** Wacht een à twee minuten en ververs de pagina.
- **Publiceren mislukt?** Kijk in GitHub onder **Actions**: rood kruisje = mislukt,
  groen vinkje = gelukt.

## Iemand anders beheerder maken
In GitHub: open de organisatie, kies **People** > **Invite member**, rol **Owner**.
