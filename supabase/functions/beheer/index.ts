// =====================================================================
// Edge Function "beheer" — inlogaccounts toevoegen, wijzigen en weghalen
// =====================================================================
// Wat is dit?
//   Een klein programma dat bij Supabase draait, niet op de telefoon.
//   Het doet dingen waarvoor de geheime beheerderssleutel van Supabase
//   nodig is. Die sleutel mag nooit in de app of in GitHub staan. Supabase
//   geeft hem zelf aan deze functie (SUPABASE_SERVICE_ROLE_KEY); je hoeft
//   hem nergens in te plakken.
//
// Wat kan het? (de app stuurt "actie" mee)
//   - "toevoegen":           nieuw inlogaccount + gebruiker + werkgroepen
//   - "toevoegen_ongedaan":  net toegevoegde persoon weer weghalen
//                            (alleen binnen 10 minuten, en alleen zonder taken
//                            of meldingen)
//   - "email_wijzigen":      ander e-mailadres voor iemand
//   - "stoppen":             iemand laten stoppen: open taken vrijgeven,
//                            vinkjes uit, inlogaccount en e-mailadres weg
//   - "terugzetten":         weer laten meedoen (ook "Ongedaan maken" na
//                            stoppen): nieuw inlogaccount met hetzelfde nummer,
//                            zodat naam en geschiedenis blijven kloppen
//   - "backup":              alle gegevens, inlogaccounts en tijdelijke
//                            links naar alle foto's ophalen voor de back-up
//                            (de app maakt er een zip-bestand van)
//   - "herstel_gegevens":    back-up terugzetten, deel 1: tabellen en
//                            inlogaccounts (alleen in een lege database)
//   - "foto_upload_links":   deel 2: tijdelijke uploadlinks om de foto's
//                            terug te zetten
//   - "herstel_afronden":    deel 3: je tijdelijke account vervangen door je
//                            eigen account uit de back-up
//   - "welkomstmail":        welkomstmail met uitleg over installeren en
//                            inloggen sturen naar iemand die meedoet
//
// Mailen gaat via Brevo, met dezelfde Secrets als de functie "gevaar-mail"
// (Supabase > Edge Functions > Secrets; ze gelden voor alle functies):
//   BREVO_API_KEY, AFZENDER_EMAIL en APP_ADRES (niet verplicht).
//
// Wie mag het?
//   Alleen een ingelogde, actieve beheerder (vinkje is_beheerder). Dat
//   controleert deze functie ZELF, bij elke aanroep, voordat er iets gebeurt.
//
// Hoe zet je dit bij Supabase? Zie BEHEER.md, "Edge Function beheer".
//   Kort: Edge Functions > Deploy a new function > Via Editor, naam "beheer",
//   alles uit dit bestand erin plakken, Deploy.
//
// Na een wijziging in dit bestand: opnieuw plakken en op Deploy klikken.
// =====================================================================

import { createClient } from "jsr:@supabase/supabase-js@2";

// Deze waarden geeft Supabase zelf aan de functie
const SUPABASE_ADRES = Deno.env.get("SUPABASE_URL");
const GEHEIME_SLEUTEL = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

// Voor de welkomstmail (zelf ingesteld bij Secrets, zie hierboven)
const BREVO_SLEUTEL = Deno.env.get("BREVO_API_KEY");
const AFZENDER = Deno.env.get("AFZENDER_EMAIL");
const APP_ADRES = Deno.env.get("APP_ADRES") || "https://app.parkdestadshoeve.nl/";

// Hoe lang na het toevoegen "Ongedaan maken" nog mag (in minuten)
const ONGEDAAN_BINNEN_MINUTEN = 10;

// De app draait op een andere website (GitHub Pages) dan deze functie.
// Deze regels laten de browser weten dat dat mag. Veilig, want zonder
// inlog van een beheerder doet de functie niets.
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// Een fout die we zelf in gewone taal uitleggen. De app laat de tekst zien.
class BeheerFout extends Error {
  status: number;
  constructor(tekst: string, status = 400) {
    super(tekst);
    this.status = status;
  }
}

// Stuurt een antwoord terug naar de app
function antwoord(gegevens: unknown, status = 200) {
  return new Response(JSON.stringify(gegevens), {
    status,
    headers: { ...CORS, "Content-Type": "application/json" },
  });
}

// ----- Hier begint het: elke aanroep van de app komt hier binnen -----
Deno.serve(async (verzoek) => {
  // De browser vraagt eerst "mag dit?" (OPTIONS). Antwoord: ja.
  if (verzoek.method === "OPTIONS") return new Response("ok", { headers: CORS });

  try {
    // Met de geheime sleutel: mag alles. Daarom eerst controleren wie het vraagt.
    const beheer = createClient(SUPABASE_ADRES!, GEHEIME_SLEUTEL!, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    // 1. Wie vraagt dit? De app stuurt de inlog van de gebruiker mee.
    const inlog = (verzoek.headers.get("Authorization") || "").replace("Bearer ", "");
    const { data: inlogGegevens } = await beheer.auth.getUser(inlog);
    const vrager = inlogGegevens?.user;
    if (!vrager) throw new BeheerFout("Je bent niet (meer) ingelogd. Log opnieuw in.", 401);

    // 2. Is dat een actieve beheerder?
    const { data: ik } = await beheer
      .from("gebruikers").select("is_beheerder, actief").eq("id", vrager.id).maybeSingle();
    if (!ik || !ik.actief || !ik.is_beheerder) {
      throw new BeheerFout("Alleen beheerders mogen dit doen.", 403);
    }

    // 3. Wat moet er gebeuren?
    const vraag = await verzoek.json();
    if (vraag.actie === "toevoegen") return antwoord(await voegToe(beheer, vraag));
    if (vraag.actie === "toevoegen_ongedaan") return antwoord(await maakToevoegenOngedaan(beheer, vraag));
    if (vraag.actie === "email_wijzigen") return antwoord(await wijzigEmail(beheer, vraag));
    if (vraag.actie === "stoppen") return antwoord(await laatStoppen(beheer, vraag, vrager.id));
    if (vraag.actie === "terugzetten") return antwoord(await zetTerug(beheer, vraag));
    if (vraag.actie === "backup") return antwoord(await maakBackup(beheer, vrager.id));
    if (vraag.actie === "herstel_gegevens") return antwoord(await herstelGegevens(beheer, vraag, vrager));
    if (vraag.actie === "foto_upload_links") return antwoord(await maakUploadLinks(beheer, vraag));
    if (vraag.actie === "herstel_afronden") return antwoord(await rondHerstelAf(beheer, vraag, vrager));
    if (vraag.actie === "welkomstmail") return antwoord(await stuurWelkomstmail(beheer, vraag));
    throw new BeheerFout("Onbekende actie.");
  } catch (fout) {
    if (fout instanceof BeheerFout) return antwoord({ fout: fout.message }, fout.status);
    console.error(fout);   // te zien in Supabase > Edge Functions > beheer > Logs
    return antwoord({ fout: "Er ging iets mis bij de database. Probeer het later opnieuw." }, 500);
  }
});


// ----- TOEVOEGEN -----
// vraag: { email, voornaam, letter, rol, isBeheerder, krijgtGevaarMail, werkgroepen: [nummers] }
// deno-lint-ignore no-explicit-any
async function voegToe(beheer: any, vraag: any) {
  const email = controleerEmail(vraag.email);
  const voornaam = String(vraag.voornaam || "").trim();
  const letter = String(vraag.letter || "").trim();
  if (voornaam.length < 1 || voornaam.length > 40) throw new BeheerFout("Vul een voornaam in (hooguit 40 tekens).");
  if (letter.length < 1 || letter.length > 3) throw new BeheerFout("Vul de eerste letter van de achternaam in.");
  if (!["vrijwilliger", "bestuur", "coordinator", "extern"].includes(vraag.rol)) throw new BeheerFout("Kies een rol.");
  // Een externe (bijv. iemand van Frion) hoort bij één externe partij, zit in
  // geen werkgroep en heeft geen vinkjes (database/29_externen.sql).
  const isExtern = vraag.rol === "extern";
  const externePartij = isExtern ? Number(vraag.externePartij) || null : null;
  if (isExtern && !externePartij) throw new BeheerFout("Kies van welke organisatie deze persoon is.");
  const werkgroepen: number[] = !isExtern && Array.isArray(vraag.werkgroepen)
    ? [...new Set(vraag.werkgroepen as number[])] : [];

  // a. Het inlogaccount. "email_confirm" = het adres hoeft niet eerst bevestigd te worden.
  //    Er gaat GEEN mail naar de persoon; de beheerder laat het zelf weten.
  const { data: nieuw, error: accountFout } = await beheer.auth.admin.createUser({
    email,
    email_confirm: true,
  });
  if (accountFout) throw vertaalAccountFout(accountFout);
  const id = nieuw.user.id;

  // b. De gebruiker en zijn werkgroepen. Lukt dat niet, dan ruimen we het
  //    account weer op, zodat er geen half toegevoegde persoon blijft staan.
  const { error: gebruikerFout } = await beheer.from("gebruikers").insert({
    id,
    voornaam,
    achternaam_letter: letter,
    rol: vraag.rol,
    externe_partij: externePartij,
    is_beheerder: !isExtern && vraag.isBeheerder === true,
    krijgt_gevaar_mail: !isExtern && vraag.krijgtGevaarMail === true,
  });
  let ledenFout = null;
  if (!gebruikerFout && werkgroepen.length > 0) {
    const { error } = await beheer
      .from("lidmaatschappen")
      .insert(werkgroepen.map((werkgroep) => ({ gebruiker: id, werkgroep })));
    ledenFout = error;
  }

  if (gebruikerFout || ledenFout) {
    console.error(gebruikerFout || ledenFout);
    await beheer.from("gebruikers").delete().eq("id", id);   // werkgroepen gaan vanzelf mee
    await beheer.auth.admin.deleteUser(id);
    throw new BeheerFout("Toevoegen is niet gelukt. Er is niets veranderd. Probeer het opnieuw.", 500);
  }

  return { gelukt: true, id };
}


// ----- TOEVOEGEN ONGEDAAN MAKEN -----
// vraag: { gebruikerId }
// Alleen voor iemand die net is toegevoegd: zo kan deze actie nooit
// per ongeluk een bestaande vrijwilliger weghalen.
// deno-lint-ignore no-explicit-any
async function maakToevoegenOngedaan(beheer: any, vraag: any) {
  const { data: account } = await beheer.auth.admin.getUserById(vraag.gebruikerId);
  if (!account?.user) throw new BeheerFout("Deze persoon bestaat niet meer.");
  const minutenOud = (Date.now() - new Date(account.user.created_at).getTime()) / 60000;
  if (minutenOud > ONGEDAAN_BINNEN_MINUTEN) {
    throw new BeheerFout("Ongedaan maken kan alleen vlak na het toevoegen.");
  }

  // Heeft de persoon al iets gedaan (taken of meldingen)? Dan weigert de
  // database het weghalen, en blijft alles staan.
  const { error } = await beheer.from("gebruikers").delete().eq("id", vraag.gebruikerId);
  if (error) {
    console.error(error);
    throw new BeheerFout("Deze persoon kan niet meer weggehaald worden. Er is niets veranderd.");
  }
  await beheer.auth.admin.deleteUser(vraag.gebruikerId);
  return { gelukt: true };
}


// ----- E-MAILADRES WIJZIGEN -----
// vraag: { gebruikerId, email }
// deno-lint-ignore no-explicit-any
async function wijzigEmail(beheer: any, vraag: any) {
  const email = controleerEmail(vraag.email);
  const { error } = await beheer.auth.admin.updateUserById(vraag.gebruikerId, {
    email,
    email_confirm: true,   // geen bevestigingsmail nodig
  });
  if (error) throw vertaalAccountFout(error);
  return { gelukt: true };
}


// ----- LATEN STOPPEN -----
// vraag: { gebruikerId }
// Eerst het database-deel (vaste actie zet_gebruiker_stop in
// database/10_stoppen.sql), dan het inlogaccount weg. Lukt dat laatste
// niet, dan zetten we het database-deel terug.
// deno-lint-ignore no-explicit-any
async function laatStoppen(beheer: any, vraag: any, vragerId: string) {
  const id = vraag.gebruikerId;
  if (id === vragerId) {
    throw new BeheerFout("Je kunt jezelf niet laten stoppen. Vraag dat aan een andere beheerder.");
  }

  // Het e-mailadres onthouden, voor "Ongedaan maken"
  const { data: account } = await beheer.auth.admin.getUserById(id);
  const email = account?.user?.email || "";

  const { data: uitslag, error } = await beheer.rpc("zet_gebruiker_stop", { gebruiker_id: id });
  if (error) throw vertaalDatabaseFout(error);

  if (account?.user) {
    const { error: weg } = await beheer.auth.admin.deleteUser(id);
    if (weg) {
      console.error(weg);
      await beheer.rpc("zet_gebruiker_terug", {
        gebruiker_id: id,
        terug_taken: uitslag.taken,
        wordt_beheerder: uitslag.was_beheerder,
        krijgt_mail_bij_gevaar: uitslag.kreeg_gevaar_mail,
      });
      throw new BeheerFout("Stoppen is niet gelukt. Er is niets veranderd. Probeer het opnieuw.", 500);
    }
  }

  return {
    gelukt: true,
    email,                                     // alleen voor "Ongedaan maken"
    taken: uitslag.taken,                      // de taken die weer open staan
    wasBeheerder: uitslag.was_beheerder,
    kreegGevaarMail: uitslag.kreeg_gevaar_mail,
  };
}


// ----- WEER LATEN MEEDOEN -----
// vraag: { gebruikerId, email, taken?, wordtBeheerder?, krijgtGevaarMail? }
// Maakt een nieuw inlogaccount met HETZELFDE nummer als vroeger. Daardoor
// horen de oude taken en meldingen meteen weer bij deze persoon.
// deno-lint-ignore no-explicit-any
async function zetTerug(beheer: any, vraag: any) {
  const id = vraag.gebruikerId;
  const email = controleerEmail(vraag.email);

  const { error: accountFout } = await beheer.auth.admin.createUser({
    id,
    email,
    email_confirm: true,
  });
  if (accountFout) throw vertaalAccountFout(accountFout);

  const { error } = await beheer.rpc("zet_gebruiker_terug", {
    gebruiker_id: id,
    terug_taken: Array.isArray(vraag.taken) ? vraag.taken : [],
    wordt_beheerder: vraag.wordtBeheerder === true,
    krijgt_mail_bij_gevaar: vraag.krijgtGevaarMail === true,
  });
  if (error) {
    await beheer.auth.admin.deleteUser(id);   // account weer weg: niets half doen
    throw vertaalDatabaseFout(error);
  }
  return { gelukt: true };
}


// ----- BACK-UP -----
// Haalt ALLE gegevens op (de geheime sleutel ziet alles, ook wat een
// beheerder in de app niet ziet) plus de inlogaccounts (nummer en
// e-mailadres) en een tijdelijke link naar elke foto. De app haalt de
// foto's op en maakt er met de gegevens een zip-bestand van; dat zet de
// beheerder op SharePoint. Zie BEHEER.md, "Back-up".
//
// Welke tabellen, en waarop ze gesorteerd worden. Komt er later een tabel
// bij, zet hem dan hier ook bij (en in de knop "Back-up terugzetten").
const BACKUP_TABELLEN: Record<string, string[]> = {
  werkgroepen: ["id"],
  plekken: ["id"],
  onderdelen: ["id"],
  externe_partijen: ["id"], // sinds 29_externen.sql (vóór gebruikers: die wijzen ernaar)
  gebruikers: ["id"],
  lidmaatschappen: ["gebruiker", "werkgroep"],
  projecten: ["id"],        // sinds 19_projecten.sql
  taken: ["id"],
  meldingen: ["id"],
  back_ups: ["id"],
};
const BACKUP_VERSIE = 4;   // verhogen als de opbouw van de back-up verandert
                           // (1 = zonder foto's, 2 = met foto's,
                           //  3 = met projecten; terugzetten: 20_herstel_projecten.sql,
                           //  4 = met externe partijen; terugzetten: 29_externen.sql)
const FOTO_MAP = "fotos";
const FOTO_LINK_SECONDEN = 60 * 60;   // de links zijn een uur geldig

// deno-lint-ignore no-explicit-any
async function maakBackup(beheer: any, vragerId: string) {
  const tabellen: Record<string, unknown[]> = {};
  for (const [tabel, sortering] of Object.entries(BACKUP_TABELLEN)) {
    tabellen[tabel] = await haalHeleTabel(beheer, tabel, sortering);
  }

  // De inlogaccounts, per 1000 tegelijk
  const accounts: { id: string; email: string }[] = [];
  for (let pagina = 1; ; pagina++) {
    const { data, error } = await beheer.auth.admin.listUsers({ page: pagina, perPage: 1000 });
    if (error) throw vertaalAccountFout(error);
    // deno-lint-ignore no-explicit-any
    data.users.forEach((u: any) => accounts.push({ id: u.id, email: u.email }));
    if (data.users.length < 1000) break;
  }

  // Alle foto's, met een tijdelijke link per foto
  const fotoPaden = await lijstAlleFotos(beheer);
  const fotoLinks = await maakFotoLinks(beheer, fotoPaden);

  // Onthouden dat er een back-up is gemaakt (tabel back_ups, 12_backup.sql)
  const { error } = await beheer.from("back_ups").insert({ gemaakt_door: vragerId });
  if (error) throw vertaalDatabaseFout(error);

  return {
    gelukt: true,
    versie: BACKUP_VERSIE,
    gemaakt_op: new Date().toISOString(),
    tabellen,
    accounts,
    fotos: fotoPaden,         // welke foto's er zijn (komt in gegevens.json)
    foto_links: fotoLinks,    // alleen om op te halen (niet in gegevens.json)
  };
}

// Alle foto's in de fotomap. Ze staan in mapjes per gebruiker:
// <gebruiker-nummer>/<foto-nummer>.jpg. Geeft een lijst met paden.
// deno-lint-ignore no-explicit-any
async function lijstAlleFotos(beheer: any) {
  const paden: string[] = [];
  for (const ding of await lijstMap(beheer, "")) {
    if (ding.id === null) {
      // Een mapje (mapjes hebben geen id): kijk wat erin zit
      for (const bestand of await lijstMap(beheer, ding.name)) {
        if (bestand.id !== null) paden.push(ding.name + "/" + bestand.name);
      }
    } else {
      paden.push(ding.name);   // een losse foto, niet in een mapje
    }
  }
  return paden;
}

// Wat staat er in één map? Per 1000 tegelijk, tot alles binnen is.
// deno-lint-ignore no-explicit-any
async function lijstMap(beheer: any, map: string) {
  // deno-lint-ignore no-explicit-any
  const alles: any[] = [];
  for (let van = 0; ; van += 1000) {
    const { data, error } = await beheer.storage.from(FOTO_MAP)
      .list(map, { limit: 1000, offset: van, sortBy: { column: "name", order: "asc" } });
    if (error) throw new BeheerFout("De fotomap kon niet worden gelezen. Probeer het opnieuw.", 500);
    alles.push(...data);
    if (data.length < 1000) break;
  }
  return alles;
}

// Maakt een tijdelijke link per foto, per 100 tegelijk.
// Geeft een lijst { pad, url }. Lukt een link niet, dan is url leeg.
// deno-lint-ignore no-explicit-any
async function maakFotoLinks(beheer: any, paden: string[]) {
  const links: { pad: string; url: string }[] = [];
  for (let van = 0; van < paden.length; van += 100) {
    const stukje = paden.slice(van, van + 100);
    const { data, error } = await beheer.storage.from(FOTO_MAP).createSignedUrls(stukje, FOTO_LINK_SECONDEN);
    if (error) throw new BeheerFout("De links naar de foto's konden niet worden gemaakt. Probeer het opnieuw.", 500);
    // deno-lint-ignore no-explicit-any
    data.forEach((link: any, i: number) => links.push({ pad: stukje[i], url: link.signedUrl || "" }));
  }
  return links;
}

// Haalt een hele tabel op. De database geeft hooguit 1000 rijen per keer,
// dus we vragen in stukjes van 1000 tot alles binnen is.
// deno-lint-ignore no-explicit-any
async function haalHeleTabel(beheer: any, tabel: string, sortering: string[]) {
  const alles: unknown[] = [];
  for (let van = 0; ; van += 1000) {
    let vraag = beheer.from(tabel).select("*");
    for (const kolom of sortering) vraag = vraag.order(kolom);
    const { data, error } = await vraag.range(van, van + 999);
    if (error) throw vertaalDatabaseFout(error);
    alles.push(...data);
    if (data.length < 1000) break;
  }
  return alles;
}


// ----- BACK-UP TERUGZETTEN -----
// Gaat in drie delen, zodat de app tussendoor de voortgang kan laten zien.
// Zie BEHEER.md, "Back-up terugzetten".

// Deel 1: de tabellen (vaste actie herstel_backup in database/13_herstel.sql,
// vervangen door de versie met projecten in database/20_herstel_projecten.sql)
// en daarna de inlogaccounts, met hun oude nummer en e-mailadres.
// Je eigen account (zelfde e-mailadres als waarmee je nu bent ingelogd)
// slaan we hier over: dat wisselen we pas in deel 3, anders word je
// halverwege uitgelogd.
// vraag: { gegevens }  (de inhoud van gegevens.json)
// deno-lint-ignore no-explicit-any
async function herstelGegevens(beheer: any, vraag: any, vrager: any) {
  const gegevens = vraag.gegevens;
  const { data: aantallen, error } = await beheer.rpc("herstel_backup", {
    gegevens,
    hersteller: vrager.id,
  });
  if (error) throw vertaalDatabaseFout(error);

  const mijnEmail = String(vrager.email || "").toLowerCase();
  let mijnOudeId = "";
  let accountsTerug = 0;
  const nietGelukt: string[] = [];
  for (const account of gegevens.accounts || []) {
    const email = String(account.email || "").toLowerCase();
    if (account.id === vrager.id) continue;                        // dat ben jij al
    if (email === mijnEmail) { mijnOudeId = account.id; continue; } // jij, in deel 3
    const { error: fout } = await beheer.auth.admin.createUser({
      id: account.id,
      email,
      email_confirm: true,
    });
    if (fout) {
      console.error(fout);
      nietGelukt.push(email);
    } else {
      accountsTerug++;
    }
  }

  return { gelukt: true, aantallen, accountsTerug, nietGelukt, mijnOudeId };
}

// Deel 2: per foto een tijdelijke uploadlink (2 uur geldig). De app zet de
// foto's daarmee één voor één terug in de fotomap.
// vraag: { paden: ["<gebruiker>/<foto>.jpg", …] }  (hooguit 100 tegelijk)
// deno-lint-ignore no-explicit-any
async function maakUploadLinks(beheer: any, vraag: any) {
  const paden: string[] = Array.isArray(vraag.paden) ? vraag.paden.slice(0, 100) : [];
  const links: { pad: string; token: string }[] = [];
  for (const pad of paden) {
    // Alleen gewone fotopaden: "mapje/naam.jpg", geen ".." of rare tekens
    if (!/^[\w-]+\/[\w-]+\.jpg$/.test(pad) && !/^[\w-]+\.jpg$/.test(pad)) {
      links.push({ pad, token: "" });
      continue;
    }
    const { data, error } = await beheer.storage.from(FOTO_MAP).createSignedUploadUrl(pad);
    // Bestaat de foto al? Dan hoeft hij niet terug (token blijft leeg, pad telt als gelukt)
    if (error) {
      const bestaatAl = String(error.message || "").toLowerCase().includes("exist");
      links.push({ pad, token: bestaatAl ? "BESTAAT_AL" : "" });
    } else {
      links.push({ pad, token: data.token });
    }
  }
  return { gelukt: true, links };
}

// Deel 3: je tijdelijke account vervangen door je eigen account uit de
// back-up (zelfde e-mailadres, oud nummer). Daarna ben je uitgelogd en log
// je opnieuw in.
// vraag: { mijnOudeId }  (uit deel 1; leeg = je stond niet in de back-up)
// deno-lint-ignore no-explicit-any
async function rondHerstelAf(beheer: any, vraag: any, vrager: any) {
  const oudeId = String(vraag.mijnOudeId || "");
  if (!oudeId || oudeId === vrager.id) {
    // Je stond niet (met een ander nummer) in de back-up: je blijft zoals je bent
    return { gelukt: true, uitloggen: false };
  }
  // Veiligheid: dat oude nummer moet echt in de teruggezette gegevens staan
  const { data: oud } = await beheer.from("gebruikers").select("id").eq("id", oudeId).maybeSingle();
  if (!oud) throw new BeheerFout("Je eigen gegevens staan niet in de back-up. Er is niets veranderd.");
  // En er mag nog geen inlogaccount met dat oude nummer bestaan
  const { data: bestaand } = await beheer.auth.admin.getUserById(oudeId);
  if (bestaand?.user) throw new BeheerFout("Je oude account bestaat al. Log uit en log opnieuw in.");

  // Eerst onthouden hoe je tijdelijke account eruitziet (gegevens en
  // werkgroepen). Gaat het hieronder mis, dan zetten we dat precies zo terug,
  // zodat je nooit buitengesloten raakt (gebeurde bijna bij een hersteltest).
  const { data: tijdelijk } = await beheer.from("gebruikers").select("*").eq("id", vrager.id).maybeSingle();
  const { data: tijdelijkeLeden } = await beheer.from("lidmaatschappen").select("*").eq("gebruiker", vrager.id);

  // 1. Je tijdelijke gegevens weg (lukt dit niet, dan is er niets veranderd)
  const { error: wegFout } = await beheer.rpc("herstel_tijdelijke_gebruiker_weg", { hersteller: vrager.id });
  if (wegFout) throw vertaalDatabaseFout(wegFout);

  // 2. Je tijdelijke inlogaccount weg
  const { error: deleteFout } = await beheer.auth.admin.deleteUser(vrager.id);
  if (deleteFout) {
    console.error(deleteFout);
    await zetTijdelijkAccountTerug(beheer, vrager, tijdelijk, tijdelijkeLeden, false);
    throw new BeheerFout("Afronden is niet gelukt. Je tijdelijke account is teruggezet. " +
      "Klik op Afronden opnieuw proberen.");
  }

  // 3. Je eigen account uit de back-up, met je oude nummer
  const { error } = await beheer.auth.admin.createUser({ id: oudeId, email: vrager.email, email_confirm: true });
  if (error) {
    console.error(error);
    await zetTijdelijkAccountTerug(beheer, vrager, tijdelijk, tijdelijkeLeden, true);
    throw new BeheerFout("Afronden is niet gelukt. Je tijdelijke account is teruggezet. " +
      "Klik op Afronden opnieuw proberen.");
  }
  return { gelukt: true, uitloggen: true };
}

// Noodstap bij afronden: je tijdelijke account precies zo terugzetten als
// het was. ookInlogaccount = true: ook het inlogaccount opnieuw aanmaken
// (met hetzelfde nummer, zodat je ingelogd blijft). Lukt ook dit niet, dan
// staat in de Logs wat er mis ging (zie BEHEER.md, "Back-up terugzetten").
// deno-lint-ignore no-explicit-any
async function zetTijdelijkAccountTerug(beheer: any, vrager: any, tijdelijk: any, leden: any, ookInlogaccount: boolean) {
  if (ookInlogaccount) {
    const { error } = await beheer.auth.admin.createUser({ id: vrager.id, email: vrager.email, email_confirm: true });
    if (error) console.error("Tijdelijk inlogaccount terugzetten mislukt:", error);
  }
  if (tijdelijk) {
    const { error } = await beheer.from("gebruikers").insert(tijdelijk);
    if (error) console.error("Tijdelijke gebruiker terugzetten mislukt:", error);
  }
  if (leden && leden.length > 0) {
    const { error } = await beheer.from("lidmaatschappen").insert(leden);
    if (error) console.error("Tijdelijke werkgroepen terugzetten mislukt:", error);
  }
}


// ----- HULPJES -----

// ----- WELKOMSTMAIL -----
// vraag: { gebruikerId }
// De functie zoekt de voornaam en het e-mailadres zelf op; de app stuurt
// alleen het nummer. Zo kan er nooit een mail naar een ander adres gaan dan
// waarmee de persoon inlogt.
// deno-lint-ignore no-explicit-any
async function stuurWelkomstmail(beheer: any, vraag: any) {
  if (!BREVO_SLEUTEL || !AFZENDER) {
    console.error("BREVO_API_KEY of AFZENDER_EMAIL ontbreekt bij Secrets.");
    throw new BeheerFout("De welkomstmail kan niet worden verstuurd: de mailinstellingen ontbreken bij Supabase. Zie BEHEER.md.", 500);
  }
  const { data: gebruiker } = await beheer
    .from("gebruikers").select("voornaam, actief").eq("id", vraag.gebruikerId).maybeSingle();
  if (!gebruiker || !gebruiker.actief) throw new BeheerFout("Deze persoon doet niet (meer) mee.");
  const { data: account } = await beheer.auth.admin.getUserById(vraag.gebruikerId);
  const email = account?.user?.email;
  if (!email) throw new BeheerFout("Deze persoon heeft geen e-mailadres in de app.");

  const gelukt = await stuurViaBrevo(email, "Welkom bij de Vrijwilligersapp van Park de Stadshoeve",
    maakWelkomstmail(gebruiker.voornaam, email));
  if (!gelukt) throw new BeheerFout("De welkomstmail is niet verstuurd. Probeer het later opnieuw.", 500);
  return { gelukt: true };
}

// De tekst van de welkomstmail: een gewone tekstversie en een opgemaakte
// (HTML) versie. Tekst aanpassen? Doe het in allebei, en plak de functie
// daarna opnieuw bij Supabase.
function maakWelkomstmail(voornaam: string, email: string) {
  const tekst = [
    "Hallo " + voornaam + ",",
    "",
    "Je kunt nu de Vrijwilligersapp van Park de Stadshoeve gebruiken. Daarin zie je de klussen van je werkgroep, pak je een klus op en meld je iets dat kapot is.",
    "",
    "Zo begin je:",
    "1. Open op je telefoon " + APP_ADRES + " (iPhone: in Safari, Android: in Chrome).",
    "2. Zet de app op je beginscherm. iPhone: tik onderaan op het deel-icoon (vierkantje met pijl) en kies 'Zet op beginscherm'. Android: tik rechtsboven op de drie puntjes en kies 'App installeren'.",
    "3. Open de app via het nieuwe icoon en vul dit e-mailadres in: " + email,
    "4. Je krijgt een mail met een code van 6 cijfers. Vul die in. Daarna blijf je ingelogd.",
    "",
    "Hulp nodig? Tik in de app rechtsboven op Hulp, of vraag het aan de beheerder van de app.",
    "",
    "Groet,",
    "Stichting de Stadshoeve",
  ].join("\n");

  const html = `
    <p>Hallo ${veilig(voornaam)},</p>
    <p>Je kunt nu de <strong>Vrijwilligersapp van Park de Stadshoeve</strong> gebruiken. Daarin zie je de klussen van je werkgroep, pak je een klus op en meld je iets dat kapot is.</p>
    <p><strong>Zo begin je:</strong></p>
    <ol>
      <li>Open op je telefoon <a href="${veilig(APP_ADRES)}">${veilig(APP_ADRES)}</a> (iPhone: in Safari, Android: in Chrome).</li>
      <li>Zet de app op je beginscherm.<br>
          iPhone: tik onderaan op het deel-icoon (vierkantje met pijl) en kies <strong>Zet op beginscherm</strong>.<br>
          Android: tik rechtsboven op de drie puntjes en kies <strong>App installeren</strong>.</li>
      <li>Open de app via het nieuwe icoon en vul dit e-mailadres in: <strong>${veilig(email)}</strong></li>
      <li>Je krijgt een mail met een code van 6 cijfers. Vul die in. Daarna blijf je ingelogd.</li>
    </ol>
    <p><a href="${veilig(APP_ADRES)}" style="display:inline-block;padding:12px 20px;background:#2e5d34;color:#ffffff;text-decoration:none;border-radius:8px;font-weight:bold">Open de app</a></p>
    <p>Hulp nodig? Tik in de app rechtsboven op <strong>Hulp</strong>, of vraag het aan de beheerder van de app.</p>
    <p>Groet,<br>Stichting de Stadshoeve</p>`;

  return { tekst, html };
}

// Maakt tekst veilig voor HTML (zodat getypte tekens als < > & niets doen).
// Zelfde als in de functie "gevaar-mail".
function veilig(tekst: string) {
  return String(tekst)
    .replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;").replaceAll("'", "&#39;");
}

// Stuurt één mail via Brevo. Geeft true als het gelukt is.
// Zelfde als in de functie "gevaar-mail" (elke functie wordt apart geplakt,
// daarom staat dit stukje in allebei).
async function stuurViaBrevo(naar: string, onderwerp: string, inhoud: { tekst: string; html: string }) {
  const antwoord = await fetch("https://api.brevo.com/v3/smtp/email", {
    method: "POST",
    headers: { "api-key": BREVO_SLEUTEL!, "Content-Type": "application/json", "Accept": "application/json" },
    body: JSON.stringify({
      sender: { email: AFZENDER, name: "Park de Stadshoeve - vrijwilligers app" },
      to: [{ email: naar }],
      subject: onderwerp,
      textContent: inhoud.tekst,
      htmlContent: inhoud.html,
    }),
  });
  if (!antwoord.ok) {
    console.error("Brevo weigert (" + antwoord.status + "):", await antwoord.text());
    return false;
  }
  return true;
}


// Maakt het adres netjes (kleine letters, geen spaties) en kijkt of het
// op een e-mailadres lijkt. Geeft het nette adres terug.
function controleerEmail(invoer: unknown) {
  const email = String(invoer || "").trim().toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    throw new BeheerFout("Dit is geen geldig e-mailadres. Controleer het adres.");
  }
  return email;
}

// Zet een fout van de database om in gewone taal. Fouten met code P0001
// hebben we zelf in gewone taal geschreven (zie de SQL-bestanden).
// deno-lint-ignore no-explicit-any
function vertaalDatabaseFout(fout: any) {
  console.error(fout);
  if (fout.code === "P0001") return new BeheerFout(fout.message);
  return new BeheerFout("Er ging iets mis bij de database. Er is niets veranderd. Probeer het opnieuw.", 500);
}

// Zet een fout van het inlogdeel om in gewone taal
// deno-lint-ignore no-explicit-any
function vertaalAccountFout(fout: any) {
  console.error(fout);
  const tekst = String(fout.message || "").toLowerCase();
  if (fout.code === "email_exists" || tekst.includes("already")) {
    return new BeheerFout("Dit e-mailadres is al in gebruik bij iemand anders.");
  }
  if (tekst.includes("not found")) return new BeheerFout("Deze persoon heeft geen inlogaccount meer.");
  return new BeheerFout("Het inlogaccount kon niet worden aangepast. Probeer het opnieuw.", 500);
}
