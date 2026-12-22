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
    afdrukRegel(lijst, "Status", meldingStatus(melding));
    afdrukRegel(lijst, "Gevaarlijk", melding.gevaarlijk ? "⚠ Ja" : "Nee");
    afdrukRegel(lijst, "Plek", melding.plek);
    afdrukRegel(lijst, "Gemeld door", melding.gemeldDoor);
    afdrukRegel(lijst, "Gemeld op", melding.datum ? afdrukDatumTijd(melding.datum) : "");
    const taak = vindTaak(melding.taakId);
    if (taak) {
      afdrukRegel(lijst, "Taak", taakNummer(taak) + ": " + taak.titel);
      afdrukRegel(lijst, "Werkgroep", taak.werkgroep);
      afdrukRegel(lijst, "Wie doet het", taak.toegewezenAan || "Nog niemand");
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

// Haalt het A4'tje weer weg (na het afdrukken of annuleren)
function ruimAfdrukOp() {
  const oud = document.getElementById("afdruk");
  if (oud) oud.remove();
  document.body.classList.remove("afdruk-bezig");
}
