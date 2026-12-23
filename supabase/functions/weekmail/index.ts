// =====================================================================
// Edge Function "weekmail" — het weekoverzicht per e-mail
// =====================================================================
// Wat is dit?
//   Een klein programma dat bij Supabase draait. Het maakt voor één persoon
//   het weekoverzicht en stuurt dat via Brevo. WAT er in de mail komt,
//   zoekt de database op (vaste actie weekmail_gegevens in
//   database/31_weekmail_inhoud.sql). Dit programma maakt er nette tekst van.
//
// Wat kan het nu? (stap 2)
//   Alleen "proef": een beheerder stuurt het overzicht van iemand naar
//   ZICHZELF, om te kijken hoe het eruitziet. De proefmail gaat altijd naar
//   het adres van de beheerder die op de knop tikt, nooit naar een ander.
//   Automatisch versturen op donderdag en de afmeldlink komen in stap 3.
//
// Wie mag het?
//   Alleen een ingelogde, actieve beheerder. Dat controleert deze functie
//   ZELF. Daarom mag "Verify JWT" bij Supabase uit staan (in stap 3 roept
//   de database deze functie aan, zonder inlog).
//
// Wat staat er NIET in de mail? Foto's (die blijven anders voor altijd in
// een mailbox staan), en wie een melding deed.
//
// Secrets: dezelfde als bij "beheer" en "gevaar-mail"
//   BREVO_API_KEY, AFZENDER_EMAIL en APP_ADRES (niet verplicht).
//
// Hoe zet je dit bij Supabase? Zie BEHEER.md, "Weekmail".
// Na een wijziging in dit bestand: opnieuw plakken en Deploy.
// =====================================================================

import { createClient } from "jsr:@supabase/supabase-js@2";

const SUPABASE_ADRES = Deno.env.get("SUPABASE_URL");
const GEHEIME_SLEUTEL = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
const BREVO_SLEUTEL = Deno.env.get("BREVO_API_KEY");
const AFZENDER = Deno.env.get("AFZENDER_EMAIL");
const APP_ADRES = Deno.env.get("APP_ADRES") || "https://app.parkdestadshoeve.nl/";

// De app draait op een andere website dan deze functie; dit staat dat toe
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function antwoord(gegevens: unknown, status = 200) {
  return new Response(JSON.stringify(gegevens), {
    status,
    headers: { ...CORS, "Content-Type": "application/json" },
  });
}

// ----- Hier begint het -----
Deno.serve(async (verzoek) => {
  if (verzoek.method === "OPTIONS") return new Response("ok", { headers: CORS });
  try {
    const db = createClient(SUPABASE_ADRES!, GEHEIME_SLEUTEL!, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    // 1. Wie vraagt dit, en is dat een actieve beheerder?
    const inlog = (verzoek.headers.get("Authorization") || "").replace("Bearer ", "");
    const { data: inlogGegevens } = await db.auth.getUser(inlog);
    const vrager = inlogGegevens?.user;
    if (!vrager?.email) return antwoord({ fout: "Je bent niet (meer) ingelogd. Log opnieuw in." }, 401);
    const { data: ik } = await db
      .from("gebruikers").select("is_beheerder, actief").eq("id", vrager.id).maybeSingle();
    if (!ik?.actief || !ik.is_beheerder) return antwoord({ fout: "Alleen beheerders mogen dit doen." }, 403);

    // 2. Wat moet er gebeuren?
    const vraag = await verzoek.json();
    if (vraag.actie !== "proef") return antwoord({ fout: "Onbekende actie." }, 400);
    if (!BREVO_SLEUTEL || !AFZENDER) {
      return antwoord({ fout: "De mail is nog niet ingesteld (BREVO_API_KEY of AFZENDER_EMAIL ontbreekt)." }, 500);
    }

    // 3. Het overzicht ophalen, er een mail van maken en naar de vrager sturen
    const { data: gegevens, error } = await db
      .rpc("weekmail_gegevens", { persoon: vraag.gebruikerId || vrager.id });
    if (error) {
      console.error(error);
      // P0001 = een uitleg in gewone taal uit de database zelf
      const uitleg = error.code === "P0001" ? error.message : "Er ging iets mis bij de database. Probeer het later opnieuw.";
      return antwoord({ fout: uitleg }, 400);
    }
    const mail = maakWeekmail(gegevens, APP_ADRES);
    const gelukt = await stuurViaBrevo(vrager.email, "PROEF (" + gegevens.voornaam + "): " + mail.onderwerp, mail);
    if (!gelukt) return antwoord({ fout: "De proefmail is niet verstuurd. Probeer het later opnieuw." }, 500);
    return antwoord({ gelukt: true });
  } catch (fout) {
    console.error("Weekmail mislukt:", fout);   // te zien bij Logs
    return antwoord({ fout: "Er ging iets mis. Probeer het later opnieuw." }, 500);
  }
});


// ===== BEGIN OPMAAK =====
// Eerst maken we een lijst van "delen", elk met groepjes regels. Daarna
// zetten we die lijst om in een gewone tekstversie en een opgemaakte (HTML)
// versie. Teksten aanpassen doe je dus maar op één plek.

const HOOGUIT_GEREED = 15;         // meer gereed gemelde taken: "en nog 12 andere"
const HOOGUIT_OMSCHRIJVING = 200;  // langere omschrijving: afkappen met …

// Eén regel in de mail: titel, met daaronder (niet verplicht) details en toelichting.
type Regel = { titel: string; details?: string; toelichting?: string };
type Groep = { kop: string; regels: Regel[] };
type Deel = { kop: string; uitleg: string; groepen: Groep[] };

// "2026-12-24" of een tijdstip → "do 24 dec"
function korteDatum(datum: string) {
  const dag = datum.length === 10 ? new Date(datum + "T12:00:00Z") : new Date(datum);
  return dag.toLocaleDateString("nl-NL", {
    timeZone: "Europe/Amsterdam", weekday: "short", day: "numeric", month: "short",
  });
}

function kortAf(tekst: string | null) {
  const net = (tekst || "").trim();
  return net.length > HOOGUIT_OMSCHRIJVING ? net.slice(0, HOOGUIT_OMSCHRIJVING).trim() + "…" : net;
}

// deno-lint-ignore no-explicit-any
function maakDelen(g: any): Deel[] {
  // deno-lint-ignore no-explicit-any
  const titel = (t: any) => "T" + t.nr + ": " + t.titel;
  // deno-lint-ignore no-explicit-any
  const wanneer = (t: any) => (t.te_laat ? "⚠ te laat, uiterlijk " : "uiterlijk ") + korteDatum(t.deadline);
  // Uitgebreid: met plek, werkgroep, datum en omschrijving
  // deno-lint-ignore no-explicit-any
  const uitgebreid = (t: any): Regel => ({
    titel: titel(t),
    details: [t.plek, t.werkgroep, wanneer(t)].join(" · "),
    toelichting: kortAf(t.omschrijving),
  });
  // Kort: alles op één regel
  // deno-lint-ignore no-explicit-any
  const kort = (t: any): Regel => ({ titel: titel(t) });
  // deno-lint-ignore no-explicit-any
  const kortMetWerkgroep = (t: any): Regel => ({
    titel: titel(t) + " (" + t.werkgroep +
      (t.deadline ? ", " + (t.te_laat ? "⚠ te laat: " : "") + korteDatum(t.deadline) : "") + ")",
  });
  // deno-lint-ignore no-explicit-any
  const gereed = (t: any): Regel => ({
    titel: titel(t),
    details: "Gedaan door " + (t.gereed_door || "iemand"),
    toelichting: t.opmerking ? "💬 " + kortAf(t.opmerking) : "",
  });
  // deno-lint-ignore no-explicit-any
  const gereedGroep = (taken: any[]): Groep => {
    const regels = taken.slice(0, HOOGUIT_GEREED).map(gereed);
    const rest = taken.length - regels.length;
    if (rest > 0) regels.push({ titel: "… en nog " + rest + (rest === 1 ? " andere taak." : " andere taken.") + " Bekijk ze in de app." });
    return { kop: "", regels };
  };
  // deno-lint-ignore no-explicit-any
  const metDatum = (taken: any[]) => taken.filter((t) => t.deadline);
  // deno-lint-ignore no-explicit-any
  const zonderDatum = (taken: any[]) => taken.filter((t) => !t.deadline);

  const delen: Deel[] = [
    {
      kop: "Jouw taken", uitleg: "",
      groepen: [
        // deno-lint-ignore no-explicit-any
        { kop: "Te laat", regels: g.jouw_taken.filter((t: any) => t.te_laat).map(uitgebreid) },
        // deno-lint-ignore no-explicit-any
        { kop: "De komende 2 weken", regels: metDatum(g.jouw_taken).filter((t: any) => !t.te_laat).map(uitgebreid) },
        { kop: "Zonder datum", regels: zonderDatum(g.jouw_taken).map(kort) },
        {
          kop: "Niet meer van jou",
          // deno-lint-ignore no-explicit-any
          regels: g.overgedragen.map((t: any) => ({
            titel: titel(t),
            details: t.naar ? "Deze taak is overgedragen aan " + t.naar + "." : "Deze taak is nu van niemand.",
          })),
        },
      ],
    },
    {
      kop: "Wie pakt dit op?",
      uitleg: "Deze taken zijn nog van niemand. Kun je er een doen? Open de app en tik op 'Ik doe dit'.",
      groepen: [
        { kop: "Jouw werkgroepen", regels: metDatum(g.vrij_eigen).map(uitgebreid) },
        { kop: "Jouw werkgroepen, zonder datum", regels: zonderDatum(g.vrij_eigen).map(kort) },
        { kop: "Andere werkgroepen", regels: g.vrij_ander.map(kortMetWerkgroep) },
      ],
    },
    {
      kop: "Jouw meldingen", uitleg: "Dit gebeurde er de afgelopen week met wat jij hebt gemeld.",
      groepen: [{
        kop: "",
        // deno-lint-ignore no-explicit-any
        regels: g.meldingen.map((m: any) => ({
          titel: "M" + m.nr + ": " + m.plek + " – " + ({
            "Taak gemaakt": "er is een taak van gemaakt",
            "Gereed": "✓ gereed",
            "Geen actie nodig": "geen actie nodig",
          } as Record<string, string>)[m.status],
          details: kortAf(m.toelichting),
          toelichting: m.reden ? "Reden: " + kortAf(m.reden) : m.opmerking ? "💬 " + kortAf(m.opmerking) : "",
        })),
      }],
    },
    {
      kop: "Door jou gemaakt en nu gereed", uitleg: "", groepen: [gereedGroep(g.gemaakt_gereed)],
    },
    {
      kop: "Gereed in je werkgroep", uitleg: "", groepen: [gereedGroep(g.werkgroep_gereed)],
    },
  ];

  // Alleen voor bestuur en coördinator (anders stuurt de database dit niet mee)
  if (g.bestuur) {
    const b = g.bestuur;
    const regels: Regel[] = [];
    if (b.nieuwe_meldingen > 0) {
      regels.push({
        titel: (b.nieuwe_meldingen === 1 ? "1 nieuwe melding wacht" : b.nieuwe_meldingen + " nieuwe meldingen wachten") + " op afhandeling",
        details: "De oudste is van " + korteDatum(b.oudste) + "." +
          (b.gevaarlijk > 0 ? " ⚠ Gevaarlijk: " + b.gevaarlijk + "." : ""),
      });
    }
    if (b.te_laat > 0) {
      regels.push({
        titel: b.te_laat === 1 ? "1 taak is te laat" : b.te_laat + " taken zijn te laat",
        details: "Van alle werkgroepen samen. Tik in de app op Overzicht.",
      });
    }
    delen.push({ kop: "Voor het bestuur", uitleg: "", groepen: [{ kop: "", regels }] });
  }

  // Lege groepjes en lege delen weglaten
  return delen
    .map((deel) => ({ ...deel, groepen: deel.groepen.filter((groep) => groep.regels.length > 0) }))
    .filter((deel) => deel.groepen.length > 0);
}

// Maakt van de gegevens uit de database de hele mail
// deno-lint-ignore no-explicit-any
function maakWeekmail(gegevens: any, appAdres: string) {
  const delen = maakDelen(gegevens);
  const begroeting = "Hallo " + gegevens.voornaam + ",";
  const inleiding = delen.length > 0
    ? "Dit is je weekoverzicht van Park de Stadshoeve."
    : "Er is deze week niets te melden: je hebt geen open taken voor de komende 2 weken, en er zijn geen taken die nog iemand zoeken.";
  const einde = "Je krijgt deze mail elke donderdag. Wil je hem niet meer? Laat het de beheerder van de app weten.";

  // --- Gewone tekst ---
  const regels = [begroeting, "", inleiding];
  for (const deel of delen) {
    regels.push("", "== " + deel.kop + " ==");
    if (deel.uitleg) regels.push(deel.uitleg);
    for (const groep of deel.groepen) {
      if (groep.kop) regels.push("", groep.kop + ":");
      for (const regel of groep.regels) {
        regels.push("- " + regel.titel);
        if (regel.details) regels.push("  " + regel.details);
        if (regel.toelichting) regels.push("  " + regel.toelichting);
      }
    }
  }
  regels.push("", "Open de app: " + appAdres, "", "Groet,", "Park de Stadshoeve", "", einde);

  // --- Opgemaakt (HTML). veilig() maakt getypte tekst onschadelijk. ---
  const htmlDelen = delen.map((deel) => `
    <h2 style="font-size:20px;color:#1f3d0c;border-bottom:4px solid #98c058;padding-bottom:4px;margin:32px 0 8px">${veilig(deel.kop)}</h2>
    ${deel.uitleg ? `<p style="margin:0 0 8px">${veilig(deel.uitleg)}</p>` : ""}
    ${deel.groepen.map((groep) => `
      ${groep.kop ? `<h3 style="font-size:16px;margin:16px 0 4px">${veilig(groep.kop)}</h3>` : ""}
      <ul style="margin:0;padding-left:20px">
        ${groep.regels.map((regel) => `<li style="margin:0 0 8px">` +
          (regel.details ? `<strong>${veilig(regel.titel)}</strong><br>${veilig(regel.details)}` : veilig(regel.titel)) +
          (regel.toelichting ? `<br><span style="color:#555555">${veilig(regel.toelichting)}</span>` : "") +
          `</li>`).join("")}
      </ul>`).join("")}`).join("");
  const html = `
    <div style="font-family:Arial,Helvetica,sans-serif;font-size:16px;line-height:1.5;color:#1a1a1a;max-width:600px">
    <p>${veilig(begroeting)}</p>
    <p>${veilig(inleiding)}</p>
    ${htmlDelen}
    <p style="margin:32px 0 16px"><a href="${veilig(appAdres)}" style="display:inline-block;padding:12px 20px;background:#2e5d34;color:#ffffff;text-decoration:none;border-radius:8px;font-weight:bold">Open de app</a></p>
    <p>Groet,<br>Park de Stadshoeve</p>
    <p style="font-size:14px;color:#555555;border-top:1px solid #cccccc;padding-top:12px">${veilig(einde)}</p>
    </div>`;

  return { onderwerp: "Weekoverzicht Park de Stadshoeve", tekst: regels.join("\n"), html };
}

// Maakt tekst veilig voor HTML (zodat getypte tekens als < > & niets doen).
// Zelfde als in "beheer" en "gevaar-mail": elke functie wordt apart geplakt.
function veilig(tekst: string) {
  return String(tekst)
    .replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;").replaceAll("'", "&#39;");
}
// ===== EINDE OPMAAK =====


// Stuurt één mail via Brevo. Geeft true als het gelukt is.
async function stuurViaBrevo(naar: string, onderwerp: string, inhoud: { tekst: string; html: string }) {
  const uitkomst = await fetch("https://api.brevo.com/v3/smtp/email", {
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
  if (!uitkomst.ok) {
    console.error("Brevo weigert (" + uitkomst.status + "):", await uitkomst.text());
    return false;
  }
  return true;
}
