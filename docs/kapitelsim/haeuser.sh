#!/bin/sh
# Rechnet die Runde Häuser neu (ENTWURF_HAEUSER.md). Aufruf: sh haeuser.sh [ordner]   Dauer auf zwei Kernen rund 75 Minuten.
set -e
# ACHTUNG: Nach diesem Bericht wurden im Modell Fehler behoben (ENTWURF_GRUENDUNG.md, Abschnitt 2). Die Zahlen des Berichts
# erhält man genau nur mit dem Modell seines Commits: git checkout 629ce98 -- docs/kapitelsim  (danach wieder zurück).
cd "$(dirname "$0")"
OUT="${1:-/tmp/haeuser}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | grep -q "^TESTS OK 216/216" || { echo "Tests nicht bestanden"; exit 1; }
# Teil 1: Hauswerte. Stand davor: Markt an, aber noch keine neuen Häuser im Angebot, Lehrfeuer und Heilhaus in alter Fassung, Gefahren wie im Spielblatt.
# Teil 2: Gegenseite mit dem fertigen Angebot.
lauf() {
  i=0
  while IFS='|' read name envs; do
    i=$((i+1)); [ $((i % 2)) -eq "$1" ] || continue
    env $envs "$OUT/sim" jahr 500 > "$OUT/$name.csv"
  done <<'L'
basis|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100
n1|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=1
n2|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=2
n3|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=3
n4|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=4
n5|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=5
n6|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=6
n7|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=7
n8|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=8
n9|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=9
n10|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE2=10
heil0|HV_NEU=0 HV_LEHR=0 HV_HEIL=0 HV_GMUL=100
heil2|HV_NEU=0 HV_LEHR=0 HV_HEIL=2 HV_GMUL=100
lehr_ilse|HV_NEU=0 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_GABE=6
lehr_doppelt|HV_NEU=0 HV_LEHR=1 HV_HEIL=1 HV_GMUL=100 HV_GABE=6
g100|HV_GMUL=100
g115|HV_GMUL=115
g130|HV_GMUL=130
s115|HV_GMUL=115 HV_GFRUEH=0
s120|X=1
z2|HV_GMUL=115 HV_ZIEL=2
b4|HV_GMUL=115 HV_BESAB=4
L
}
lauf 0 & lauf 1; wait
echo "Fertig. Auswertung: gepaarter Vergleich jeder Datei mit basis.csv über jahr.py (lies), Tabellen wie in ergebnisse/haeuser.md."
