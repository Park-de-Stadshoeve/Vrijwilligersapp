#!/usr/bin/env bash
# =====================================================================
# sql-tests.sh — bouwt een lege database op en draait alle SQL-tests
# =====================================================================
# GitHub draait dit bij elke push (zie .github/workflows/controle.yml).
#
# Wat doet het?
#   1. Nagebootste Supabase klaarzetten.
#   2. Alle SQL-bestanden met een nummer uitvoeren, op volgorde (01, 02, ...).
#   3. Alle bestanden database/test_*.sql uitvoeren en de uitkomsten lezen.
#   Een nieuw bestand gaat vanzelf mee: je hoeft hier niets aan te passen.
#
# Wanneer is het fout?
#   - een SQL-bestand geeft een foutmelding, of
#   - in de kolom "goed" staat iets anders dan "goed", of
#   - een testbestand geeft geen enkele uitkomst.
#
# Met welke database? Dat staat in de variabelen PGHOST, PGUSER enzovoort,
# die het bestand controle.yml invult. Dat is altijd de lege database die
# GitHub net heeft gemaakt, nooit DEV of PROD.
# =====================================================================
set -uo pipefail
cd "$(dirname "$0")/.."

# Slot: alleen op deze computer zelf, nooit een database op internet
if [ "${PGHOST:-}" != "localhost" ]; then
  echo "Gestopt: dit script mag alleen op een lege database op localhost."
  exit 1
fi

# psql is het programma dat SQL naar de database stuurt.
# ON_ERROR_STOP=1 = stop bij de eerste foutmelding.
export PGOPTIONS="-c client_min_messages=warning"
voer_uit() { psql -X -q -v ON_ERROR_STOP=1 "$@"; }

echo "=== Database opbouwen ==="
opbouwen() {
  echo "  $1"
  voer_uit -o /dev/null -f "$1" || { echo "FOUT: $1 geeft een foutmelding (zie hierboven)."; exit 1; }
}
opbouwen tests/nagebootste_supabase.sql
for bestand in database/[0-9][0-9]_*.sql; do
  opbouwen "$bestand"
  case "$bestand" in
    database/14_*) opbouwen tests/testgegevens.sql ;;
  esac
done

echo
echo "=== Tests ==="
totaal=0
mislukt=0
for bestand in database/test_*.sql; do
  # -At = alleen de regels, zonder opmaak. -F = streepje tussen de kolommen.
  if ! uitkomst=$(voer_uit -At -F ' | ' -f "$bestand" 2>&1); then
    echo "FOUT  $bestand stopte met een foutmelding:"
    echo "$uitkomst" | sed 's/^/        /'
    mislukt=$((mislukt + 1))
    continue
  fi
  # Een uitkomst begint met het nummer van de test
  regels=$(echo "$uitkomst" | grep -cE '^[0-9]+ \| ' || true)
  slecht=$(echo "$uitkomst" | grep -E '^[0-9]+ \| ' | grep -vE ' \| goed$' || true)
  totaal=$((totaal + regels))
  if [ "$regels" -eq 0 ]; then
    echo "FOUT  $bestand gaf geen uitkomsten"
    mislukt=$((mislukt + 1))
  elif [ -n "$slecht" ]; then
    echo "FOUT  $bestand (nummer | wat | verwacht | uitkomst):"
    echo "$slecht" | sed 's/^/        /'
    mislukt=$((mislukt + 1))
  else
    echo "goed  $bestand ($regels tests)"
  fi
done

echo
if [ "$mislukt" -gt 0 ]; then
  echo "NIET GOED: $mislukt testbestand(en) met een fout. Voeg niet samen met main."
  exit 1
fi
echo "ALLES GOED: $totaal tests."
