// Logica van de Vrijwilligersapp: gegevens, schermen en wat er gebeurt na een tik.
// Dit bestand wordt geladen door index.html, helemaal onderaan.

// ===== VERSIE =====
// Het versienummer is de datum waarop de nieuwe versie naar main ging.
// Het staat onderaan het Hulp-venster (hulp.js), zodat iemand die een probleem
// meldt kan zeggen welke versie hij of zij heeft.
// BIJ ELKE SAMENVOEGING NAAR MAIN: deze datum aanpassen, en in HANDLEIDING.md
// onder "Wat is er nieuw" een kopje met dezelfde datum en wat er nieuw is.
const APP_VERSIE = "30 december 2026";

// ===== VOORBEELDGEGEVENS =====
// Tijdelijk: later komen deze uit de database.
// Gebruik hier NOOIT echte namen: deze code is openbaar.

// Wie is er ingelogd? Wordt ingevuld door startApp (onderaan), na het
// inloggen. Naam, rol en werkgroepen komen uit de database (zie inloggen.js).
const ingelogdeGebruiker = {
  id: null,
  naam: "",
  werkgroepen: [],
  magAllesZien: false,  // true = bestuur of coördinator
  isBeheerder: false,
  // Iemand van een externe partij (bijv. Frion of een klusbedrijf)? Die zit
  // in de werkgroep van die partij en ziet alleen de taken van de eigen
  // werkgroep(en) en de taken op eigen naam (database/29_externen.sql).
  // Verder mag een externe hetzelfde als een vrijwilliger.
  isExtern: false
};

// Alle werkgroepen. Komen uit de database (zie haalTakenOp).
let alleWerkgroepen = [];

// Alle actieve gebruikers met hun werkgroepen, voor de keuzelijst bij toewijzen.
// Komt uit de database (zie haalTakenOp). Alleen bestuur en coördinator
// krijgen deze lijst; voor anderen blijft hij leeg.
// Vorm: { id: "…", naam: "Piet", werkgroepen: ["Dieren"] }
let personen = [];

// De taken. Deze lijst is eerst leeg. Na het inloggen vult haalTakenOp hem
// met de taken uit de database (zie "TAKEN UIT DE DATABASE", verderop).
// Komt een taak uit een melding, dan staan foto ("meldingFotoPad"),
// toelichting en melder van die melding erbij.
const taken = [];

// Plekken op het park, voor "Waar is het?" (bij meldingen én taken), in de
// volgorde van de knoppen. Komen uit de database (zie haalTakenOp); de
// beheerder past ze daar aan, niet hier.
let plekNamen = [];          // bijv. ["Stal", "Weides", …, "Overig"]
let werkgroepBijPlek = {};   // bij welke werkgroep hoort een plek meestal? bijv. { "Stal": "Dieren" }

// De database werkt met nummers. Deze opzoektabellen zetten een naam om in
// het nummer, bijv. plekNummer["Stal"] = 1. Nodig bij het bewaren van een taak.
let plekNummer = {};
let werkgroepNummer = {};

// De meldingen. Eerst leeg; haalTakenOp vult de lijst uit de database.
// Vrijwilligers krijgen alleen hun eigen meldingen, bestuur en coördinator alle.
// Van een melding kunnen 1 tot 3 taken zijn gemaakt; welke, zoekt takenVanMelding op.
// status = "Nieuw", "Taak gemaakt", "Toegewezen", "Gereed" of "Geen actie nodig"
//          (rekent de database uit, zie melding_status in 03_rechten.sql).
const meldingen = [];


// Hoe lang we wachten op het versturen van een foto (30000 = 30 seconden).
// Langer dan bij andere acties: een foto is groter.
const WACHTTIJD_FOTO = 30000;

// Hoe lang we een tijdelijke fotolink gebruiken (in milliseconden: 55 minuten).
// De link zelf verloopt na een uur; we vragen ruim op tijd een nieuwe aan.
const FOTO_LINK_GELDIG = 55 * 60 * 1000;

// Hoe lang de melding "Ongedaan maken" zichtbaar blijft (in milliseconden: 6000 = 6 seconden)
const MELDING_DUUR = 6000;

// Standaard deadline voor een nieuwe taak (in dagen vanaf vandaag)
const DAGEN_GEVAARLIJK = 1;    // morgen
const DAGEN_NORMAAL = 14;      // over twee weken

// Terugkerende taken (database/21_herhaling.sql). Links hoe de database het
// bewaart, rechts wat je in de app ziet. "" = niet herhalen. Meld je een
// herhalende taak gereed, dan zet de database zelf de volgende keer klaar.
// Een keuze erbij? Dan ook in 21_herhaling.sql (check en herhaling_stap).
const HERHALING_TEKST = {
  "":          "Niet herhalen",
  "week":      "Elke week",
  "2_weken":   "Elke 2 weken",
  "maand":     "Elke maand",
  "kwartaal":  "Elk kwartaal",
  "half_jaar": "Elk half jaar",
  "jaar":      "Elk jaar"
};

// Foto's worden op de telefoon verkleind voordat ze verder gaan (zie verkleinFoto).
const FOTO_MAX_PIXELS = 1280;  // langste kant van de foto, in pixels
const FOTO_KWALITEIT = 0.8;    // 0.8 = 80%: kleiner bestand, verschil nauwelijks te zien

// ===== HULPFUNCTIES =====

// De datum van vandaag, in dezelfde vorm als de deadlines ("2026-10-11")
const vandaag = new Date().toISOString().slice(0, 10);

// De datum over een aantal dagen, in dezelfde vorm
function datumOver(dagen) {
  const datum = new Date();
  datum.setDate(datum.getDate() + dagen);
  return datum.toISOString().slice(0, 10);
}

// Zet "2026-10-14" om in "di 14 okt"
function leesbareDatum(datum) {
  return new Date(datum).toLocaleDateString("nl-NL", { weekday: "short", day: "numeric", month: "short" });
}

// Maakt een lange tekst kort ("Splinter in de leuning van de tr…")
function kortTekst(tekst, maximum) {
  return tekst.length > maximum ? tekst.slice(0, maximum).trim() + "…" : tekst;
}


// Gereed gemelde taken (zie "GEREED GEMELDE TAKEN" bij toonLijst)
let gereedOpen = false;      // staat het kopje "Gereed (N)" open?
let laterOpen = false;       // staat het kopje "Later (N)" open? (taken voor later, 27_later.sql)
const netGereed = new Set(); // nummers van taken die je net gereed meldde

// Volgorde taken: open eerst, daarna op deadline (vroegste bovenaan).
// Een taak die je net gereed hebt gemeld telt nog even als open, zodat hij
// op zijn plek blijft staan (zie netGereed).
function sorteerTaken(a, b) {
  const aOpen = a.status === "open" || netGereed.has(a.id);
  const bOpen = b.status === "open" || netGereed.has(b.id);
  if (aOpen !== bOpen) return aOpen ? -1 : 1;
  // Een taak zonder datum komt onderaan ("9999" komt na elke echte datum)
  return (a.deadline || "9999").localeCompare(b.deadline || "9999");
}

// Onder welke naam wijs je een taak aan jezelf toe?
// (Wordt ingevuld door startApp, na het inloggen.)
let mijnToewijsNaam = "";

// Is deze taak van mij? (We vergelijken het nummer, niet de naam: er
// kunnen twee mensen met dezelfde voornaam zijn.)
function isMijnTaak(taak) {
  return Boolean(taak.toegewezenAanId) && taak.toegewezenAanId === ingelogdeGebruiker.id;
}

// De naam van iemand uit de lijst personen ("" als we hem niet kennen)
function naamVanPersoon(id) {
  const persoon = personen.find(p => p.id === id);
  return persoon ? persoon.naam : "";
}

// Mag de ingelogde gebruiker deze taak gereed melden?
// (Geldt voor vrijwilligers en externen op dezelfde manier: de eigen
// werkgroep, of de taak staat op je naam. De database controleert hetzelfde,
// zie mag_taak_bewerken in database/03_rechten.sql.)
function magGereedMelden(taak) {
  return ingelogdeGebruiker.magAllesZien
    || ingelogdeGebruiker.werkgroepen.includes(taak.werkgroep)
    || isMijnTaak(taak);
}

// Mag ik deze taak zelf oppakken met "Ik doe dit"?
// Een vrije, open taak van een eigen werkgroep. Een vrijwilliger ziet ook
// de taken van andere werkgroepen (bijv. Frion), maar pakt die niet op.
function magZelfOppakken(taak) {
  return taak.status === "open"
    && !taak.toegewezenAanId
    && ingelogdeGebruiker.werkgroepen.includes(taak.werkgroep);
}

// Maakt een eenvoudige tweede knop (met rand)
function maakTweedeKnop(tekst, actie) {
  const knop = document.createElement("button");
  knop.className = "knop-tweede";
  knop.textContent = tekst;
  knop.addEventListener("click", actie);
  return knop;
}

// Maakt een grote hoofdknop
function maakHoofdKnop(tekst, actie) {
  const knop = document.createElement("button");
  knop.className = "knop-gereed";
  knop.textContent = tekst;
  knop.addEventListener("click", actie);
  return knop;
}

// Foto met een kort bijschrift erboven ("Foto bij melding", "Foto na afloop")
function maakFotoMetLabel(url, bijschrift, alt) {
  const blok = document.createElement("div");
  const label = document.createElement("p");
  label.className = "details foto-label";
  label.textContent = bijschrift;
  const foto = document.createElement("img");
  foto.className = "foto";
  foto.src = url;
  foto.alt = alt;
  blok.append(label, foto);
  return blok;
}

// Maakt een foto-knop die je overal kunt gebruiken.
// "bijFoto" is een functie die bepaalt wat er met de gekozen foto gebeurt.
function maakFotoKnop(knopTekst, bijFoto) {
  const blok = document.createElement("div");

  const label = document.createElement("label");
  label.className = "knop-foto";
  const knopTekstVak = document.createElement("span"); // apart, zodat we de tekst kunnen wisselen
  knopTekstVak.textContent = knopTekst;

  // Privacy-tip, in gewone taal. Hier komt ook een foutmelding als het misgaat.
  const tip = document.createElement("p");
  tip.className = "foto-tip";
  const TIP_TEKST = "Fotografeer alleen het werk, geen mensen.";
  tip.textContent = TIP_TEKST;

  const invoer = document.createElement("input");
  invoer.type = "file";
  invoer.accept = "image/*";         // alleen foto's
  invoer.className = "verborgen";
  invoer.addEventListener("change", async () => {
    const bestand = invoer.files[0];
    if (!bestand) return;            // niets gekozen: niets doen

    // Direct laten zien dat er iets gebeurt
    knopTekstVak.textContent = "Foto verwerken…";
    tip.textContent = TIP_TEKST;
    tip.classList.remove("fout");

    try {
      const kleineFoto = await verkleinFoto(bestand);
      // Geef de verkleinde foto door. "await": wacht tot die klaar is
      // (bijvoorbeeld met versturen), daarna de knoptekst terugzetten.
      await bijFoto(kleineFoto);
      knopTekstVak.textContent = knopTekst;
    } catch (fout) {
      knopTekstVak.textContent = knopTekst;
      tip.textContent = "Deze foto kon niet worden gebruikt. Maak een nieuwe foto of kies een andere.";
      tip.classList.add("fout");
    }
    invoer.value = "";               // zodat je dezelfde foto nog eens kunt kiezen
  });
  label.append(knopTekstVak, invoer);
  blok.append(label, tip);

  return blok;
}

// Maakt een foto kleiner en haalt alle verborgen gegevens eruit.
// Hoe: de foto wordt opnieuw getekend op een "canvas" (een onzichtbaar tekenvel)
// en daarna als nieuwe JPEG bewaard. Alleen de pixels gaan mee; verborgen gegevens
// zoals de gps-locatie, het merk telefoon en de datum blijven achter.
// De maat en kwaliteit staan bovenin dit bestand: FOTO_MAX_PIXELS en FOTO_KWALITEIT.
async function verkleinFoto(bestand) {
  // 1. Foto inlezen. De browser zet hem daarbij vanzelf rechtop.
  const adres = URL.createObjectURL(bestand);
  const plaatje = new Image();
  plaatje.src = adres;
  try {
    await plaatje.decode();          // wacht tot de foto helemaal ingelezen is
  } finally {
    URL.revokeObjectURL(adres);      // origineel uit het geheugen halen
  }

  // 2. Nieuwe maat uitrekenen. Kleine foto's worden niet groter gemaakt.
  const schaal = Math.min(1, FOTO_MAX_PIXELS / Math.max(plaatje.naturalWidth, plaatje.naturalHeight));
  const tekenvel = document.createElement("canvas");
  tekenvel.width = Math.round(plaatje.naturalWidth * schaal);
  tekenvel.height = Math.round(plaatje.naturalHeight * schaal);

  // 3. Foto op het tekenvel tekenen, op de nieuwe maat.
  tekenvel.getContext("2d").drawImage(plaatje, 0, 0, tekenvel.width, tekenvel.height);

  // 4. Tekenvel bewaren als JPEG-bestand.
  return new Promise((gelukt, mislukt) => {
    tekenvel.toBlob(
      nieuweFoto => nieuweFoto ? gelukt(nieuweFoto) : mislukt(new Error("Foto opslaan mislukt")),
      "image/jpeg",
      FOTO_KWALITEIT
    );
  });
}

// Maakt een vraag met keuzeknoppen (zoals "Waar is het?")
function maakKeuzeVeld(vraag, keuzes, gekozen, bijKiezen) {
  const veld = document.createElement("div");
  veld.className = "veld";
  const titel = document.createElement("p");
  titel.className = "veld-titel";
  titel.textContent = vraag;
  veld.append(titel);

  const kiezer = document.createElement("div");
  kiezer.className = "kiezer";
  keuzes.forEach(keuze => {
    const knop = document.createElement("button");
    knop.textContent = keuze;
    knop.setAttribute("aria-pressed", keuze === gekozen);
    knop.addEventListener("click", () => bijKiezen(keuze));
    kiezer.append(knop);
  });
  veld.append(kiezer);
  return veld;
}

// Maakt een invoerveld. soort = "tekst" (één regel), "lang" (meer regels), "datum" of "email".
function maakInvoerVeld(labelTekst, soort, waarde, bijWijzigen) {
  const veld = document.createElement("div");
  veld.className = "veld";
  const label = document.createElement("label");
  label.className = "veld-titel";
  label.textContent = labelTekst;

  const invoer = document.createElement(soort === "lang" ? "textarea" : "input");
  if (soort === "tekst") invoer.type = "text";
  if (soort === "datum") invoer.type = "date";
  if (soort === "email") {
    invoer.type = "email";
    invoer.autocapitalize = "none";   // geen hoofdletter aan het begin
    invoer.autocomplete = "off";      // niet je eigen adres voorstellen
  }
  invoer.value = waarde;
  invoer.addEventListener("input", () => bijWijzigen(invoer.value));

  label.append(invoer);
  veld.append(label);
  return veld;
}

// Maakt een keuzelijst (select) met namen. "" wordt getoond als "Nog niemand".
// Keuzelijst "wie doet het?" voor bestuur en coördinator.
// Bovenaan "Nog niemand", dan de leden van de werkgroep, dan alle anderen.
// gekozenId/gekozenNaam = wie het nu doet. bijKiezen krijgt het nummer
// van de gekozen persoon ("" = nog niemand).
function maakPersoonKeuzelijst(labelTekst, werkgroep, gekozenId, gekozenNaam, bijKiezen) {
  const label = document.createElement("label");
  label.className = "toewijzen";
  label.textContent = labelTekst;

  const keuze = document.createElement("select");
  keuze.append(maakOptie("", "Nog niemand", gekozenId));

  // Twee groepjes. <optgroup> = een kopje in de keuzelijst.
  const leden = personen.filter(p => p.werkgroepen.includes(werkgroep));
  const anderen = personen.filter(p => !p.werkgroepen.includes(werkgroep));
  [["Werkgroep " + werkgroep, leden], ["Anderen", anderen]].forEach(([kopje, groep]) => {
    if (groep.length === 0) return;
    const groepje = document.createElement("optgroup");
    groepje.label = kopje;
    groep.forEach(p => groepje.append(maakOptie(p.id, p.naam, gekozenId)));
    keuze.append(groepje);
  });

  // Staat de taak op naam van iemand die niet in de lijst staat (bijv. gestopt)?
  // Laat die naam dan toch zien, anders lijkt het alsof niemand hem doet.
  if (gekozenId && !personen.some(p => p.id === gekozenId)) {
    keuze.append(maakOptie(gekozenId, gekozenNaam || "Onbekend", gekozenId));
  }

  keuze.addEventListener("change", () => bijKiezen(keuze.value));
  label.append(keuze);
  return label;
}

// Eén regel in een keuzelijst
function maakOptie(waarde, tekst, gekozen) {
  const optie = document.createElement("option");
  optie.value = waarde;
  optie.textContent = tekst;
  optie.selected = waarde === (gekozen || "");
  return optie;
}

// ===== TAKEN =====

// Het taaknummer zoals de app het laat zien, bijv. "T123". Het getal is het
// unieke nummer dat de database elke taak geeft (kolom id); het telt vanzelf op
// en verandert nooit. Handig om naar een taak te verwijzen ("T123 is klaar").
function taakNummer(taak) {
  return "T" + taak.id;
}

// Hetzelfde voor een melding, bijv. "M45" (kolom id van meldingen). Staat
// ook in de gevaar-mail (supabase/functions/gevaar-mail).
function meldingNummer(melding) {
  return "M" + melding.id;
}

// ===== KLEINE KAARTJES (Alle taken) =====
// Op Alle taken staan kleine kaartjes: alleen titel, plek, datum, werkgroep,
// wie het doet en
// (als het zo is) "⚠ Te laat". Tik je erop, dan gaat het kaartje open en zie
// je alles, met de knoppen. Tik je op de titel van een open kaartje, dan gaat
// het weer dicht. Mijn taken heeft altijd volledige kaartjes: daar wil je
// direct op "Gereed melden" kunnen tikken.

const openKaarten = new Set();   // nummers van taken waarvan het kaartje open staat

// Kiest het juiste kaartje voor Alle taken: klein, of groot als hij open staat
function maakKaartVoorAlleTaken(taak) {
  return openKaarten.has(taak.id) ? maakTaakKaart(taak, true) : maakKleinKaartje(taak);
}

// De titel van een kaartje als knop (om open of dicht te klappen), met ▸ of ▾.
function maakKaartKop(titelTekst, isOpen, bijTik) {
  const kop = document.createElement("h2");
  const knop = document.createElement("button");
  knop.className = "kaart-kop";
  knop.setAttribute("aria-expanded", isOpen);
  const tekst = document.createElement("span");
  tekst.textContent = titelTekst;
  const pijl = document.createElement("span");
  pijl.className = "kaart-pijl";
  pijl.setAttribute("aria-hidden", "true");
  pijl.textContent = isOpen ? "▾" : "▸";
  knop.append(tekst, pijl);
  knop.addEventListener("click", bijTik);
  kop.append(knop);
  return kop;
}

// Het kleine kaartje. Het hele kaartje is aan te tikken (niet alleen de titel).
function maakKleinKaartje(taak) {
  const kaart = document.createElement("article");
  kaart.className = "taak taak-klein";
  kaart.dataset.taak = taak.id;   // om hem terug te vinden (knop "Bekijk taak")
  if (taak.status === "gereed" || taak.status === "vervallen") kaart.classList.add("taak-klaar");

  const openKlappen = () => {
    openKaarten.add(taak.id);
    kaart.replaceWith(maakTaakKaart(taak, true));   // alleen dit kaartje, de rest blijft staan
  };
  kaart.append(maakKaartKop(taakNummer(taak) + ": " + taak.titel, false, e => { e.stopPropagation(); openKlappen(); }));
  kaart.addEventListener("click", openKlappen);

  const details = document.createElement("p");
  details.className = "details";
  const wanneer = taak.deadline ? "Uiterlijk " + leesbareDatum(taak.deadline) : "Geen datum";
  // Ook wie het doet: zo zie je zonder openklappen welke taken nog vrij zijn
  details.textContent = "📍 " + taak.plek + " · " + wanneer + " · " + taak.werkgroep +
                        " · " + (taak.toegewezenAan || "Nog niemand");
  kaart.append(details);

  // Waarschuwing in tekst én kleur (nooit alleen kleur)
  if (taak.status === "open" && taak.deadline && taak.deadline < vandaag) {
    const teLaat = document.createElement("p");
    teLaat.className = "te-laat";
    teLaat.textContent = "⚠ Te laat";
    kaart.append(teLaat);
  }
  return kaart;
}

// Maakt het "kaartje" voor één taak.
// inklapbaar = true: op Alle taken; de titel is dan een knop die het kaartje
// weer klein maakt.
function maakTaakKaart(taak, inklapbaar = false) {
  const kaart = document.createElement("article");
  kaart.className = "taak";
  kaart.dataset.taak = taak.id;   // om hem terug te vinden (knop "Bekijk taak")
  // Gereed of vervallen: grijs kaartje (stijl.css), zodat het niet lijkt op
  // een open taak. Het woord "Gereed" of "Vervallen" staat er ook in tekst.
  if (taak.status === "gereed" || taak.status === "vervallen") kaart.classList.add("taak-klaar");

  // De titel met het taaknummer ervoor, bijv. "T17: Hooi bestellen"
  if (inklapbaar) {
    kaart.append(maakKaartKop(taakNummer(taak) + ": " + taak.titel, true, () => {
      openKaarten.delete(taak.id);
      kaart.replaceWith(maakKleinKaartje(taak));
    }));
  } else {
    const titel = document.createElement("h2");
    titel.textContent = taakNummer(taak) + ": " + taak.titel;
    kaart.append(titel);
  }

  // De plek
  const plek = document.createElement("p");
  plek.className = "details";
  plek.textContent = "📍 " + taak.plek;
  kaart.append(plek);

  // Het project (als de taak bij een project hoort)
  if (taak.projectId) {
    const project = document.createElement("p");
    project.className = "details";
    project.textContent = "📁 " + projectNaam(taak.projectId);
    kaart.append(project);
  }

  // Komt de taak terug? (alleen bij open taken: bij gereed staat de volgende al klaar)
  if (taak.herhaling && taak.status === "open") {
    const herhaling = document.createElement("p");
    herhaling.className = "details";
    herhaling.textContent = "🔁 " + (HERHALING_TEKST[taak.herhaling] || "Herhaalt");
    kaart.append(herhaling);
  }

  const omschrijving = document.createElement("p");
  omschrijving.textContent = taak.omschrijving;
  kaart.append(omschrijving);

  const details = document.createElement("p");
  details.className = "details";
  const wie = taak.toegewezenAan || "Nog niemand";
  const wanneer = taak.deadline ? "Uiterlijk " + leesbareDatum(taak.deadline) : "Geen datum";
  details.textContent = wanneer + " · " + taak.werkgroep + " · " + wie;
  kaart.append(details);

  // Wie heeft de taak gemaakt? (bij een taak uit een melding: wie de taak maakte, niet de melder)
  if (taak.aangemaaktDoor) {
    const maker = document.createElement("p");
    maker.className = "details";
    maker.textContent = "Gemaakt door " + taak.aangemaaktDoor;
    kaart.append(maker);
  }

  // Waarschuwing in tekst én kleur (nooit alleen kleur)
  if (taak.status === "open" && taak.deadline && taak.deadline < vandaag) {
    const teLaat = document.createElement("p");
    teLaat.className = "te-laat";
    teLaat.textContent = "⚠ Te laat";
    kaart.append(teLaat);
  }

  // Foto bij de taak (gemaakt bij het aanmaken, bijv. hoe het er nu uitziet
  // of waar het materiaal ligt). Niet verplicht.
  if (taak.fotoVoorafPad) {
    const link = geldigeFotoLink(taak.fotoVoorafPad);
    if (link) {
      kaart.append(maakFotoMetLabel(link, "Foto bij de taak", "Foto bij de taak: " + taak.titel));
    } else {
      const zonder = document.createElement("p");
      zonder.className = "details foto-label";
      zonder.textContent = "📷 Er is een foto bij de taak. Die zie je als je weer bereik hebt.";
      kaart.append(zonder);
    }
  }

  // Komt de taak uit een melding? Dan de "voor"-foto, de toelichting en wie
  // het meldde (voor als er meer informatie nodig is).
  if (taak.meldingId || taak.meldingFotoPad) {
    const link = geldigeFotoLink(taak.meldingFotoPad);
    if (link) {
      kaart.append(maakFotoMetLabel(link, "Foto bij melding", "Foto bij de melding: " + taak.titel));
    } else if (taak.meldingFotoPad) {
      const zonder = document.createElement("p");
      zonder.className = "details foto-label";
      zonder.textContent = "📷 Er is een foto bij de melding. Die zie je als je weer bereik hebt.";
      kaart.append(zonder);
    }
    const herkomst = document.createElement("p");
    herkomst.className = "details";
    herkomst.textContent = "Melding" + (taak.meldingId ? " M" + taak.meldingId : "") +
                           (taak.meldingDoor ? " van " + taak.meldingDoor : "") +
                           (taak.meldingTekst ? ": " + taak.meldingTekst : "");
    kaart.append(herkomst);
    // Staat de melding in je lijst (bestuur: altijd; vrijwilliger: als je
    // hem zelf deed)? Dan een knop terug naar die melding (later-lijst 43).
    const melding = meldingen.find(m => m.id === taak.meldingId);
    if (melding) {
      kaart.append(maakLinkKnop("Bekijk melding " + meldingNummer(melding),
        () => openMeldingOpScherm(melding)));
    }
  }

  const status = document.createElement("span");
  status.className = "status status-" + taak.status;
  status.textContent = taak.status === "gereed" ? "✓ Gereed gemeld door " + taak.gereedGemeldDoor
    : taak.status === "vervallen" ? "✕ Vervallen" +
        (taak.vervallenDoor ? " (" + taak.vervallenDoor + ", " + leesbareDatum(taak.vervallenOp.slice(0, 10)) + ")" : "")
    : "○ Open";
  kaart.append(status);

  // Knoppen bij open taken. Ze komen samen in "knoppen": zijn het er twee
  // (bijv. Teruggeven en Gereed melden), dan staan ze naast elkaar, met de
  // hoofdknop rechts (dichtst bij de duim).
  const knoppen = [];
  if (taak.status === "open") {
    if (ingelogdeGebruiker.magAllesZien) {
      kaart.append(maakPersoonKeuzelijst("Toegewezen aan", taak.werkgroep,
        taak.toegewezenAanId, taak.toegewezenAan,
        persoonId => wijsToe(taak, persoonId)));
      knoppen.push(maakTweedeKnop("✏ Wijzigen", () => openTaakWijzigen(taak)));
    } else if (magZelfOppakken(taak)) {
      knoppen.push(maakTweedeKnop("🙋 Ik doe dit", () => pakTaakOp(taak)));
    } else if (isMijnTaak(taak)) {
      // Je eigen taak: je kunt hem teruggeven
      knoppen.push(maakTweedeKnop("↩ Teruggeven", () => geefTaakTerug(taak)));
    }
  }

  // Knop "Gereed melden" bij open taken die aan iemand zijn toegewezen
  if (taak.status === "open" && taak.toegewezenAan && magGereedMelden(taak)) {
    knoppen.push(maakHoofdKnop("✓ Gereed melden", () => meldGereed(taak)));
  }

  if (knoppen.length === 2) {
    const rij = document.createElement("div");
    rij.className = "knoppen-rij taak-knoppen";   // stijl.css
    rij.append(...knoppen);
    kaart.append(rij);
  } else {
    kaart.append(...knoppen);
  }

  // Foto en knoppen bij gereed gemelde taken
  if (taak.status === "gereed") {
    if (taak.fotoPad) {
      const link = geldigeFotoLink(taak.fotoPad);
      if (link) {
        kaart.append(maakFotoMetLabel(link, "Foto na afloop", "Foto na afloop: " + taak.titel));
      } else {
        // Geen (geldige) tijdelijke link, meestal omdat er geen bereik is
        const zonder = document.createElement("p");
        zonder.className = "details foto-label";
        zonder.textContent = "📷 Er is een foto. Die zie je als je weer bereik hebt.";
        kaart.append(zonder);
      }
    }
    // De opmerking na afloop (als die er is), met wie hem schreef
    if (taak.opmerking) {
      const opmerking = document.createElement("p");
      opmerking.className = "opmerking";
      opmerking.textContent = "💬 " + (taak.opmerkingDoor ? taak.opmerkingDoor + ": " : "") + taak.opmerking;
      kaart.append(opmerking);
    }
    if (magGereedMelden(taak)) {
      kaart.append(maakOpmerkingDeel(taak));
      const fotoTekst = taak.fotoPad ? "📷 Foto vervangen" : "📷 Foto toevoegen";
      kaart.append(maakFotoKnop(fotoTekst, kleineFoto => voegTaakFotoToe(taak, kleineFoto)));
      if (taak.fotoPad) {
        kaart.append(maakTweedeKnop("Foto verwijderen", () => zetTaakFoto(taak, "")));
      }
      kaart.append(maakTweedeKnop("↺ Weer openen", () => heropenTaak(taak)));
    }
  }

  // Vervallen taak: de reden (als die er is) en "Weer openen"
  if (taak.status === "vervallen") {
    if (taak.opmerking) {
      const reden = document.createElement("p");
      reden.className = "opmerking";
      reden.textContent = "💬 " + (taak.opmerkingDoor ? taak.opmerkingDoor + ": " : "") + taak.opmerking;
      kaart.append(reden);
    }
    if (magGereedMelden(taak)) {
      kaart.append(maakOpmerkingDeel(taak));
      kaart.append(maakTweedeKnop("↺ Weer openen", () => zetVervallenTaakTerug(taak)));
    }
  }

  // Bestuur en coördinator: de taak op één A4 afdrukken (afdrukken.js)
  if (ingelogdeGebruiker.magAllesZien) {
    kaart.append(maakAfdrukKnop(() => drukTaakAf(taak)));
  }

  return kaart;
}

// ===== KNOPPEN BIJ EEN TAAK (bewaard in de database) =====
// Elke knop vraagt de database om een "vaste actie" uit te voeren (zie
// database/03_rechten.sql). De database controleert zelf of het mag.
// Pas als de database "gelukt" zegt, passen we de taak op het scherm aan.
// "Ongedaan maken" voert de tegenovergestelde actie uit.

// 🙋 "Ik doe dit"
async function pakTaakOp(taak) {
  if (!await vraagDatabase("taak_oppakken", { taak_id: taak.id })) return;
  taak.toegewezenAanId = ingelogdeGebruiker.id;
  taak.toegewezenAan = mijnToewijsNaam;
  takenGewijzigd();
  toonMelding("Je doet deze taak", () => geefTaakTerug(taak));
}

// ↩ "Teruggeven"
async function geefTaakTerug(taak) {
  if (!await vraagDatabase("taak_teruggeven", { taak_id: taak.id })) return;
  taak.toegewezenAanId = "";
  taak.toegewezenAan = "";
  takenGewijzigd();
  toonMelding("Taak is weer vrij", () => pakTaakOp(taak));
}

// ✓ "Gereed melden". "fotoPad" en "opmerking" zijn alleen nodig bij het
// ongedaan maken van "Weer openen": dan komen de oude foto en opmerking terug.
// Anders leeg (null).
async function meldGereed(taak, fotoPad = null, opmerking = null) {
  if (!await vraagDatabase("taak_gereed_melden", { taak_id: taak.id, foto: fotoPad })) return;
  taak.status = "gereed";
  taak.gereedGemeldDoor = mijnToewijsNaam;
  taak.gereedOp = new Date().toISOString();
  netGereed.add(taak.id);   // blijft op zijn plek, voor een foto of opmerking
  taak.fotoPad = fotoPad || "";
  taak.opmerking = "";
  taak.opmerkingDoor = "";
  if (opmerking && await vraagDatabase("taak_opmerking_zetten", { taak_id: taak.id, opmerking })) {
    taak.opmerking = opmerking;
    taak.opmerkingDoor = mijnToewijsNaam;
  }
  takenGewijzigd();
  // Herhalende taak: de database heeft de volgende keer klaargezet. Die
  // halen we op, zodat hij meteen in de lijst staat.
  if (taak.herhaling) {
    await haalTakenOp();
    verversScherm();
    toonMelding("Taak gereed gemeld. De volgende keer staat klaar.", () => heropenTaak(taak));
  } else {
    toonMelding("Taak gereed gemeld", () => heropenTaak(taak));
  }
}

// ↺ "Weer openen"
async function heropenTaak(taak) {
  const vorigeFotoPad = taak.fotoPad || null;        // onthouden voor "Ongedaan maken"
  const vorigeOpmerking = taak.opmerking || null;    // idem
  if (!await vraagDatabase("taak_heropenen", { taak_id: taak.id })) return;
  taak.status = "open";
  taak.gereedGemeldDoor = "";
  taak.fotoPad = "";
  taak.opmerking = "";       // de database maakt hem ook leeg (11_opmerking.sql)
  taak.opmerkingDoor = "";
  takenGewijzigd();
  // Herhalende taak: de database heeft de volgende keer weer weggehaald
  // (of, als iemand die al had opgepakt, de herhaling hier uitgezet).
  if (taak.herhaling) {
    await haalTakenOp();
    verversScherm();
  }
  toonMelding("Taak staat weer open", () => meldGereed(taak, vorigeFotoPad, vorigeOpmerking));
}

// ===== OPMERKING NA AFLOOP =====
// Bij een gereed gemelde taak kun je een korte opmerking zetten, bijvoorbeeld
// "Nieuwe scharnieren, de oude lagen in de container." Niet verplicht.
// De database bewaart hem bij de taak (database/11_opmerking.sql).

const OPMERKING_MAX = 500;      // tekens; de database bewaakt dit ook

let opmerkingOpenBij = null;    // nummer van de taak waar het tekstvak open staat
let opmerkingTekst = "";        // wat er in het tekstvak staat

// De knop "Opmerking toevoegen/wijzigen", of het open tekstvak met Opslaan
function maakOpmerkingDeel(taak) {
  const deel = document.createElement("div");
  if (opmerkingOpenBij !== taak.id) {
    const knopTekst = taak.opmerking ? "💬 Opmerking wijzigen" : "💬 Opmerking toevoegen";
    deel.append(maakTweedeKnop(knopTekst, () => {
      opmerkingOpenBij = taak.id;
      opmerkingTekst = taak.opmerking;
      verversScherm();
    }));
    return deel;
  }

  const veld = maakInvoerVeld("Opmerking (niet verplicht, hooguit " + OPMERKING_MAX + " tekens)",
    "lang", opmerkingTekst, waarde => { opmerkingTekst = waarde; });
  veld.classList.add("opmerking-veld");
  veld.querySelector("textarea").maxLength = OPMERKING_MAX;
  deel.append(veld);
  if (taak.opmerking) {
    const tip = document.createElement("p");
    tip.className = "foto-tip";
    tip.textContent = "Maak het vak leeg en tik op Opslaan om de opmerking weg te halen.";
    deel.append(tip);
  }
  deel.append(maakHoofdKnop("Opmerking opslaan", () => slaOpmerkingOp(taak, opmerkingTekst.trim())));
  deel.append(maakTweedeKnop("Annuleren", () => {
    opmerkingOpenBij = null;
    verversScherm();
  }));
  return deel;
}

// 💬 Opmerking opslaan (leeg = weghalen), met "Ongedaan maken"
async function slaOpmerkingOp(taak, tekst) {
  const vorige = taak.opmerking;   // onthouden voor "Ongedaan maken"
  if (!await vraagDatabase("taak_opmerking_zetten", { taak_id: taak.id, opmerking: tekst })) return;
  opmerkingOpenBij = null;
  taak.opmerking = tekst;
  taak.opmerkingDoor = tekst ? mijnToewijsNaam : "";
  takenGewijzigd();
  toonMelding(tekst ? "Opmerking opgeslagen" : "Opmerking weggehaald", () => slaOpmerkingOp(taak, vorige));
}

// Na een gelukte actie: lijst op de telefoon bijwerken en scherm opnieuw tekenen
function takenGewijzigd() {
  bewaarTakenOpToestel();
  verversScherm();
}

// Vraagt de database om een vaste actie. Geeft true als het gelukt is.
// Lukt het niet, dan staat onderaan wat er mis is en wat je kunt doen.
async function vraagDatabase(actie, gegevens) {
  const antwoord = await stuurNaarDatabase(signaal => database.rpc(actie, gegevens).abortSignal(signaal));
  return antwoord.gelukt;
}

// Stuurt een vraag naar de database, met wachttijd en foutmeldingen.
// "maakVraag" bouwt de vraag; hij krijgt het signaal om te stoppen mee.
// Geeft { gelukt: true/false, data: wat de database terugstuurt }.
// "geenVerbindingTekst" (niet verplicht) = eigen melding bij geen bereik.
async function stuurNaarDatabase(maakVraag, geenVerbindingTekst) {
  toonMelding("Even geduld…");   // direct laten zien dat de tik is aangekomen
  const stopper = new AbortController();
  const wekker = setTimeout(() => stopper.abort(), WACHTTIJD_DATABASE);
  let fout = null;
  let data = null;
  try {
    const antwoord = await maakVraag(stopper.signal);
    fout = antwoord.error;
    data = antwoord.data;
  } catch (probleem) {
    fout = probleem;
  } finally {
    clearTimeout(wekker);
  }
  if (!fout) return { gelukt: true, data };

  console.warn("Database-vraag mislukt:", fout);
  if (fout.code === "42501") {
    // 42501 = de rijbeveiliging weigert (regels in 03_rechten.sql)
    toonMelding("Dit mag je niet doen. Er is niets veranderd.");
  } else if (fout.code === "P0001") {
    // De database zegt zelf wat er mis is, in gewone taal (zie 03_rechten.sql),
    // bijvoorbeeld "Iemand anders heeft deze taak al opgepakt."
    // De lijst opnieuw ophalen, zodat je ziet hoe het nu echt zit.
    await haalTakenOp();
    verversScherm();
    toonMelding(fout.message);
  } else if (isVerbindingsFout(fout)) {
    toonMelding(geenVerbindingTekst ||
      "Geen verbinding. Er is niets veranderd. Probeer het opnieuw als je bereik hebt.");
  } else {
    toonMelding("Er ging iets mis (" + fout.message + "). Er is niets veranderd. Probeer het opnieuw.");
  }
  return { gelukt: false, data: null };
}

// Komt een fout door slecht of geen bereik? (of duurde het te lang)
function isVerbindingsFout(fout) {
  const tekst = ((fout.name || "") + " " + (fout.message || "")).toLowerCase();
  // "load failed" is hoe Safari (iPhone) zegt dat er geen verbinding is
  return tekst.includes("fetch") || tekst.includes("network") || tekst.includes("abort")
      || tekst.includes("load failed");
}

// 👤 Toewijzen met de keuzelijst (bestuur en coördinator).
// persoonId = nummer van de gekozen persoon ("" = aan niemand).
async function wijsToe(taak, persoonId) {
  const vorigeId = taak.toegewezenAanId || "";   // onthouden voor "Ongedaan maken"
  const vorigeNaam = taak.toegewezenAan;
  if (!await vraagDatabase("taak_toewijzen", { taak_id: taak.id, persoon: persoonId || null })) {
    verversScherm();   // keuzelijst terugzetten op wat er echt bewaard is
    return;
  }
  taak.toegewezenAanId = persoonId;
  taak.toegewezenAan = naamVanPersoon(persoonId);
  takenGewijzigd();
  let tekst = persoonId ? "Toegewezen aan " + taak.toegewezenAan : "Taak is weer vrij";
  if (persoonId && vorigeNaam) tekst += " (was: " + vorigeNaam + ")";
  toonMelding(tekst, () => wijsToe(taak, vorigeId));
}

// ===== FOTO NA AFLOOP =====
// Een foto gaat in twee stappen:
// 1. de verkleinde foto naar de afgesloten fotomap in de database
//    (in je eigen map: <jouw nummer>/<willekeurige code>.jpg);
// 2. de vaste actie taak_foto_zetten koppelt die foto aan de taak.
// Bekijken gaat met een tijdelijke link die na een uur verloopt (zie
// haalFotoLinksOp). Zonder bereik zie je de foto niet; dat is bewust,
// zodat er geen foto's van het park op telefoons blijven staan.

// Tijdelijke links die we al hebben: pad → { adres, geldigTot }
const fotoLinks = {};

// Geeft de tijdelijke link bij een foto, of "" als we die (nog) niet hebben
function geldigeFotoLink(pad) {
  const link = fotoLinks[pad];
  return link && link.geldigTot > Date.now() ? link.adres : "";
}

// 📷 Een nieuwe foto: eerst versturen, dan aan de taak koppelen
async function voegTaakFotoToe(taak, kleineFoto) {
  const pad = await stuurFotoNaarDatabase(kleineFoto, "De foto is niet verstuurd. De taak is wel gereed gemeld.");
  if (!pad) return;   // mislukt: de melding staat er al
  // De foto staat al op deze telefoon; die laten we meteen zien
  fotoLinks[pad] = { adres: URL.createObjectURL(kleineFoto), geldigTot: Date.now() + FOTO_LINK_GELDIG };
  await zetTaakFoto(taak, pad);
}

// Koppelt een foto aan de taak ("" = foto verwijderen).
// "Ongedaan maken" koppelt de vorige foto weer; die staat nog in de fotomap.
async function zetTaakFoto(taak, pad) {
  const vorigPad = taak.fotoPad || "";
  if (!await vraagDatabase("taak_foto_zetten", { taak_id: taak.id, foto: pad })) return;
  taak.fotoPad = pad;
  takenGewijzigd();
  let tekst = "Foto verwijderd";
  if (pad) tekst = vorigPad ? "Foto vervangen" : "Foto toegevoegd";
  toonMelding(tekst, () => zetTaakFoto(taak, vorigPad));
}

// Stuurt een foto naar de fotomap. Geeft het pad terug, of "" als het mislukt.
// "watMislukt" = de eerste zin van de melding als het mislukt, bijvoorbeeld
// "De melding is niet verstuurd." "bijGeenBereik" (niet verplicht) = wat er
// bij geen bereik achter komt.
async function stuurFotoNaarDatabase(kleineFoto, watMislukt,
                                     bijGeenBereik = "Probeer het opnieuw als je bereik hebt.") {
  toonMelding("Foto versturen…");
  // crypto.randomUUID() maakt een willekeurige code die niemand kan raden
  const pad = ingelogdeGebruiker.id + "/" + crypto.randomUUID() + ".jpg";
  const versturen = database.storage
    .from("fotos")
    .upload(pad, kleineFoto, { contentType: "image/jpeg", upsert: false });
  // Na WACHTTIJD_FOTO geven we het op (de wekker "wint" dan de race)
  const teLaat = new Promise(klaar =>
    setTimeout(() => klaar({ error: { message: "abort: duurde te lang" } }), WACHTTIJD_FOTO));

  let fout;
  try {
    ({ error: fout } = await Promise.race([versturen, teLaat]));
  } catch (probleem) {
    fout = probleem;
  }
  if (!fout) return pad;

  console.warn("Foto versturen mislukt:", fout);
  if (isVerbindingsFout(fout)) {
    toonMelding(watMislukt + " " + bijGeenBereik);
  } else {
    toonMelding(watMislukt + " (" + fout.message + ") Probeer het opnieuw.");
  }
  return "";
}

// Vraagt tijdelijke links aan voor alle foto's (na afloop en bij meldingen) waar we er nog
// geen (geldige) van hebben. De database geeft alleen links voor foto's die
// jij mag zien (regels in 04_fotos.sql). Lukt het niet, dan geen links:
// de kaartjes zeggen dan "Die zie je als je weer bereik hebt".
async function haalFotoLinksOp() {
  // Alle foto's: na afloop, bij de taak, bij meldingen, en de meldingsfoto bij een taak
  const alleFotos = [
    ...taken.map(taak => taak.fotoPad),
    ...taken.map(taak => taak.fotoVoorafPad),
    ...taken.map(taak => taak.meldingFotoPad),
    ...meldingen.map(melding => melding.fotoPad)
  ];
  // Alleen die er zijn en waar we nog geen geldige link van hebben, elk één keer
  const paden = [...new Set(alleFotos.filter(pad => pad && !geldigeFotoLink(pad)))];
  if (paden.length === 0) return;
  try {
    const { data, error } = await database.storage
      .from("fotos")
      .createSignedUrls(paden, 60 * 60);   // 60 × 60 seconden = een uur
    if (error) throw error;
    data.forEach(link => {
      if (link.signedUrl) {
        fotoLinks[link.path] = { adres: link.signedUrl, geldigTot: Date.now() + FOTO_LINK_GELDIG };
      }
    });
  } catch (fout) {
    console.warn("Fotolinks ophalen mislukt:", fout);
  }
}

// ===== GEBREKEN MELDEN =====

// Wat er tot nu toe is ingevuld in het meldformulier.
// foto = adres om de foto te laten zien; fotoBestand = de verkleinde foto zelf;
// fotoPad = waar hij in de fotomap staat, zodra hij is verstuurd.
// Lukt versturen niet, dan blijft alles hier staan zolang de app open is.
function leegFormulier() {
  return { foto: "", fotoBestand: null, fotoPad: "", plek: "", tekst: "", gevaarlijk: false };
}
let nieuweMelding = leegFormulier();

// Het formulier "Gebrek melden". Je komt hier via de knop "+ Nieuwe melding"
// bovenaan Meldingen (er is geen eigen menuknop meer). Intern heet dit scherm
// nog "melden". Ga je weg zonder te versturen (bijv. via het menu), dan blijft
// wat je invulde bewaard tot je terugkomt; "Annuleren" maakt het leeg.
function toonMelden() {
  huidigScherm = "melden";
  document.getElementById("titel").textContent = "Gebrek melden";
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren();

  // 1. Foto
  const fotoVeld = document.createElement("div");
  fotoVeld.className = "veld";
  if (nieuweMelding.foto) {
    const foto = document.createElement("img");
    foto.className = "foto";
    foto.src = nieuweMelding.foto;
    foto.alt = "Foto van het gebrek";
    fotoVeld.append(foto);
  }
  const fotoTekst = nieuweMelding.foto ? "📷 Andere foto" : "📷 Foto maken";
  fotoVeld.append(maakFotoKnop(fotoTekst, kleineFoto => {
    // De foto gaat pas naar de database bij "Melding versturen"
    nieuweMelding.foto = URL.createObjectURL(kleineFoto);
    nieuweMelding.fotoBestand = kleineFoto;
    nieuweMelding.fotoPad = "";   // nieuwe foto: nog niet verstuurd
    verversScherm();
  }));
  inhoud.append(fotoVeld);

  // 2. Waar is het? (keuzeknoppen: één tik)
  inhoud.append(maakKeuzeVeld("Waar is het?", plekNamen, nieuweMelding.plek, plek => {
    nieuweMelding.plek = plek;
    verversScherm();
  }));

  // 3. Toelichting (niet verplicht)
  const tekstVeld = maakInvoerVeld("Wat is er mis, en waar precies? (niet verplicht)", "lang",
    nieuweMelding.tekst, waarde => { nieuweMelding.tekst = waarde; });
  tekstVeld.querySelector("textarea").placeholder = "Bijv. plank los, achter de schuur";
  inhoud.append(tekstVeld);

  // 4. Gevaarlijk? (standaard: nee)
  const gevaarKeuze = nieuweMelding.gevaarlijk ? "Ja, gevaarlijk" : "Nee";
  inhoud.append(maakKeuzeVeld("Is het gevaarlijk?", ["Nee", "Ja, gevaarlijk"], gevaarKeuze, keuze => {
    nieuweMelding.gevaarlijk = keuze === "Ja, gevaarlijk";
    verversScherm();
  }));
  // Bij gevaar: een tip voor als het niet kan wachten (de mail is niet voor acute nood)
  if (nieuweMelding.gevaarlijk) {
    const tip = document.createElement("p");
    tip.className = "uitleg-bovenaan";
    tip.textContent = GEVAAR_TIP;
    inhoud.append(tip);
  }

  // Foutmelding (leeg tot er iets mis is)
  const fout = document.createElement("p");
  fout.id = "melden-fout";
  fout.className = "fout";
  fout.setAttribute("role", "alert");
  inhoud.append(fout);

  const versturen = maakHoofdKnop("Melding versturen", verstuurMelding);
  versturen.id = "knop-melding-versturen";
  inhoud.append(versturen);
  inhoud.append(maakTweedeKnop("Annuleren", () => {
    nieuweMelding = leegFormulier();
    toonMeldingen();
  }));
  markeerMenu("meldingen");   // in het menu blijft Meldingen oplichten
}

// Tip bij een gevaarlijke melding (in het formulier, als "Ja, gevaarlijk" gekozen is)
const GEVAAR_TIP = "⚠️ Is het acuut gevaarlijk? Stuur een WhatsApp naar het bestuur.";

// Wat er staat als een melding niet verstuurd kon worden
const MELDING_NIET_VERSTUURD = "De melding is niet verstuurd. Je hoeft niets opnieuw in te vullen.";
// Wat er bij geen bereik achter komt. Na de vliegtuigstand duurde het in een
// test ongeveer 2 minuten voordat versturen weer lukte.
const MELDING_BEREIK_TIP = "Is je bereik net terug? Wacht dan een minuut of twee en probeer het opnieuw.";

// Controleert het formulier en verstuurt de melding, in twee stappen:
// 1. de foto naar de fotomap (als dat nog niet gelukt was);
// 2. de melding zelf naar de tabel meldingen.
async function verstuurMelding() {
  const fout = document.getElementById("melden-fout");
  if (!nieuweMelding.foto) { fout.textContent = "Maak eerst een foto van het gebrek."; return; }
  if (!nieuweMelding.plek) { fout.textContent = "Kies waar het is."; return; }
  fout.textContent = "";

  // De knop uitzetten, zodat een tweede tik niet twee meldingen maakt
  const knop = document.getElementById("knop-melding-versturen");
  knop.disabled = true;
  const formulier = nieuweMelding;

  // 1. De foto. Is hij bij een eerdere poging al verstuurd, dan niet nog eens.
  if (!formulier.fotoPad) {
    formulier.fotoPad = await stuurFotoNaarDatabase(formulier.fotoBestand, MELDING_NIET_VERSTUURD,
                                                    MELDING_BEREIK_TIP);
    if (!formulier.fotoPad) { knop.disabled = false; return; }
  }

  // 2. De melding. Wie meldt en wanneer vult de database zelf in.
  const rij = {
    plek: plekNummer[formulier.plek],
    foto: formulier.fotoPad,
    toelichting: formulier.tekst.trim() || null,
    gevaarlijk: formulier.gevaarlijk
  };
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("meldingen").insert(rij).select("id, gemeld_op").single().abortSignal(signaal),
    MELDING_NIET_VERSTUURD + " " + MELDING_BEREIK_TIP);
  if (!antwoord.gelukt) { knop.disabled = false; return; }

  // Gelukt: de melding komt in de lijst, het formulier wordt leeg
  const melding = {
    id: antwoord.data.id,
    plek: formulier.plek,
    fotoPad: formulier.fotoPad,
    tekst: rij.toelichting || "",
    gevaarlijk: formulier.gevaarlijk,
    gemeldDoorId: ingelogdeGebruiker.id,
    gemeldDoor: mijnToewijsNaam,
    datum: antwoord.data.gemeld_op,
    aantalTaken: 0,
    aantalGereed: 0,
    status: "Nieuw",
    geenActieReden: "",
    geenActieDoor: ""
  };
  // De foto staat al op deze telefoon; die laten we meteen zien
  fotoLinks[melding.fotoPad] = { adres: formulier.foto, geldigTot: Date.now() + FOTO_LINK_GELDIG };
  meldingen.push(melding);
  nieuweMelding = leegFormulier();   // formulier leegmaken voor de volgende keer
  bewaarTakenOpToestel();
  // Terug naar de lijst, met de nieuwe melding in beeld (gevaarlijke
  // meldingen staan bovenaan, dus de nieuwe staat niet altijd helemaal boven)
  zoekMeldingen = "";   // zoekvak leeg, anders staat de nieuwe melding er misschien niet bij
  openMeldingen.add(melding.id);   // de nieuwe melding groot (open)
  toonMeldingen();
  zetMeldingInBeeld(melding.id);
  // Bij gevaar: zeggen dat er een mail gaat, maar alleen als dat echt zo is
  // (er moet iemand het vinkje "krijgt mail bij gevaar" hebben)
  const krijgtMail = melding.gevaarlijk && await gaatErEenGevaarMail();
  const verstuurd = "Melding " + meldingNummer(melding) + " verstuurd";
  toonMelding(krijgtMail ? verstuurd + ". De coördinator krijgt een e-mail." : verstuurd,
              () => trekMeldingIn(melding));
}

// Heeft iemand het vinkje "krijgt mail bij gevaar"? (database/14_gevaar_mail.sql)
// De mail zelf verstuurt de database; dit is alleen voor de zin op het scherm.
// Lukt het vragen niet binnen 3 seconden, dan zeggen we niets over de mail.
async function gaatErEenGevaarMail() {
  try {
    const stopper = new AbortController();
    const wekker = setTimeout(() => stopper.abort(), 3000);
    const { data, error } = await database.rpc("er_is_iemand_voor_gevaar_mail").abortSignal(stopper.signal);
    clearTimeout(wekker);
    return !error && data === true;
  } catch (fout) {
    return false;
  }
}

// Trekt een melding in (alleen voor "Ongedaan maken"). Mag zolang de
// melding nog "Nieuw" is (regel in 03_rechten.sql).
async function trekMeldingIn(melding) {
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("meldingen").delete().eq("id", melding.id).select("id").abortSignal(signaal));
  if (!antwoord.gelukt) return;
  if (antwoord.data.length === 0) {
    toonMelding("Deze melding kon niet worden ingetrokken. Misschien is er al iets mee gedaan.");
    return;
  }
  meldingen.splice(meldingen.indexOf(melding), 1);
  bewaarTakenOpToestel();
  verversScherm();
  toonMelding("Melding ingetrokken");
}

// ===== STATUS VAN EEN MELDING =====
// De status rekent de database uit (melding_status in 35_meer_taken.sql), op
// basis van de gekoppelde taken. Zo ziet de melder ook de status van een taak
// die hij of zij zelf niet mag zien.
function meldingStatus(melding) {
  return melding.status || "Nieuw";
}

// Hoe elke status op het scherm staat (met teken, zodat het niet alleen kleur is)
const STATUS_TEKST = {
  "Nieuw": "● Nieuw",
  "Taak gemaakt": "📋 Taak gemaakt",
  "Toegewezen": "👤 Toegewezen",
  "Gereed": "✓ Gereed",
  "Geen actie nodig": "– Geen actie nodig"
};

// De status zoals hij op het scherm staat. Bij meer taken waarvan een deel
// klaar is, staat dat erbij: "👤 Toegewezen · 1 van 2 taken klaar".
function meldingStatusTekst(melding) {
  const status = meldingStatus(melding);
  const deel = melding.aantalTaken > 1 && status !== "Gereed"
    ? " · " + melding.aantalGereed + " van " + melding.aantalTaken + " taken klaar" : "";
  return STATUS_TEKST[status] + deel;
}

// Uit één melding mogen hooguit 3 taken komen (de database controleert dat ook)
const MAX_TAKEN_PER_MELDING = 3;

// De taken die van deze melding zijn gemaakt, oudste eerst. Alleen taken die
// jij mag zien (een externe ziet niet alles).
function takenVanMelding(melding) {
  return taken.filter(taak => taak.meldingId === melding.id && taak.status !== "vervallen")
    .sort((a, b) => a.id - b.id);
}

// Rekent de status opnieuw uit nadat het bestuur een taak heeft gemaakt of
// weggehaald, zodat het scherm meteen klopt. Zelfde regels als melding_status
// in de database: pas Gereed als alle taken gereed zijn.
function werkMeldingStatusBij(melding) {
  const lijst = takenVanMelding(melding);
  const open = lijst.filter(taak => taak.status !== "gereed");
  melding.aantalTaken = lijst.length;
  melding.aantalGereed = lijst.length - open.length;
  melding.status = lijst.length === 0 ? "Nieuw"
    : open.length === 0 ? "Gereed"
    : open.some(taak => taak.toegewezenAanId) ? "Toegewezen"
    : "Taak gemaakt";
}

// Is er met deze melding niets meer te doen?
function isMeldingKlaar(melding) {
  const status = meldingStatus(melding);
  return status === "Gereed" || status === "Geen actie nodig";
}

// Het scherm "Meldingen"
function toonMeldingen() {
  huidigScherm = "meldingen";
  const alles = ingelogdeGebruiker.magAllesZien;
  document.getElementById("titel").textContent = alles ? "Alle meldingen" : "Mijn meldingen";
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren();

  // Knop "+ Nieuwe melding", net als "+ Nieuwe taak": iedereen mag melden.
  // Hij blijft bovenaan staan als je naar beneden scrollt (stijl.css, .vaste-knop).
  const knopVak = document.createElement("div");
  knopVak.className = "vaste-knop";
  knopVak.append(maakHoofdKnop("+ Nieuwe melding", toonMelden));
  inhoud.append(knopVak);

  // Geen verbinding? Zeg dat boven de lijst.
  if (takenUitleg) {
    const uitleg = document.createElement("p");
    uitleg.className = "uitleg-bovenaan";
    uitleg.setAttribute("role", "status");
    uitleg.textContent = "📶 " + takenUitleg;
    inhoud.append(uitleg);
  }

  // Vrijwilligers zien alleen hun eigen meldingen (de database stuurt ook
  // alleen die; dit is een extra controle)
  const lijst = alles
    ? [...meldingen]
    : meldingen.filter(m => m.gemeldDoorId === ingelogdeGebruiker.id);

  // Zoekvak en keuzelijsten Plek en Gevaarlijk (zie ZOEKEN EN FILTEREN),
  // daaronder het vak met de lijst
  inhoud.append(maakZoekvak(zoekMeldingen, "Zoek, bijv. hek of M45",
    tekst => { zoekMeldingen = tekst; tekenLijst(); }));
  const plekKeuze = maakPlekFilter(lijst, gekozenPlekMeldingen,
    waarde => { gekozenPlekMeldingen = waarde; verversScherm(); });
  const gevaarKeuze = maakFilterKeuzelijst("Gevaarlijk",
    [{ waarde: "", tekst: "Alle meldingen" }, { waarde: "ja", tekst: "Alleen gevaarlijk" }],
    alleenGevaarlijk ? "ja" : "", waarde => { alleenGevaarlijk = waarde === "ja"; verversScherm(); });
  inhoud.append(maakFilterRij([plekKeuze, gevaarKeuze]));
  inhoud.append(maakOverzichtBalk("meldingen"));   // filter uit het Overzicht (als dat aan staat)
  const lijstVak = document.createElement("div");
  inhoud.append(lijstVak);
  lijst.sort(sorteerMeldingen);
  tekenLijst = () => {
    lijstVak.replaceChildren();
    const gefilterd = filterOpOverzicht(filterOpPlek(lijst, gekozenPlekMeldingen), "meldingen")
      .filter(m => !alleenGevaarlijk || m.gevaarlijk);
    const gevonden = gefilterd.filter(meldingPastBijZoekwoord);
    // Bovenaan de nieuwe meldingen: daar is nog niets mee gedaan. Daaronder
    // dichtgeklapt, elk onder een eigen kopje: Taak loopt, Gereed en Geen
    // actie nodig (later-lijst 41)
    const nieuw = gevonden.filter(m => meldingGroep(m) === "Nieuw");
    // (niet bij zoeken als er onder een ander kopje wel iets gevonden is)
    if (nieuw.length === 0 && !(gevonden.length > 0 && isAanHetZoeken(zoekMeldingen))) {
      const leeg = document.createElement("p");
      leeg.className = "leeg";
      if (lijst.length === 0) leeg.textContent = "Er zijn nog geen meldingen.";
      else if (gevonden.length > 0) leeg.textContent = "Er zijn geen nieuwe meldingen.";
      else if (isAanHetZoeken(zoekMeldingen)) leeg.textContent = "Niets gevonden. Probeer een ander woord, of een nummer zoals M45.";
      else leeg.textContent = "Geen meldingen met deze keuze. Kies hierboven iets anders.";
      lijstVak.append(leeg);
    }
    if (nieuw.length > 0) {
      const kop = document.createElement("h2");
      kop.className = "deel-kop";
      kop.textContent = "Nieuw (" + nieuw.length + ")";
      lijstVak.append(kop);
    }
    nieuw.forEach(m => lijstVak.append(maakKaartVoorMeldingen(m)));
    for (const groep of ["Taak loopt", "Gereed", "Geen actie nodig"]) {
      lijstVak.append(maakMeldingGroep(groep, gevonden.filter(m => meldingGroep(m) === groep)));
    }
    // Bestuur en coördinator: deze lijst als tabel afdrukken (afdrukken.js, stap 2)
    if (alles && gevonden.length > 0) {
      lijstVak.append(maakLijstAfdrukKnop(() => drukMeldingenLijstAf(gevonden)));
    }
  };
  tekenLijst();
  markeerMenu("meldingen");
}

// ===== GROEPEN OP HET SCHERM MELDINGEN (later-lijst 41) =====
// Nieuwe meldingen staan altijd zichtbaar bovenaan. De rest staat dichtgeklapt
// daaronder, elk onder een eigen kopje, net als "Gereed (N)" bij de taken:
//   "Taak loopt (N)"        er is een taak van gemaakt die nog open is
//   "Gereed (N)"            alle taken zijn gereed
//   "Geen actie nodig (N)"  er hoeft niets te gebeuren
// Tijdens het zoeken staan ze open (met een kopje
// in plaats van een knop), zodat je ze ook vindt.
// Welke kopjes staan open? Per groep, bijv. { "Gereed": true }.
const meldingGroepOpen = { "Taak loopt": false, "Gereed": false, "Geen actie nodig": false };

// In welke groep hoort deze melding? Taak gemaakt en Toegewezen staan samen
// onder "Taak loopt"; de andere groepen heten net als de status.
function meldingGroep(melding) {
  const status = meldingStatus(melding);
  return status === "Taak gemaakt" || status === "Toegewezen" ? "Taak loopt" : status;
}

function maakMeldingGroep(groep, lijst) {
  const deel = document.createElement("section");
  if (lijst.length === 0) return deel;
  const tekst = groep + " (" + lijst.length + ")";
  let isOpen = meldingGroepOpen[groep];
  if (isAanHetZoeken(zoekMeldingen)) {
    const kop = document.createElement("h2");
    kop.className = "deel-kop";
    kop.textContent = tekst;
    deel.append(kop);
    isOpen = true;
  } else {
    const knop = maakTweedeKnop((isOpen ? "▾ " : "▸ ") + tekst, () => {
      meldingGroepOpen[groep] = !meldingGroepOpen[groep];
      verversScherm();
    });
    knop.setAttribute("aria-expanded", isOpen);
    deel.append(knop);
  }
  if (isOpen) {
    // Nieuwste melding bovenaan; bij Taak loopt eerst de gevaarlijke
    [...lijst].sort(groep === "Taak loopt" ? sorteerMeldingen : (a, b) => b.datum.localeCompare(a.datum))
      .forEach(m => deel.append(maakKaartVoorMeldingen(m)));
  }
  return deel;
}

// Volgorde meldingen: openstaande eerst, daarin gevaarlijk eerst, dan nieuwste bovenaan
function sorteerMeldingen(a, b) {
  const aKlaar = isMeldingKlaar(a);
  const bKlaar = isMeldingKlaar(b);
  if (aKlaar !== bKlaar) return aKlaar ? 1 : -1;
  if (a.gevaarlijk !== b.gevaarlijk) return a.gevaarlijk ? -1 : 1;
  return b.datum.localeCompare(a.datum);
}

// NIEUW: welke melding toont nu het vak "Waarom geen actie?" (null = geen)
let meldingMetRedenOpen = null;
let redenTekst = "";

// ===== KLEINE MELDINGENKAARTJES (later-lijst 52) =====
// Net als op Alle taken staan op Meldingen kleine kaartjes: titel ("M45: Stal"),
// één regel met datum, melder en status, het begin van de toelichting, en
// (als het zo is) "⚠ Gevaarlijk". Tik je erop, dan gaat het kaartje open met
// de foto en de knoppen. Tik je op de titel van een open kaartje, dan gaat
// het weer dicht. Geldt voor iedereen (besluit eigenaar 22 december 2026).
// Groot open staat een melding na het versturen, via "Bekijk melding" en via
// de link uit de gevaar-mail. Na een tik op een menuknop is alles weer klein.

const openMeldingen = new Set();   // nummers van meldingen waarvan het kaartje open staat

// Kiest het juiste kaartje: klein, of groot als hij open staat
function maakKaartVoorMeldingen(melding) {
  return openMeldingen.has(melding.id) ? maakMeldingKaart(melding, true) : maakKleinMeldingKaartje(melding);
}

// Het kleine kaartje. Het hele kaartje is aan te tikken (niet alleen de titel).
function maakKleinMeldingKaartje(melding) {
  const kaart = document.createElement("article");
  kaart.className = "taak taak-klein";
  kaart.dataset.melding = melding.id;

  const openKlappen = () => {
    openMeldingen.add(melding.id);
    kaart.replaceWith(maakMeldingKaart(melding, true));   // alleen dit kaartje, de rest blijft staan
  };
  kaart.append(maakKaartKop(meldingNummer(melding) + ": " + melding.plek, false,
    e => { e.stopPropagation(); openKlappen(); }));
  kaart.addEventListener("click", openKlappen);

  const details = document.createElement("p");
  details.className = "details";
  details.textContent = leesbareDatum(melding.datum) + " · " + melding.gemeldDoor + " · " +
                        meldingStatusTekst(melding);
  kaart.append(details);

  // Het begin van de toelichting, op één regel (stijl.css: .kaart-kort, met … als hij te lang is)
  if (melding.tekst) {
    const kort = document.createElement("p");
    kort.className = "kaart-kort";
    kort.textContent = melding.tekst.replace(/\s+/g, " ");
    kaart.append(kort);
  }

  // Waarschuwing in tekst én kleur (nooit alleen kleur)
  if (melding.gevaarlijk) {
    const gevaar = document.createElement("p");
    gevaar.className = "te-laat";
    gevaar.textContent = "⚠ Gevaarlijk";
    kaart.append(gevaar);
  }
  return kaart;
}

// Het grote kaartje van een melding.
// inklapbaar = true: op Meldingen; de titel is dan een knop die het kaartje
// weer klein maakt.
function maakMeldingKaart(melding, inklapbaar = false) {
  const kaart = document.createElement("article");
  kaart.className = "taak";
  kaart.dataset.melding = melding.id;   // om hem terug te vinden (link uit de gevaar-mail)

  // De titel bovenaan, bijv. "M45: Stal ▾" (tik = weer klein)
  if (inklapbaar) {
    kaart.append(maakKaartKop(meldingNummer(melding) + ": " + melding.plek, true, () => {
      openMeldingen.delete(melding.id);
      kaart.replaceWith(maakKleinMeldingKaartje(melding));
    }));
  }

  // De foto, via een tijdelijke link. Geen link (meestal geen bereik)? Dan een zin.
  const link = geldigeFotoLink(melding.fotoPad);
  if (link) {
    const foto = document.createElement("img");
    foto.className = "foto";
    foto.src = link;
    foto.alt = "Foto van het gebrek bij " + melding.plek;
    kaart.append(foto);
  } else if (melding.fotoPad) {
    const zonder = document.createElement("p");
    zonder.className = "details";
    zonder.textContent = "📷 Er is een foto. Die zie je als je weer bereik hebt.";
    kaart.append(zonder);
  }

  if (!inklapbaar) {
    const titel = document.createElement("h2");
    titel.textContent = meldingNummer(melding) + ": " + melding.plek;   // bijv. "M45: Stal"
    kaart.append(titel);
  }

  if (melding.gevaarlijk) {
    const gevaar = document.createElement("p");
    gevaar.className = "te-laat";
    gevaar.textContent = "⚠ Gevaarlijk";
    kaart.append(gevaar);
  }

  if (melding.tekst) {
    const tekst = document.createElement("p");
    tekst.textContent = melding.tekst;
    kaart.append(tekst);
  }

  const details = document.createElement("p");
  details.className = "details";
  details.textContent = "Gemeld door " + melding.gemeldDoor + " · " + leesbareDatum(melding.datum);
  kaart.append(details);

  // Zijn er taken van gemaakt (1 tot 3)? Laat zien welke en bij wie.
  // Een taak staat alleen in je lijst als je hem mag zien; tik = naar die taak
  // op Alle taken (later-lijst 43).
  const gemaakteTaken = takenVanMelding(melding);
  for (const taak of gemaakteTaken) {
    kaart.append(maakLinkKnop("Bekijk taak " + taakNummer(taak) + ": " + taak.titel,
      () => openTaakOpAlleTaken(taak)));
    const taakInfo = document.createElement("p");
    taakInfo.className = "details";
    taakInfo.textContent = taak.werkgroep + " · " + (taak.toegewezenAan || "Nog niemand") +
      // Bij meer taken: per taak of hij klaar is
      (gemaakteTaken.length > 1 ? (taak.status === "gereed" ? " · ✓ Gereed" : " · ○ Open") : "");
    kaart.append(taakInfo);
  }

  const status = meldingStatus(melding);
  const statusLabel = document.createElement("span");
  statusLabel.className = isMeldingKlaar(melding) ? "status status-gereed" : "status status-open";
  statusLabel.textContent = meldingStatusTekst(melding);
  kaart.append(statusLabel);

  // De toelichting bij "Geen actie nodig" (ziet de melder ook)
  if (status === "Geen actie nodig" && melding.geenActieReden) {
    const reden = document.createElement("p");
    reden.textContent = "Toelichting van " + melding.geenActieDoor + ": " + melding.geenActieReden;
    kaart.append(reden);
  }

  // Knoppen voor bestuur en coördinator
  if (ingelogdeGebruiker.magAllesZien) {
    if (status === "Nieuw" && meldingMetRedenOpen === melding) {
      // Vak om uit te leggen waarom er geen actie nodig is
      kaart.append(maakInvoerVeld("Waarom is er geen actie nodig? De melder ziet dit.", "lang",
        redenTekst, waarde => { redenTekst = waarde; }));
      const fout = document.createElement("p");
      fout.id = "reden-fout";
      fout.className = "fout";
      fout.setAttribute("role", "alert");
      kaart.append(fout);
      kaart.append(maakHoofdKnop("Opslaan", () => slaGeenActieOp(melding)));
      kaart.append(maakTweedeKnop("Annuleren", () => {
        meldingMetRedenOpen = null;
        redenTekst = "";
        verversScherm();
      }));
    } else if (status === "Nieuw") {
      kaart.append(maakHoofdKnop("📋 Maak taak", () => openTaakUitMelding(melding)));
      // Opent eerst het vak voor de toelichting
      kaart.append(maakTweedeKnop("Geen actie nodig", () => {
        meldingMetRedenOpen = melding;
        redenTekst = "";
        verversScherm();
      }));
    } else if (status === "Geen actie nodig") {
      kaart.append(maakTweedeKnop("↺ Weer openen", () => zetGeenActie(melding, false, "")));
    } else if (gemaakteTaken.length < MAX_TAKEN_PER_MELDING) {
      // Er is al een taak, maar er is meer nodig (later-lijst 40). Kan ook als
      // de melding al Gereed is: hij staat daarna weer open.
      kaart.append(maakTweedeKnop("+ Nog een taak", () => openTaakUitMelding(melding)));
    }
    // Is er een taak? Dan regel je de rest bij de taak zelf (onder "Alle taken").
    // De melding op één A4 afdrukken (afdrukken.js)
    kaart.append(maakAfdrukKnop(() => drukMeldingAf(melding)));
  }
  return kaart;
}

// Controleert of er een toelichting is, en slaat "Geen actie nodig" op
function slaGeenActieOp(melding) {
  if (!redenTekst.trim()) {
    document.getElementById("reden-fout").textContent = "Schrijf kort op waarom er geen actie nodig is.";
    return;
  }
  zetGeenActie(melding, redenTekst.trim());
}

// Zet een melding op "Geen actie nodig" (met toelichting), of weer open
// (reden = ""). Direct in de tabel meldingen: alleen bestuur mag dat (regels
// in 03_rechten.sql), en de tabel controleert dat de toelichting niet leeg is.
async function zetGeenActie(melding, reden) {
  const vorigeReden = melding.geenActieReden;   // onthouden voor "Ongedaan maken"
  const rij = reden
    ? { geen_actie_reden: reden, geen_actie_door: ingelogdeGebruiker.id }
    : { geen_actie_reden: null, geen_actie_door: null };
  // .is("taak", null) = alleen als er intussen geen taak van is gemaakt
  // (bijvoorbeeld door een ander bestuurslid)
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("meldingen").update(rij).eq("id", melding.id).is("taak", null)
      .select("id").abortSignal(signaal));
  if (!antwoord.gelukt) return;
  if (antwoord.data.length === 0) {
    await haalTakenOp();
    verversScherm();
    toonMelding("Deze melding is intussen al afgehandeld of ingetrokken. Je ziet nu hoe het is.");
    return;
  }
  melding.geenActieReden = reden;
  melding.geenActieDoor = reden ? mijnToewijsNaam : "";
  melding.status = reden ? "Geen actie nodig" : "Nieuw";
  meldingMetRedenOpen = null;
  redenTekst = "";
  bewaarTakenOpToestel();
  verversScherm();
  toonMelding(reden ? "Geen actie nodig" : "Melding staat weer open",
              () => zetGeenActie(melding, vorigeReden));
}
// ===== NIEUW: TAAKFORMULIER (aanmaken, uit melding, wijzigen) =====
// Eén formulier voor drie situaties. "modus" zegt welke:
//   "nieuw"    = nieuwe taak, bijvoorbeeld uit de jaarplanning
//   "melding"  = nieuwe taak vanuit een melding
//   "wijzigen" = een bestaande taak aanpassen

let taakFormulier = null;   // wat er is ingevuld in het formulier

// ===== FOTO BIJ DE TAAK (in het taakformulier) =====
// Bij een nieuwe taak kun je een foto toevoegen (niet verplicht), bijv. hoe
// het er nu uitziet of waar het materiaal ligt (database/26_foto_bij_taak.sql).
// De foto gaat pas naar de fotomap bij "Taak aanmaken" of "Wijzigingen
// opslaan", net als bij een melding. Velden in het formulier:
//   fotoVoorafPad     = waar de foto in de fotomap staat ("" = geen foto,
//                       of nog niet verstuurd)
//   fotoVoorafBestand = de verkleinde nieuwe foto, zolang hij nog niet is verstuurd
//   fotoVoorafAdres   = adres om de nieuwe foto in het formulier te laten zien

// Lege fotovelden voor een nieuw formulier
function geenTaakFoto() {
  return { fotoVoorafPad: "", fotoVoorafBestand: null, fotoVoorafAdres: "" };
}

// Het fotoveld in het taakformulier: de foto (als die er is), een knop
// "Foto toevoegen" of "Andere foto", en "Foto weghalen".
function maakTaakFotoVeld(formulier) {
  const veld = document.createElement("div");
  veld.className = "veld";
  const titel = document.createElement("p");
  titel.className = "veld-titel";
  titel.textContent = "Foto bij de taak (niet verplicht)";
  veld.append(titel);

  // Welke foto laten we zien? Een net gekozen foto, anders de bewaarde.
  const adres = formulier.fotoVoorafAdres || geldigeFotoLink(formulier.fotoVoorafPad);
  const heeftFoto = !!(formulier.fotoVoorafBestand || formulier.fotoVoorafPad);
  if (adres) {
    const foto = document.createElement("img");
    foto.className = "foto";
    foto.src = adres;
    foto.alt = "Foto bij de taak";
    veld.append(foto);
  } else if (heeftFoto) {
    const zonder = document.createElement("p");
    zonder.className = "details";
    zonder.textContent = "📷 Er is een foto. Die zie je als je weer bereik hebt.";
    veld.append(zonder);
  } else {
    const uitleg = document.createElement("p");
    uitleg.className = "details";
    uitleg.textContent = "Bijv. hoe het er nu uitziet, of waar het materiaal ligt.";
    veld.append(uitleg);
  }

  const fotoBlok = maakFotoKnop(heeftFoto ? "📷 Andere foto" : "📷 Foto toevoegen", kleineFoto => {
    formulier.fotoVoorafBestand = kleineFoto;
    formulier.fotoVoorafAdres = URL.createObjectURL(kleineFoto);
    formulier.fotoVoorafPad = "";   // nieuwe foto: nog niet verstuurd
    verversScherm();
  });
  veld.append(fotoBlok);

  // Is er een foto? Dan "Andere foto" en "Foto weghalen" naast elkaar, met de
  // privacy-tip eronder (die zit in fotoBlok, onder de knop).
  if (heeftFoto) {
    const rij = document.createElement("div");
    rij.className = "knoppen-rij foto-knoppen";
    rij.append(fotoBlok.querySelector(".knop-foto"), maakTweedeKnop("Foto weghalen", () => {
      Object.assign(formulier, geenTaakFoto());
      verversScherm();
    }));
    fotoBlok.prepend(rij);
  }
  return veld;
}

// Nieuwe taak zonder melding (knop "+ Nieuwe taak" onder Mijn taken en Alle taken).
// "terugScherm" = waar je na opslaan of annuleren weer uitkomt ("mijn" of "werkgroep").
// Een vrijwilliger krijgt een kleiner formulier (zie toonTaakFormulier):
// alleen een eigen werkgroep, en "Wie doet het?" met Ik (alvast gekozen) of
// Nog niemand.
function openNieuweTaak(terugScherm) {
  const mogelijk = werkgroepenVoorNieuweTaak();
  // Welke werkgroep alvast invullen?
  //  - vanuit Alle taken: de werkgroep die je daar bekijkt (als je die mag kiezen);
  //  - zit je als vrijwilliger in maar één werkgroep: die;
  //  - anders nog niets.
  let werkgroep = "";
  if (terugScherm === "werkgroep" && mogelijk.includes(gekozenWerkgroep)) werkgroep = gekozenWerkgroep;
  else if (!ingelogdeGebruiker.magAllesZien && mogelijk.length === 1) werkgroep = mogelijk[0];

  taakFormulier = {
    modus: "nieuw",
    melding: null,
    taak: null,
    terugScherm,
    titel: "",
    omschrijving: "",
    plek: "",
    werkgroep,
    projectId: null,   // null = geen project
    herhaling: "",     // "" = niet herhalen
    // Nieuwe taak staat standaard op Later (besluit eigenaar december 2026),
    // en dan zonder datum. Kies je Nu, dan komt er een datum (zie "Wanneer?"
    // in toonTaakFormulier).
    later: true,
    // Vrijwilliger: alvast op eigen naam ("Ik"). Bestuur: nog niemand.
    toegewezenAanId: ingelogdeGebruiker.magAllesZien ? "" : ingelogdeGebruiker.id,
    deadline: "",
    ...geenTaakFoto()
  };
  toonTaakFormulier();
  verversProjecten(taakFormulier);
}

// Nieuwe taak vanuit een melding (knop "Maak taak" of "+ Nog een taak"):
// alvast ingevuld. Bij een extra taak blijft de titel leeg, anders krijgen
// twee taken dezelfde naam.
function openTaakUitMelding(melding) {
  const isExtra = takenVanMelding(melding).length > 0;
  taakFormulier = {
    modus: "melding",
    melding: melding,
    taak: null,
    terugScherm: "meldingen",
    titel: isExtra ? "" : melding.tekst ? kortTekst(melding.tekst, 40) : "Gebrek bij " + melding.plek,
    omschrijving: melding.tekst,
    // Doet de plek niet meer mee? Dan moet je zelf een plek kiezen.
    plek: plekNummer[melding.plek] ? melding.plek : "",
    werkgroep: werkgroepBijPlek[melding.plek] || "",   // "" als er geen vaste werkgroep is
    projectId: null,
    herhaling: "",
    later: false,   // een gebrek uit een melding is Nu aan de beurt
    toegewezenAanId: "",
    deadline: datumOver(melding.gevaarlijk ? DAGEN_GEVAARLIJK : DAGEN_NORMAAL),
    ...geenTaakFoto()   // de foto van de melding staat er al bij
  };
  toonTaakFormulier();
  verversProjecten(taakFormulier);
}

// Bestaande taak wijzigen (knop "Wijzigen"): ingevuld met wat er nu staat
function openTaakWijzigen(taak) {
  taakFormulier = {
    modus: "wijzigen",
    melding: null,
    taak: taak,
    terugScherm: huidigScherm,
    titel: taak.titel,
    omschrijving: taak.omschrijving,
    plek: taak.plek || "",
    werkgroep: taak.werkgroep,
    projectId: taak.projectId || null,
    herhaling: taak.herhaling || "",
    later: !!taak.later,
    toegewezenAanId: taak.toegewezenAanId || "",
    toegewezenAan: taak.toegewezenAan,   // naam, voor als iemand niet meer in de lijst staat
    deadline: taak.deadline,
    ...geenTaakFoto(),
    fotoVoorafPad: taak.fotoVoorafPad || "",   // de foto die er nu bij staat
    vervalStap: false,   // true = het tekstvak "waarom vervalt de taak?" staat open
    vervalReden: ""
  };
  toonTaakFormulier();
  verversProjecten(taakFormulier);
}

// Het scherm met het taakformulier
function toonTaakFormulier() {
  if (!taakFormulier) { toonMijnTaken(); return; }   // geen formulier open: terug
  huidigScherm = "taak-formulier";
  const formulier = taakFormulier;
  document.getElementById("titel").textContent =
    formulier.modus === "wijzigen" ? "Taak " + taakNummer(formulier.taak) + " wijzigen" : "Taak maken";
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren();

  // De "voor"-foto, ter herinnering
  const voorFotoPad = formulier.melding ? formulier.melding.fotoPad
                    : formulier.taak ? formulier.taak.meldingFotoPad : "";
  const voorFoto = geldigeFotoLink(voorFotoPad);
  if (voorFoto) {
    inhoud.append(maakFotoMetLabel(voorFoto, "Foto bij melding", "Foto bij de melding"));
  }

  // Extra taak bij een melding: laten zien welke taken er al zijn
  const alGemaakt = formulier.melding ? takenVanMelding(formulier.melding) : [];
  if (alGemaakt.length > 0) {
    const uitleg = document.createElement("p");
    uitleg.textContent = "Bij melding " + meldingNummer(formulier.melding) + " hoort al: " +
      alGemaakt.map(t => taakNummer(t) + " " + t.titel + " (" + t.werkgroep + ")").join(", ") + ".";
    inhoud.append(uitleg);
  }

  inhoud.append(maakInvoerVeld("Titel", "tekst", formulier.titel,
    waarde => { formulier.titel = waarde; }));

  inhoud.append(maakInvoerVeld("Omschrijving", "lang", formulier.omschrijving,
    waarde => { formulier.omschrijving = waarde; }));

  // Foto bij de taak (niet verplicht). Niet bij een taak uit een melding:
  // daar staat de foto van de melding al bij.
  const uitMelding = formulier.modus === "melding" || (formulier.taak && formulier.taak.meldingFotoPad);
  if (!uitMelding) inhoud.append(maakTaakFotoVeld(formulier));

  // Bestuur en coördinator krijgen het hele formulier. Een vrijwilliger alleen
  // titel, omschrijving, plek, eigen werkgroep, "Wie doet het?" en datum
  // (de database controleert dat ook, zie 25_vrijwilliger_taak.sql).
  const isBestuur = ingelogdeGebruiker.magAllesZien;
  const werkgroepKeuzes = werkgroepenVoorNieuweTaak();

  // Waar is het? Is de werkgroep nog leeg, vul dan alvast de werkgroep bij die
  // plek in (alleen als je die werkgroep mag kiezen).
  inhoud.append(maakKeuzeVeld("Waar is het?", plekNamen, formulier.plek, plek => {
    formulier.plek = plek;
    if (!formulier.werkgroep && werkgroepKeuzes.includes(werkgroepBijPlek[plek])) {
      formulier.werkgroep = werkgroepBijPlek[plek];
    }
    verversScherm();
  }));

  inhoud.append(maakKeuzeVeld("Welke werkgroep?", werkgroepKeuzes, formulier.werkgroep, werkgroep => {
    formulier.werkgroep = werkgroep;
    verversScherm();   // de keuzelijst hieronder zet de leden van deze werkgroep bovenaan
  }));

  if (isBestuur) {
    // Bij welk project hoort de taak? (niet verplicht)
    inhoud.append(maakProjectVeld(formulier));

    // Komt de taak terug? Bij gereed melden zet de database de volgende keer klaar.
    const herhalingen = Object.keys(HERHALING_TEKST);
    inhoud.append(maakKeuzeVeld("Herhalen? (na gereed melden staat de volgende keer klaar)",
      herhalingen.map(soort => HERHALING_TEKST[soort]), HERHALING_TEKST[formulier.herhaling || ""],
      tekst => {
        formulier.herhaling = herhalingen.find(soort => HERHALING_TEKST[soort] === tekst);
        verversScherm();
      }));
  }

  if (!isBestuur) {
    // Vrijwilliger: doe je het zelf, of mag iemand uit de werkgroep het oppakken?
    const ikDoeHet = formulier.toegewezenAanId === ingelogdeGebruiker.id;
    inhoud.append(maakKeuzeVeld("Wie doet het?", ["Ik", "Nog niemand"], ikDoeHet ? "Ik" : "Nog niemand",
      keuze => {
        formulier.toegewezenAanId = keuze === "Ik" ? ingelogdeGebruiker.id : "";
        verversScherm();
      }));
  } else if (formulier.werkgroep) {
    // Bestuur: persoon kiezen kan pas als de werkgroep bekend is
    const veld = document.createElement("div");
    veld.className = "veld";
    veld.append(maakPersoonKeuzelijst("Wie gaat het doen? (niet verplicht)", formulier.werkgroep,
      formulier.toegewezenAanId, formulier.toegewezenAan,
      persoonId => { formulier.toegewezenAanId = persoonId; }));
    inhoud.append(veld);
  }

  // Nu aan de beurt, of Later als er tijd is? Voor iedereen die een taak maakt.
  inhoud.append(maakKeuzeVeld("Wanneer? (Nu = heeft prioriteit, Later = als er tijd is)", ["Nu", "Later"],
    formulier.later ? "Later" : "Nu", keuze => {
      formulier.later = keuze === "Later";
      // Nu heeft een datum nodig: vul alvast een datum in als die leeg is
      if (!formulier.later && !formulier.deadline) formulier.deadline = datumOver(DAGEN_NORMAAL);
      verversScherm();
    }));

  inhoud.append(maakInvoerVeld(formulier.later ? "Uiterlijk klaar op (niet verplicht)" : "Uiterlijk klaar op",
    "datum", formulier.deadline, waarde => { formulier.deadline = waarde; }));

  const fout = document.createElement("p");
  fout.id = "taak-fout";
  fout.className = "fout";
  fout.setAttribute("role", "alert");
  inhoud.append(fout);

  const knopTekst = formulier.modus === "wijzigen" ? "Wijzigingen opslaan" : "Taak aanmaken";
  const opslaan = maakHoofdKnop(knopTekst, slaTaakOp);
  opslaan.id = "knop-taak-opslaan";
  inhoud.append(opslaan);
  inhoud.append(maakTweedeKnop("Annuleren", () => {
    const terug = formulier.terugScherm;
    taakFormulier = null;
    toonScherm(terug);
  }));

  // Laten vervallen: apart, helemaal onderaan. Alleen bij een open taak.
  if (formulier.modus === "wijzigen" && formulier.taak.status === "open") {
    inhoud.append(maakVervalDeel(formulier));
  }

  markeerMenu(formulier.terugScherm);   // in het menu blijft het vorige scherm oplichten
}

// ===== PROJECT KIEZEN (in het taakformulier) =====
// Een taak hoort bij hooguit één project, bijvoorbeeld "Nieuw varkenshok"
// (database/19_projecten.sql). Keuzeknoppen: "Geen", de lopende projecten
// en "+ Nieuw project". Na een tik op "+ Nieuw project" verschijnt een
// tekstvak met de knop "Project toevoegen". Alleen bestuur en coördinator
// zien dit formulier; de database controleert dat ook.

const PROJECT_NAAM_MAX = 60;   // tekens; de database bewaakt dit ook

function maakProjectVeld(formulier) {
  // De lopende projecten. Hoort deze taak bij een afgerond project? Dan
  // staat dat er ook tussen, anders lijkt het alsof er geen project is.
  const keuzes = (lijsten.projecten || []).filter(p => p.actief);
  if (formulier.projectId && !keuzes.some(p => p.id === formulier.projectId)) {
    keuzes.push({ id: formulier.projectId, naam: projectNaam(formulier.projectId) + " (afgerond)" });
  }
  const gekozen = keuzes.find(p => p.id === formulier.projectId);

  // Een project kiezen. Het veld heeft een eigen naam (id), zodat
  // verversProjecten het kan vervangen.
  const veld = maakKeuzeVeld("Bij welk project? (niet verplicht)",
    ["Geen", ...keuzes.map(p => p.naam)],
    gekozen ? gekozen.naam : "Geen",
    naam => {
      const project = keuzes.find(p => p.naam === naam);
      formulier.projectId = project ? project.id : null;
      formulier.nieuwProjectOpen = false;
      verversScherm();
    });

  veld.id = "veld-project";

  // Knop "+ Nieuw project" achter de andere keuzes
  const nieuw = document.createElement("button");
  nieuw.textContent = "+ Nieuw project";
  nieuw.setAttribute("aria-pressed", !!formulier.nieuwProjectOpen);
  nieuw.addEventListener("click", () => {
    formulier.nieuwProjectOpen = !formulier.nieuwProjectOpen;
    verversScherm();
  });
  veld.querySelector(".kiezer").append(nieuw);

  // Het tekstvak voor de naam, alleen als "+ Nieuw project" open staat
  if (formulier.nieuwProjectOpen) {
    veld.append(maakInvoerVeld("Naam van het nieuwe project", "tekst", formulier.nieuwProjectNaam || "",
      waarde => { formulier.nieuwProjectNaam = waarde; }));
    veld.append(maakTweedeKnop("Project toevoegen", () => voegProjectToe(formulier)));
  }
  return veld;
}

// Haalt bij het openen van het taakformulier de projecten opnieuw op, op de
// achtergrond. Zo staat een project dat net is gemaakt (in het beheerscherm of
// op een ander toestel) er altijd bij. Alleen het veld met de projecten wordt
// vervangen; de rest van het formulier blijft staan, ook als je al typt.
// Lukt het niet (geen bereik), dan blijven de keuzes zoals ze waren.
async function verversProjecten(formulier) {
  if (!ingelogdeGebruiker.magAllesZien) return;   // een vrijwilliger kiest geen project
  const stopper = new AbortController();
  const wekker = setTimeout(() => stopper.abort(), WACHTTIJD_DATABASE);
  try {
    const antwoord = await database.from("projecten").select("id, naam, actief")
      .order("naam").abortSignal(stopper.signal);
    if (antwoord.error) throw antwoord.error;
    lijsten.projecten = antwoord.data.map(p => ({ id: p.id, naam: p.naam, actief: p.actief }));
    bewaarTakenOpToestel();
  } catch (fout) {
    console.warn("Projecten verversen mislukt:", fout);
    return;
  } finally {
    clearTimeout(wekker);
  }
  // Nog steeds hetzelfde formulier, en ben je geen nieuwe projectnaam aan het typen?
  const oudVeld = document.getElementById("veld-project");
  if (taakFormulier === formulier && oudVeld && !formulier.nieuwProjectOpen) {
    oudVeld.replaceWith(maakProjectVeld(formulier));
  }
}

// ➕ Nieuw project in de database, en meteen kiezen voor deze taak.
// "Ongedaan maken" haalt het project weer weg.
async function voegProjectToe(formulier) {
  const naam = (formulier.nieuwProjectNaam || "").trim();
  if (!naam) { toonMelding("Vul eerst de naam van het project in."); return; }
  if (naam.length > PROJECT_NAAM_MAX) {
    toonMelding("De naam is te lang (hooguit " + PROJECT_NAAM_MAX + " tekens). Maak hem korter.");
    return;
  }
  // Bestaat er al een project met deze naam (ook met andere hoofdletters)?
  const bestaand = (lijsten.projecten || []).find(p => p.naam.trim().toLowerCase() === naam.toLowerCase());
  if (bestaand && bestaand.actief) {
    formulier.projectId = bestaand.id;
    formulier.nieuwProjectOpen = false;
    formulier.nieuwProjectNaam = "";
    verversScherm();
    toonMelding("Dit project bestaat al. Het is nu gekozen.");
    return;
  }
  if (bestaand) {
    toonMelding("Er is al een afgerond project met deze naam. Kies een andere naam.");
    return;
  }

  // insert = nieuwe rij; select(...).single() = stuur het nieuwe project terug
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("projecten").insert({ naam }).select("id, naam, actief").single().abortSignal(signaal));
  if (!antwoord.gelukt) return;   // de melding onderaan zegt wat er mis is

  const project = antwoord.data;
  if (!lijsten.projecten) lijsten.projecten = [];
  lijsten.projecten.push(project);
  lijsten.projecten.sort((a, b) => a.naam.localeCompare(b.naam, "nl"));
  formulier.projectId = project.id;
  formulier.nieuwProjectOpen = false;
  formulier.nieuwProjectNaam = "";
  bewaarTakenOpToestel();
  if (huidigScherm === "taak-formulier") verversScherm();
  toonMelding("Project " + project.naam + " toegevoegd", () => verwijderProject(project, formulier));
}

// Haalt een project weg dat net is toegevoegd (alleen voor "Ongedaan maken").
// Dat kan alleen zolang er nog geen taak aan hangt.
async function verwijderProject(project, formulier) {
  if (taken.some(taak => taak.projectId === project.id)) {
    toonMelding("Er hangt al een taak aan dit project. Het blijft staan.");
    return;
  }
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("projecten").delete().eq("id", project.id).select("id").abortSignal(signaal));
  if (!antwoord.gelukt) return;
  if (antwoord.data.length === 0) {
    toonMelding("Dit project kon niet worden weggehaald. Ververs het scherm.");
    return;
  }
  lijsten.projecten = lijsten.projecten.filter(p => p.id !== project.id);
  if (formulier.projectId === project.id) formulier.projectId = null;
  bewaarTakenOpToestel();
  if (huidigScherm === "taak-formulier") verversScherm();
  toonMelding("Project weggehaald");
}

// ===== LATEN VERVALLEN =====
// Een taak die niet meer nodig is, wordt niet weggegooid maar krijgt de
// status "vervallen" (database/15_vervallen.sql). Alleen bestuur en
// coördinator kunnen een taak laten vervallen; iedereen die de taak mag
// bewerken kan hem weer openen. Vervallen taken staan onderaan "Alle taken".

let vervallenOpen = false;   // staat het kopje "Vervallen" open?

// Onderaan het taakformulier: knop, en na een tik het tekstvak voor de reden
function maakVervalDeel(formulier) {
  const deel = document.createElement("div");
  if (!formulier.vervalStap) {
    const knop = maakTweedeKnop("Laten vervallen", () => {
      formulier.vervalStap = true;
      toonTaakFormulier();
    });
    knop.classList.add("knop-stoppen");   // zelfde rode stijl als "Laten stoppen"
    deel.append(knop);
    return deel;
  }
  // De reden is verplicht (later-lijst 42, besluit eigenaar december 2026):
  // de werkgroep ziet hem op het kaartje onder "Vervallen". Alleen in de app
  // gecontroleerd; de database staat een lege reden nog toe.
  const veld = maakInvoerVeld("Waarom vervalt de taak?", "lang", formulier.vervalReden,
    waarde => { formulier.vervalReden = waarde; });
  veld.classList.add("opmerking-veld");
  veld.querySelector("textarea").maxLength = OPMERKING_MAX;
  veld.querySelector("textarea").placeholder = "Bijv. het hek wordt in het voorjaar vervangen";
  deel.append(veld);
  const fout = document.createElement("p");
  fout.className = "fout";
  fout.setAttribute("role", "alert");
  deel.append(fout);
  const doe = maakHoofdKnop("Laten vervallen", () => {
    if (!formulier.vervalReden.trim()) {
      fout.textContent = "Schrijf kort op waarom de taak vervalt.";
      return;
    }
    laatTaakVervallen(formulier.taak, formulier.vervalReden.trim());
  });
  doe.classList.add("knop-vervallen");
  deel.append(doe);
  deel.append(maakTweedeKnop("Toch niet", () => {
    formulier.vervalStap = false;
    toonTaakFormulier();
  }));
  return deel;
}

// ✕ Laten vervallen, met "Ongedaan maken"
async function laatTaakVervallen(taak, reden) {
  const antwoord = await stuurNaarDatabase(signaal =>
    database.rpc("taak_laten_vervallen", { taak_id: taak.id, reden: reden || null }).abortSignal(signaal));
  if (!antwoord.gelukt) return;   // formulier blijft staan; de melding zegt wat er mis is
  const meldingId = antwoord.data;   // losgekoppelde melding (of niets)

  if (taakFormulier && taakFormulier.taak === taak) {
    huidigScherm = taakFormulier.terugScherm;
    taakFormulier = null;
  }
  await haalTakenOp();   // alles opnieuw, ook de melding die weer op "Nieuw" staat
  verversScherm();
  // Heeft de melding nog andere taken, dan staat hij niet op Nieuw
  const melding = meldingen.find(m => m.id === meldingId);
  const weerNieuw = melding && meldingStatus(melding) === "Nieuw";
  toonMelding(weerNieuw ? "Taak vervallen. De melding staat weer op Nieuw." : "Taak vervallen",
              () => zetVervallenTaakTerug(taak, meldingId));
}

// ↺ Weer openen (ook "Ongedaan maken" na laten vervallen).
// meldingId (niet verplicht): die melding weer aan de taak koppelen.
async function zetVervallenTaakTerug(taak, meldingId = null) {
  const reden = taak.opmerking;   // onthouden voor "Ongedaan maken"
  if (!await vraagDatabase("taak_vervallen_terug", { taak_id: taak.id, melding_id: meldingId })) return;
  await haalTakenOp();
  verversScherm();
  // Alleen bestuur en coördinator kunnen hem daarna weer laten vervallen
  toonMelding("Taak staat weer open",
    ingelogdeGebruiker.magAllesZien ? () => laatTaakVervallen(taak, reden) : null);
}

// Onderaan "Alle taken": de vervallen taken, dichtgeklapt
function maakVervallenDeel(vervallen, maakKaart = maakTaakKaart) {
  return maakDichtgeklaptDeel("Vervallen", vervallen, vervallenOpen, "vervallenOp", () => {
    vervallenOpen = !vervallenOpen;
  }, maakKaart);
}

// Een knop "▸ Naam (aantal)" met daaronder (als hij open staat) de kaartjes,
// nieuwste eerst. Gebruikt voor "Later", "Gereed" en "Vervallen".
//   naam      = tekst op de knop
//   lijst     = de taken in dit deel
//   isOpen    = staat het deel nu open?
//   datumVeld = op welke datum we sorteren (bijv. "gereedOp"); null = op
//               "uiterlijk klaar op", vroegste eerst (voor Later)
//   wissel    = zet open/dicht om (daarna tekenen we het scherm opnieuw)
//   maakKaart = welk kaartje (Alle taken: klein, zie maakKaartVoorAlleTaken)
// Ben je aan het zoeken, dan staat het deel altijd open (met een kopje in
// plaats van een knop): wat je zoekt, wil je meteen zien.
function maakDichtgeklaptDeel(naam, lijst, isOpen, datumVeld, wissel, maakKaart = maakTaakKaart) {
  const deel = document.createElement("section");
  if (lijst.length === 0) return deel;
  if (isAanHetZoeken(zoekTaken)) {
    const kop = document.createElement("h2");
    kop.className = "deel-kop";
    kop.textContent = naam + " (" + lijst.length + ")";
    deel.append(kop);
    isOpen = true;
  } else {
    const knop = maakTweedeKnop((isOpen ? "▾ " : "▸ ") + naam + " (" + lijst.length + ")", () => {
      wissel();
      verversScherm();
    });
    knop.setAttribute("aria-expanded", isOpen);
    deel.append(knop);
  }
  if (isOpen) {
    if (datumVeld) lijst.sort((a, b) => (b[datumVeld] || "").localeCompare(a[datumVeld] || ""));   // nieuwste eerst
    else lijst.sort(sorteerTaken);   // geen datumVeld (Later): zoals de open taken
    lijst.forEach(taak => deel.append(maakKaart(taak)));
  }
  return deel;
}

// Controleert het formulier en maakt of wijzigt de taak
async function slaTaakOp() {
  const formulier = taakFormulier;
  const fout = document.getElementById("taak-fout");
  if (!formulier.titel.trim()) { fout.textContent = "Geef de taak een titel."; return; }
  if (!formulier.plek)         { fout.textContent = "Kies waar het is."; return; }
  if (!formulier.werkgroep)    { fout.textContent = "Kies een werkgroep."; return; }
  // Een datum is verplicht bij Nu; bij Later mag hij leeg blijven
  if (!formulier.deadline && !formulier.later) { fout.textContent = "Kies een datum, of kies Later."; return; }

  // De ingevulde waarden, netjes bij elkaar (zoals de app ze kent: met namen)
  const waarden = {
    titel: formulier.titel.trim(),
    omschrijving: formulier.omschrijving,
    plek: formulier.plek,
    werkgroep: formulier.werkgroep,
    projectId: formulier.projectId,
    herhaling: formulier.herhaling || "",
    later: !!formulier.later,
    toegewezenAanId: formulier.toegewezenAanId,
    // De naam erbij. Een vrijwilliger heeft geen lijst met personen; die kan
    // alleen zichzelf kiezen.
    toegewezenAan: formulier.toegewezenAanId === ingelogdeGebruiker.id ? mijnToewijsNaam
      : naamVanPersoon(formulier.toegewezenAanId) || formulier.toegewezenAan || "",
    deadline: formulier.deadline
  };

  // De knop uitzetten, zodat een tweede tik niet twee taken maakt
  const knop = document.getElementById("knop-taak-opslaan");
  if (knop) knop.disabled = true;

  // Een nieuwe foto bij de taak eerst naar de fotomap. Is hij bij een eerdere
  // poging al verstuurd, dan niet nog eens (fotoVoorafPad is dan al gevuld).
  if (formulier.fotoVoorafBestand && !formulier.fotoVoorafPad) {
    const pad = await stuurFotoNaarDatabase(formulier.fotoVoorafBestand,
      "De taak is niet opgeslagen. Je hoeft niets opnieuw in te vullen.");
    if (!pad) {
      if (knop) knop.disabled = false;
      return;
    }
    formulier.fotoVoorafPad = pad;
    // De foto staat al op deze telefoon; die laten we meteen zien
    fotoLinks[pad] = { adres: formulier.fotoVoorafAdres, geldigTot: Date.now() + FOTO_LINK_GELDIG };
  }
  waarden.fotoVoorafPad = formulier.fotoVoorafPad || "";

  // Wijzigen of nieuw. Mislukt het, dan blijft het formulier staan met alles
  // wat je had ingevuld (de melding onderaan zegt wat er mis is).
  let gelukt;
  if (formulier.modus === "wijzigen")      gelukt = await wijzigTaak(formulier.taak, waarden);
  else if (formulier.modus === "melding")  gelukt = await maakTaakUitMelding(waarden, formulier.melding);
  else                                     gelukt = await maakTaak(waarden);
  if (!gelukt) {
    if (knop) knop.disabled = false;
    return;
  }

  // Gelukt: terug naar het vorige scherm. "Alle taken" toont één werkgroep
  // tegelijk; zet die op de werkgroep van deze taak, zodat je hem daar meteen
  // ziet. Ook als je vanuit Mijn taken begon (anders lijkt de taak weg).
  // Bekijkt het bestuur "Alles", dan blijft dat zo.
  taakFormulier = null;
  // ("Mijn werkgroepen" blijft ook staan: een vrijwilliger maakt alleen
  // taken voor een eigen werkgroep, die zie je daar dus.)
  if (gekozenWerkgroep !== "Alles" && gekozenWerkgroep !== "Mijn") {
    gekozenWerkgroep = waarden.werkgroep;
  }
  // Een taak voor Later staat onder "Later (N)": klap dat open, anders lijkt
  // de taak weg
  if (waarden.later) laterOpen = true;
  huidigScherm = formulier.terugScherm;
  takenGewijzigd();
}

// Zet de waarden van een taak om naar een rij zoals de database die wil:
// met nummers in plaats van namen, en leeg = null.
function taakNaarRij(waarden) {
  return {
    titel: waarden.titel,
    omschrijving: waarden.omschrijving.trim() || null,
    plek: plekNummer[waarden.plek],
    werkgroep: werkgroepNummer[waarden.werkgroep],
    project: waarden.projectId || null,
    herhaling: waarden.herhaling || null,   // null = niet herhalen
    later: !!waarden.later,                 // true = Later, false = Nu (27_later.sql)
    toegewezen_aan: waarden.toegewezenAanId || null,
    deadline: waarden.deadline || null,
    foto_vooraf: waarden.fotoVoorafPad || null   // foto bij de taak; null = geen
  };
}

// ➕ Nieuwe taak in de database. "Ongedaan maken" verwijdert hem weer.
// De database vult zelf in wie de taak maakt (aangemaakt_door) en wanneer.
// Een vrijwilliger kan "Ongedaan maken" ook: de database staat toe dat je
// je eigen taak binnen 10 minuten weghaalt (25_vrijwilliger_taak.sql).
// Geeft true als het gelukt is.
async function maakTaak(waarden) {
  // insert = nieuwe rij toevoegen; select("id") = stuur het nieuwe nummer terug
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("taken").insert(taakNaarRij(waarden)).select("id").single().abortSignal(signaal));
  if (!antwoord.gelukt) return false;

  const taak = {
    id: antwoord.data.id,   // het nummer dat de database heeft gegeven
    ...waarden,
    aangemaaktDoor: mijnToewijsNaam,
    status: "open",
    gereedGemeldDoor: "",
    fotoPad: "",
    meldingFotoPad: ""   // niet uit een melding
  };
  taken.push(taak);
  // Een vrijwilliger die "Nog niemand" koos, ziet de taak niet onder Mijn taken
  const tekst = ingelogdeGebruiker.magAllesZien || isMijnTaak(taak)
    ? "Taak " + taakNummer(taak) + " aangemaakt"
    : "Taak " + taakNummer(taak) + " aangemaakt. Je vindt hem onder Alle taken.";
  toonMelding(tekst, () => verwijderTaak(taak));
  return true;
}

// Haalt een taak weg die net is aangemaakt (alleen voor "Ongedaan maken")
// Geeft true als het gelukt is.
async function verwijderTaak(taak) {
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("taken").delete().eq("id", taak.id).select("id").abortSignal(signaal));
  if (!antwoord.gelukt) return false;
  if (antwoord.data.length === 0) {
    // Niets verwijderd: de taak bestond al niet meer, of je mocht het niet
    toonMelding("Deze taak kon niet worden weggehaald. Ververs het scherm.");
    return false;
  }
  taken.splice(taken.indexOf(taak), 1);
  takenGewijzigd();
  toonMelding("Taak weggehaald");
  return true;
}

// 📋 "Maak taak" en "+ Nog een taak" bij een melding: taak maken én koppelen,
// in één keer, via de vaste actie taak_uit_melding (database/35_meer_taken.sql).
// "Ongedaan maken" verwijdert de taak; was het de enige, dan staat de melding
// weer op "Nieuw".
// Geeft true als het gelukt is.
async function maakTaakUitMelding(waarden, melding) {
  const rij = taakNaarRij(waarden);
  const antwoord = await stuurNaarDatabase(signaal =>
    database.rpc("taak_uit_melding", {
      melding_id: melding.id,
      titel: rij.titel,
      omschrijving: rij.omschrijving,
      plek: rij.plek,
      werkgroep: rij.werkgroep,
      persoon: rij.toegewezen_aan,
      deadline: rij.deadline,
      // Hoeveel taken zie ik nu? Klopt dat niet meer (een ander bestuurslid was
      // net eerder), dan weigert de database.
      al_gemaakt: takenVanMelding(melding).length
    }).abortSignal(signaal));
  if (!antwoord.gelukt) return false;

  // Project, herhaling en Later gaan niet mee in de vaste actie; die zetten we
  // er meteen achteraan. Lukt dat niet, dan bestaat de taak wel, maar zonder
  // (en op Nu).
  let projectId = waarden.projectId;
  let herhaling = waarden.herhaling;
  let later = waarden.later;
  if (projectId || herhaling || later) {
    const erbij = await stuurNaarDatabase(signaal =>
      database.from("taken").update({ project: projectId || null, herhaling: herhaling || null, later: !!later })
        .eq("id", antwoord.data).select("id").abortSignal(signaal));
    if (!erbij.gelukt || erbij.data.length === 0) { projectId = null; herhaling = ""; later = false; }
  }

  const taak = {
    id: antwoord.data,   // het nummer van de nieuwe taak
    ...waarden,
    projectId,
    herhaling,
    later,
    status: "open",
    gereedGemeldDoor: "",
    fotoPad: "",
    meldingId: melding.id,
    meldingFotoPad: melding.fotoPad,
    meldingTekst: melding.tekst,
    meldingDoor: melding.gemeldDoor
  };
  taken.push(taak);
  werkMeldingStatusBij(melding);
  // De melding staat nu onder "Taak loopt": klap dat open, anders lijkt hij weg
  meldingGroepOpen["Taak loopt"] = true;
  const tekst = (waarden.projectId && !projectId) || (waarden.herhaling && !herhaling) || (waarden.later && !later)
    ? "Taak " + taakNummer(taak) + " gemaakt, maar zonder project, herhaling of Later. Kies die via Wijzigen."
    : "Taak " + taakNummer(taak) + " gemaakt van de melding";
  toonMelding(tekst, async () => {
    if (await verwijderTaak(taak)) {
      werkMeldingStatusBij(melding);
      takenGewijzigd();
    }
  });
  return true;
}

// ✏ Bestaande taak wijzigen. "Ongedaan maken" zet de oude waarden terug.
// Geeft true als het gelukt is.
async function wijzigTaak(taak, waarden) {
  const oud = {   // hoe de taak was, voor "Ongedaan maken"
    titel: taak.titel,
    omschrijving: taak.omschrijving,
    plek: taak.plek,
    werkgroep: taak.werkgroep,
    projectId: taak.projectId || null,
    herhaling: taak.herhaling || "",
    later: !!taak.later,
    toegewezenAanId: taak.toegewezenAanId || "",
    toegewezenAan: taak.toegewezenAan,
    deadline: taak.deadline,
    fotoVoorafPad: taak.fotoVoorafPad || ""   // de oude foto staat nog in de fotomap
  };
  // update = rij aanpassen; eq("id", …) = alleen de rij met dit nummer
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("taken").update(taakNaarRij(waarden)).eq("id", taak.id).select("id").abortSignal(signaal));
  if (!antwoord.gelukt) return false;
  if (antwoord.data.length === 0) {
    // Niets gewijzigd: de taak bestaat niet meer, of je mag hem niet wijzigen
    toonMelding("Deze taak kon niet worden gewijzigd. Misschien is hij weggehaald. Ververs het scherm.");
    return false;
  }
  Object.assign(taak, waarden);
  toonMelding("Taak gewijzigd", async () => {
    if (await wijzigTaak(taak, oud)) takenGewijzigd();
  });
  return true;
}

// ===== TAKEN UIT DE DATABASE =====
// De database bewaart plek, werkgroep en persoon als nummers die naar een
// andere tabel wijzen. De app werkt met namen ("Weides", "Klussen", "Piet").
// haalTakenOp vraagt de taken op en zet de nummers om in namen.
//
// Slecht bereik: na elke keer ophalen bewaren we de lijst op de telefoon.
// Lukt ophalen niet, dan laten we de bewaarde lijst zien, met de tijd erbij.

// Hoe lang we op de database wachten (in milliseconden: 8000 = 8 seconden)
const WACHTTIJD_DATABASE = 8000;

// Wat er boven de takenlijst staat als we de bewaarde lijst laten zien
// ("" = niets, alles is net opgehaald)
let takenUitleg = "";

async function haalTakenOp() {
  try {
    const antwoord = await vraagTakenOpBijDatabase();
    taken.splice(0, taken.length, ...antwoord.taken);   // lijst leegmaken en vullen
    mijnToewijsNaam = antwoord.mijnNaam;
    personen = antwoord.personen;
    lijsten = antwoord.lijsten;
    zetLijsten(lijsten);
    meldingen.splice(0, meldingen.length, ...antwoord.meldingen);
    takenUitleg = "";
    bewaarTakenOpToestel();
    await haalFotoLinksOp();   // tijdelijke links voor de foto's na afloop
  } catch (fout) {
    console.warn("Taken ophalen mislukt:", fout);
    const bewaard = leesOpslag(OPSLAG_TAKEN);
    if (bewaard && bewaard.gebruikerId === ingelogdeGebruiker.id) {
      taken.splice(0, taken.length, ...bewaard.taken);
      mijnToewijsNaam = bewaard.mijnNaam;
      personen = bewaard.personen || [];
      lijsten = bewaard.lijsten || lijsten;
      zetLijsten(lijsten);
      meldingen.splice(0, meldingen.length, ...(bewaard.meldingen || []));
      takenUitleg = "Geen verbinding. Je ziet de lijst van " + leesbareTijd(bewaard.tijd) + ".";
    } else {
      taken.splice(0, taken.length);
      takenUitleg = "Geen verbinding. De taken konden niet worden geladen. " +
                    "Open de app opnieuw als je bereik hebt.";
    }
  }
}

// Bewaart de takenlijst op de telefoon, voor als er straks geen bereik is
function bewaarTakenOpToestel() {
  schrijfOpslag(OPSLAG_TAKEN, {
    gebruikerId: ingelogdeGebruiker.id,   // zodat iemand anders ze nooit ziet
    tijd: Date.now(),
    mijnNaam: mijnToewijsNaam,
    taken: taken,
    personen: personen,   // alleen gevuld voor bestuur en coördinator
    lijsten: lijsten,     // werkgroepen en plekken
    meldingen: meldingen  // zonder foto's: alleen waar de foto staat
  });
}

// Werkgroepen, plekken en projecten zoals laatst opgehaald (met hun nummers)
let lijsten = { werkgroepen: [], plekken: [], projecten: [] };

// Naam van een project bij zijn nummer (ook van een afgerond project)
function projectNaam(id) {
  const project = (lijsten.projecten || []).find(p => p.id === id);
  return project ? project.naam : "Onbekend project";
}

// Haalt de taken opnieuw op en tekent het scherm opnieuw, als je nog op
// hetzelfde scherm bent. Gebruikt bij een tik op "Mijn taken" of "Alle taken".
async function ververs(scherm) {
  await haalTakenOp();
  if (huidigScherm === scherm) verversScherm();
}

// Zet werkgroepen en plekken uit de database in de lijsten die de schermen gebruiken
function zetLijsten(lijsten) {
  alleWerkgroepen = lijsten.werkgroepen.map(w => w.naam);
  werkgroepNummer = {};
  lijsten.werkgroepen.forEach(w => { werkgroepNummer[w.naam] = w.id; });

  // Alleen plekken die meedoen worden knoppen. De namen van alle plekken
  // (ook oude) zijn nodig om oude meldingen te kunnen laten zien.
  const actievePlekken = lijsten.plekken.filter(p => p.actief !== false);
  plekNamen = actievePlekken.map(p => p.naam);
  plekNummer = {};
  plekNaamVan = {};
  werkgroepBijPlek = {};
  lijsten.plekken.forEach(p => { plekNaamVan[p.id] = p.naam; });
  actievePlekken.forEach(p => {
    plekNummer[p.naam] = p.id;
    // Alleen een werkgroep die meedoet alvast invullen (een uitgezette kun je niet kiezen)
    if (p.werkgroep && werkgroepNummer[p.werkgroep]) werkgroepBijPlek[p.naam] = p.werkgroep;
  });
}

// Opzoektabel: nummer van een plek → naam (ook van plekken die niet meer meedoen)
let plekNaamVan = {};

// Het echte werk: zeven vragen aan de database (acht voor bestuur), voor taken,
// meldingen, namen, werkgroepen, plekken en projecten.
// De database geeft alleen de taken die jij mag zien (regels in 03_rechten.sql).
async function vraagTakenOpBijDatabase() {
  // Stopt het wachten na WACHTTIJD_DATABASE, zodat de app niet blijft hangen
  const stopper = new AbortController();
  const wekker = setTimeout(() => stopper.abort(), WACHTTIJD_DATABASE);
  try {
    // 1. De taken. "plekken(naam)" en "werkgroepen(naam)" halen meteen de
    //    naam op uit de tabel waar het nummer naar wijst.
    const takenVraag = database
      .from("taken")
      .select("id, titel, omschrijving, deadline, status, toegewezen_aan, gereed_gemeld_door, gereed_gemeld_op, foto_na_afloop, " +
              "opmerking, opmerking_door, vervallen_door, vervallen_op, project, herhaling, later, aangemaakt_door, " +
              "foto_vooraf, " +
              "plek_naam:plekken(naam), werkgroep_naam:werkgroepen(naam)")
      .abortSignal(stopper.signal);

    // 2. De namen van alle gebruikers ("Piet", of "Piet P." bij een dubbele voornaam).
    //    Ook van wie gestopt is: die naam blijft bij oude taken staan.
    const namenVraag = database
      .from("gebruikers_weergave")
      .select("id, naam, actief")
      .abortSignal(stopper.signal);

    // 3. Alleen voor bestuur en coördinator: wie zit in welke werkgroep
    //    (voor de keuzelijst bij toewijzen). Anderen: een lege lijst.
    const ledenVraag = ingelogdeGebruiker.magAllesZien
      ? database.from("lidmaatschappen").select("gebruiker, werkgroepen(naam)").abortSignal(stopper.signal)
      : Promise.resolve({ data: [], error: null });

    // 4. De werkgroepen die meedoen (actief), in de volgorde uit het beheerscherm
    //    (zonder volgorde: achteraan, op nummer)
    const werkgroepenVraag = database
      .from("werkgroepen")
      .select("id, naam")
      .eq("actief", true)
      .order("volgorde", { nullsFirst: false })
      .order("id")
      .abortSignal(stopper.signal);

    // 5. Alle plekken, in de volgorde van de knoppen, met de werkgroep die
    //    er meestal bij hoort. Ook plekken die niet meer meedoen (actief =
    //    false): die worden geen knop, maar oude meldingen hebben hun naam nodig.
    const plekkenVraag = database
      .from("plekken")
      .select("id, naam, volgorde, actief, werkgroep:werkgroepen(naam)")
      .order("volgorde")
      .abortSignal(stopper.signal);

    // 6. Meldingen, met hun status. Vrijwilligers: alleen hun eigen.
    let meldingenVraag = database
      .from("meldingen_met_status")
      .select("id, plek, foto, toelichting, gevaarlijk, gemeld_door, gemeld_op, " +
              "geen_actie_reden, geen_actie_door, status, aantal_taken, aantal_gereed");
    if (!ingelogdeGebruiker.magAllesZien) {
      meldingenVraag = meldingenVraag.eq("gemeld_door", ingelogdeGebruiker.id);
    }
    meldingenVraag = meldingenVraag.abortSignal(stopper.signal);

    // 7. Alle projecten (ook afgeronde: oude taken hebben hun naam nodig),
    //    op alfabet. Zie database/19_projecten.sql.
    const projectenVraag = database
      .from("projecten")
      .select("id, naam, actief")
      .order("naam")
      .abortSignal(stopper.signal);

    // 8. Welke taak komt uit welke melding (één regel per taak), met wat het
    //    kaartje van de taak over de melding laat zien. Zie 35_meer_taken.sql.
    const koppelVraag = database
      .from("taken_met_melding")
      .select("taak, melding, foto, toelichting, gemeld_door")
      .abortSignal(stopper.signal);

    // Alle vragen tegelijk versturen, en wachten tot ze allemaal klaar zijn
    const antwoorden = await Promise.all(
      [takenVraag, namenVraag, ledenVraag, werkgroepenVraag, plekkenVraag, meldingenVraag, projectenVraag, koppelVraag]);
    for (const antwoord of antwoorden) {
      if (antwoord.error) throw antwoord.error;
    }
    const [takenAntwoord, namenAntwoord, ledenAntwoord, werkgroepenAntwoord, plekkenAntwoord,
           meldingenAntwoord, projectenAntwoord, koppelAntwoord] = antwoorden;

    // Werkgroepen, plekken en projecten, in een eenvoudige vorm
    const lijsten = {
      projecten: projectenAntwoord.data.map(p => ({ id: p.id, naam: p.naam, actief: p.actief })),
      werkgroepen: werkgroepenAntwoord.data.map(w => ({ id: w.id, naam: w.naam })),
      plekken: plekkenAntwoord.data.map(p => ({
        id: p.id,
        naam: p.naam,
        actief: p.actief,
        werkgroep: p.werkgroep ? p.werkgroep.naam : ""   // "" bij bijv. "Overig"
      }))
    };
    const plekNaam = {};
    lijsten.plekken.forEach(p => { plekNaam[p.id] = p.naam; });

    // Opzoeklijst: nummer van een gebruiker → naam
    const naamVan = {};
    namenAntwoord.data.forEach(persoon => { naamVan[persoon.id] = persoon.naam; });

    // De lijst personen voor de keuzelijst: alleen wie actief is, op alfabet
    const nieuwePersonen = ingelogdeGebruiker.magAllesZien
      ? namenAntwoord.data
          .filter(persoon => persoon.actief)
          .map(persoon => ({
            id: persoon.id,
            naam: persoon.naam,
            werkgroepen: ledenAntwoord.data
              .filter(lid => lid.gebruiker === persoon.id)
              .map(lid => lid.werkgroepen.naam)
          }))
          .sort((a, b) => a.naam.localeCompare(b.naam, "nl"))
      : [];

    // Opzoeklijst: nummer van een taak → de melding waar hij uit komt
    const meldingBijTaak = {};
    koppelAntwoord.data.forEach(rij => { meldingBijTaak[rij.taak] = rij; });

    // Elke rij uit de database omzetten naar een taak zoals de app die kent
    const nieuweTaken = takenAntwoord.data.map(rij => {
      const melding = meldingBijTaak[rij.id];   // de melding waar de taak uit komt (als die er is)
      return {
        id: rij.id,
        titel: rij.titel,
        omschrijving: rij.omschrijving || "",
        plek: rij.plek_naam.naam,
        werkgroep: rij.werkgroep_naam.naam,
        projectId: rij.project || null,                     // nummer van het project (null = geen)
        herhaling: rij.herhaling || "",                     // "" = niet herhalen (zie HERHALING_TEKST)
        later: !!rij.later,                                 // true = Later (als er tijd is), false = Nu
        toegewezenAanId: rij.toegewezen_aan || "",          // nummer, om te vergelijken
        toegewezenAan: naamVan[rij.toegewezen_aan] || "",   // naam, om te laten zien
        deadline: rij.deadline || "",
        aangemaaktDoor: naamVan[rij.aangemaakt_door] || "",   // wie de taak heeft gemaakt
        status: rij.status,
        gereedGemeldDoor: naamVan[rij.gereed_gemeld_door] || "",
        gereedOp: rij.gereed_gemeld_op || "",                       // wanneer gereed gemeld (voor de volgorde)
        vervallenDoor: naamVan[rij.vervallen_door] || "",          // bij status "vervallen"
        vervallenOp: rij.vervallen_op || "",
        opmerking: rij.opmerking || "",                          // opmerking na afloop
        opmerkingDoor: naamVan[rij.opmerking_door] || "",
        fotoPad: rij.foto_na_afloop || "",   // waar de foto na afloop in de fotomap staat
        fotoVoorafPad: rij.foto_vooraf || "",   // foto bij de taak (bij aanmaken), "" = geen
        // Van de melding (leeg als de taak niet uit een melding komt):
        meldingId: melding ? melding.melding : null,             // nummer van de melding (voor "M45")
        meldingFotoPad: melding ? melding.foto : "",
        meldingTekst: melding ? melding.toelichting || "" : "",
        meldingDoor: melding && !ingelogdeGebruiker.isExtern   // externen zien niet wie het meldde
          ? naamVan[melding.gemeld_door] || "" : ""
      };
    });

    // Mijn eigen naam zoals de app hem laat zien (bijv. "Piet P.")
    const mijnNaam = naamVan[ingelogdeGebruiker.id] || ingelogdeGebruiker.naam;
    // Elke melding omzetten naar de vorm die de app kent
    const nieuweMeldingen = meldingenAntwoord.data.map(rij => ({
      id: rij.id,
      plek: plekNaam[rij.plek] || "Onbekende plek",
      fotoPad: rij.foto,                 // waar de foto in de fotomap staat
      tekst: rij.toelichting || "",
      gevaarlijk: rij.gevaarlijk,
      gemeldDoorId: rij.gemeld_door,
      gemeldDoor: naamVan[rij.gemeld_door] || "",
      datum: rij.gemeld_op,              // datum en tijd, bijv. "2026-11-15T10:32:00+00:00"
      aantalTaken: rij.aantal_taken || 0,     // hoeveel taken eruit zijn gemaakt (hooguit 3)
      aantalGereed: rij.aantal_gereed || 0,   // en hoeveel daarvan gereed zijn
      status: rij.status,
      geenActieReden: rij.geen_actie_reden || "",
      geenActieDoor: naamVan[rij.geen_actie_door] || ""
    }));

    return { taken: nieuweTaken, mijnNaam, personen: nieuwePersonen, lijsten, meldingen: nieuweMeldingen };
  } finally {
    clearTimeout(wekker);   // wekker uitzetten, ook als er iets misging
  }
}

// Zet een tijdstip om in "14:32" (vandaag) of "di 14 okt 14:32" (eerder)
function leesbareTijd(tijd) {
  const datum = new Date(tijd);
  const uur = datum.toLocaleTimeString("nl-NL", { hour: "2-digit", minute: "2-digit" });
  if (datum.toDateString() === new Date().toDateString()) return uur;
  return datum.toLocaleDateString("nl-NL", { weekday: "short", day: "numeric", month: "short" }) + " " + uur;
}

// ===== MELDING ONDERAAN =====
let meldingTimer = null;      // de "wekker" die de melding weer verbergt
let ongedaanActie = null;     // wat er gebeurt bij "Ongedaan maken"

// Zonder actieBijOngedaan (bijv. "Even geduld…" of een fout) is er geen knop.
function toonMelding(tekst, actieBijOngedaan) {
  document.getElementById("melding-tekst").textContent = tekst;
  ongedaanActie = actieBijOngedaan || null;
  document.getElementById("knop-ongedaan").hidden = !actieBijOngedaan;
  document.getElementById("melding").hidden = false;
  clearTimeout(meldingTimer);                              // oude wekker uitzetten
  meldingTimer = setTimeout(verbergMelding, MELDING_DUUR); // nieuwe wekker zetten
}

function verbergMelding() {
  document.getElementById("melding").hidden = true;
  ongedaanActie = null;
}

document.getElementById("knop-ongedaan").addEventListener("click", () => {
  if (ongedaanActie) ongedaanActie();
  verbergMelding();
});

// ===== SCHERMEN =====

let huidigScherm = "mijn";   // onthoudt welk scherm open is

// Sommige knoppen blijven bij het scrollen net ONDER de kopbalk staan
// (+ Nieuwe taak, de keuzeknoppen bij Beheer). De kopbalk is niet altijd even
// hoog (een lange titel past soms niet op één regel), dus meten we hem en zetten
// we de hoogte in --kopbalk-hoogte (gebruikt in stijl.css). Een ResizeObserver
// meldt zich elke keer als de kopbalk van grootte verandert.
new ResizeObserver(() => {
  const hoogte = document.querySelector("header").offsetHeight;
  document.documentElement.style.setProperty("--kopbalk-hoogte", hoogte + "px");
}).observe(document.querySelector("header"));

// Opent het scherm dat bij een naam hoort
function toonScherm(scherm) {
  if (scherm === "mijn") toonMijnTaken();
  else if (scherm === "werkgroep") toonWerkgroep();
  else if (scherm === "melden") toonMelden();
  else if (scherm === "meldingen") toonMeldingen();
  else if (scherm === "taak-formulier") toonTaakFormulier();   // NIEUW (nieuwe naam)
  else if (scherm === "beheer") toonBeheer();                  // staat in beheer.js
  else if (scherm === "gebruiker-formulier") toonGebruikerFormulier();   // ook in beheer.js
  else if (scherm === "herstel") toonHerstelScherm();                     // ook in beheer.js
  else if (scherm === "lijst-formulier") toonLijstFormulier();            // in beheer-lijsten.js
  else if (scherm === "overzicht") toonOverzicht();                       // in rapportage.js
  // Staat er een nieuwe versie klaar? Dan nu laden, als het een rustig moment is.
  if (nieuweVersieKlaar) laadNieuweVersieAlsHetKan();
}

// Tekent het huidige scherm opnieuw (na een wijziging)
function verversScherm() {
  toonScherm(huidigScherm);
}

// Laat in het menu zien welk scherm open is. Zet ook de naam van het scherm
// op <body data-tab="...">; stijl.css kiest daarmee de kleur van de streep
// onder de kopbalk (elk tabblad een eigen kleur uit het logo).
function markeerMenu(scherm) {
  document.body.dataset.tab = scherm;
  document.querySelectorAll("nav button").forEach(knop => {
    if (knop.dataset.scherm === scherm) knop.setAttribute("aria-current", "page");
    else knop.removeAttribute("aria-current");
  });
}

// Zet een lijst taken op het scherm, in "doel" (het vak onder het zoekvak).
// "lijst" is al gefilterd op werkgroep, project en zoekwoord.
// "elders" = hoeveel gevonden taken er nog ergens anders staan (bij Vervallen);
// alleen nodig voor de juiste zin als er niets gevonden is.
// "maakKaart" = welk kaartje (Alle taken: klein, zie maakKaartVoorAlleTaken).
function toonLijst(lijst, doel, elders = 0, maakKaart = maakTaakKaart) {
  // Geen verbinding? Zeg dat boven de lijst.
  if (takenUitleg) {
    const uitleg = document.createElement("p");
    uitleg.className = "uitleg-bovenaan";
    uitleg.setAttribute("role", "status");
    uitleg.textContent = "📶 " + takenUitleg;
    doel.append(uitleg);
  }

  // Eerst de open taken die Nu aan de beurt zijn (en wat je net gereed
  // meldde), daaronder dichtgeklapt "Later (N)" en "Gereed (N)".
  // Vervallen taken komen hier niet in (zie toonWerkgroep).
  const allesOpen = lijst.filter(taak => taak.status === "open" || netGereed.has(taak.id));
  const open = allesOpen.filter(taak => !taak.later);
  const later = allesOpen.filter(taak => taak.later);
  const gereed = lijst.filter(taak => taak.status === "gereed" && !netGereed.has(taak.id));

  // Filter uit het Overzicht op gereed of vervallen: dan staan er geen open
  // taken, en is een zin daarover alleen verwarrend.
  const alleenKlaar = overzichtFilterVoor(huidigScherm) && gereed.length + elders > 0;
  if (open.length === 0 && !alleenKlaar) {
    const leeg = document.createElement("p");
    leeg.className = "leeg";
    const anders = later.length + gereed.length;   // staat er onderaan nog iets?
    if (isAanHetZoeken(zoekTaken)) {
      leeg.textContent = anders + elders > 0 ? "Geen taken voor nu gevonden."
        : "Niets gevonden. Probeer een ander woord, of een nummer zoals T17.";
    } else if (gekozenProjectId || gekozenPlekTaken || gekozenUiterlijk ||
               (huidigScherm === "werkgroep" && (gekozenWie || overzichtFilterVoor("werkgroep")))) {
      // Er staat een filter aan: zeg dat, anders lijkt het alsof er niets is
      leeg.textContent = anders > 0 ? "Geen taken voor nu met deze keuze."
        : "Geen taken met deze keuze. Kies hierboven iets anders.";
    } else if (later.length > 0) {
      leeg.textContent = "Er staan hier geen taken voor nu. Kijk bij Later.";
    } else {
      leeg.textContent = gereed.length > 0 ? "Er staan hier geen open taken." : "Er zijn hier geen taken.";
    }
    doel.append(leeg);
  }
  open.sort(sorteerTaken);
  open.forEach(taak => doel.append(maakKaart(taak)));
  // Later: op datum, zoals de open taken (zonder datum onderaan)
  doel.append(maakDichtgeklaptDeel("Later", later, laterOpen, null, () => {
    laterOpen = !laterOpen;
  }, maakKaart));
  doel.append(maakDichtgeklaptDeel("Gereed", gereed, gereedOpen, "gereedOp", () => {
    gereedOpen = !gereedOpen;
  }, maakKaart));
}

// ===== ZOEKEN EN FILTEREN =====
// Bovenaan Mijn taken en Alle taken: een zoekvak, en daaronder de keuzelijsten
// Werkgroep, Project, Plek en Datum (twee per regel). Op Meldingen een zoekvak met de
// keuzelijsten Plek en Gevaarlijk. De keuzelijsten staan er altijd, ook als er
// maar één keuze is, zodat elk scherm er hetzelfde uitziet (besluit eigenaar,
// december 2026). Zoeken en filteren gebeurt op de telefoon zelf, in de lijst
// die er al is: het werkt dus ook bij slecht bereik.
//
// Terwijl je typt, tekenen we alleen de lijst opnieuw (niet het zoekvak zelf),
// anders zou het toetsenbord steeds verdwijnen. Elk scherm zet daarvoor in
// "tekenLijst" de functie die zijn lijst tekent.

let zoekTaken = "";          // zoekwoord op Mijn taken en Alle taken (geldt voor allebei)
let zoekMeldingen = "";      // zoekwoord op Meldingen
let alleenGevaarlijk = false;    // keuzelijst Gevaarlijk op Meldingen
let gekozenWerkgroepMijn = "";   // keuzelijst Werkgroep op Mijn taken ("" = alle)
let tekenLijst = () => {};   // tekent de lijst van het huidige scherm opnieuw

// Is er iets ingetypt?
function isAanHetZoeken(zoekwoord) {
  return zoekwoord.trim() !== "";
}

// Tekst klaarmaken om te vergelijken: kleine letters, zonder accenten
// ("Café" wordt "cafe"), zodat het niet uitmaakt hoe je typt.
function maakZoekbaar(tekst) {
  return (tekst || "").toLocaleLowerCase("nl").normalize("NFD").replace(/[̀-ͯ]/g, "");
}

// Past dit ding bij het zoekwoord?
//   nummer  = het nummer (id) van de taak of melding
//   letter  = "t" voor taken, "m" voor meldingen: "T17" en "17" vinden nummer 17
//   teksten = de teksten waarin we zoeken (titel, omschrijving, …)
function pastBijZoekwoord(zoekwoord, nummer, letter, teksten) {
  const zoek = maakZoekbaar(zoekwoord).trim();
  if (!zoek) return true;
  const metNummer = zoek.match(new RegExp("^" + letter + "?\\s*(\\d+)$"));
  if (metNummer && Number(metNummer[1]) === nummer) return true;
  return teksten.some(tekst => maakZoekbaar(tekst).includes(zoek));
}

// Zoeken in taken: titel, omschrijving en taaknummer
function taakPastBijZoekwoord(taak) {
  return pastBijZoekwoord(zoekTaken, taak.id, "t", [taak.titel, taak.omschrijving]);
}

// Zoeken in meldingen: plek, toelichting, wie het meldde en meldingnummer
function meldingPastBijZoekwoord(melding) {
  return pastBijZoekwoord(zoekMeldingen, melding.id, "m", [melding.plek, melding.tekst, melding.gemeldDoor]);
}

// Het zoekvak. "bijTypen" krijgt na elke letter de nieuwe tekst.
function maakZoekvak(waarde, voorbeeld, bijTypen) {
  const vak = document.createElement("div");
  vak.className = "zoekvak";
  const invoer = document.createElement("input");
  invoer.type = "search";                    // geeft op de meeste telefoons een ✕ om leeg te maken
  invoer.value = waarde;
  invoer.placeholder = "🔍 " + voorbeeld;
  invoer.setAttribute("aria-label", "Zoeken");
  invoer.setAttribute("enterkeyhint", "search");
  invoer.autocomplete = "off";
  invoer.addEventListener("input", () => bijTypen(invoer.value));
  // Enter: toetsenbord weg, zodat je de lijst ziet
  invoer.addEventListener("keydown", e => { if (e.key === "Enter") invoer.blur(); });
  vak.append(invoer);
  return vak;
}

// Een keuzelijst voor de filterrij. keuzes = [{ waarde, tekst }].
function maakFilterKeuzelijst(labelTekst, keuzes, gekozen, bijKiezen) {
  const label = document.createElement("label");
  label.className = "toewijzen";
  label.textContent = labelTekst;
  const keuze = document.createElement("select");
  keuzes.forEach(k => keuze.append(maakOptie(k.waarde, k.tekst, gekozen)));
  keuze.addEventListener("change", () => bijKiezen(keuze.value));
  label.append(keuze);
  return label;
}

// De keuzelijsten, twee naast elkaar per regel (stijl.css, .filter-rij).
// Lege plekken worden overgeslagen.
function maakFilterRij(keuzelijsten) {
  const aanwezig = keuzelijsten.filter(Boolean);
  if (aanwezig.length === 0) return document.createDocumentFragment();
  const rij = document.createElement("div");
  rij.className = "filter-rij";
  rij.append(...aanwezig);
  return rij;
}

// ===== GEREED GEMELDE TAKEN =====
// Gereed gemelde taken staan onderaan Mijn taken en Alle taken, dichtgeklapt
// onder "Gereed (N)". Meld je zelf net een taak gereed, dan blijft die nog op
// zijn plek staan (grijs), zodat je er meteen een foto of opmerking bij kunt
// zetten. Tik je op een knop in het menu, dan verhuist hij naar "Gereed".
// (De twee variabelen gereedOpen en netGereed staan bovenaan, bij sorteerTaken.)

// ===== FILTER OP PROJECT =====
// Bovenaan Mijn taken en Alle taken: een keuzelijst "Project". Je ziet dan
// alleen de taken van dat project. De keuze geldt voor beide schermen.
// Bestuur en coördinator kunnen het gekozen project daar ook afronden
// (of weer openen).

let gekozenProjectId = null;   // null = alle projecten

// Alleen de taken van het gekozen project (of alles, als er niets gekozen is)
function filterOpProject(lijst) {
  if (!gekozenProjectId) return lijst;
  return lijst.filter(taak => taak.projectId === gekozenProjectId);
}

// De keuzelijst (staat in de filterrij, naast Werkgroep).
// "takenOpScherm" = de taken van dit scherm, vóór het filter.
// Je ziet alle lopende projecten, ook als er nog geen taak bij hoort
// (later-lijst 54), en afgeronde projecten alleen als er op dit scherm een taak
// van is. Een externe ziet alleen projecten van de eigen taken.
function maakProjectFilter(takenOpScherm) {
  const lopend = ingelogdeGebruiker.isExtern ? []
    : (lijsten.projecten || []).filter(p => p.actief).map(p => p.id);
  // Set = elk project maar één keer
  const ids = [...new Set([...lopend, ...takenOpScherm.map(taak => taak.projectId).filter(Boolean)])];
  if (gekozenProjectId && !ids.includes(gekozenProjectId)) ids.push(gekozenProjectId);
  const keuzes = ids
    .map(id => ({ id, naam: projectNaam(id), actief: projectLoopt(id) }))
    .sort((a, b) => a.naam.localeCompare(b.naam, "nl"))
    .map(p => ({ waarde: String(p.id), tekst: p.naam + (p.actief ? "" : " (afgerond)") }));
  return maakFilterKeuzelijst("Project", [{ waarde: "", tekst: "Alle projecten" }, ...keuzes],
    String(gekozenProjectId || ""), waarde => {
      gekozenProjectId = waarde ? Number(waarde) : null;
      verversScherm();
    });
}

// Bestuur en coördinator: onder de filterrij twee knoppen naast elkaar voor
// het gekozen project: "Naam wijzigen" (later-lijst 44) en "Project afronden"
// (of "Project weer openen"). Geeft niets als er geen project gekozen is.
// Na een tik op "Naam wijzigen" staat er een tekstvak met Opslaan en Annuleren.
let projectNaamBezig = null;   // nummer van het project waarvan de naam gewijzigd wordt
let nieuweProjectNaam = "";    // wat er in het tekstvak staat

function maakProjectAfrondKnop() {
  if (!gekozenProjectId || !ingelogdeGebruiker.magAllesZien) return document.createDocumentFragment();
  const loopt = projectLoopt(gekozenProjectId);
  const id = gekozenProjectId;

  // Bezig met de naam? Dan het tekstvak in plaats van de twee knoppen
  if (projectNaamBezig === id) {
    const deel = document.createElement("div");
    deel.className = "knop-project-afronden";
    const veld = maakInvoerVeld("Nieuwe naam van het project", "tekst", nieuweProjectNaam,
      waarde => { nieuweProjectNaam = waarde; });
    veld.querySelector("input").maxLength = PROJECT_NAAM_MAX;
    deel.append(veld);
    const rij = document.createElement("div");
    rij.className = "knoppen-rij";
    rij.append(
      maakTweedeKnop("Annuleren", () => { projectNaamBezig = null; verversScherm(); }),
      maakTweedeKnop("Opslaan", () => wijzigProjectNaam(id, nieuweProjectNaam)));
    deel.append(rij);
    return deel;
  }

  const rij = document.createElement("div");
  rij.className = "knoppen-rij knop-project-afronden";
  rij.append(
    maakTweedeKnop("Naam wijzigen", () => {
      projectNaamBezig = id;
      nieuweProjectNaam = projectNaam(id);
      verversScherm();
    }),
    maakTweedeKnop(loopt ? "Project afronden" : "Project weer openen",
      () => zetProjectLopend(id, !loopt)));
  return rij;
}

// ✏ Naam van een project wijzigen, met "Ongedaan maken" (later-lijst 44).
// Direct in de tabel projecten: alleen bestuur en coördinator mogen dat
// (regels in database/19_projecten.sql). Een naam die al bestaat (ook met
// andere hoofdletters) wordt geweigerd; de database bewaakt dat ook.
async function wijzigProjectNaam(id, naam) {
  naam = (naam || "").trim();
  const oudeNaam = projectNaam(id);
  if (!naam) { toonMelding("Vul een naam in voor het project."); return; }
  if (naam.length > PROJECT_NAAM_MAX) {
    toonMelding("De naam is te lang (hooguit " + PROJECT_NAAM_MAX + " tekens). Maak hem korter.");
    return;
  }
  if (naam === oudeNaam) { projectNaamBezig = null; verversScherm(); return; }   // niets veranderd
  const dubbel = (lijsten.projecten || []).find(p =>
    p.id !== id && p.naam.trim().toLowerCase() === naam.toLowerCase());
  if (dubbel) {
    toonMelding("Er is al een project met de naam " + dubbel.naam + ". Kies een andere naam.");
    return;
  }

  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("projecten").update({ naam }).eq("id", id).select("id").abortSignal(signaal));
  if (!antwoord.gelukt) return;   // het tekstvak blijft staan; de melding zegt wat er mis is
  if (antwoord.data.length === 0) {
    toonMelding("Dit project kon niet worden gewijzigd. Ververs het scherm.");
    return;
  }
  const project = (lijsten.projecten || []).find(p => p.id === id);
  if (project) project.naam = naam;
  (lijsten.projecten || []).sort((a, b) => a.naam.localeCompare(b.naam, "nl"));
  projectNaamBezig = null;
  bewaarTakenOpToestel();
  verversScherm();
  toonMelding("Project heet nu " + naam + " (was: " + oudeNaam + ")",
    () => wijzigProjectNaam(id, oudeNaam));
}

// ===== FILTER OP PLEK =====
// Keuzelijst "Plek" op Mijn taken en Alle taken (geldt voor allebei, net als
// Project) en een eigen keuze op Meldingen.

let gekozenPlekTaken = "";      // "" = alle plekken
let gekozenPlekMeldingen = "";  // "" = alle plekken

// De keuzelijst Plek: alle plekken die meedoen, ook als er nog niets bij hoort
// (later-lijst 54), in de volgorde van het park (zoals in het beheerscherm).
// "dingen" = de taken of meldingen op het scherm: een uitgezette plek staat er
// alleen bij als die daarin nog voorkomt. "bijKiezen" krijgt de gekozen plek
// ("" = alle).
function maakPlekFilter(dingen, gekozen, bijKiezen) {
  const volgorde = (lijsten.plekken || []).map(p => p.naam);
  const namen = [...new Set([...plekNamen, ...dingen.map(ding => ding.plek).filter(Boolean)])];
  if (gekozen && !namen.includes(gekozen)) namen.push(gekozen);
  const plaats = naam => volgorde.includes(naam) ? volgorde.indexOf(naam) : volgorde.length;
  namen.sort((a, b) => plaats(a) - plaats(b) || a.localeCompare(b, "nl"));
  return maakFilterKeuzelijst("Plek",
    [{ waarde: "", tekst: "Alle plekken" }, ...namen.map(naam => ({ waarde: naam, tekst: naam }))],
    gekozen, bijKiezen);
}

// Alleen de taken (of meldingen) van de gekozen plek
function filterOpPlek(lijst, gekozen) {
  return gekozen ? lijst.filter(ding => ding.plek === gekozen) : lijst;
}

// De keuzelijst Plek voor de takenschermen
function maakPlekFilterTaken(takenOpScherm) {
  return maakPlekFilter(takenOpScherm, gekozenPlekTaken,
    waarde => { gekozenPlekTaken = waarde; verversScherm(); });
}

// ===== FILTER OP DATUM (keuzelijst "Datum") =====
// Keuzelijst op Mijn taken en Alle taken (geldt voor allebei). Je ziet de taken
// die uiterlijk op die dag klaar moeten zijn, dus ook taken die al te laat zijn.
// Taken zonder datum vallen dan weg; met "Zonder datum" zie je juist alleen die.
// Twee keuzes werken anders (later-lijst 46, zodat een tik in het Overzicht
// precies dezelfde taken laat zien als het getal daar):
//   "Te laat"                         = de datum is voorbij;
//   "Komende 30 dagen (niet te laat)" = vandaag t/m 29 dagen verder.

let gekozenUiterlijk = "";   // "" = alle datums

// De keuzes
const UITERLIJK_KEUZES = [
  { waarde: "",            tekst: "Alle datums" },
  { waarde: "te_laat",     tekst: "Te laat" },
  { waarde: "vandaag",     tekst: "Vandaag" },
  { waarde: "week",        tekst: "Deze week" },
  { waarde: "twee_weken",  tekst: "Komende 2 weken" },
  { waarde: "maand",       tekst: "Deze maand" },
  { waarde: "dertig",      tekst: "Komende 30 dagen (niet te laat)" },
  { waarde: "zonder",      tekst: "Zonder datum" }
];

// Datum als "2026-12-20", in Nederlandse tijd (de klok van de telefoon)
function lokaleDatum(datum) {
  const maand = String(datum.getMonth() + 1).padStart(2, "0");
  const dag = String(datum.getDate()).padStart(2, "0");
  return datum.getFullYear() + "-" + maand + "-" + dag;
}

// De laatste dag die meetelt bij een keuze
function laatsteDagVoor(keuze) {
  const dag = new Date();
  if (keuze === "week") {
    // t/m zondag van deze week (getDay: zondag = 0)
    dag.setDate(dag.getDate() + (7 - dag.getDay()) % 7);
  } else if (keuze === "twee_weken") {
    dag.setDate(dag.getDate() + 14);
  } else if (keuze === "maand") {
    dag.setMonth(dag.getMonth() + 1, 0);   // dag 0 van volgende maand = laatste dag van deze
  }
  return lokaleDatum(dag);
}

// Alleen de taken die passen bij de gekozen datum
function filterOpUiterlijk(lijst) {
  if (!gekozenUiterlijk) return lijst;
  if (gekozenUiterlijk === "zonder") return lijst.filter(taak => !taak.deadline);
  const vandaag = lokaleDatum(new Date());
  if (gekozenUiterlijk === "te_laat") {
    return lijst.filter(taak => taak.deadline && taak.deadline < vandaag);
  }
  if (gekozenUiterlijk === "dertig") {
    const dag = new Date();
    dag.setDate(dag.getDate() + 29);
    const grens = lokaleDatum(dag);
    return lijst.filter(taak => taak.deadline && taak.deadline >= vandaag && taak.deadline <= grens);
  }
  const grens = laatsteDagVoor(gekozenUiterlijk);
  return lijst.filter(taak => taak.deadline && taak.deadline <= grens);
}

// De keuzelijst zelf
function maakUiterlijkFilter() {
  return maakFilterKeuzelijst("Datum", UITERLIJK_KEUZES, gekozenUiterlijk,
    waarde => { gekozenUiterlijk = waarde; verversScherm(); });
}

// ===== FILTER OP PERSOON (keuzelijst "Wie") =====
// Alleen op Alle taken (op Mijn taken staan toch al alleen jouw taken).
// Keuzes: "Iedereen", "Van niemand" (nog niet toegewezen) en de mensen die op
// dit scherm een taak hebben, op alfabet. Bewaard wordt het nummer van de
// persoon, niet de naam (twee mensen kunnen dezelfde naam hebben).
// (later-lijst 46; ook bedoeld voor de afdruk van later-lijst 45)

let gekozenWie = "";   // "" = iedereen, "niemand" = van niemand, anders het nummer

// Alleen de taken van de gekozen persoon
function filterOpWie(lijst) {
  if (!gekozenWie) return lijst;
  if (gekozenWie === "niemand") return lijst.filter(taak => !taak.toegewezenAanId);
  return lijst.filter(taak => String(taak.toegewezenAanId) === gekozenWie);
}

// De keuzelijst. "takenOpScherm" = de taken van dit scherm, vóór het filter.
function maakWieFilter(takenOpScherm) {
  const mensen = new Map();   // nummer -> naam
  takenOpScherm.forEach(taak => {
    if (taak.toegewezenAanId) mensen.set(String(taak.toegewezenAanId), taak.toegewezenAan || "?");
  });
  // Iemand gekozen die hier geen taak meer heeft? Dan terug naar Iedereen.
  if (gekozenWie && gekozenWie !== "niemand" && !mensen.has(gekozenWie)) gekozenWie = "";
  const keuzes = [...mensen]
    .sort((a, b) => a[1].localeCompare(b[1], "nl"))
    .map(([id, naam]) => ({ waarde: id, tekst: naam }));
  return maakFilterKeuzelijst("Wie",
    [{ waarde: "", tekst: "Iedereen" }, { waarde: "niemand", tekst: "Van niemand" }, ...keuzes],
    gekozenWie, waarde => { gekozenWie = waarde; verversScherm(); });
}

// ===== FILTER UIT HET OVERZICHT (balkje boven de lijst) =====
// Tik je in het Overzicht (rapportage.js) op een getal dat over een periode
// gaat, dan moet de lijst precies die taken of meldingen laten zien. Een
// periode past niet in de keuzelijsten, dus staat er een geel balkje boven de
// lijst, bijv. "Alleen gereed gemeld van 22 november 2026 t/m 21 december
// 2026", met een knop "✕ Weghalen". Het balkje verdwijnt ook bij een tik op
// een menuknop. (later-lijst 46)
//   scherm: "werkgroep" (Alle taken) of "meldingen"
//   soort:  "gereed", "vervallen" (taken), "gemeld" of "nieuw" (meldingen)
//   van, tot: "2026-11-22" (niet bij "nieuw")
let overzichtFilter = null;

const OVERZICHT_FILTER_TEKST = {
  gereed: "Alleen taken die gereed zijn gemeld",
  vervallen: "Alleen taken die zijn vervallen",
  gemeld: "Alleen meldingen gedaan",
  nieuw: "Alleen meldingen met status Nieuw (er is nog niets mee gedaan)"
};

// Staat er een filter uit het Overzicht aan voor dit scherm?
function overzichtFilterVoor(scherm) {
  return overzichtFilter && overzichtFilter.scherm === scherm ? overzichtFilter : null;
}

// Valt dit tijdstip (bijv. "2026-12-15T10:32:00+00:00") in de periode van het filter?
// We rekenen met de datum in Nederlandse tijd, net als de database.
function valtInPeriode(tijdstip, filter) {
  if (!tijdstip) return false;
  const dag = lokaleDatum(new Date(tijdstip));
  return dag >= filter.van && dag <= filter.tot;
}

// Alleen de taken (op Alle taken) of meldingen die bij het filter passen
function filterOpOverzicht(lijst, scherm) {
  const filter = overzichtFilterVoor(scherm);
  if (!filter) return lijst;
  if (filter.soort === "gereed") return lijst.filter(t => t.status === "gereed" && valtInPeriode(t.gereedOp, filter));
  if (filter.soort === "vervallen") return lijst.filter(t => t.status === "vervallen" && valtInPeriode(t.vervallenOp, filter));
  if (filter.soort === "gemeld") return lijst.filter(m => valtInPeriode(m.datum, filter));
  if (filter.soort === "nieuw") return lijst.filter(m => meldingStatus(m) === "Nieuw");
  return lijst;
}

// Het gele balkje (of niets als er geen filter aan staat)
function maakOverzichtBalk(scherm) {
  const filter = overzichtFilterVoor(scherm);
  if (!filter) return document.createDocumentFragment();
  const balk = document.createElement("div");
  balk.className = "uitleg-bovenaan overzicht-balk";
  balk.setAttribute("role", "status");
  const tekst = document.createElement("p");
  tekst.textContent = OVERZICHT_FILTER_TEKST[filter.soort] +
    (filter.van ? " van " + langeDatum(filter.van) + " t/m " + langeDatum(filter.tot) : "") + ".";
  const knop = document.createElement("button");
  knop.type = "button";
  knop.className = "overzicht-balk-knop";
  knop.textContent = "✕ Weghalen";
  knop.setAttribute("aria-label", "Dit filter weghalen");
  knop.addEventListener("click", () => { overzichtFilter = null; verversScherm(); });
  balk.append(tekst, knop);
  return balk;
}

// Loopt dit project nog? (false = afgerond)
function projectLoopt(id) {
  const project = (lijsten.projecten || []).find(p => p.id === id);
  return project ? project.actief : false;
}

// ✓ Project afronden (loopt = false) of weer openen (loopt = true).
// Een afgerond project staat niet meer bij de keuzes in het taakformulier;
// de taken houden hun project. "Ongedaan maken" doet het omgekeerde.
// Afronden kan pas als alle taken gereed of vervallen zijn (besluit eigenaar,
// december 2026). De database bewaakt dat ook (34_projecten_beheer.sql).
async function zetProjectLopend(id, loopt) {
  const nogOpen = taken.filter(taak => taak.projectId === id && taak.status === "open").length;
  if (!loopt && nogOpen > 0) {
    toonMelding(afrondenKanNiet(nogOpen));
    return;
  }
  const antwoord = await stuurNaarDatabase(signaal =>
    database.from("projecten").update({ actief: loopt }).eq("id", id).select("id").abortSignal(signaal));
  if (!antwoord.gelukt) return;
  if (antwoord.data.length === 0) {
    toonMelding("Dit project kon niet worden gewijzigd. Ververs het scherm.");
    return;
  }
  const project = (lijsten.projecten || []).find(p => p.id === id);
  if (project) project.actief = loopt;
  bewaarTakenOpToestel();
  verversScherm();

  const naam = projectNaam(id);
  toonMelding("Project " + naam + (loopt ? " loopt weer." : " is afgerond."),
    () => zetProjectLopend(id, !loopt));
}

// Waarom een project nog niet afgerond kan worden (ook gebruikt in beheer-lijsten.js)
function afrondenKanNiet(aantalOpen) {
  return "Afronden kan nog niet: er " + (aantalOpen === 1 ? "is nog 1 open taak" : "zijn nog " + aantalOpen + " open taken") +
    ". Meld " + (aantalOpen === 1 ? "die" : "ze") + " eerst gereed of laat " + (aantalOpen === 1 ? "hem" : "ze") + " vervallen.";
}

// Voor welke werkgroepen mag ik een taak maken? Bestuur en coördinator: alle.
// Vrijwilligers: hun eigen werkgroepen die meedoen (database/25_vrijwilliger_taak.sql),
// in dezelfde volgorde als overal.
function werkgroepenVoorNieuweTaak() {
  if (ingelogdeGebruiker.magAllesZien) return alleWerkgroepen;
  return alleWerkgroepen.filter(naam => ingelogdeGebruiker.werkgroepen.includes(naam));
}

// Knop "+ Nieuwe taak", bovenaan Mijn taken en Alle taken. Voor bestuur en
// coördinator, en voor iedereen die in een werkgroep zit (die maakt dan een
// taak voor die werkgroep). Hij staat in een eigen vakje dat bovenaan blijft
// staan als je naar beneden scrollt (stijl.css, .vaste-knop).
// Geeft niets terug als je geen taak mag maken.
function maakNieuweTaakKnop(terugScherm) {
  if (werkgroepenVoorNieuweTaak().length === 0) return document.createDocumentFragment();
  const vak = document.createElement("div");
  vak.className = "vaste-knop";
  vak.append(maakHoofdKnop("+ Nieuwe taak", () => openNieuweTaak(terugScherm)));
  return vak;
}

function toonMijnTaken() {
  huidigScherm = "mijn";
  document.getElementById("titel").textContent = "Mijn taken";
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren(); // scherm leegmaken
  inhoud.append(maakNieuweTaakKnop("mijn"));
  const mijn = taken.filter(taak => isMijnTaak(taak) && taak.status !== "vervallen");

  // Keuzelijst Werkgroep: de werkgroepen van jouw taken
  const mijnGroepen = alleWerkgroepen.filter(naam => mijn.some(taak => taak.werkgroep === naam));
  mijn.forEach(taak => { if (!mijnGroepen.includes(taak.werkgroep)) mijnGroepen.push(taak.werkgroep); });
  if (!mijnGroepen.includes(gekozenWerkgroepMijn)) gekozenWerkgroepMijn = "";
  const werkgroepKeuze = maakFilterKeuzelijst("Werkgroep",
    [{ waarde: "", tekst: "Alle werkgroepen" }, ...mijnGroepen.map(naam => ({ waarde: naam, tekst: naam }))],
    gekozenWerkgroepMijn, waarde => { gekozenWerkgroepMijn = waarde; verversScherm(); });
  const vanWerkgroep = gekozenWerkgroepMijn
    ? mijn.filter(taak => taak.werkgroep === gekozenWerkgroepMijn)
    : mijn;

  // Zoekvak, filterrij, en daaronder het vak met de lijst
  inhoud.append(maakZoekvak(zoekTaken, "Zoek, bijv. hek of T17", tekst => { zoekTaken = tekst; tekenLijst(); }));
  inhoud.append(maakFilterRij([werkgroepKeuze, maakProjectFilter(vanWerkgroep), maakPlekFilterTaken(vanWerkgroep), maakUiterlijkFilter()]));
  inhoud.append(maakProjectAfrondKnop());
  const lijstVak = document.createElement("div");
  inhoud.append(lijstVak);
  tekenLijst = () => {
    lijstVak.replaceChildren();
    const lijst = filterOpUiterlijk(filterOpPlek(filterOpProject(vanWerkgroep), gekozenPlekTaken));
    toonLijst(lijst.filter(taakPastBijZoekwoord), lijstVak);
  };
  tekenLijst();
  markeerMenu("mijn");
}

let gekozenWerkgroep = "";   // leeg = de eerste keuze (zie hieronder)

function toonWerkgroep() {
  huidigScherm = "werkgroep";
  // Op het scherm heet dit "Alle taken" (intern nog "werkgroep", zie index.html)
  document.getElementById("titel").textContent = "Alle taken";
  const inhoud = document.getElementById("inhoud");
  inhoud.replaceChildren();

  // Welke keuzes krijgt deze persoon?
  // Je eigen werkgroepen in dezelfde volgorde als overal (uitgezette achteraan)
  const mijnWerkgroepen = [
    ...alleWerkgroepen.filter(naam => ingelogdeGebruiker.werkgroepen.includes(naam)),
    ...ingelogdeGebruiker.werkgroepen.filter(naam => !alleWerkgroepen.includes(naam))
  ];
  // "Alles" = alle taken die je mag zien. Iedereen ziet alle taken (besluit
  // december 2026, database/29_externen.sql), behalve een externe: die
  // krijgt alleen de taken van de eigen werkgroep(en).
  //  - bestuur: Alles en elke werkgroep;
  //  - vrijwilliger: eerst "Mijn werkgroepen" (intern "Mijn"), dan Alles en
  //    elke werkgroep;
  //  - externe: Alles en de eigen werkgroep(en).
  let keuzes;
  if (ingelogdeGebruiker.isExtern) {
    keuzes = ["Alles", ...mijnWerkgroepen];
  } else if (!ingelogdeGebruiker.magAllesZien && mijnWerkgroepen.length > 0) {
    keuzes = ["Mijn", "Alles", ...alleWerkgroepen];
  } else {
    keuzes = ["Alles", ...alleWerkgroepen];
  }
  if (!keuzes.includes(gekozenWerkgroep)) gekozenWerkgroep = keuzes[0];

  // Hier kun je een nieuwe taak maken (bestuur: elke werkgroep; anderen: een eigen werkgroep)
  inhoud.append(maakNieuweTaakKnop("werkgroep"));

  // Keuzelijst Werkgroep. "Alles" heet op het scherm "Alle werkgroepen"
  // (intern blijft het "Alles").
  const werkgroepKeuze = maakFilterKeuzelijst("Werkgroep",
    keuzes.map(naam => ({ waarde: naam,
      tekst: naam === "Alles" ? "Alle werkgroepen" : naam === "Mijn" ? "Mijn werkgroepen" : naam })),
    gekozenWerkgroep, waarde => { gekozenWerkgroep = waarde; verversScherm(); });

  const vanWerkgroep = gekozenWerkgroep === "Alles" ? [...taken]
    : gekozenWerkgroep === "Mijn" ? taken.filter(taak => ingelogdeGebruiker.werkgroepen.includes(taak.werkgroep))
    : taken.filter(taak => taak.werkgroep === gekozenWerkgroep);

  // Zoekvak, filterrij (Werkgroep, Project, Plek, Datum, Wie), en daaronder het vak met
  // de lijst. De filters en het zoekwoord gelden ook voor Vervallen onderaan.
  inhoud.append(maakZoekvak(zoekTaken, "Zoek, bijv. hek of T17", tekst => { zoekTaken = tekst; tekenLijst(); }));
  inhoud.append(maakFilterRij([werkgroepKeuze, maakProjectFilter(vanWerkgroep), maakPlekFilterTaken(vanWerkgroep),
    maakUiterlijkFilter(), maakWieFilter(vanWerkgroep)]));
  inhoud.append(maakProjectAfrondKnop());
  inhoud.append(maakOverzichtBalk("werkgroep"));
  const lijstVak = document.createElement("div");
  inhoud.append(lijstVak);
  tekenLijst = () => {
    lijstVak.replaceChildren();
    const lijst = filterOpOverzicht(
      filterOpWie(filterOpUiterlijk(filterOpPlek(filterOpProject(vanWerkgroep), gekozenPlekTaken))), "werkgroep")
      .filter(taakPastBijZoekwoord);
    const vervallen = lijst.filter(taak => taak.status === "vervallen");
    toonLijst(lijst.filter(taak => taak.status !== "vervallen"), lijstVak, vervallen.length, maakKaartVoorAlleTaken);
    lijstVak.append(maakVervallenDeel(vervallen, maakKaartVoorAlleTaken));
    // Bestuur en coördinator: deze lijst als tabel afdrukken (afdrukken.js, stap 2)
    if (ingelogdeGebruiker.magAllesZien && lijst.length > 0) {
      lijstVak.append(maakLijstAfdrukKnop(() => drukTakenLijstAf(lijst)));
    }
  };
  tekenLijst();
  markeerMenu("werkgroep");
}

// ===== START =====
// Elke menuknop opent het scherm dat in zijn "data-scherm" staat
// Bij de takenschermen halen we daarna ook de nieuwste taken op: je ziet meteen
// de lijst die je al had, en zodra de database antwoordt de nieuwste.
document.querySelectorAll("nav button").forEach(knop => {
  knop.addEventListener("click", () => {
    const scherm = knop.dataset.scherm;
    netGereed.clear();   // net gereed gemelde taken nu naar "Gereed (N)"
    openKaarten.clear(); // kaartjes op Alle taken weer klein
    openMeldingen.clear(); // kaartjes op Meldingen weer klein
    projectNaamBezig = null;   // tekstvak "Nieuwe naam van het project" dicht
    overzichtFilter = null;    // geel balkje uit het Overzicht weg
    // Zoekvak leeg: wie op een menuknop tikt, wil de hele lijst zien.
    // (De keuzelijsten Werkgroep en Project blijven staan.)
    zoekTaken = "";
    zoekMeldingen = "";
    toonScherm(scherm);
    if (scherm === "mijn" || scherm === "werkgroep" || scherm === "meldingen") ververs(scherm);
  });
});

// Start de app voor de ingelogde persoon. Wordt aangeroepen door inloggen.js
// zodra bekend is wie er is ingelogd. "profiel" komt uit de database.
// "async" betekent: deze functie mag wachten (hier: op de database).
async function startApp(profiel) {
  ingelogdeGebruiker.id = profiel.id;
  ingelogdeGebruiker.naam = profiel.naam;
  ingelogdeGebruiker.werkgroepen = profiel.werkgroepen;
  ingelogdeGebruiker.magAllesZien = profiel.rol === "bestuur" || profiel.rol === "coordinator";
  ingelogdeGebruiker.isBeheerder = profiel.isBeheerder;
  ingelogdeGebruiker.isExtern = profiel.rol === "extern";
  // Knop "Beheer" bovenin alleen voor beheerders (het scherm staat in beheer.js)
  document.getElementById("knop-beheer").hidden = !profiel.isBeheerder;
  // Knop "Overzicht" bovenin alleen voor bestuur en coördinator (rapportage.js)
  document.getElementById("knop-overzicht").hidden = !ingelogdeGebruiker.magAllesZien;
  mijnToewijsNaam = ingelogdeGebruiker.naam;

  // Direct laten zien dat er iets gebeurt, dan de taken ophalen
  document.getElementById("titel").textContent = "Mijn taken";
  const laden = document.createElement("p");
  laden.className = "leeg";
  laden.textContent = "Taken laden…";
  document.getElementById("inhoud").replaceChildren(laden);
  await haalTakenOp();
  // Adresbalk schoonmaken: opnieuw laden begint daarna gewoon op Mijn taken
  if (meldingUitLink || taakUitLink) history.replaceState(null, "", location.pathname);
  if (meldingUitLink) toonMeldingUitLink();
  else if (taakUitLink) toonTaakUitLink();
  else toonMijnTaken();
}

// ===== OPENEN OP EEN MELDING OF TAAK (link uit een mail) =====
// De knop "Open de app" in de mail bij een gevaarlijke melding heeft het
// meldingnummer achter het adres, bijv. app.parkdestadshoeve.nl/?melding=123.
// Dan opent de app (na het inloggen, als dat nog moet) meteen op Meldingen,
// met die melding in beeld. De links in de weekmail werken net zo: ?melding=123
// voor een melding en ?taak=17 voor een taak (die opent op Alle taken).
//
// Het nummer blijft in de adresbalk staan tot je bent ingelogd (startApp haalt
// het weg). Want: moet je eerst in je mail een code opzoeken, dan laadt de
// telefoon deze pagina soms opnieuw. Zo weet de app daarna nog wat je wilde zien.
let meldingUitLink = Number(new URLSearchParams(location.search).get("melding")) || null;
let taakUitLink = Number(new URLSearchParams(location.search).get("taak")) || null;

function toonTaakUitLink() {
  const nummer = taakUitLink;
  taakUitLink = null;               // maar één keer
  const taak = taken.find(t => t.id === nummer);
  if (taak) {
    openTaakOpAlleTaken(taak);
    return;
  }
  // Niet in de lijst: geen bereik (oude lijst), taak is weg, of je mag hem niet zien
  toonWerkgroep();
  toonMelding("Die taak staat niet in je lijst. Heb je geen bereik? Tik dan straks op Alle taken.");
}

function toonMeldingUitLink() {
  const nummer = meldingUitLink;
  meldingUitLink = null;            // maar één keer
  const melding = meldingen.find(m => m.id === nummer);
  if (melding && openMeldingOpScherm(melding)) return;
  // Niet in de lijst: geen bereik (oude lijst), of je mag hem niet zien
  zoekMeldingen = "";
  toonMeldingen();
  toonMelding("Die melding staat niet in je lijst. Heb je geen bereik? Tik dan straks op Meldingen.");
}

// Brengt het kaartje van een melding in beeld en laat het even oplichten
// (stijl.css: .oplichten). Gebruikt bij de link uit een mail en na
// het versturen van een nieuwe melding. Geeft false als het kaartje er niet is.
function zetMeldingInBeeld(nummer) {
  return zetKaartInBeeld('[data-melding="' + nummer + '"]');
}

// Zelfde voor elk kaartje (melding of taak), via een "selector": een
// zoekopdracht naar een stukje van de pagina, bijv. [data-taak="17"].
function zetKaartInBeeld(selector) {
  const kaart = document.querySelector(selector);
  if (!kaart) return false;
  kaart.scrollIntoView({ block: "center" });
  kaart.classList.add("oplichten");
  setTimeout(() => kaart.classList.remove("oplichten"), 4000);
  return true;
}

// ===== VAN MELDING NAAR TAAK EN TERUG (later-lijst 43) =====
// Een knop die eruitziet als een onderstreepte tekst met een pijl ervoor
// (stijl.css: .link-knop). Toch 48 px hoog, zodat hij makkelijk te raken is.
function maakLinkKnop(tekst, actie) {
  const knop = document.createElement("button");
  knop.className = "link-knop";
  knop.textContent = "➜ " + tekst;
  knop.addEventListener("click", actie);
  return knop;
}

// Opent Alle taken met deze taak open en in beeld. Filters die de taak
// zouden verbergen gaan uit: Werkgroep = de werkgroep van de taak (of Alle
// werkgroepen als je die werkgroep niet kunt kiezen), Project, Plek, Datum en
// het zoekvak leeg. Staat de taak onder Later, Gereed of Vervallen, dan klapt
// dat deel open.
function openTaakOpAlleTaken(taak) {
  zoekTaken = "";
  gekozenProjectId = null;
  gekozenPlekTaken = "";
  gekozenUiterlijk = "";
  gekozenWie = "";
  overzichtFilter = null;
  const magWerkgroepKiezen = ingelogdeGebruiker.isExtern
    ? ingelogdeGebruiker.werkgroepen.includes(taak.werkgroep)
    : alleWerkgroepen.includes(taak.werkgroep);
  gekozenWerkgroep = magWerkgroepKiezen ? taak.werkgroep : "Alles";
  if (taak.status === "gereed") gereedOpen = true;
  if (taak.status === "vervallen") vervallenOpen = true;
  if (taak.status === "open" && taak.later) laterOpen = true;
  openKaarten.add(taak.id);
  toonWerkgroep();
  if (!zetKaartInBeeld('[data-taak="' + taak.id + '"]')) {
    toonMelding("Die taak staat niet in de lijst. Tik op Alle taken om de lijst te verversen.");
  }
}

// Opent Meldingen met deze melding in beeld. Zoekvak en filters gaan uit;
// staat de melding onder een dichtgeklapt kopje (bijv. "Gereed (N)"), dan gaat dat open.
// Geeft false als het kaartje er toch niet is.
function openMeldingOpScherm(melding) {
  zoekMeldingen = "";
  gekozenPlekMeldingen = "";
  alleenGevaarlijk = false;
  overzichtFilter = null;
  if (meldingGroep(melding) !== "Nieuw") meldingGroepOpen[meldingGroep(melding)] = true;
  openMeldingen.add(melding.id);   // groot (open), zodat je alles ziet
  toonMeldingen();
  return zetMeldingInBeeld(melding.id);
}

// Eerst inloggen (of nagaan of je al bent ingelogd). Staat in inloggen.js.
startMetInloggen();

// Zet de service worker aan: die bewaart de app op de telefoon, zodat hij
// ook bij slecht bereik opent. Uitleg staat in service-worker.js.
// Oude browsers kennen dit niet; dan werkt de app gewoon zonder.
if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("service-worker.js");
}

// ===== NIEUWE VERSIE VAN DE APP =====
// Een app op het beginscherm wordt vaak niet echt opnieuw geopend: de telefoon
// haalt hem terug van de achtergrond, met de oude versie nog in het geheugen.
// Daarom kijkt de app elke keer dat hij weer in beeld komt (hooguit één keer
// per minuut) of de bestanden bij GitHub veranderd zijn. Zo ja, dan laadt hij
// de nieuwe versie, maar alleen op een rustig moment (niet midden in een
// formulier).
//
// Hoe weet de app of er iets veranderd is? Hij vraagt per bestand alleen de
// "kopregels" op (HEAD), niet het bestand zelf. Daarin staat een kenmerk dat
// verandert zodra het bestand verandert (ETag, of anders datum en grootte).

const VERSIE_BESTANDEN = ["index.html", "stijl.css", "instellingen.js", "inloggen.js",
                          "beheer.js", "beheer-lijsten.js", "rapportage.js",
                          "hulp.js", "HANDLEIDING.md", "afdrukken.js",
                          "app.js", "service-worker.js"];
const VERSIE_CONTROLE_ELKE = 60 * 1000;   // hooguit één keer per minuut kijken

let geladenVersie = "";          // kenmerk van de versie die nu draait
let laatsteVersieControle = 0;   // wanneer we het laatst keken
let nieuweVersieKlaar = false;   // true = er staat een nieuwe versie klaar

// Het kenmerk van de bestanden zoals ze nu bij GitHub staan.
// Geeft "" als het niet lukt (bijv. geen bereik).
async function haalVersieKenmerkOp() {
  try {
    const delen = await Promise.all(VERSIE_BESTANDEN.map(async bestand => {
      const antwoord = await fetch(bestand, { method: "HEAD", cache: "no-cache" });
      if (!antwoord.ok) throw new Error(bestand + ": " + antwoord.status);
      const kop = antwoord.headers;
      return kop.get("etag") || (kop.get("last-modified") + "/" + kop.get("content-length"));
    }));
    return delen.join("|");
  } catch (fout) {
    console.warn("Versie controleren lukt niet:", fout);
    return "";
  }
}

// Kijkt of er een nieuwe versie is (en onthoudt bij de eerste keer de huidige)
async function controleerVersie() {
  if (nieuweVersieKlaar || Date.now() - laatsteVersieControle < VERSIE_CONTROLE_ELKE) return;
  laatsteVersieControle = Date.now();
  const kenmerk = await haalVersieKenmerkOp();
  if (!kenmerk) return;                                 // geen bereik: volgende keer
  if (!geladenVersie) { geladenVersie = kenmerk; return; }
  if (kenmerk !== geladenVersie) {
    nieuweVersieKlaar = true;
    laadNieuweVersieAlsHetKan();
  }
}

// Is dit een rustig moment? (Niet midden in een formulier of tekstvak.)
function isRustigMoment() {
  const rustigeSchermen = ["mijn", "werkgroep", "meldingen", "beheer", "overzicht"];
  return ingelogdeGebruiker.id !== null          // niet op het inlogscherm
      && rustigeSchermen.includes(huidigScherm)
      && opmerkingOpenBij === null && meldingMetRedenOpen === null
      && !document.activeElement?.matches("input, textarea")   // niet terwijl je typt (bijv. zoeken)
      && !document.getElementById("hulp-venster").open;   // niet terwijl de hulp open is
}

let versieMeldingGetoond = false;

// Laadt de nieuwe versie, of zegt dat dat straks gebeurt
async function laadNieuweVersieAlsHetKan() {
  if (!isRustigMoment()) {
    if (!versieMeldingGetoond) {
      toonMelding("Er is een nieuwe versie van de app. Die wordt geladen als je klaar bent.");
      versieMeldingGetoond = true;
    }
    return;
  }
  toonMelding("Nieuwe versie van de app laden…");
  await vraagServiceWorkerNieuweKopie();
  location.reload();
}

// Vraagt de service worker om eerst alle nieuwe bestanden op te halen, zodat
// het herladen zeker de nieuwe versie geeft (ook bij een trage verbinding).
// Wacht hooguit 15 seconden.
function vraagServiceWorkerNieuweKopie() {
  const werker = navigator.serviceWorker && navigator.serviceWorker.controller;
  if (!werker) return Promise.resolve();
  return new Promise(klaar => {
    const kanaal = new MessageChannel();
    kanaal.port1.onmessage = () => klaar();
    werker.postMessage("haal-nieuwe-versie", [kanaal.port2]);
    setTimeout(klaar, 15000);
  });
}

// Bij het starten: de huidige versie onthouden
controleerVersie();
// Elke keer dat de app weer in beeld komt: kijken of er iets nieuws is.
// Ook de service worker zelf laten kijken of hij een nieuwe versie heeft.
document.addEventListener("visibilitychange", () => {
  if (document.visibilityState !== "visible") return;
  controleerVersie();
  if (navigator.serviceWorker) {
    navigator.serviceWorker.getRegistration().then(r => r && r.update()).catch(() => {});
  }
});
