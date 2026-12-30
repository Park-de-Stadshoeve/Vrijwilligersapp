#!/usr/bin/env bash
# =====================================================================
# bestanden.sh — controleert of lijstjes in de code nog kloppen
# =====================================================================
# GitHub draait dit bij elke push (zie .github/workflows/controle.yml).
#
#   1. Elk kopje waar hulp.js naar zoekt, staat in HANDLEIDING.md.
#      Anders ontbreekt er in de app stil een stuk hulp.
#   2. Elk script en de opmaak uit index.html staat in APP_BESTANDEN
#      (service-worker.js) en VERSIE_BESTANDEN (app.js). Anders werkt de
#      app niet zonder bereik, of merkt hij een nieuwe versie niet.
#   3. Elk bestand uit die twee lijsten bestaat ook echt.
# =====================================================================
set -uo pipefail
cd "$(dirname "$0")/.."
fouten=0
fout() { echo "FOUT  $1"; fouten=$((fouten + 1)); }

# Geeft de teksten tussen aanhalingstekens uit een lijst in een bestand.
# $1 = bestand, $2 = naam van de lijst
lijst_uit() {
  tr -d '\r' < "$1" | sed -n "/^const $2 = /,/\];/p" | sed 's#//.*##' | grep -oE '"[^"]+"' | tr -d '"'
}

# ----- 1. Kopjes van de hulp -----
# Alles van HULP_PER_SCHERM tot BEHEER_SCHERMEN, zonder uitleg (//) en zonder
# de schermnamen (de tekst vóór een dubbele punt).
kopjes=$(tr -d '\r' < hulp.js \
  | sed -n '/^const HULP_PER_SCHERM/,/^const BEHEER_SCHERMEN/p' \
  | grep -v '^const BEHEER_SCHERMEN' \
  | sed -E 's#//.*##; s#"[^"]+" *:##g' | grep -oE '"[^"]+"' | tr -d '"' | sort -u)
aantal=0
while IFS= read -r kopje; do
  [ -z "$kopje" ] && continue
  aantal=$((aantal + 1))
  tr -d '\r' < HANDLEIDING.md | sed -E 's/^#+ //;t;d' | grep -xF -- "$kopje" > /dev/null \
    || fout "hulp.js zoekt het kopje \"$kopje\", maar dat staat niet in HANDLEIDING.md"
done <<< "$kopjes"
[ "$aantal" -gt 0 ] || fout "geen kopjes gevonden in hulp.js (is de opbouw veranderd?)"
echo "Kopjes van de hulp nagekeken: $aantal"

# ----- 2. Scripts en opmaak uit index.html -----
app_lijst=$(lijst_uit service-worker.js APP_BESTANDEN)
versie_lijst=$(lijst_uit app.js VERSIE_BESTANDEN)
eigen=$(tr -d '\r' < index.html | grep -oE '(<script src|<link rel="stylesheet" href)="[^"]+"' \
  | sed -E 's/.*="([^"]+)"$/\1/' | grep -v '^https:')
aantal=0
for bestand in $eigen; do
  aantal=$((aantal + 1))
  grep -qxF "$bestand" <<< "$app_lijst"    || fout "$bestand staat niet in APP_BESTANDEN (service-worker.js)"
  grep -qxF "$bestand" <<< "$versie_lijst" || fout "$bestand staat niet in VERSIE_BESTANDEN (app.js)"
done
[ "$aantal" -gt 0 ] || fout "geen scripts gevonden in index.html (is de opbouw veranderd?)"
echo "Bestanden uit index.html nagekeken: $aantal"

# ----- 3. Bestaan de bestanden? -----
for bestand in $app_lijst $versie_lijst; do
  [ -e "$bestand" ] || fout "$bestand staat in een lijst, maar bestaat niet"
done

if [ "$fouten" -gt 0 ]; then
  echo "NIET GOED: $fouten fout(en). Voeg niet samen met main."
  exit 1
fi
echo "ALLES GOED."
