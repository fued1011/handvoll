#!/bin/sh
# Rechnet das verbundene Jahr aus VERSUCH_JAHR.md neu. Aufruf: sh jahr.sh [ordner]   Dauer auf zwei Kernen rund 35 Minuten.
set -e
# ACHTUNG: Nach diesem Bericht wurden im Modell Fehler behoben (ENTWURF_GRUENDUNG.md, Abschnitt 2). Die Zahlen des Berichts
# erhält man genau nur mit dem Modell seines Commits: git checkout 0454d58 -- docs/kapitelsim  (danach wieder zurück).
# Stand dieses Berichts: Deichmühle zwei Portionen.
export HV_MUEHLE=2 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_NEU=0
# Regelstand dieses Berichts: Ersetzen beim Zuzug noch erlaubt, kein Unterhalt.
export HV_BESESSEN=1 HV_POLSATZ=3
cd "$(dirname "$0")"
OUT="${1:-/tmp/jahr}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | grep -q "^TESTS OK 229/229" || { echo "Tests nicht bestanden"; exit 1; }
for t in 0 1; do ( "$OUT/sim" jahr 6000 $t 2 > "$OUT/j$t.csv"; HV_OHNEFEUER=1 "$OUT/sim" jahr 2000 $t 2 > "$OUT/of$t.csv" ) & done; wait
( HV_ERSATZ=2 "$OUT/sim" jahr 1500 > "$OUT/ers2.csv" ) & ( HV_ERSATZ=4 "$OUT/sim" jahr 1500 > "$OUT/ers4.csv" ) ; wait
python3 jahr.py "$OUT/j0.csv" "$OUT/j1.csv" -- "$OUT/of0.csv" "$OUT/of1.csv" > "$OUT/jahr.md"
echo "Fertig: $OUT/jahr.md"
