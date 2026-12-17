#!/bin/sh
# Rechnet die neue Teststrecke und alle Entwurfsvarianten aus ENTWURF_DRUCK.md neu. Aufruf: sh strecke.sh [ordner]
# Dauer auf zwei Kernen rund 40 Minuten.
set -e
# Diese Reihen gehören zum ursprünglichen Spielblatt. Die Grundstellung des Modells ist seit der Zusage vom 16.12.2026 die neue Regel.
export HV_MIN=4 HV_SKAL=0 HV_SENTA=0 HV_ILSE=3 HV_OTTI=1 HV_LAGER=0 HV_KUECHE=0 HV_GERB=0 HV_LEHR=0 HV_HEIL=1 HV_MUEHLE=2
cd "$(dirname "$0")"
OUT="${1:-/tmp/strecke}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | grep -q "^TESTS OK 229/229" || { echo "Tests nicht bestanden"; exit 1; }
lauf() { # $1 = Teil
  i=0
  while IFS='|' read name envs modus; do
    i=$((i+1)); [ $((i % 2)) -eq "$1" ] || continue
    env $envs "$OUT/sim" $modus > "$OUT/$name.csv"
  done <<'L'
w_basis|HV_MEHR=3|winterkurz 30
w_ohnefeuer|HV_MEHR=3 HV_OHNEFEUER=1|winterkurz 30
w_min6|HV_MEHR=3 HV_MIN=6|winterkurz 30
w_min6_ohnefeuer|HV_MEHR=3 HV_MIN=6 HV_OHNEFEUER=1|winterkurz 30
w_min7|HV_MEHR=3 HV_MIN=7|winterkurz 30
w_skal4|HV_MEHR=3 HV_SKAL=4|winterkurz 30
w_faul|HV_MEHR=3 HV_FAUL=1|winterkurz 30
w_faul_ohnefeuer|HV_MEHR=3 HV_FAUL=1 HV_OHNEFEUER=1|winterkurz 30
w_h_skal|HV_MEHR=3 HV_MIN=0 HV_SKAL=4|winterkurz 30
w_h_skal_ohnefeuer|HV_MEHR=3 HV_MIN=0 HV_SKAL=4 HV_OHNEFEUER=1|winterkurz 30
w_h_faul|HV_MEHR=3 HV_MIN=0 HV_FAUL=1|winterkurz 30
w_h_skal_senta2|HV_MEHR=3 HV_MIN=0 HV_SKAL=4 HV_SENTA=2|winterkurz 30
w_senta1|HV_MEHR=3 HV_SENTA=1|winterkurz 30
w_senta2|HV_MEHR=3 HV_SENTA=2|winterkurz 30
w_senta3|HV_MEHR=3 HV_SENTA=3|winterkurz 30
f_basis|HV_ACT=3|fruehling 10
f_ohnefeuer|HV_ACT=3 HV_OHNEFEUER=1|fruehling 10
f_ilse2|HV_ACT=3 HV_ILSE=2|fruehling 10
f_ilse1|HV_ACT=3 HV_ILSE=1|fruehling 10
f_falk2|HV_ACT=3 HV_FALK=2|fruehling 10
f_senta1|HV_ACT=3 HV_SENTA=1|fruehling 10
f_faul|HV_ACT=3 HV_FAUL=1|fruehling 10
f_haelfte|HV_ACT=3 HV_MIN=0|fruehling 10
f_otti2|HV_ACT=3 HV_OTTI=2|fruehling 10
f_lager|HV_ACT=3 HV_ILSE=2 HV_LAGER=3|fruehling 10
f_paket|HV_ACT=3 HV_ILSE=2 HV_LAGER=3 HV_OTTI=2 HV_SENTA=2 HV_MIN=0|fruehling 10
f_paket_ohnefeuer|HV_ACT=3 HV_ILSE=2 HV_LAGER=3 HV_OTTI=2 HV_SENTA=2 HV_MIN=0 HV_OHNEFEUER=1|fruehling 10
L
}
lauf 0 & lauf 1; wait
python3 strecke.py "$OUT" > "$OUT/strecke.md"
echo "Fertig: $OUT/strecke.md"
