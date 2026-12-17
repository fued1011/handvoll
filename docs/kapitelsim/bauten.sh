#!/bin/sh
# Rechnet die Entwurfsrunde Bauten neu (ENTWURF_BAUTEN.md). Aufruf: sh bauten.sh [ordner]   Dauer auf zwei Kernen rund 45 Minuten.
# Grundstellung: kein Ersetzen, Unterhalt ab dem vierten Besonderen.
set -e
# ACHTUNG: Nach diesem Bericht wurden im Modell Fehler behoben (ENTWURF_GRUENDUNG.md, Abschnitt 2). Die Zahlen des Berichts
# erhält man genau nur mit dem Modell seines Commits: git checkout 230d8af -- docs/kapitelsim  (danach wieder zurück).
# Stand dieses Berichts: Deichmühle zwei Portionen, noch kein Markt am Kapitelwechsel.
export HV_MUEHLE=2 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_NEU=0 HV_OHNEMARKT=1
cd "$(dirname "$0")"
OUT="${1:-/tmp/bauten}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | grep -q "^TESTS OK 229/229" || { echo "Tests nicht bestanden"; exit 1; }
lauf() {
  i=0
  while IFS='|' read name envs; do
    i=$((i+1)); [ $((i % 2)) -eq "$1" ] || continue
    env $envs "$OUT/sim" jahr 500 > "$OUT/$name.csv"
  done <<'L'
basis|X=1
g1|HV_GABE=1
g3|HV_GABE=3
g4|HV_GABE=4
g6|HV_GABE=6
g7|HV_GABE=7
g8|HV_GABE=8
g9|HV_GABE=9
g10|HV_GABE=10
g11|HV_GABE=11
g12|HV_GABE=12
g13|HV_GABE=13
m1|HV_MARKT=1
m2|HV_MARKT=2
m3|HV_MARKT=3
m2k|HV_MARKT=2 HV_HAUSKNECHT=1
L
}
lauf 0 & lauf 1; wait
echo "Fertig. Auswertung wie in ergebnisse/bauten.md: gepaarter Vergleich jeder Datei mit basis.csv über jahr.py (lies)."
