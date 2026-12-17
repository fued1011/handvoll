#!/bin/sh
# Rechnet die Gründungsrunde neu (ENTWURF_GRUENDUNG.md), Stand nach den Berichtigungen. Aufruf: sh gruendung.sh [ordner]   Dauer rund 50 Minuten.
set -e
cd "$(dirname "$0")"
OUT="${1:-/tmp/gruendung}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | grep -q "^TESTS OK 216/216" || { echo "Tests nicht bestanden"; exit 1; }
A="HV_ILSEK=3 HV_KUNOK=1 HV_OTTIK=1 HV_SCHEUNE=0 HV_GMUL=120 HV_GFRUEH=0"
( env $A "$OUT/sim" jahr 600 > "$OUT/f_basis.csv"; env $A HV_ILSEK=2 HV_KUNOK=2 HV_OTTIK=2 HV_SCHEUNE=2 "$OUT/sim" jahr 600 > "$OUT/f_kombi_sch2.csv"; "$OUT/sim" jahr 700 0 2 > "$OUT/final0.csv" ) &
( env $A HV_ILSEK=2 HV_KUNOK=2 HV_OTTIK=2 "$OUT/sim" jahr 600 > "$OUT/f_kombi.csv"; env $A HV_ILSEK=2 HV_KUNOK=2 HV_OTTIK=2 HV_GMUL=130 "$OUT/sim" jahr 600 > "$OUT/f_kombi_130.csv"; "$OUT/sim" jahr 700 1 2 > "$OUT/final1.csv" ) ; wait
cat "$OUT/final0.csv" "$OUT/final1.csv" > "$OUT/final.csv"
python3 gruendung.py "nach den Berichtigungen=$OUT/f_basis.csv" "Ilse, Kuno, Ottilie Kampf 2=$OUT/f_kombi.csv" "dazu Scheune als zweiter Feuerplatz=$OUT/f_kombi_sch2.csv" "ohne Scheune neu, x1,3=$OUT/f_kombi_130.csv" "neue Grundstellung=$OUT/final.csv" > "$OUT/gruendung.md"
echo "Fertig: $OUT/gruendung.md"
