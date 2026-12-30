# Map database

Hier staan de SQL-bestanden die de database opbouwen. SQL is de taal waarmee je een
database opbouwt en bevraagt. Het ontwerp in gewone taal staat in `../DATABASE.md`.

## Bestanden (in deze volgorde uitvoeren)
| Bestand | Wat het doet | Status |
|---|---|---|
| `01_tabellen.sql` | Maakt de zeven tabellen met hun regels, en de overzichten "meldingen met status" en "naam die de app laat zien" | uitgevoerd in testproject |
| `02_startgegevens.sql` | Vult de werkgroepen en plekken | uitgevoerd in testproject |
| `03_rechten.sql` | Wie wat mag zien en doen: regels per tabel en vaste acties voor taken | uitgevoerd in testproject |
| `04_fotos.sql` | Afgesloten fotomap, wie welke foto mag zien en neerzetten, overzicht van foto's om op te ruimen | uitgevoerd in testproject |
| `05_toewijzen.sql` | Vaste actie "toewijzen" voor bestuur, en een betere foutmelding bij gereed melden | uitgevoerd in testproject |
| `06_meldingen.sql` | Vaste actie "Maak taak": taak maken en aan de melding koppelen in één keer | uitgevoerd in testproject |
| `07_ping.sql` | Mini-functie "ping" waarmee GitHub de database wakker houdt (zie `BEHEER.md`) | uitgevoerd in testproject |
| `08_beheer.sql` | Vaste actie "gebruiker wijzigen" voor het beheerscherm, en een bewaker: er blijft altijd minstens één beheerder | uitgevoerd in testproject |
| `09_email.sql` | Beheerders kunnen het e-mailadres van een gebruiker zien (in het formulier "Wijzigen") | uitgevoerd in testproject |
| `10_stoppen.sql` | Database-deel van "Laten stoppen" en "Weer laten meedoen" (alleen voor de Edge Function) | uitgevoerd in testproject |
| `11_opmerking.sql` | Opmerking bij een gereed gemelde taak: twee kolommen, vaste actie "opmerking zetten", en Weer openen maakt hem leeg | uitgevoerd in testproject |
| `12_backup.sql` | Tabel back_ups: wanneer en door wie een back-up is gemaakt (alleen beheerders zien hem) | uitgevoerd in testproject |
| `13_herstel.sql` | Back-up terugzetten in een lege database (alleen voor de Edge Function) | uitgevoerd in testproject |
| `14_gevaar_mail.sql` | Seintje naar de Edge Function gevaar-mail bij een gevaarlijke melding; tabel app_instellingen (zet eerst pg_net aan, vul daarna het adres in) | uitgevoerd in testproject |
| `15_vervallen.sql` | Status "vervallen" voor taken: laten vervallen (bestuur) en weer openen; verwijderen alleen nog bij open taken | uitgevoerd in testproject |
| `16_lijsten_beheer.sql` | Voor het beheerscherm: tellen wat er aan een werkgroep hangt, en de volgorde van plekken veranderen | uitgevoerd in testproject |
| `17_werkgroep_volgorde.sql` | Volgorde van de werkgroepen (kolom volgorde en vaste actie werkgroep_verplaatsen) | uitgevoerd in testproject |
| `18_tabelrechten.sql` | Wie überhaupt bij de tabellen mag (ingelogd, Edge Functions). Nieuwe Supabase-projecten geven dat niet meer vanzelf. Mag vaker uitgevoerd worden | uitgevoerd in testproject en PROD |
| `19_projecten.sql` | Projecten bij taken: tabel projecten, kolom project bij taken, wie mag wat. **In PROD pas samen met 20** | uitgevoerd in testproject en PROD |
| `20_herstel_projecten.sql` | Nieuwe versie van "terugzetten" (vervangt die uit 13): zet ook de projecten terug, kent back-ups van versie 3. Uitvoeren na 19. De Edge Function **beheer** moet daarna opnieuw geplakt worden (back-up versie 3) | uitgevoerd in testproject en PROD |
| `21_herhaling.sql` | Terugkerende taken: kolommen herhaling en volgende_taak; gereed melden zet de volgende keer klaar, weer openen haalt hem weg. Uitvoeren na 20. **In PROD vóór het samenvoegen van de app** (de app vraagt de kolom herhaling op) | uitgevoerd in testproject en PROD |
| `22_rapportage.sql` | Cijfers voor het scherm "Overzicht" (functie rapportage_taken, alleen bestuur en coördinator), met een controlevraag onderaan. Uitvoeren na 21. Mag vaker uitgevoerd worden. **In PROD vóór het samenvoegen van de app** (anders geeft de knop Overzicht een fout) | uitgevoerd in testproject en PROD |
| `23_rapportage_meldingen.sql` | Meldingen in het scherm "Overzicht": kolom geen_actie_op (de database vult zelf in wanneer "Geen actie nodig" is gekozen) en functie rapportage_meldingen (alleen bestuur en coördinator), met een controlevraag onderaan. Uitvoeren na 22. **Niet meer uitvoeren na 35** (die bevat een nieuwere versie van rapportage_meldingen). **In PROD vóór het samenvoegen van de app** (anders geeft de knop Overzicht een fout) | uitgevoerd in testproject en PROD |
| `24_rapportage_projecten.sql` | Projecten in het scherm "Overzicht": functie rapportage_projecten (alleen bestuur en coördinator) met per project open, te laat, gereed, aantal taken en de laatste datum, met een controlevraag onderaan. Uitvoeren na 23. Mag vaker uitgevoerd worden. **In PROD vóór het samenvoegen van de app** (anders geeft de knop Overzicht een fout) | uitgevoerd in testproject en PROD |
| `25_vrijwilliger_taak.sql` | Vrijwilligers mogen zelf een taak aanmaken: alleen voor een eigen werkgroep die meedoet, op eigen naam of op niemands naam, zonder project of herhaling; en hun eigen nieuwe taak binnen 10 minuten weer weghalen (Ongedaan maken). Met een controlevraag onderaan. Uitvoeren na 24. Mag vaker uitgevoerd worden. **In PROD vóór het samenvoegen van de app** (anders krijgt een vrijwilliger "Dit mag je niet doen") | uitgevoerd in testproject en PROD |
| `26_foto_bij_taak.sql` | Foto bij de taak (bij aanmaken, niet verplicht): kolom foto_vooraf in taken; een vrijwilliger mag alleen een eigen foto gebruiken; wie de taak mag zien, ziet ook de foto; het overzicht van foto's om op te ruimen telt hem mee. Met een controlevraag onderaan. Uitvoeren na 25. Mag vaker uitgevoerd worden. **In PROD vóór het samenvoegen van de app** (de app vraagt de kolom foto_vooraf op; zonder die kolom laadt hij geen taken) | uitgevoerd in testproject en PROD |
| `27_later.sql` | Nu of Later: kolom later in taken (standaard nee = Nu); gereed melden van een terugkerende taak geeft de volgende keer dezelfde keuze Nu/Later en geen project meer. Met een controlevraag onderaan. Uitvoeren na 26. Mag vaker uitgevoerd worden. **In PROD vóór het samenvoegen van de app** (de app vraagt de kolom later op; zonder die kolom laadt hij geen taken) | uitgevoerd in testproject en PROD |
| `28_email_lijst.sql` | E-mailadressen kopiëren in het beheerscherm (Gebruikers, "Mail aan iedereen"): vaste actie email_lijst geeft de adressen van alle actieve gebruikers, of van één werkgroep. Alleen voor beheerders. Met een controlevraag onderaan. Uitvoeren na 27. Mag vaker uitgevoerd worden. **In PROD vóór het samenvoegen van de app** (anders geeft de knop een foutmelding) | uitgevoerd in DEV en PROD (december 2026) |
| `29_externen.sql` | Vrijwilligers zien alle taken, en rol extern voor externe partijen (bijv. Frion, een klusbedrijf), die als gewone werkgroep in de app staan: rol extern erbij, een externe heeft nooit de vinkjes beheerder of mail bij gevaar, nieuwe zien-regel voor taken (iedereen alles, een externe alleen de eigen werkgroep en taken op eigen naam), namenlijst beperkt voor externen, gebruiker_wijzigen kent rol extern. Geen nieuwe tabel, back-up blijft versie 3. Met een controlevraag onderaan. Uitvoeren na 28. Mag vaker uitgevoerd worden. **In PROD vóór het samenvoegen van de app**, en de functie beheer opnieuw plakken (anders kan het beheerscherm niemand met rol Extern toevoegen) | uitgevoerd in DEV en PROD (december 2026) |
| `30_weekmail.sql` | Vinkje krijgt_weekmail bij gebruikers (standaard ja), bewaker voor oude back-ups zonder dit vinkje, en gebruiker_wijzigen kan het vinkje opslaan. Verstuurt nog geen mail. Met een controlevraag onderaan. Uitvoeren na 29; vaker mag, maar voer 29 daarna niet opnieuw uit. **In PROD vóór het samenvoegen van de app**, en daarna de functie beheer opnieuw plakken | uitgevoerd in DEV en PROD (december 2026) |
| `31_weekmail_inhoud.sql` | Inhoud van de weekmail: weekmail_gegevens(persoon) zoekt alles op voor één persoon (alleen voor de Edge Function weekmail), en twee kolommen bij taken die onthouden dat een taak naar iemand anders ging. Met een controlevraag onderaan. Uitvoeren na 30. **Niet meer uitvoeren na 35** (die bevat een nieuwere versie van weekmail_gegevens) | uitgevoerd in DEV en PROD (december 2026) |
| `32_weekmail_versturen.sql` | Weekmail versturen en afmelden: tabel weekmail_verzending (afmeldcode en week van de laatste mail), weekmail_voorkeur voor de afmeldpagina, en start_weekmail (startsein op donderdag). Zet nog niets aan: dat staat onderaan het bestand, alleen voor PROD. Uitvoeren na 31. Mag vaker uitgevoerd worden | uitgevoerd in DEV en PROD (december 2026) |
| `33_oude_fouten.sql` | Twee fouten opgelost: een back-up van vóór 13 december 2026 (zonder Nu of Later) is weer terug te zetten, en de Edge Function gevaar-mail mag de voornaam van de melder opzoeken. Uitvoeren na 31 (na 32 mag ook). Mag vaker uitgevoerd worden. Daarna de functie gevaar-mail opnieuw plakken | uitgevoerd in DEV en PROD (december 2026) |
| `34_projecten_beheer.sql` | Beheerders mogen ook projecten aanmaken, wijzigen en verwijderen (eerst alleen bestuur en coördinator), voor de knop Projecten in het beheerscherm. En een bewaker: een project afronden kan pas als alle taken gereed of vervallen zijn. Met een controlevraag onderaan. Uitvoeren na 33. Mag vaker uitgevoerd worden. **In PROD vóór het samenvoegen van de app** | uitgevoerd in DEV en PROD (december 2026) |
| `35_meer_taken.sql` | Meer taken uit één melding (hooguit 3): kolom extra_melding bij taken, melding pas Gereed als alle taken gereed zijn, overzicht taken_met_melding voor de app, en nieuwe versies van Maak taak, Laten vervallen, Weer openen, het Overzicht (meldingen) en de weekmail. Met een controlevraag onderaan. Uitvoeren na 34. Mag vaker uitgevoerd worden, maar voer 03, 06, 15, 23, 26 en 31 daarna niet opnieuw uit. **In PROD vóór het samenvoegen van de app** (anders laadt hij geen taken) | uitgevoerd in DEV en PROD (december 2026) |
| `36_weer_koppelen.sql` | Vervallen taak weer openen koppelt ook de melding weer: kolom vervallen_melding bij taken, en nieuwe versies van Laten vervallen en Weer openen. Met een controlevraag onderaan. Uitvoeren na 35. Mag vaker uitgevoerd worden, maar voer 15 en 35 daarna niet opnieuw uit. De app hoeft er niet voor te veranderen | uitgevoerd in DEV en PROD (december 2026) |

## Testbestanden
Deze mag je zo vaak uitvoeren als je wilt. Ze ruimen hun eigen testgegevens op.
Gebruik ze na een wijziging, om te zien of alles nog werkt.

GitHub draait ze ook vanzelf, bij elke push, in een lege en nagebootste database (zie
`../BEHEER.md`, "Automatische controle"). Een nieuw bestand gaat vanzelf mee, als het:
- `test_` en het nummer van het SQL-bestand in de naam heeft, en
- eindigt met de vraag die `nr, wat, verwacht, uitkomst, goed` laat zien.

| Bestand | Wat het controleert |
|---|---|
| `test_01_regels.sql` | De regels uit `01_tabellen.sql` (12 tests). In de kolom "goed" moet overal "goed" staan. Getest: alles goed. |
| `test_03_rechten.sql` | Wie wat mag (48 tests), met zeven verzonnen gebruikers: taken, meldingen, taak van een ander, Geen actie nodig, jezelf een andere rol geven, en wie gestopt is. Uitvoeren na 29. |
| `test_04_fotos.sql` | Wie welke foto mag zien en neerzetten (10 tests). Uitvoeren na 29. Draait aan het eind alles terug. Getest: alles goed. |
| `test_05_toewijzen.sql` | Wie een taak mag toewijzen, en aan wie (6 tests). Getest: alles goed. |
| `test_06_meldingen.sql` | "Maak taak" en "Geen actie nodig": wie mag het, en klopt de status (8 tests). Getest: alles goed. |
| `test_08_beheer.sql` | Wie gebruikers mag wijzigen, en of er altijd een beheerder overblijft (9 tests). Zet de echte beheerders heel even uit en daarna terug. Getest: alles goed. |
| `test_09_email.sql` | Wie e-mailadressen mag zien (4 tests). Gebruikt een verzonnen adres op `voorbeeld.invalid`; daar gaat nooit mail heen. Getest: alles goed. |
| `test_10_stoppen.sql` | Laten stoppen en weer laten meedoen: taken, vinkjes, wie het mag (7 tests). Zet de echte beheerders heel even uit en daarna terug. Getest: alles goed. |
| `test_11_opmerking.sql` | Wie een opmerking mag zetten, lengte, weghalen en Weer openen (8 tests). Getest: alles goed. |
| `test_12_backup.sql` | Wie de back-up-regels mag zien en wijzigen (4 tests). Getest: alles goed. |
| `test_13_herstel.sql` | Dat terugzetten NIET kan als er al gegevens zijn, en niet vanuit de app (5 tests). Verandert niets. Getest: alles goed. |
| `test_14_gevaar_mail.sql` | Adres ingevuld, seintje alleen bij gevaar, app kan de instellingen niet lezen (5 tests). Draait alles terug: er gaat geen echte mail. |
| `test_15_vervallen.sql` | Laten vervallen en weer openen: wie mag het, melding weer Nieuw, gereed taak blijft, gestopte persoon (10 tests). Getest: alles goed. |
| `test_16_lijsten_beheer.sql` | Tellen en verplaatsen, en wie het mag (6 tests). Draait alles terug. Getest: alles goed. |
| `test_17_werkgroep_volgorde.sql` | Werkgroepen verplaatsen, uitgezette overslaan, wie het mag (5 tests). Draait alles terug. Getest: alles goed. |
| `test_19_projecten.sql` | Projecten zien, aanmaken, dubbele en lege naam, koppelen aan een taak, verwijderen, wie het mag (9 tests). Draait alles terug. Getest: alles goed. |
| `test_20_herstel_projecten.sql` | Terugzetten kent versie 3, weigert versie 4, weigert een volle database en de app, en zet projecten terug (4 tests). Verandert niets. |
| `test_21_herhaling.sql` | Volgende keer bij gereed melden, datum in het ritme (ook heel laat), afgerond project, weer openen haalt weg, al opgepakt blijft staan, wie herhaling mag zetten (10 tests). Ruimt op. Getest: alles goed. Sinds `27_later.sql` verwacht test 1 geen project meer bij de volgende keer (vóór 27 uitvoeren geeft test 1 dan FOUT). |
| `test_22_rapportage.sql` | Tellen per werkgroep (open, te laat, komende 30 dagen en nog van niemand, gereed en vervallen in de periode), uitgezette werkgroepen, wie het overzicht mag zien, verkeerde periode (7 tests). Draait alles terug. Getest: alles goed. |
| `test_23_rapportage_meldingen.sql` | Meldingen tellen (nog nieuw, gemeld, gevaarlijk), reactie en opgelost per groep (minder dan 1 dag … nog niet) en de grenzen van de groepen, per plek, de datum bij Geen actie nodig (invullen, niet met de hand te veranderen, leeg bij Weer openen), wie het mag zien, verkeerde periode (11 tests). Draait alles terug: er gaat geen e-mail. Getest: alles goed. |
| `test_24_rapportage_projecten.sql` | Tellen per project (vervallen telt niet), laatste datum, project zonder taken, afgerond project, wie het mag zien (5 tests). Draait alles terug. Getest: alles goed. |
| `test_25_vrijwilliger_taak.sql` | Vrijwilliger maakt een taak: eigen werkgroep op eigen naam of niemands naam mag; andere werkgroep, naam van een ander, project, herhaling, iemand anders als maker, uitgezette werkgroep en gestopte vrijwilliger niet; bestuur blijft alles mogen; weghalen alleen eigen taak binnen 10 minuten; wijzigen niet; maker en tijd vanzelf ingevuld (15 tests). Draait alles terug. Getest: alles goed. |
| `test_26_foto_bij_taak.sql` | Foto bij de taak: vrijwilliger met eigen foto mag, met andermans foto niet; bestuur mag; elke vrijwilliger ziet de foto, een externe uit een andere werkgroep niet; niet bij de foto's om op te ruimen; gaat niet mee naar de volgende keer van een terugkerende taak (8 tests). Uitvoeren na 29. Draait alles terug, ook de nep-foto's. Getest: alles goed. |
| `test_27_later.sql` | Nu of Later: standaard Nu; vrijwilliger maakt een taak op Later; vrijwilliger kan Nu/Later niet wijzigen, bestuur wel; volgende keer van een terugkerende taak houdt Later en krijgt geen project; Nu blijft Nu (6 tests). Draait alles terug. Getest: alles goed. |
| `test_28_email_lijst.sql` | E-mailadressen kopiëren: lijst van één werkgroep, iedereen zonder gestopten, bestuur zonder beheerder-vinkje, vrijwilliger en niet ingelogd geweigerd (5 tests). Ruimt op. In DEV: alles goed. |
| `test_29_externen.sql` | Externen als werkgroep: vrijwilliger ziet alle taken maar pakt die van Frion niet op; externe ziet alleen eigen werkgroep en eigen taken, niet die van een andere partij; oppakken, gereed melden door collega, taak maken alleen voor eigen werkgroep; meldingen en namen die een externe ziet; beheerder maakt iemand extern (vinkjes uit, jezelf niet); database weigert externe met vinkje (14 tests). Alles wordt teruggedraaid. In DEV: alles goed. |
| `test_32_weekmail_versturen.sql` | Wie krijgt mail, geheim woord, nooit twee in één week, opnieuw na mislukken, afmelden met code en Ongedaan maken, codes niet via de app (12 tests). Er gaat geen mail weg. Alles wordt teruggedraaid. |
| `test_30_weekmail.sql` | Vinkje weekmail: standaard ja, beheerder zet uit en aan, niet meegestuurd blijft zoals het was, externe mag, vrijwilliger geweigerd, blijft bij stoppen, oude back-up zonder vinkje (8 tests). Alles wordt teruggedraaid. In DEV: alles goed. |
| `test_33_oude_fouten.sql` | Taak uit een oude back-up komt op Nu, Later blijft Later, de Edge Function vindt de naam van de melder en de app mag dat niet zelf (4 tests). Alles wordt teruggedraaid. |
| `test_34_projecten_beheer.sql` | Projecten beheren: beheerder zonder bestuursrol mag maken, wijzigen en verwijderen; project met taak blijft; bestuur kan alles nog; vrijwilliger en gestopte beheerder niet; afronden met een open taak geweigerd (10 tests). Alles wordt teruggedraaid. |
| `test_31_weekmail_inhoud.sql` | Wat er in wiens weekmail staat: eigen taken, vrije taken, meldingen, gereed (niet dubbel), overdracht en Ongedaan maken, bestuur, externe, wie het mag (14 tests). Alles wordt teruggedraaid. |
| `test_35_meer_taken.sql` | Meer taken uit één melding: hooguit 3, wie het mag, status en aantallen, vervallen en Ongedaan maken, extra taak na Gereed, eerste taak weg, Overzicht en weekmail, externe (18 tests). Alles wordt teruggedraaid. |
| `test_36_weer_koppelen.sql` | Vervallen taak weer openen: melding weer gekoppeld (ook door de werkgroep), Ongedaan maken, al 3 taken, Geen actie nodig (7 tests). Alles wordt teruggedraaid. |

Let op: na `08_beheer.sql` heeft het project minstens één echte beheerder nodig om de
tests uit te voeren. Anders houdt de bewaker het opruimen van de testgebruikers tegen.

## Voorbeeldgegevens (alleen testproject)
Nooit uitvoeren in het echte project. Alleen verzonnen namen.

| Bestand | Wat het doet |
|---|---|
| `voorbeeld_1_testvrijwilliger.sql` | Maakt van een e-mailadres (eerst toevoegen bij Authentication > Users) een "Testvrijwilliger" in Klussen. Het adres vul je alleen in de SQL Editor in, niet in GitHub. |
| `voorbeeld_2_taken.sql` | Zet elf verzonnen taken in de database, met deadlines vanaf vandaag. Werkt alleen als er nog geen taken zijn. |

## Sjablonen: veel taken tegelijk invoeren (DEV en PROD)
Deze mag je in allebei de projecten gebruiken, zo vaak als nodig. Probeer een nieuwe
lijst eerst in het testproject. Uitleg staat bovenin elk bestand en in `BEHEER.md`,
"Veel taken tegelijk invoeren".

| Bestand | Wat het doet |
|---|---|
| `sjabloon_taken.xlsx` | Excel-bestand om de lijst in te maken: de juiste kolommen, drie verzonnen voorbeeldtaken, uitleg en keuzelijsten voor plek en werkgroep. Sla een ingevulde kopie op in `intern/` (gaat niet naar GitHub). |
| `sjabloon_taken_invoeren.sql` | Regels uit Excel plakken en in één keer als taken invoeren. Controleert elke regel; bij één fout wordt er niets ingevoerd. Maakt een nieuw project aan als dat nog niet bestaat. Je echte lijst plak je alleen in de SQL Editor, niet in GitHub. |
| `sjabloon_taken_terugdraaien.sql` | Haalt een invoer weer weg (eerste en laatste taaknummer invullen), alleen zolang er nog niets met de taken is gedaan. |

## Alleen voor de hersteltest (testproject)
| Bestand | Wat het doet |
|---|---|
| `herstel_leegmaken.sql` | Maakt het TESTPROJECT leeg (taken, meldingen, gebruikers, inlogaccounts), om terugzetten te oefenen. Heeft een veiligheidsslot. Nooit in het echte project. Zie `BEHEER.md`, "Back-up terugzetten". |

## Controleren of de fotomap afgesloten is
Voer uit in de SQL Editor:
`select id, public, file_size_limit, allowed_mime_types from storage.buckets where id = 'fotos';`
Goed is: `public` = false, `file_size_limit` = 2097152 (2 MB), `allowed_mime_types` = {image/jpeg}.
In het dashboard: **Storage** > **fotos** > **Edit bucket**: "Public bucket" staat uit.

## Foto's opruimen (maandelijks)
1. Open de **SQL Editor** en voer uit: `select * from fotos_zonder_koppeling;`
2. Ga naar **Storage** > **fotos** en verwijder de foto's uit dat lijstje.
   (Met SQL verwijderen kan niet; Supabase staat dat niet toe.)

## Zo voer je een bestand uit (Supabase)
1. Log in op supabase.com en open het project.
2. Kies links **SQL Editor** en daarna **New query**.
3. Open het SQL-bestand op GitHub, kopieer de hele inhoud en plak die in het venster.
4. Klik op **Run**. Onderaan staat "Success" als het gelukt is.
5. Controleer bij **Table Editor** of de tabellen er staan.

Elk bestand voer je **één keer** uit, op een leeg project. Nog een keer uitvoeren geeft
een foutmelding ("already exists"). Dat is niet erg, maar er verandert dan niets.

## Veilig
- Na `01_tabellen.sql` staat de rijbeveiliging op elke tabel aan. Zonder de regels uit
  `03_rechten.sql` kan nog niemand via de app iets lezen of schrijven. Dat is de bedoeling.
- In deze bestanden staan nooit namen, e-mailadressen of sleutels. De repository is
  openbaar.
