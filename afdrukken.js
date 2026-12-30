// ===== AFDRUKKEN: ÉÉN TAAK OF MELDING OP ÉÉN A4 (later-lijst 45, stap 1) =====
// Bestuur en coördinator zien onderaan het grote kaartje van een taak of
// melding de knop "🖨 Afdrukken". Die zet alles van die taak of melding op één
// A4'tje: de gegevens, de foto's, en onderaan een leeg vak waarin de
// uitvoerder zelf aantekeningen kan schrijven.
//
// Hoe werkt het?
// 1. We bouwen het A4'tje als een apart stuk pagina (<section id="afdruk">).
//    Op het scherm is het onzichtbaar (stijl.css, "AFDRUKKEN").
// 2. We zetten op <body> het kenmerk "afdruk-bezig". Bij het afdrukken
//    verbergt stijl.css dan alles behalve het A4'tje.
// 3. We wachten tot de foto's geladen zijn en openen het afdrukvenster van de
//    browser (window.print). Daar kies je een printer of "Opslaan als PDF".
// 4. Na het afdrukken (gebeurtenis "afterprint") halen we het A4'tje weer weg.
//
// Er wordt niets bewaard of verstuurd: alles gebeurt in de browser.
// Privacy: op het papier staan voornamen en foto's. Onderaan staat daarom
// "Lever dit formulier in bij de coördinator onderhoud als de klus klaar is."
// (besluit eigenaar 22 december 2026): dan slingert het niet rond.
//
// Let op: alle scripts delen één naamruimte. Functies hier beginnen daarom
// met "afdruk" of "drukAf", zodat ze niet botsen met namen in app.js.

const AFDRUK_WACHT_OP_FOTOS = 5000;   // hooguit 5 seconden wachten op de foto's
const AFDRUK_LIJNEN = 10;             // hooguit 10 regels voor aantekeningen
const AFDRUK_KRAP_STAPPEN = 5;        // zoveel keer mag het A4'tje kleiner (stijl.css: data-krap)

// De knop "🖨 Afdrukken" (ziet eruit als een onderstreepte tekst, zoals
// "Bekijk taak": het is geen hoofdactie van het kaartje)
function maakAfdrukKnop(actie) {
  const knop = document.createElement("button");
  knop.className = "link-knop";
  knop.textContent = "🖨 Afdrukken";
  knop.addEventListener("click", actie);
  return knop;
}

// Datum op papier mét jaartal: "14 oktober 2026" (een A4'tje blijft langer liggen)
function afdrukDatum(datum) {
  return new Date(datum).toLocaleDateString("nl-NL", { day: "numeric", month: "long", year: "numeric" });
}

// Datum en tijd: "14 oktober 2026, 10:32"
function afdrukDatumTijd(tijd) {
  const moment = new Date(tijd);
  return afdrukDatum(tijd) + ", " +
         moment.toLocaleTimeString("nl-NL", { hour: "2-digit", minute: "2-digit" });
}

// Een regel in het lijstje met gegevens: "Plek    Stal"
// (Lege waarden slaan we over, dan blijft het A4'tje kort.)
function afdrukRegel(lijst, kop, waarde) {
  if (!waarde) return;
  const dt = document.createElement("dt");
  dt.textContent = kop;
  const dd = document.createElement("dd");
  dd.textContent = waarde;
  lijst.append(dt, dd);
}

// Een alinea met een kopje erboven (omschrijving, opmerking, enz.)
function afdrukAlinea(blad, kop, tekst) {
  if (!tekst) return;
  const h = document.createElement("h3");
  h.textContent = kop;
  const p = document.createElement("p");
  p.className = "afdruk-tekst";
  p.textContent = tekst;
  blad.append(h, p);
}

// De foto's naast elkaar, elk met een bijschrift. "fotos" is een lijst van
// { pad, bijschrift }. Zonder tijdelijke link (geen bereik) staat er een zin.
function afdrukFotos(blad, fotos) {
  const metPad = fotos.filter(foto => foto.pad);
  if (metPad.length === 0) return;
  const rij = document.createElement("div");
  rij.className = "afdruk-fotos afdruk-fotos-" + Math.min(metPad.length, 3);   // stijl.css: hoogte per aantal
  for (const foto of metPad) {
    const figuur = document.createElement("figure");
    const link = geldigeFotoLink(foto.pad);
    if (link) {
      const img = document.createElement("img");
      img.src = link;
      img.alt = foto.bijschrift;
      figuur.append(img);
    } else {
      const geen = document.createElement("p");
      geen.className = "afdruk-geen-foto";
      geen.textContent = "Foto niet beschikbaar (geen bereik). Probeer het opnieuw met bereik.";
      figuur.append(geen);
    }
    const bijschrift = document.createElement("figcaption");
    bijschrift.textContent = foto.bijschrift;
    figuur.append(bijschrift);
    rij.append(figuur);
  }
  blad.append(rij);
}

// Het lege vak onderaan, voor de uitvoerder: hooguit 10 lijntjes om op te
// schrijven, en "Gedaan op / Door". Het vak bestaat uit drie losse delen
// (kopje, lijntjes, "Gedaan op") die samen één omlijnd vak vormen
// (stijl.css). Zo kan alleen het deel met de lijntjes krimpen als er veel op
// het A4'tje staat; het kopje en "Gedaan op" blijven altijd heel.
function afdrukAantekeningen(blad) {
  const kop = document.createElement("h3");
  kop.className = "afdruk-aantekeningen-kop";
  kop.textContent = "Aantekeningen van de uitvoerder";
  const lijnen = document.createElement("div");
  lijnen.className = "afdruk-lijnen";
  for (let i = 0; i < AFDRUK_LIJNEN; i++) {
    const lijn = document.createElement("div");
    lijn.className = "afdruk-lijn";   // een lege regel met een streep eronder (stijl.css)
    lijnen.append(lijn);
  }
  const onder = document.createElement("p");
  onder.className = "afdruk-gedaan";
  onder.textContent = "Gedaan op: ____________________     Door: ____________________";
  blad.append(kop, lijnen, onder);
}

// Bouwt het hele A4'tje: kopregel, titel, gegevens, en daarna wat "vulInhoud"
// erbij zet. Daarna aantekeningen en de voetregel.
function maakAfdrukBlad(soort, titel, vulInhoud) {
  const blad = document.createElement("section");
  blad.id = "afdruk";

  const kopregel = document.createElement("p");
  kopregel.className = "afdruk-kopregel";
  kopregel.textContent = "Park de Stadshoeve · " + soort;
  const h = document.createElement("h2");
  h.textContent = titel;
  blad.append(kopregel, h);

  vulInhoud(blad);
  afdrukAantekeningen(blad);

  const voet = document.createElement("p");
  voet.className = "afdruk-voet";
  voet.textContent = "Afgedrukt op " + afdrukDatumTijd(new Date()) +
                     " · Lever dit formulier in bij de coördinator onderhoud als de klus klaar is.";
  blad.append(voet);
  return blad;
}

// Een taak op papier
function drukTaakAf(taak) {
  const blad = maakAfdrukBlad("Taak", taakNummer(taak) + ": " + taak.titel, blad => {
    const lijst = document.createElement("dl");
    lijst.className = "afdruk-gegevens";
    const status = taak.status === "gereed" ? "Gereed" + (taak.gereedOp ? " op " + afdrukDatum(taak.gereedOp) : "") +
                     (taak.gereedGemeldDoor ? ", door " + taak.gereedGemeldDoor : "")
                 : taak.status === "vervallen" ? "Vervallen" + (taak.vervallenOp ? " op " + afdrukDatum(taak.vervallenOp) : "") +
                     (taak.vervallenDoor ? ", door " + taak.vervallenDoor : "")
                 : "Open";
    afdrukRegel(lijst, "Status", status);
    afdrukRegel(lijst, "Plek", taak.plek);
    afdrukRegel(lijst, "Werkgroep", taak.werkgroep);
    afdrukRegel(lijst, "Wie doet het", taak.toegewezenAan || "Nog niemand");
    afdrukRegel(lijst, "Uiterlijk klaar", taak.deadline ? afdrukDatum(taak.deadline) : "Geen datum");
    if (taak.status === "open") afdrukRegel(lijst, "Wanneer", taak.later ? "Later (als er tijd is)" : "Nu (heeft prioriteit)");
    if (taak.projectId) afdrukRegel(lijst, "Project", projectNaam(taak.projectId));
    if (taak.herhaling) afdrukRegel(lijst, "Herhaling", HERHALING_TEKST[taak.herhaling] || "Herhaalt");
    afdrukRegel(lijst, "Gemaakt door", taak.aangemaaktDoor);
    if (taak.meldingId) {
      afdrukRegel(lijst, "Uit melding", "M" + taak.meldingId + (taak.meldingDoor ? " van " + taak.meldingDoor : ""));
    }
    blad.append(lijst);

    afdrukAlinea(blad, "Omschrijving", taak.omschrijving);
    afdrukAlinea(blad, "Toelichting bij de melding", taak.meldingTekst);
    afdrukAlinea(blad, taak.status === "vervallen" ? "Reden" : "Opmerking na afloop",
                 taak.opmerking ? (taak.opmerkingDoor ? taak.opmerkingDoor + ": " : "") + taak.opmerking : "");

    afdrukFotos(blad, [
      { pad: taak.fotoVoorafPad, bijschrift: "Foto bij de taak" },
      { pad: taak.meldingFotoPad, bijschrift: "Foto bij de melding" },
      { pad: taak.status === "gereed" ? taak.fotoPad : "", bijschrift: "Foto na afloop" }
    ]);
  });
  toonAfdruk(blad);
}

// Een melding op papier
function drukMeldingAf(melding) {
  const blad = maakAfdrukBlad("Melding", meldingNummer(melding) + ": " + melding.plek, blad => {
    const lijst = document.createElement("dl");
    lijst.className = "afdruk-gegevens";
    const gemaakteTaken = takenVanMelding(melding);
    const deel = gemaakteTaken.length > 1 && meldingStatus(melding) !== "Gereed"
      ? " (" + melding.aantalGereed + " van " + melding.aantalTaken + " taken klaar)" : "";
    afdrukRegel(lijst, "Status", meldingStatus(melding) + deel);
    afdrukRegel(lijst, "Gevaarlijk", melding.gevaarlijk ? "⚠ Ja" : "Nee");
    afdrukRegel(lijst, "Plek", melding.plek);
    afdrukRegel(lijst, "Gemeld door", melding.gemeldDoor);
    afdrukRegel(lijst, "Gemeld op", melding.datum ? afdrukDatumTijd(melding.datum) : "");
    if (gemaakteTaken.length === 1) {
      const taak = gemaakteTaken[0];
      afdrukRegel(lijst, "Taak", taakNummer(taak) + ": " + taak.titel);
      afdrukRegel(lijst, "Werkgroep", taak.werkgroep);
      afdrukRegel(lijst, "Wie doet het", taak.toegewezenAan || "Nog niemand");
    } else {
      // Meer taken uit één melding: één regel per taak
      gemaakteTaken.forEach((taak, i) => afdrukRegel(lijst, "Taak " + (i + 1),
        taakNummer(taak) + ": " + taak.titel + " · " + taak.werkgroep + " · " +
        (taak.toegewezenAan || "Nog niemand") + " · " + (taak.status === "gereed" ? "Gereed" : "Open")));
    }
    blad.append(lijst);

    afdrukAlinea(blad, "Toelichting", melding.tekst);
    if (meldingStatus(melding) === "Geen actie nodig") {
      afdrukAlinea(blad, "Waarom geen actie nodig",
                   (melding.geenActieDoor ? melding.geenActieDoor + ": " : "") + melding.geenActieReden);
    }
    afdrukFotos(blad, [{ pad: melding.fotoPad, bijschrift: "Foto van het gebrek" }]);
  });
  toonAfdruk(blad);
}

// Zet het A4'tje in de pagina, wacht op de foto's en opent het afdrukvenster
async function toonAfdruk(blad) {
  ruimAfdrukOp();   // een vorig A4'tje dat nog staat, eerst weg
  document.body.append(blad);
  document.body.classList.add("afdruk-bezig");

  // Wachten tot elke foto geladen is (of mislukt), maar niet langer dan 5 s
  const fotos = [...blad.querySelectorAll("img")];
  const geladen = Promise.all(fotos.map(img => img.complete ? null :
    new Promise(klaar => { img.onload = klaar; img.onerror = klaar; })));
  await Promise.race([geladen, new Promise(klaar => setTimeout(klaar, AFDRUK_WACHT_OP_FOTOS))]);

  // Past alles op één A4? Het A4'tje staat onzichtbaar buiten beeld, even
  // groot als op papier (in mm). Is de inhoud hoger dan het blad
  // (scrollHeight > clientHeight), dan maken we het stap voor stap kleiner:
  // eerst de foto's lager, dan kleinere letters, en als laatste zonder
  // lijntjes voor aantekeningen (stijl.css: data-krap).
  for (let stap = 1; stap <= AFDRUK_KRAP_STAPPEN && blad.scrollHeight > blad.clientHeight + 1; stap++) {
    blad.dataset.krap = stap;
  }

  window.addEventListener("afterprint", ruimAfdrukOp, { once: true });
  window.print();
}

// Haalt het A4'tje of de lijst weer weg (na het afdrukken of annuleren)
function ruimAfdrukOp() {
  for (const id of ["afdruk", "afdruk-lijst", "afdruk-liggend"]) {
    const oud = document.getElementById(id);
    if (oud) oud.remove();
  }
  document.body.classList.remove("afdruk-bezig");
}

// ===== AFDRUKKEN: EEN LIJST ALS TABEL (later-lijst 45, stap 2) =====
// Onderaan Alle taken en Meldingen staat voor bestuur en coördinator de knop
// "🖨 Lijst afdrukken". Die zet precies de lijst die je op het scherm ziet
// (met de gekozen keuzes en het zoekwoord) in een tabel, zonder foto's en
// zonder knoppen. Het papier ligt dwars (A4 liggend), zodat alle kolommen
// passen. Een lange lijst loopt door over meer bladzijden; de kopjes van de
// tabel komen dan op elke bladzijde terug. Paginanummers zet de browser
// eronder (bij "Kop- en voetteksten" in het afdrukvenster).
//
// Welke taken? Eerst de taken op Nu, daaronder Later. Gereed en Vervallen
// alleen als je die op het scherm hebt opengeklapt (of als je zoekt: dan
// staan ze ook open). Bij de meldingen net zo: eerst wat nog open staat,
// Gereed en Geen actie nodig alleen als die open staan.

// De knop onderaan de lijst. "maakBlad" bouwt de afdruk pas bij de tik.
function maakLijstAfdrukKnop(maakBlad) {
  const vak = document.createElement("div");
  vak.className = "lijst-afdrukken";
  vak.append(maakTweedeKnop("🖨 Lijst afdrukken", () => toonLijstAfdruk(maakBlad())));
  return vak;
}

// De gekozen keuzes in gewone taal, voor bovenaan het papier.
// Geeft een lijst van zinnetjes, bijv. ["Werkgroep: Klussen", "Plek: Stal"].
function afdrukKeuzesTaken() {
  const keuzes = [];
  if (gekozenWerkgroep && gekozenWerkgroep !== "Alles") {
    keuzes.push("Werkgroep: " + (gekozenWerkgroep === "Mijn" ? "Mijn werkgroepen" : gekozenWerkgroep));
  }
  if (gekozenProjectId) keuzes.push("Project: " + projectNaam(gekozenProjectId));
  if (gekozenPlekTaken) keuzes.push("Plek: " + gekozenPlekTaken);
  if (gekozenUiterlijk) {
    const keuze = UITERLIJK_KEUZES.find(k => k.waarde === gekozenUiterlijk);
    keuzes.push("Datum: " + (keuze ? keuze.tekst : gekozenUiterlijk));
  }
  if (gekozenWie === "niemand") keuzes.push("Wie: Van niemand");
  else if (gekozenWie) {
    const taak = taken.find(t => String(t.toegewezenAanId) === gekozenWie);
    keuzes.push("Wie: " + (taak ? taak.toegewezenAan : "?"));
  }
  if (isAanHetZoeken(zoekTaken)) keuzes.push("Zoekwoord: " + zoekTaken.trim());
  afdrukKeuzeOverzicht(keuzes, "werkgroep");
  return keuzes;
}

function afdrukKeuzesMeldingen() {
  const keuzes = [];
  if (gekozenPlekMeldingen) keuzes.push("Plek: " + gekozenPlekMeldingen);
  if (alleenGevaarlijk) keuzes.push("Alleen gevaarlijk");
  if (isAanHetZoeken(zoekMeldingen)) keuzes.push("Zoekwoord: " + zoekMeldingen.trim());
  afdrukKeuzeOverzicht(keuzes, "meldingen");
  return keuzes;
}

// Het gele balkje uit het Overzicht (een periode) hoort er ook bij
function afdrukKeuzeOverzicht(keuzes, scherm) {
  const filter = overzichtFilterVoor(scherm);
  if (!filter) return;
  keuzes.push(OVERZICHT_FILTER_TEKST[filter.soort] +
    (filter.van ? " van " + afdrukDatum(filter.van) + " t/m " + afdrukDatum(filter.tot) : ""));
}

// Bovenkant en onderkant van de lijst. "vulInhoud" zet de tabellen erin.
function maakLijstAfdrukBlad(soort, titel, keuzes, aantal, vulInhoud) {
  const blad = document.createElement("section");
  blad.id = "afdruk-lijst";

  const kopregel = document.createElement("p");
  kopregel.className = "afdruk-kopregel";
  kopregel.textContent = "Park de Stadshoeve · " + soort + " · Afgedrukt op " + afdrukDatumTijd(new Date());
  const h = document.createElement("h2");
  h.textContent = titel + " (" + aantal + ")";
  const keuzeRegel = document.createElement("p");
  keuzeRegel.className = "afdruk-keuzes";
  keuzeRegel.textContent = "Gekozen: " + (keuzes.length > 0 ? keuzes.join(" · ") : "alles (geen keuzes)");
  blad.append(kopregel, h, keuzeRegel);

  vulInhoud(blad);

  const voet = document.createElement("p");
  voet.className = "afdruk-voet";
  voet.textContent = "Lever dit formulier in bij de coördinator onderhoud als de klus klaar is.";
  blad.append(voet);
  return blad;
}

// Een kopje (bijv. "Later (4)") met daaronder een tabel.
//   kolommen = lijst van { kop, waarde: ding => tekst, klasse? }
function afdrukTabel(blad, kop, dingen, kolommen) {
  if (dingen.length === 0) return;
  const h = document.createElement("h3");
  h.textContent = kop + " (" + dingen.length + ")";
  const tabel = document.createElement("table");
  const thead = document.createElement("thead");
  const kopRij = document.createElement("tr");
  for (const kolom of kolommen) {
    const th = document.createElement("th");
    th.textContent = kolom.kop;
    if (kolom.klasse) th.className = kolom.klasse;
    kopRij.append(th);
  }
  thead.append(kopRij);
  const tbody = document.createElement("tbody");
  for (const ding of dingen) {
    const rij = document.createElement("tr");
    for (const kolom of kolommen) {
      const td = document.createElement("td");
      td.textContent = kolom.waarde(ding) || "";
      if (kolom.klasse) td.className = kolom.klasse;
      rij.append(td);
    }
    tbody.append(rij);
  }
  tabel.append(thead, tbody);
  blad.append(h, tabel);
}

// Korte datum op de lijst: "14-10-2026" (past in een smalle kolom)
function afdrukKorteDatum(datum) {
  return new Date(datum).toLocaleDateString("nl-NL", { day: "numeric", month: "numeric", year: "numeric" });
}

// De takenlijst. "lijst" = de taken die nu op Alle taken staan (na alle
// keuzes en het zoekwoord), ook de vervallen taken.
function drukTakenLijstAf(lijst) {
  const zoeken = isAanHetZoeken(zoekTaken);
  const nu = lijst.filter(t => t.status === "open" && !t.later).sort(sorteerTaken);
  const later = lijst.filter(t => t.status === "open" && t.later).sort(sorteerTaken);
  // Gereed: alles als het deel openstaat; anders alleen wat je net gereed
  // meldde (dat staat op het scherm nog tussen de open taken)
  const gereed = lijst.filter(t => t.status === "gereed" && (gereedOpen || zoeken || netGereed.has(t.id)))
    .sort((a, b) => (b.gereedOp || "").localeCompare(a.gereedOp || ""));
  const vervallen = lijst.filter(t => t.status === "vervallen" && (vervallenOpen || zoeken))
    .sort((a, b) => (b.vervallenOp || "").localeCompare(a.vervallenOp || ""));

  const vandaag = lokaleDatum(new Date());
  // Is er één werkgroep gekozen? Dan staat die bovenaan en is de kolom overbodig.
  const eenWerkgroep = gekozenWerkgroep && gekozenWerkgroep !== "Alles" && gekozenWerkgroep !== "Mijn";
  const kolommen = [
    { kop: "Nr", waarde: taakNummer, klasse: "afdruk-smal" },
    { kop: "Taak", waarde: t => t.titel },
    { kop: "Plek", waarde: t => t.plek },
    ...(eenWerkgroep ? [] : [{ kop: "Werkgroep", waarde: t => t.werkgroep }]),
    { kop: "Wie", waarde: t => t.toegewezenAan || "Nog niemand", klasse: "afdruk-kort" },
    { kop: "Uiterlijk klaar", klasse: "afdruk-datum", waarde: t => !t.deadline ? "" :
        afdrukKorteDatum(t.deadline) + (t.status === "open" && t.deadline < vandaag ? " ⚠ te laat" : "") },
    { kop: "Klaar ✓ / opmerking", waarde: () => "", klasse: "afdruk-invul" }
  ];

  const aantal = nu.length + later.length + gereed.length + vervallen.length;
  const blad = maakLijstAfdrukBlad("Takenlijst", "Alle taken", afdrukKeuzesTaken(), aantal, blad => {
    afdrukTabel(blad, "Nu", nu, kolommen);
    afdrukTabel(blad, "Later", later, kolommen);
    afdrukTabel(blad, "Gereed", gereed, kolommen);
    afdrukTabel(blad, "Vervallen", vervallen, kolommen);
  });
  return blad;
}

// De meldingenlijst. "lijst" = de meldingen die nu op Meldingen staan.
function drukMeldingenLijstAf(lijst) {
  const zoeken = isAanHetZoeken(zoekMeldingen);
  const nieuwsteEerst = (a, b) => b.datum.localeCompare(a.datum);
  const nieuw = lijst.filter(m => meldingGroep(m) === "Nieuw");   // al op volgorde (gevaarlijk eerst)
  // De andere groepen alleen als het kopje op het scherm open staat
  const uitGroep = groep => lijst.filter(m => meldingGroep(m) === groep && (meldingGroepOpen[groep] || zoeken));
  const loopt = uitGroep("Taak loopt");
  const gereed = uitGroep("Gereed").sort(nieuwsteEerst);
  const geenActie = uitGroep("Geen actie nodig").sort(nieuwsteEerst);

  const kolommen = [
    { kop: "Nr", waarde: meldingNummer, klasse: "afdruk-smal" },
    { kop: "Gemeld op", waarde: m => m.datum ? afdrukKorteDatum(m.datum) : "", klasse: "afdruk-datum" },
    { kop: "Plek", waarde: m => m.plek },
    { kop: "Gevaarlijk", waarde: m => m.gevaarlijk ? "⚠ Ja" : "Nee" },
    { kop: "Toelichting", waarde: m => m.tekst, klasse: "afdruk-breed" },
    { kop: "Gemeld door", waarde: m => m.gemeldDoor },
    { kop: "Status", waarde: meldingStatus },
    { kop: "Taak", waarde: m => takenVanMelding(m).map(taakNummer).join(", ") }
  ];

  const aantal = nieuw.length + loopt.length + gereed.length + geenActie.length;
  return maakLijstAfdrukBlad("Meldingenlijst", "Alle meldingen", afdrukKeuzesMeldingen(), aantal, blad => {
    afdrukTabel(blad, "Nieuw", nieuw, kolommen);
    afdrukTabel(blad, "Taak loopt", loopt, kolommen);
    afdrukTabel(blad, "Gereed", gereed, kolommen);
    afdrukTabel(blad, "Geen actie nodig", geenActie, kolommen);
  });
}

// Zet de lijst in de pagina, zet het papier dwars en opent het afdrukvenster.
// "Dwars" kan alleen via een stukje stijl (@page) dat geldt voor de hele
// afdruk; daarom zetten we dat er even bij en halen het daarna weer weg.
function toonLijstAfdruk(blad) {
  ruimAfdrukOp();
  document.body.append(blad);
  const liggend = document.createElement("style");
  liggend.id = "afdruk-liggend";
  liggend.textContent = "@media print { @page { size: A4 landscape; margin: 12mm; } }";
  document.head.append(liggend);
  document.body.classList.add("afdruk-bezig");
  window.addEventListener("afterprint", ruimAfdrukOp, { once: true });
  window.print();
}
