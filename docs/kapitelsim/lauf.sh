#!/bin/sh
# Baut die Simulation, prüft die Regeln und rechnet alle Reihen des Versuchsberichts neu.
# Aufruf: sh lauf.sh [ordner]   Dauer auf zwei Kernen rund eine Stunde.
set -e
# Diese Reihen gehören zum ursprünglichen Spielblatt. Die Grundstellung des Modells ist seit der Zusage vom 16.12.2026 die neue Regel.
export HV_MIN=4 HV_SKAL=0 HV_SENTA=0 HV_ILSE=3 HV_OTTI=1 HV_LAGER=0 HV_KUECHE=0 HV_GERB=0 HV_LEHR=0 HV_HEIL=1 HV_MUEHLE=2
cd "$(dirname "$0")"
OUT="${1:-/tmp/kapitelsim}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | tee "$OUT/test.txt"
grep -q "^TESTS OK 181/181" "$OUT/test.txt" || { echo "Tests nicht bestanden"; exit 1; }
for t in 0 1; do ( "$OUT/sim" winter 60 $t 2 > "$OUT/w$t.csv"; "$OUT/sim" fruehling 40 $t 2 > "$OUT/f$t.csv" ) & done; wait
python3 auswertung.py "$OUT"/w?.csv "$OUT"/f?.csv > "$OUT/tabellen.md"
# Gegenproben: weniger Handlungen, stärkere Gefahren
for v in "HV_ACT=4" "HV_ACT=3" "HV_ACT=2" "HV_GMUL=150" "HV_OHNEFEUER=1" "HV_ACT=3 HV_OHNEFEUER=1" "HV_MEHR=3" "HV_MEHR=3 HV_OHNEFEUER=1"; do
  n=$(echo $v | tr -d '=_ ')
  ( env $v "$OUT/sim" winterkurz 30 > "$OUT/g_w_$n.csv" ) &
  ( env $v "$OUT/sim" fruehling 6 > "$OUT/g_f_$n.csv" ) &
  wait
done
for t in 0 1; do ( HV_MEHR=3 "$OUT/sim" hausprobe 40 $t 2 > "$OUT/h12_$t.csv" ) & done; wait
python3 gegenprobe.py "$OUT" > "$OUT/gegenproben.md"
echo "Fertig: $OUT/tabellen.md und $OUT/gegenproben.md"
