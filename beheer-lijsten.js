// Beheerscherm, deel 2: werkgroepen, plekken en projecten (alleen voor beheerders).
// Dit bestand wordt geladen door index.html, na beheer.js en vóór app.js.
//
// Bovenaan het beheerscherm staan vijf keuzeknoppen: Gebruikers |
// Werkgroepen | Plekken | Projecten | Back-up. Ze blijven staan als je naar beneden
// scrollt (stijl.css, .beheer-tabs). Gebruikers en Back-up staan in beheer.js,
// Werkgroepen, Plekken en Projecten hier.
//
// Wat kan er?
//   - Werkgroepen: toevoegen, naam wijzigen, volgorde (knoppen ▲ en ▼),
//     uitzetten en weer aanzetten.
//   - Plekken: toevoegen, naam en standaardwerkgroep wijzigen, volgorde van
//     de knoppen (▲ en ▼), uitzetten en weer aanzetten.
//   - Projecten: toevoegen, naam wijzigen, afronden en weer openen. Verwijderen
//     kan alleen als er geen taken bij het project horen. Bestuur en
//     coördinator kunnen dit (behalve verwijderen) ook op Alle taken (app.js).
//   Een werkgroep of plek verwijderen kan niet: er hangen taken, meldingen en mensen aan. Een
//   uitgezette werkgroep of plek verdwijnt uit de keuzes; oude taken en
//   meldingen houden de naam.
//
// Veilig? De database bepaalt wie dit mag (alleen beheerders, regels in
// database/03_rechten.sql, 16_lijsten_beheer.sql en 17_werkgroep_volgorde.sql;
// projecten ook bestuur en coördinator, 34_projecten_beheer.sql).

// Welk deel van het beheerscherm open staat
let beheerTab = "gebruikers";
const BEHEER_TABS = {
  gebruikers: "Gebruikers", werkgroepen: "Werkgroepen", plekken: "Plekken",
  projecten: "Projecten", backup: "Back-up"
};

// Per soort: het woord op het scherm, "Nieuwe" of "Nieuw", en de tabel in de
// database (zo heet de lijst ook in beheerLijsten).
const LIJST_SOORTEN = {
  werkgroep: { woord: "werkgroep", nieuw: "Nieuwe", tabel: "werkgroepen" },
  plek:      { woord: "plek",      nieuw: "Nieuwe", tabel: "plekken" },
  project:   { woord: "project",   nieuw: "Nieuw",  tabel: "projecten" }
};

// De lijsten zoals laatst opgehaald (ook wat uitgezet of afgerond is)
let beheerLijsten = { werkgroepen: [], plekken: [], projecten: [] };

// Wanneer de laatste back-up is gemaakt (null = nooit, of niet op te halen).
// Wordt bij elk beheerscherm opnieuw opgehaald, voor de waarschuwing bovenaan.
let laatsteBackupDatum = null;

// De vijf keuzeknoppen bovenaan het beheerscherm
function maakBeheerTabs() {
  const kiezer = document.createElement("div");
  kiezer.className = "kiezer beheer-tabs";
  Object.entries(BEHEER_TABS).forEach(([tab, tekst]) => {
    const knop = document.createElement("button");
    knop.textContent = tekst;
    knop.setAttribute("aria-pressed", tab === beheerTab);
    knop.addEventListener("click", () => {
      beheerTab = tab;
      window.scrollTo(0, 0);   // ander beheerscherm: begin bovenaan
      toonBeheer();
    });
    kiezer.append(knop);
  });
  return kiezer;
}

// Bovenkant van elk beheerscherm: de keuzeknoppen en, als de laatste back-up
// te oud is, de waarschuwing. Gebruik: inhoud.replaceChildren(...maakBeheerBovenkant())
// (de drie puntjes zetten de delen uit de lijst één voor één neer).
function maakBeheerBovenkant() {
  const delen = [maakBeheerTabs()];
  const waarschuwing = maakBackupWaarschuwing(laatsteBackupDatum);
  if (waarschuwing) delen.push(waarschuwing);
  return delen;
}

// Opent het tabblad Werkgroepen, Plekken of Projecten (toonBeheer in beheer.js roept dit aan)
async function toonLijstenBeheer() {
  const inhoud = document.getElementById("inhoud");
  const laden = document.createElement("p");
  laden.className = "leeg";
  laden.textContent = "Laden…";
  inhoud.replaceChildren(maakBeheerTabs(), laden);

  try {
    // Tegelijk: de lijsten en de datum van de laatste back-up (voor de waarschuwing)
    [beheerLijsten, laatsteBackupDatum] = await Promise.all([haalBeheerLijstenOp(), haalLaatsteBackupOp()]);
  } catch (fout) {
    console.warn("Lijsten voor het beheerscherm ophalen mislukt:", fout);
    if (huidigScherm !== "beheer") return;
    const melding = document.createElement("p");
    melding.className = "uitleg-bovenaan";
    melding.setAttribute("role", "status");
    melding.textContent = isVerbindingsFout(fout)
      ? "📶 Geen verbinding. Het beheerscherm werkt alleen als je bereik hebt. Probeer het opnieuw."
      : "Er ging iets mis (" + fout.message + "). Probeer het opnieuw.";
    inhoud.replaceChildren(maakBeheerTabs(), melding, maakTweedeKnop("Opnieuw proberen", toonBeheer));
    return;
  }
  if (huidigScherm !== "beheer") return;   // intussen een ander scherm gekozen
  if (beheerTab === "werkgroepen") toonWerkgroepenLijst();
  else if (beheerTab === "projecten") toonProjectenLijst();
  else toonPlekkenLijst();
}

// Alle werkgroepen, plekken en projecten, ook wat uitgezet of afgerond is.
// Bij elk project komt de status van de taken mee (taken(status)), om ze te tellen.
async function haalBeheerLijstenOp() {
  const stopper = new AbortController();
  const wekker = setTimeout(() => stopper.abort(), WACHTTIJD_DATABASE);
  try {
    const [werkgroepen, plekken, projecten] = await Promise.all([
      database.from("werkgroepen").select("id, naam, actief, volgorde")
        .order("volgorde", { nullsFirst: false }).order("id").abortSignal(stopper.signal),
      database.from("plekken").select("id, naam, standaard_werkgroep, volgorde, actief")
        .order("volgorde").order("id").abortSignal(stopper.signal),
      database.from("projecten").select("id, naam, actief, taken(status)")
        .order("naam").abortSignal(stopper.signal)
    ]);
    if (werkgroepen.error) throw werkgroepen.error;
    if (plekken.error) throw plekken.error;
    if (projecten.error) throw projecten.error;
    return {
      werkgroepen: werkgroepen.data,
      plekken: plekken.data,
      projecten: projecten.data.map(p => ({
        id: p.id, naam: p.naam, actief: p.actief,
        aantalTaken: p.taken.length,
        openTaken: p.taken.filter(taak => taak.status === "open").length
      }))
    };
  } finally {
    clearTimeout(wekker);
  }
}

// Naam van een werkgroep bij zijn nummer
function werkgroepNaam(id) {
  const werkgroep = beheerLijsten.werkgroepen.find(w => w.id === id);
  return werkgroep ? werkgroep.naam : "";
}

// Kopje, bijv. "Werkgroepen (7)"
function maakBeheerKop(tekst) {
  const kop = document.createElement("h2");
  kop.className = "beheer-kop";
  kop.textContent = tekst;
  return kop;
}


// ===== WERKGROEPEN =====

function toonWerkgroepenLijst() {
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren(...maakBeheerBovenkant());
  inhoud.append(maakHoofdKnop("+ Werkgroep toevoegen", () => openLijstFormulier("werkgroep", null)));

  const aan = beheerLijsten.werkgroepen.filter(w => w.actief);
  const uit = beheerLijsten.werkgroepen.filter(w => !w.actief);
  inhoud.append(maakBeheerKop("Werkgroepen (" + aan.length + "), in de volgorde van de knoppen"));
  aan.forEach((w, i) => inhoud.append(maakWerkgroepKaart(w, i === 0, i === aan.length - 1)));
  if (uit.length > 0) {
    inhoud.append(maakBeheerKop("Uitgezet (" + uit.length + ")"));
    uit.forEach(w => inhoud.append(maakWerkgroepKaart(w, true, true)));
  }
}

function maakWerkgroepKaart(werkgroep, eerste, laatste) {
  const kaart = document.createElement("article");
  kaart.className = "taak";
  kaart.dataset.kaart = "werkgroep-" + werkgroep.id;   // om het kaartje terug te vinden (houdInBeeld)
  const naam = document.createElement("h2");
  naam.textContent = werkgroep.naam;
  kaart.append(naam);
  if (!werkgroep.actief) kaart.append(maakLabel("Uitgezet"));
  // Onderaan één regel: Wijzigen, en (alleen als hij aan staat) ▲ en ▼
  const wijzigen = maakTweedeKnop("Wijzigen", () => openLijstFormulier("werkgroep", werkgroep));
  const pijlen = werkgroep.actief
    ? maakPijlen(eerste, laatste, omhoog => verplaatsWerkgroep(werkgroep, omhoog))
    : [];
  kaart.append(maakKnoppenRij(wijzigen, pijlen));
  return kaart;
}

// ▲▼ Een werkgroep één plaats verschuiven (vaste actie werkgroep_verplaatsen), met Ongedaan maken
async function verplaatsWerkgroep(werkgroep, omhoog) {
  const terugInBeeld = houdInBeeld("werkgroep-" + werkgroep.id);
  if (!await vraagDatabase("werkgroep_verplaatsen", { werkgroep_id: werkgroep.id, omhoog })) return;
  await naLijstWijziging();
  terugInBeeld();
  toonMelding(werkgroep.naam + (omhoog ? " staat een plaats hoger" : " staat een plaats lager"),
              () => verplaatsWerkgroep(werkgroep, !omhoog));
}

// De knoppen ▲ (omhoog) en ▼ (omlaag). "bijTik(omhoog)" doet het werk.
// Geeft een lege lijst als er niets te verplaatsen valt (maar één in de lijst).
function maakPijlen(eerste, laatste, bijTik) {
  if (eerste && laatste) return [];
  const omhoog = maakTweedeKnop("▲", () => bijTik(true));
  const omlaag = maakTweedeKnop("▼", () => bijTik(false));
  // Een schermlezer leest "Omhoog" en "Omlaag" voor in plaats van het teken;
  // "title" laat die tekst ook zien als je met de muis op de knop blijft staan.
  for (const [knop, tekst] of [[omhoog, "Omhoog"], [omlaag, "Omlaag"]]) {
    knop.setAttribute("aria-label", tekst);
    knop.title = tekst;
    knop.classList.add("knop-pijl");
  }
  omhoog.disabled = eerste;    // bovenaan: niet hoger
  omlaag.disabled = laatste;   // onderaan: niet lager
  return [omhoog, omlaag];
}

// Eén regel met knoppen: de brede knop links, de pijlen (of bij een project de
// knop Taken bekijken) er rechts naast
function maakKnoppenRij(knop, pijlen) {
  const rij = document.createElement("div");
  rij.className = "knoppen-rij";
  rij.append(knop, ...pijlen);
  return rij;
}

// Houdt een kaartje op dezelfde hoogte op het scherm terwijl de lijst opnieuw
// getekend wordt. Zonder dit spring je na ▲/▼ naar de bovenkant van de pagina,
// want tijdens het laden is de pagina even heel kort.
// Gebruik: eerst "const terug = houdInBeeld(sleutel)", dan de lijst opnieuw
// tekenen, dan "terug()". De sleutel staat in data-kaart, bijv. "plek-12".
function houdInBeeld(sleutel) {
  const zoek = () => document.querySelector('[data-kaart="' + sleutel + '"]');
  const kaart = zoek();
  // Hoe ver staat het kaartje nu van de bovenkant van het scherm?
  const hoogteOpScherm = kaart ? kaart.getBoundingClientRect().top : null;
  return function terugInBeeld() {
    const nieuweKaart = zoek();
    if (!nieuweKaart) return;   // intussen een ander scherm gekozen
    if (hoogteOpScherm === null) {
      nieuweKaart.scrollIntoView({ block: "center" });   // bijv. bij Ongedaan maken van elders
    } else {
      window.scrollBy(0, nieuweKaart.getBoundingClientRect().top - hoogteOpScherm);
    }
  };
}


// ===== PLEKKEN =====

function toonPlekkenLijst() {
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren(...maakBeheerBovenkant());
  inhoud.append(maakHoofdKnop("+ Plek toevoegen", () => openLijstFormulier("plek", null)));

  const aan = beheerLijsten.plekken.filter(p => p.actief);
  const uit = beheerLijsten.plekken.filter(p => !p.actief);
  inhoud.append(maakBeheerKop("Plekken (" + aan.length + "), in de volgorde van de knoppen"));
  aan.forEach((plek, i) => inhoud.append(maakPlekKaart(plek, i === 0, i === aan.length - 1)));
  if (uit.length > 0) {
    inhoud.append(maakBeheerKop("Uitgezet (" + uit.length + ")"));
    uit.forEach(plek => inhoud.append(maakPlekKaart(plek, true, true)));
  }
}

function maakPlekKaart(plek, eerste, laatste) {
  const kaart = document.createElement("article");
  kaart.className = "taak";
  kaart.dataset.kaart = "plek-" + plek.id;   // om het kaartje terug te vinden (houdInBeeld)
  const naam = document.createElement("h2");
  naam.textContent = plek.naam;
  kaart.append(naam);

  const werkgroep = document.createElement("p");
  werkgroep.className = "details";
  werkgroep.textContent = plek.standaard_werkgroep
    ? "Standaard werkgroep: " + werkgroepNaam(plek.standaard_werkgroep)
    : "Geen standaard werkgroep";
  kaart.append(werkgroep);
  if (!plek.actief) kaart.append(maakLabel("Uitgezet"));

  // Onderaan één regel: Wijzigen, en (alleen als de plek aan staat) ▲ en ▼
  const wijzigen = maakTweedeKnop("Wijzigen", () => openLijstFormulier("plek", plek));
  const pijlen = plek.actief
    ? maakPijlen(eerste, laatste, omhoog => verplaatsPlek(plek, omhoog))
    : [];
  kaart.append(maakKnoppenRij(wijzigen, pijlen));
  return kaart;
}

// ▲▼ Een plek één plaats verschuiven (vaste actie plek_verplaatsen), met Ongedaan maken
async function verplaatsPlek(plek, omhoog) {
  const terugInBeeld = houdInBeeld("plek-" + plek.id);
  if (!await vraagDatabase("plek_verplaatsen", { plek_id: plek.id, omhoog })) return;
  await naLijstWijziging();
  terugInBeeld();
  toonMelding(plek.naam + (omhoog ? " staat een plaats hoger" : " staat een plaats lager"),
              () => verplaatsPlek(plek, !omhoog));
}


// ===== PROJECTEN (later-lijst 55) =====

function toonProjectenLijst() {
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren(...maakBeheerBovenkant());
  inhoud.append(maakHoofdKnop("+ Project toevoegen", () => openLijstFormulier("project", null)));

  const lopend = beheerLijsten.projecten.filter(p => p.actief);
  const afgerond = beheerLijsten.projecten.filter(p => !p.actief);
  inhoud.append(maakBeheerKop("Lopende projecten (" + lopend.length + ")"));
  lopend.forEach(p => inhoud.append(maakProjectKaart(p)));
  if (afgerond.length > 0) {
    inhoud.append(maakBeheerKop("Afgerond (" + afgerond.length + ")"));
    afgerond.forEach(p => inhoud.append(maakProjectKaart(p)));
  }
}

function maakProjectKaart(project) {
  const kaart = document.createElement("article");
  kaart.className = "taak";
  const naam = document.createElement("h2");
  naam.textContent = project.naam;
  const details = document.createElement("p");
  details.className = "details";
  details.textContent = project.aantalTaken === 0
    ? "Geen taken"
    : telTaken(project.aantalTaken) + ", waarvan " + project.openTaken + " open";
  kaart.append(naam, details);
  if (!project.actief) kaart.append(maakLabel("Afgerond"));
  // Onderaan één regel: Wijzigen, en (alleen als er taken zijn) Taken bekijken
  const wijzigen = maakTweedeKnop("Wijzigen", () => openLijstFormulier("project", project));
  const bekijken = project.aantalTaken > 0
    ? [maakTweedeKnop("Taken bekijken", () => bekijkProjectTaken(project))]
    : [];
  kaart.append(maakKnoppenRij(wijzigen, bekijken));
  return kaart;
}

// Opent Alle taken met dit project gekozen, voor alle werkgroepen. Andere keuzes
// en het zoekvak gaan uit; dat doet openTakenVanuitOverzicht (rapportage.js),
// dezelfde actie als een tik op een project in het Overzicht. Zijn er geen open
// taken, dan klappen Gereed en Vervallen open, anders lijkt de lijst leeg.
function bekijkProjectTaken(project) {
  if (project.openTaken === 0) {
    gereedOpen = true;
    vervallenOpen = true;
  }
  openTakenVanuitOverzicht(null, "open", { projectId: project.id });
  ververs("werkgroep");   // op de achtergrond de nieuwste taken ophalen
}

// "1 taak" of "8 taken"
function telTaken(aantal) {
  return aantal + (aantal === 1 ? " taak" : " taken");
}

// Onderaan het formulier van een bestaand project: afronden (als er geen open
// taken meer zijn) of weer openen, en verwijderen. Verwijderen kan alleen zonder taken; anders staat er waarom niet.
function maakProjectKnoppen(project) {
  const deel = document.createElement("div");
  if (!project.actief) {
    deel.append(maakTweedeKnop("Project weer openen", () => zetLijstItemAan("project", project, true)));
  } else if (project.openTaken > 0) {
    // Afronden kan pas als alle taken gereed of vervallen zijn (de database
    // bewaakt dat ook, 34_projecten_beheer.sql). Zeg waarom de knop er niet is.
    const uitleg = document.createElement("p");
    uitleg.className = "details";
    uitleg.textContent = afrondenKanNiet(project.openTaken);
    deel.append(uitleg);
  } else {
    deel.append(maakTweedeKnop("Project afronden", () => zetLijstItemAan("project", project, false)));
  }
  if (project.aantalTaken === 0) {
    const weg = maakTweedeKnop("Verwijderen", () => verwijderProjectBeheer(project));
    weg.classList.add("knop-stoppen");
    deel.append(weg);
  } else {
    const uitleg = document.createElement("p");
    uitleg.className = "details";
    uitleg.textContent = "Verwijderen kan niet, want er " +
      (project.aantalTaken === 1 ? "hoort " : "horen ") + telTaken(project.aantalTaken) + " bij dit project.";
    deel.append(uitleg);
  }
  return deel;
}

// Verwijdert een project zonder taken. "Ongedaan maken" maakt het opnieuw aan.
// Heeft iemand er intussen een taak aan gekoppeld, dan weigert de database.
async function verwijderProjectBeheer(project) {
  let nietLeeg = false;
  const antwoord = await stuurNaarDatabase(async signaal => {
    const uitkomst = await database.from("projecten").delete().eq("id", project.id).select("id").abortSignal(signaal);
    // 23503 = er verwijst nog een taak naar dit project
    nietLeeg = Boolean(uitkomst.error) && uitkomst.error.code === "23503";
    return uitkomst;
  });
  if (nietLeeg) {
    lijstFormulier = null;
    await naLijstWijziging();
    toonMelding("Er hoort nu een taak bij " + project.naam + ". Het project blijft staan.");
    return;
  }
  if (!antwoord.gelukt) return;
  if (antwoord.data.length === 0) {
    toonMelding("Dit project kon niet worden verwijderd. Ververs het scherm.");
    return;
  }
  // Stond dit project gekozen op Mijn taken of Alle taken? Dan weer alle projecten.
  if (gekozenProjectId === project.id) gekozenProjectId = null;
  lijstFormulier = null;
  await naLijstWijziging();
  toonMelding("Verwijderd: " + project.naam, async () => {
    const terug = await stuurNaarDatabase(signaal =>
      database.from("projecten").insert({ naam: project.naam, actief: project.actief })
        .select("id").single().abortSignal(signaal));
    if (terug.gelukt) { await naLijstWijziging(); toonMelding("Teruggezet: " + project.naam); }
  });
}


// ===== FORMULIER (toevoegen en wijzigen) =====
// Eén formulier voor alle drie. soort = "werkgroep", "plek" of "project".

let lijstFormulier = null;   // null = er staat geen formulier open

function openLijstFormulier(soort, item) {
  lijstFormulier = {
    soort,
    item,                                  // null = nieuw
    naam: item ? item.naam : "",
    standaardWerkgroep: item && soort === "plek" ? item.standaard_werkgroep : null
  };
  toonLijstFormulier();
}

function toonLijstFormulier() {
  if (!lijstFormulier) { toonBeheer(); return; }
  huidigScherm = "lijst-formulier";
  const formulier = lijstFormulier;
  const isPlek = formulier.soort === "plek";
  const isProject = formulier.soort === "project";
  const { woord, nieuw } = LIJST_SOORTEN[formulier.soort];
  document.getElementById("titel").textContent =
    (formulier.item ? "Wijzigen: " : nieuw + " ") + woord;
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren();

  const naamVeld = maakInvoerVeld("Naam van " + (isProject ? "het " : "de ") + woord, "tekst", formulier.naam,
    waarde => { formulier.naam = waarde; });
  if (isProject) naamVeld.querySelector("input").maxLength = PROJECT_NAAM_MAX;   // staat in app.js
  inhoud.append(naamVeld);

  // Plek: welke werkgroep hoort er meestal bij? (wordt alvast ingevuld bij "Maak taak")
  if (isPlek) {
    const actieveWerkgroepen = beheerLijsten.werkgroepen.filter(w => w.actief);
    const keuzes = ["Geen", ...actieveWerkgroepen.map(w => w.naam)];
    const gekozen = werkgroepNaam(formulier.standaardWerkgroep) || "Geen";
    inhoud.append(maakKeuzeVeld("Standaard werkgroep (wordt alvast ingevuld bij een taak)", keuzes, gekozen,
      keuze => {
        const werkgroep = actieveWerkgroepen.find(w => w.naam === keuze);
        formulier.standaardWerkgroep = werkgroep ? werkgroep.id : null;
        toonLijstFormulier();
      }));
  }

  const fout = document.createElement("p");
  fout.id = "lijst-fout";
  fout.className = "fout";
  fout.setAttribute("role", "alert");
  inhoud.append(fout);

  const opslaan = maakHoofdKnop(formulier.item ? "Opslaan" : "Toevoegen", slaLijstItemOp);
  opslaan.id = "knop-lijst-opslaan";
  inhoud.append(opslaan);
  inhoud.append(maakTweedeKnop("Annuleren", () => { lijstFormulier = null; toonBeheer(); }));

  // Uitzetten of weer aanzetten: apart, helemaal onderaan
  if (formulier.item && isProject) {
    inhoud.append(maakProjectKnoppen(formulier.item));
  } else if (formulier.item) {
    if (formulier.item.actief) {
      const uit = maakTweedeKnop("Uitzetten", () => zetLijstItemAan(formulier.soort, formulier.item, false));
      uit.classList.add("knop-stoppen");
      inhoud.append(uit);
    } else {
      inhoud.append(maakTweedeKnop("Weer aanzetten", () => zetLijstItemAan(formulier.soort, formulier.item, true)));
    }
  }
  markeerMenu("beheer");
}

// Opslaan: toevoegen of wijzigen, met Ongedaan maken
async function slaLijstItemOp() {
  const formulier = lijstFormulier;
  const isPlek = formulier.soort === "plek";
  const isProject = formulier.soort === "project";
  const { woord, tabel } = LIJST_SOORTEN[formulier.soort];
  const lijst = beheerLijsten[tabel];
  const fout = document.getElementById("lijst-fout");
  const naam = formulier.naam.trim();

  if (!naam) { fout.textContent = "Vul een naam in."; return; }
  // Twee keer dezelfde naam mag niet (ook niet met andere hoofdletters)
  const dubbel = lijst.find(x => x.naam.trim().toLowerCase() === naam.toLowerCase()
                              && (!formulier.item || x.id !== formulier.item.id));
  if (dubbel) {
    fout.textContent = "Er is al een " + woord + " met deze naam" +
      (dubbel.actief ? "."
        : isProject ? " (afgerond). Open dat project weer, of kies een andere naam."
        : " (uitgezet). Zet die weer aan in plaats van een nieuwe te maken.");
    return;
  }

  const knop = document.getElementById("knop-lijst-opslaan");
  if (knop) knop.disabled = true;

  const rij = { naam };
  if (isPlek) rij.standaard_werkgroep = formulier.standaardWerkgroep;

  if (!formulier.item) {
    // Nieuw. Een nieuwe plek of werkgroep komt onderaan de volgorde.
    // (Projecten staan op alfabet en hebben geen volgorde.)
    if (!isProject) rij.volgorde = Math.max(0, ...lijst.map(x => x.volgorde || 0)) + 10;
    const antwoord = await stuurNaarDatabase(signaal =>
      database.from(tabel).insert(rij).select("id").single().abortSignal(signaal));
    if (!antwoord.gelukt) { if (knop) knop.disabled = false; return; }
    const nieuweId = antwoord.data.id;
    lijstFormulier = null;
    await naLijstWijziging();
    toonMelding("Toegevoegd: " + naam, async () => {
      // Ongedaan maken: weer weghalen (kan, want er hangt nog niets aan)
      const terug = await stuurNaarDatabase(signaal =>
        database.from(tabel).delete().eq("id", nieuweId).select("id").abortSignal(signaal));
      if (terug.gelukt) { await naLijstWijziging(); toonMelding("Weggehaald: " + naam); }
    });
    return;
  }

  // Wijzigen
  const oud = { naam: formulier.item.naam };
  if (isPlek) oud.standaard_werkgroep = formulier.item.standaard_werkgroep;
  if (!await wijzigLijstItem(tabel, formulier.item.id, rij)) { if (knop) knop.disabled = false; return; }
  lijstFormulier = null;
  await naLijstWijziging();
  toonMelding("Opgeslagen: " + naam, async () => {
    if (await wijzigLijstItem(tabel, formulier.item.id, oud)) {
      await naLijstWijziging();
      toonMelding("Teruggezet: " + oud.naam);
    }
  });
}

// Uitzetten (aan = false) of weer aanzetten (aan = true), met Ongedaan maken
async function zetLijstItemAan(soort, item, aan) {
  const { tabel } = LIJST_SOORTEN[soort];

  // Bij een werkgroep uitzetten: eerst tellen wat eraan hangt, voor de waarschuwing
  let waarschuwing = "";
  if (soort === "werkgroep" && !aan) {
    const gebruik = await stuurNaarDatabase(signaal =>
      database.rpc("werkgroep_gebruik", { werkgroep_id: item.id }).abortSignal(signaal));
    if (!gebruik.gelukt) return;
    const g = gebruik.data;
    const delen = [];
    if (g.mensen > 0) delen.push(g.mensen + (g.mensen === 1 ? " persoon" : " mensen") + " in deze werkgroep");
    if (g.open_taken > 0) delen.push(g.open_taken + (g.open_taken === 1 ? " open taak" : " open taken"));
    if (g.plekken > 0) delen.push(g.plekken + (g.plekken === 1 ? " plek" : " plekken") + " met deze werkgroep als standaard");
    // Bijv. " Let op: nog 4 mensen in deze werkgroep, 2 open taken."
    if (delen.length > 0) waarschuwing = " Let op: nog " + delen.join(", ") + ".";
  }

  const gedaan = soort === "project"
    ? (aan ? "Loopt weer: " : "Afgerond: ")
    : (aan ? "Weer aangezet: " : "Uitgezet: ");

  if (!await wijzigLijstItem(tabel, item.id, { actief: aan })) return;
  lijstFormulier = null;
  await naLijstWijziging();
  toonMelding(gedaan + item.naam + "." + waarschuwing, async () => {
    if (await wijzigLijstItem(tabel, item.id, { actief: !aan })) {
      await naLijstWijziging();
      toonMelding("Teruggezet: " + item.naam);
    }
  });
}

// Wijzigt één werkgroep, plek of project. Geeft true als het gelukt is.
async function wijzigLijstItem(tabel, id, wijziging) {
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from(tabel).update(wijziging).eq("id", id).select("id").abortSignal(signaal));
  if (!antwoord.gelukt) return false;
  if (antwoord.data.length === 0) {
    toonMelding("Dit kon niet worden opgeslagen. Ververs het scherm en probeer het opnieuw.");
    return false;
  }
  return true;
}

// Na elke wijziging: het beheerscherm opnieuw tekenen, en de lijsten die de
// rest van de app gebruikt (knoppen bij Melden en bij taken) vernieuwen.
async function naLijstWijziging() {
  huidigScherm = "beheer";
  await toonBeheer();
  neemLijstenOver();
  haalTakenOp();   // op de achtergrond; hoeft niet af te wachten
}

// Zet de lijsten van het beheerscherm meteen in de lijsten van de app. Anders
// mist een nieuw project, een nieuwe plek of een nieuwe werkgroep in de keuzes
// totdat haalTakenOp klaar is (bij slecht bereik duurt dat een paar seconden).
function neemLijstenOver() {
  lijsten.projecten = beheerLijsten.projecten.map(p => ({ id: p.id, naam: p.naam, actief: p.actief }));
  lijsten.werkgroepen = beheerLijsten.werkgroepen.filter(w => w.actief).map(w => ({ id: w.id, naam: w.naam }));
  lijsten.plekken = beheerLijsten.plekken.map(p => ({
    id: p.id, naam: p.naam, actief: p.actief, werkgroep: werkgroepNaam(p.standaard_werkgroep)
  }));
  zetLijsten(lijsten);   // staat in app.js
}
