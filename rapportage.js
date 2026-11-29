// Scherm "Overzicht": cijfers voor het bestuur en de coördinator.
// Dit bestand wordt geladen door index.html, vóór app.js.
//
// Stap 1 (dit bestand nu): taken per werkgroep.
//   - Open en Te laat: zoals het NU is.
//   - Komende 30 dagen (en hoeveel daarvan nog van niemand): vanaf vandaag.
//   - Gereed en Vervallen: wat er IN DE GEKOZEN PERIODE gebeurde.
// Later: meldingen (stap 2) en projecten (stap 3).
//
// De cijfers rekent de database uit (vaste actie rapportage_taken, zie
// database/22_rapportage.sql). Die controleert zelf of je bestuur of
// coördinator bent. Het verbergen van de knop is dus gemak, de database is
// de echte bewaker. Er staan geen namen in het overzicht, alleen aantallen.
//
// De cijfers worden niet op het toestel bewaard. Zonder bereik werkt dit
// scherm dus niet (net als Beheer).

// De keuzes voor de periode, met hoe ver ze terug gaan
const OVERZICHT_PERIODES = ["Afgelopen maand", "Dit kwartaal", "Dit jaar"];

let overzichtPeriode = "Afgelopen maand";   // de gekozen periode
let overzichtVraagNummer = 0;   // om een oud antwoord te negeren als je snel wisselt

// Zet een datum om in "2026-11-29" (in Nederlandse tijd, niet in UTC)
function datumVoorDatabase(datum) {
  const maand = String(datum.getMonth() + 1).padStart(2, "0");
  const dag = String(datum.getDate()).padStart(2, "0");
  return datum.getFullYear() + "-" + maand + "-" + dag;
}

// Zet "2026-11-29" om in "29 november 2026"
function langeDatum(tekst) {
  const [jaar, maand, dag] = tekst.split("-").map(Number);
  return new Date(jaar, maand - 1, dag)
    .toLocaleDateString("nl-NL", { day: "numeric", month: "long", year: "numeric" });
}

// Eerste en laatste dag van de gekozen periode. Vandaag telt altijd mee.
//   Afgelopen maand = de laatste 30 dagen (vandaag en 29 dagen ervoor)
//   Dit kwartaal    = vanaf 1 januari, 1 april, 1 juli of 1 oktober
//   Dit jaar        = vanaf 1 januari
function berekenPeriode(keuze) {
  const nu = new Date();
  let begin;
  if (keuze === "Dit jaar") {
    begin = new Date(nu.getFullYear(), 0, 1);
  } else if (keuze === "Dit kwartaal") {
    const eersteMaand = Math.floor(nu.getMonth() / 3) * 3;   // 0, 3, 6 of 9
    begin = new Date(nu.getFullYear(), eersteMaand, 1);
  } else {
    begin = new Date(nu.getFullYear(), nu.getMonth(), nu.getDate() - 29);
  }
  return { van: datumVoorDatabase(begin), tot: datumVoorDatabase(nu) };
}

// Opent het scherm: eerst de keuzeknoppen en "laden", dan de cijfers
async function toonOverzicht() {
  huidigScherm = "overzicht";
  document.getElementById("titel").textContent = "Overzicht";
  markeerMenu("overzicht");   // geen knop in het menu onderaan is dan gekleurd

  const inhoud = document.getElementById("inhoud");
  const laden = document.createElement("p");
  laden.className = "leeg";
  laden.textContent = "Cijfers laden…";
  inhoud.replaceChildren(maakPeriodeKeuze(), laden);

  const ditNummer = ++overzichtVraagNummer;
  const periode = berekenPeriode(overzichtPeriode);
  let cijfers;
  try {
    cijfers = await haalOverzichtOp(periode);
  } catch (fout) {
    console.warn("Overzicht ophalen mislukt:", fout);
    if (huidigScherm !== "overzicht" || ditNummer !== overzichtVraagNummer) return;
    const melding = document.createElement("p");
    melding.className = "uitleg-bovenaan";
    melding.setAttribute("role", "status");
    melding.textContent = isVerbindingsFout(fout)
      ? "📶 Geen verbinding. Het overzicht werkt alleen als je bereik hebt. Probeer het opnieuw."
      : (fout.code === "P0001" ? fout.message
                               : "Er ging iets mis (" + fout.message + "). Probeer het opnieuw.");
    inhoud.replaceChildren(maakPeriodeKeuze(), melding,
      maakTweedeKnop("Opnieuw proberen", toonOverzicht));
    return;
  }
  // Intussen een ander scherm of een andere periode gekozen? Dan niets doen.
  if (huidigScherm !== "overzicht" || ditNummer !== overzichtVraagNummer) return;
  toonOverzichtCijfers(cijfers);
}

// De keuzeknoppen voor de periode (maakKeuzeVeld staat in app.js)
function maakPeriodeKeuze() {
  return maakKeuzeVeld("Periode", OVERZICHT_PERIODES, overzichtPeriode, keuze => {
    overzichtPeriode = keuze;
    toonOverzicht();
  });
}

// Vraagt de cijfers op bij de database. Stopt na WACHTTIJD_DATABASE (app.js).
async function haalOverzichtOp(periode) {
  const stopper = new AbortController();
  const wekker = setTimeout(() => stopper.abort(), WACHTTIJD_DATABASE);
  try {
    const { data, error } = await database
      .rpc("rapportage_taken", { van: periode.van, tot: periode.tot })
      .abortSignal(stopper.signal);
    if (error) throw error;
    return data;
  } finally {
    clearTimeout(wekker);
  }
}

// Zet de cijfers op het scherm. Twee delen:
//   "Nu en de komende 30 dagen": open, te laat, binnenkort, nog van niemand
//   "In de periode": gereed en vervallen
function toonOverzichtCijfers(cijfers) {
  const inhoud = document.getElementById("inhoud");
  const werkgroepen = cijfers.werkgroepen;

  // Totalen optellen
  const totaal = { open: 0, te_laat: 0, binnenkort: 0, binnenkort_vrij: 0,
                   gereed: 0, vervallen: 0 };
  werkgroepen.forEach(w => {
    Object.keys(totaal).forEach(soort => { totaal[soort] += w[soort]; });
  });

  // Vakjes met de totalen (2 x 2 op de telefoon, 4 naast elkaar op de computer)
  const vakjes = document.createElement("div");
  vakjes.className = "overzicht-vakjes";
  vakjes.append(
    maakOverzichtVakje("Open taken", totaal.open, false),
    maakOverzichtVakje("Te laat", totaal.te_laat, totaal.te_laat > 0),
    maakOverzichtVakje("Komende 30 dagen", totaal.binnenkort, false,
      totaal.binnenkort_vrij + " nog van niemand"),
    maakOverzichtVakje("Gereed in periode", totaal.gereed, false)
  );

  // Deel 1: nu en de komende 30 dagen
  const kopNu = maakOverzichtKop("Nu en de komende 30 dagen");
  const uitlegNu = document.createElement("p");
  uitlegNu.className = "details";
  uitlegNu.textContent = "Te laat: de datum is voorbij. Komende 30 dagen: de datum " +
    "valt vandaag of in de 30 dagen hierna. Van een terugkerende taak telt alleen " +
    "de eerstvolgende keer.";
  const tabelNu = maakOverzichtTabel(werkgroepen, totaal,
    ["Open", "Te laat", "Komende 30 dagen", "Van niemand"],
    ["open", "te_laat", "binnenkort", "binnenkort_vrij"]);

  // Deel 2: wat er in de gekozen periode gebeurde
  const kopPeriode = maakOverzichtKop("In de periode");
  const periodeRegel = document.createElement("p");
  periodeRegel.className = "details";
  periodeRegel.textContent = langeDatum(cijfers.van) + " t/m " + langeDatum(cijfers.tot);
  const tabelPeriode = maakOverzichtTabel(werkgroepen, totaal,
    ["Gereed", "Vervallen"], ["gereed", "vervallen"]);

  inhoud.replaceChildren(maakPeriodeKeuze(), vakjes,
    kopNu, uitlegNu, tabelNu, kopPeriode, periodeRegel, tabelPeriode);
}

// Een kopje boven een tabel
function maakOverzichtKop(tekst) {
  const kop = document.createElement("h2");
  kop.className = "beheer-kop";
  kop.textContent = tekst;
  return kop;
}

// Eén vakje met een totaal. "waarschuwing" = rood met ⚠ (niet alleen kleur).
// "onder" = een kleine regel onder het getal (mag leeg blijven).
function maakOverzichtVakje(tekst, getal, waarschuwing, onder) {
  const vakje = document.createElement("div");
  vakje.className = "overzicht-vakje";
  const label = document.createElement("p");
  label.className = "overzicht-label";
  label.textContent = tekst;
  const waarde = document.createElement("p");
  waarde.className = "overzicht-getal" + (waarschuwing ? " te-laat" : "");
  waarde.textContent = (waarschuwing ? "⚠ " : "") + getal;
  vakje.append(label, waarde);
  if (onder) {
    const regel = document.createElement("p");
    regel.className = "overzicht-label";
    regel.textContent = onder;
    vakje.append(regel);
  }
  return vakje;
}

// Een tabel: één regel per werkgroep, onderaan het totaal.
// "koppen" = de kopjes van de kolommen, "soorten" = welk cijfer erin staat.
function maakOverzichtTabel(werkgroepen, totaal, koppen, soorten) {
  const tabel = document.createElement("table");
  tabel.className = "overzicht-tabel";

  const kopRegel = document.createElement("tr");
  ["Werkgroep", ...koppen].forEach(tekst => {
    const cel = document.createElement("th");
    cel.scope = "col";
    cel.textContent = tekst;
    kopRegel.append(cel);
  });
  const kop = document.createElement("thead");
  kop.append(kopRegel);

  const lijf = document.createElement("tbody");
  werkgroepen.forEach(w => {
    // Een werkgroep die uit staat, maar nog wel taken heeft: "(uit)" erachter
    const naam = w.naam + (w.actief ? "" : " (uit)");
    lijf.append(maakTabelRegel(naam, w, soorten, false));
  });
  lijf.append(maakTabelRegel("Totaal", totaal, soorten, true));

  tabel.append(kop, lijf);
  const schuif = document.createElement("div");   // zie .overzicht-schuif in stijl.css
  schuif.className = "overzicht-schuif";
  schuif.append(tabel);
  return schuif;
}

// Eén regel van een tabel. "vet" = de regel met het totaal.
function maakTabelRegel(naam, cijfers, soorten, vet) {
  const regel = document.createElement("tr");
  if (vet) regel.className = "overzicht-totaal";
  const naamCel = document.createElement("th");
  naamCel.scope = "row";
  naamCel.textContent = naam;
  regel.append(naamCel);
  soorten.forEach(soort => {
    const cel = document.createElement("td");
    const getal = cijfers[soort];
    if (soort === "te_laat" && getal > 0) {
      cel.className = "te-laat";
      cel.textContent = "⚠ " + getal;
    } else {
      cel.textContent = getal;
    }
    regel.append(cel);
  });
  return regel;
}

// De knop "Overzicht" bovenin. Of hij te zien is, regelt startApp (app.js).
document.getElementById("knop-overzicht").addEventListener("click", toonOverzicht);
