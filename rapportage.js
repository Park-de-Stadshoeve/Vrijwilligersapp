// Scherm "Overzicht": cijfers voor het bestuur en de coördinator.
// Dit bestand wordt geladen door index.html, vóór app.js.
//
// Stap 1: taken per werkgroep.
//   - Open en Te laat: zoals het NU is.
//   - Komende 30 dagen (en hoeveel daarvan nog van niemand): vanaf vandaag.
//   - Gereed en Vervallen: wat er IN DE GEKOZEN PERIODE gebeurde.
// Stap 2: meldingen.
//   - Nog nieuw: zoals het NU is.
//   - Gemeld, hoe snel (reactie en opgelost) en per plek: IN DE PERIODE.
// Stap 3: projecten (lopend, en dichtgeklapt de afgeronde), zoals het NU is:
//   open, te laat, "5 van 8" klaar en de laatste datum. Vervallen taken
//   tellen niet mee. De periode geldt hier niet.
//
// De cijfers rekent de database uit (vaste acties rapportage_taken,
// rapportage_meldingen en rapportage_projecten, zie database/22, 23 en 24).
// Die controleren zelf of je bestuur of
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

// Vraagt de cijfers over taken, meldingen en projecten tegelijk op bij de
// database.
// Lukt één van de drie niet, dan komt er een foutmelding (geen half scherm).
async function haalOverzichtOp(periode) {
  const vanTot = { van: periode.van, tot: periode.tot };
  const [taken, meldingen, projecten] = await Promise.all([
    vraagOverzichtCijfers("rapportage_taken", vanTot),
    vraagOverzichtCijfers("rapportage_meldingen", vanTot),
    vraagOverzichtCijfers("rapportage_projecten", {})   // geen periode
  ]);
  return { taken, meldingen, projecten };
}

// Eén vraag aan de database. Stopt na WACHTTIJD_DATABASE (app.js).
async function vraagOverzichtCijfers(actie, gegevens) {
  const stopper = new AbortController();
  const wekker = setTimeout(() => stopper.abort(), WACHTTIJD_DATABASE);
  try {
    const { data, error } = await database
      .rpc(actie, gegevens)
      .abortSignal(stopper.signal);
    if (error) throw error;
    return data;
  } finally {
    clearTimeout(wekker);
  }
}

// Zet alle cijfers op het scherm: eerst de taken, dan de meldingen
function toonOverzichtCijfers(cijfers) {
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren(maakPeriodeKeuze(),
    ...maakTakenDeel(cijfers.taken), ...maakMeldingenDeel(cijfers.meldingen),
    ...maakProjectenDeel(cijfers.projecten));
}

// Het deel over taken. Vier vakjes en twee tabellen:
//   "Taken nu en de komende 30 dagen": open, te laat, binnenkort, van niemand
//   "Taken in de periode": gereed en vervallen
function maakTakenDeel(cijfers) {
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
  const kopNu = maakOverzichtKop("Taken nu en de komende 30 dagen");
  const uitlegNu = document.createElement("p");
  uitlegNu.className = "details";
  uitlegNu.textContent = "Te laat: de datum is voorbij. Komende 30 dagen: de datum " +
    "valt vandaag of in de 30 dagen hierna. Van een terugkerende taak telt alleen " +
    "de eerstvolgende keer. Tik op een getal om die taken te zien.";
  const tabelNu = maakOverzichtTabel(werkgroepen, totaal,
    ["Open", "Te laat", "Komende 30 dagen", "Van niemand"],
    ["open", "te_laat", "binnenkort", "binnenkort_vrij"], "Werkgroep", openTakenVanuitOverzicht);

  // Deel 2: wat er in de gekozen periode gebeurde
  const kopPeriode = maakOverzichtKop("Taken in de periode");
  const tabelPeriode = maakOverzichtTabel(werkgroepen, totaal,
    ["Gereed", "Vervallen"], ["gereed", "vervallen"]);

  return [vakjes, kopNu, uitlegNu, tabelNu,
          kopPeriode, maakPeriodeRegel(cijfers), tabelPeriode];
}

// Het deel over meldingen: twee vakjes, "Hoe snel?" en meldingen per plek
function maakMeldingenDeel(cijfers) {
  const kop = maakOverzichtKop("Meldingen");

  const vakjes = document.createElement("div");
  vakjes.className = "overzicht-vakjes";
  vakjes.append(
    maakOverzichtVakje("Nog nieuw", cijfers.nog_nieuw, cijfers.nog_nieuw > 0,
      "waarvan " + cijfers.nog_nieuw_gevaarlijk + " gevaarlijk"),
    maakOverzichtVakje("Gemeld in periode", cijfers.gemeld, false,
      "waarvan " + cijfers.gemeld_gevaarlijk + " gevaarlijk")
  );
  const uitlegNieuw = document.createElement("p");
  uitlegNieuw.className = "details";
  uitlegNieuw.textContent = "Nog nieuw: nu, ook van vóór de periode. " +
    "Er is nog geen taak van gemaakt en ook niet gekozen voor Geen actie nodig.";

  // Hoe snel? Twee tabellen: hoeveel meldingen in elke groep vallen
  const kopReactie = maakOverzichtKop("Hoe snel gebeurde er iets mee?");
  const uitlegReactie = document.createElement("p");
  uitlegReactie.className = "details";
  uitlegReactie.textContent = "Van melden tot er een taak van is gemaakt of Geen " +
    "actie nodig is gekozen. Nog niet: er is nog niets mee gedaan.";
  const tabelReactie = maakSnelheidTabel(cijfers.reactie);

  const kopOpgelost = maakOverzichtKop("Hoe snel was het opgelost?");
  const uitlegOpgelost = document.createElement("p");
  uitlegOpgelost.className = "details";
  uitlegOpgelost.textContent = "Van melden tot de taak gereed is. Nog niet: de " +
    "taak is nog niet gereed, of er is nog geen taak. Meldingen met Geen actie " +
    "nodig tellen hier niet mee.";
  const tabelOpgelost = maakSnelheidTabel(cijfers.opgelost);

  // Per plek
  const kopPlek = maakOverzichtKop("Meldingen per plek");
  let plekDeel;
  if (cijfers.plekken.length === 0) {
    plekDeel = document.createElement("p");
    plekDeel.className = "leeg";
    plekDeel.textContent = "Geen meldingen in deze periode.";
  } else {
    const totaal = { meldingen: cijfers.gemeld, gevaarlijk: cijfers.gemeld_gevaarlijk };
    plekDeel = maakOverzichtTabel(cijfers.plekken, totaal,
      ["Meldingen", "Gevaarlijk"], ["meldingen", "gevaarlijk"], "Plek");
  }

  return [kop, maakPeriodeRegel(cijfers), vakjes, uitlegNieuw,
          kopReactie, uitlegReactie, tabelReactie,
          kopOpgelost, uitlegOpgelost, tabelOpgelost, kopPlek, plekDeel];
}

// De regel met de dagen van de periode, bijv. "1 november 2026 t/m 29 november 2026"
function maakPeriodeRegel(cijfers) {
  const regel = document.createElement("p");
  regel.className = "details";
  regel.textContent = langeDatum(cijfers.van) + " t/m " + langeDatum(cijfers.tot);
  return regel;
}

// Het deel over projecten: tabel met lopende projecten, en daaronder een
// knop die de afgeronde projecten laat zien (standaard dichtgeklapt)
function maakProjectenDeel(cijfers) {
  const kop = maakOverzichtKop("Projecten");
  const uitleg = document.createElement("p");
  uitleg.className = "details";
  uitleg.textContent = "Zoals het nu is. Klaar: hoeveel taken gereed zijn. " +
    "Laatste datum: de datum van de laatste open taak. Vervallen taken tellen niet mee.";

  const lopend = cijfers.projecten.filter(p => p.actief);
  const afgerond = cijfers.projecten.filter(p => !p.actief);

  let lopendDeel;
  if (lopend.length === 0) {
    lopendDeel = document.createElement("p");
    lopendDeel.className = "leeg";
    lopendDeel.textContent = "Er zijn geen lopende projecten.";
  } else {
    lopendDeel = maakProjectTabel(lopend);
  }
  const delen = [kop, uitleg, lopendDeel];

  // Afgeronde projecten: dichtgeklapt, open en dicht met de knop
  if (afgerond.length > 0) {
    const tabel = maakProjectTabel(afgerond);
    tabel.hidden = true;
    const tekst = "Afgeronde projecten (" + afgerond.length + ")";
    const knop = maakTweedeKnop("▸ " + tekst, () => {
      tabel.hidden = !tabel.hidden;
      knop.textContent = (tabel.hidden ? "▸ " : "▾ ") + tekst;
      knop.setAttribute("aria-expanded", !tabel.hidden);
    });
    knop.setAttribute("aria-expanded", false);
    delen.push(knop, tabel);
  }
  return delen;
}

// Tabel met projecten: Open, Te laat, Klaar ("5 van 8") en Laatste datum
function maakProjectTabel(projecten) {
  const regels = projecten.map(p => ({
    naam: p.naam,
    open: p.open,
    te_laat: p.te_laat,
    klaar: p.gereed + " van " + p.taken,
    laatste: p.laatste_datum ? korteDatum(p.laatste_datum) : "–"
  }));
  return maakOverzichtTabel(regels, null,
    ["Open", "Te laat", "Klaar", "Laatste datum"],
    ["open", "te_laat", "klaar", "laatste"], "Project");
}

// Zet "2026-12-12" om in "12 dec 2026" (korter dan langeDatum, past in de tabel)
function korteDatum(tekst) {
  const [jaar, maand, dag] = tekst.split("-").map(Number);
  return new Date(jaar, maand - 1, dag)
    .toLocaleDateString("nl-NL", { day: "numeric", month: "short", year: "numeric" });
}

// Tabel met groepen ("Minder dan 1 dag", "1–3 dagen", … "Nog niet") en per
// groep het aantal: alle meldingen en alleen de gevaarlijke. Onderaan het
// totaal. De namen van de groepen komen uit de database
// (23_rapportage_meldingen.sql).
function maakSnelheidTabel(groepen) {
  const regels = groepen.map(g => ({ naam: g.groep, alle: g.alle, gevaarlijk: g.gevaarlijk }));
  const totaal = { alle: 0, gevaarlijk: 0 };
  regels.forEach(r => { totaal.alle += r.alle; totaal.gevaarlijk += r.gevaarlijk; });
  return maakOverzichtTabel(regels, totaal,
    ["Alle meldingen", "Gevaarlijk"], ["alle", "gevaarlijk"], "Hoe lang");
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

// Een tabel: één regel per werkgroep (of plek), onderaan het totaal.
// "koppen" = de kopjes van de kolommen, "soorten" = welk cijfer erin staat.
// "totaal" leeg (null) = geen regel Totaal. "eersteKop" = kopje van de
// eerste kolom (standaard "Werkgroep").
// "bijTik" (niet verplicht) = wat er gebeurt na een tik op een getal:
// bijTik(werkgroep, soort). werkgroep = null bij de regel Totaal. Een getal
// 0 en een werkgroep die uit staat worden geen knop.
function maakOverzichtTabel(werkgroepen, totaal, koppen, soorten, eersteKop = "Werkgroep", bijTik = null) {
  const tabel = document.createElement("table");
  tabel.className = "overzicht-tabel";

  const kopRegel = document.createElement("tr");
  [eersteKop, ...koppen].forEach(tekst => {
    const cel = document.createElement("th");
    cel.scope = "col";
    cel.textContent = tekst;
    kopRegel.append(cel);
  });
  const kop = document.createElement("thead");
  kop.append(kopRegel);

  const lijf = document.createElement("tbody");
  werkgroepen.forEach(w => {
    // Een werkgroep of plek die uit staat, maar nog wel iets telt: "(uit)" erachter
    const naam = w.naam + (w.actief === false ? " (uit)" : "");
    const tik = bijTik && w.actief !== false ? soort => bijTik(w.naam, soort) : null;
    lijf.append(maakTabelRegel(naam, w, soorten, false, tik));
  });
  if (totaal) {
    const tik = bijTik ? soort => bijTik(null, soort) : null;
    lijf.append(maakTabelRegel("Totaal", totaal, soorten, true, tik));
  }

  tabel.append(kop, lijf);
  const schuif = document.createElement("div");   // zie .overzicht-schuif in stijl.css
  schuif.className = "overzicht-schuif";
  schuif.append(tabel);
  return schuif;
}

// Eén regel van een tabel. "vet" = de regel met het totaal.
// "tik" (niet verplicht): elk getal groter dan 0 wordt een knop die tik(soort) doet.
function maakTabelRegel(naam, cijfers, soorten, vet, tik = null) {
  const regel = document.createElement("tr");
  if (vet) regel.className = "overzicht-totaal";
  const naamCel = document.createElement("th");
  naamCel.scope = "row";
  naamCel.textContent = naam;
  regel.append(naamCel);
  soorten.forEach(soort => {
    const cel = document.createElement("td");
    const getal = cijfers[soort];
    const tekst = (soort === "te_laat" && getal > 0) ? "⚠ " + getal : String(getal);
    if (soort === "te_laat" && getal > 0) cel.className = "te-laat";
    if (tik && getal > 0) {
      const knop = document.createElement("button");
      knop.type = "button";
      knop.className = "overzicht-getal-knop";
      knop.textContent = tekst;
      // Voor schermlezers: wat er achter het getal zit
      knop.setAttribute("aria-label", naam + ": " + getal + " " + OVERZICHT_SOORT_TEKST[soort] + ". Toon deze taken.");
      knop.addEventListener("click", () => tik(soort));
      cel.append(knop);
    } else {
      cel.textContent = tekst;
    }
    regel.append(cel);
  });
  return regel;
}

// Hoe een soort getal heet (voor schermlezers bij de knoppen hierboven)
const OVERZICHT_SOORT_TEKST = {
  open: "open", te_laat: "te laat", binnenkort: "in de komende 30 dagen",
  binnenkort_vrij: "in de komende 30 dagen van niemand"
};

// Tik op een getal in "Taken nu en de komende 30 dagen" (later-lijst 46):
// open Alle taken met de keuzes die bij dat getal horen. Het zoekvak, Project
// en Plek gaan uit; Later klapt open, want het Overzicht telt die taken ook.
//   open            -> alle open taken
//   te_laat         -> Datum "Te laat"
//   binnenkort      -> Datum "Komende 30 dagen (niet te laat)"
//   binnenkort_vrij -> idem, en Wie "Van niemand"
// werkgroep = null (regel Totaal) -> Alle werkgroepen.
// De variabelen en toonWerkgroep staan in app.js.
function openTakenVanuitOverzicht(werkgroep, soort) {
  zoekTaken = "";
  gekozenProjectId = null;
  gekozenPlekTaken = "";
  gekozenUiterlijk = soort === "te_laat" ? "te_laat"
    : (soort === "binnenkort" || soort === "binnenkort_vrij") ? "dertig" : "";
  gekozenWie = soort === "binnenkort_vrij" ? "niemand" : "";
  gekozenWerkgroep = werkgroep && alleWerkgroepen.includes(werkgroep) ? werkgroep : "Alles";
  laterOpen = true;
  openKaarten.clear();
  toonWerkgroep();
  window.scrollTo(0, 0);
}

// De knop "Overzicht" bovenin. Of hij te zien is, regelt startApp (app.js).
document.getElementById("knop-overzicht").addEventListener("click", toonOverzicht);
