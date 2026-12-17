#!/bin/sh
# Rechnet Sommer, Herbst und die Zahlenproben aus VERSUCH_SOMMER_HERBST.md neu. Aufruf: sh sommerherbst.sh [ordner]
# Dauer auf zwei Kernen rund 30 Minuten. Grundstellung des Modells ist der zugesagte Regelstand.
set -e
# ACHTUNG: Nach diesem Bericht wurden im Modell Fehler behoben (ENTWURF_GRUENDUNG.md, Abschnitt 2). Die Zahlen des Berichts
# erhält man genau nur mit dem Modell seines Commits: git checkout d4ac6a9 -- docs/kapitelsim  (danach wieder zurück).
# Stand dieses Berichts: Deichmühle zwei Portionen.
export HV_MUEHLE=2 HV_LEHR=0 HV_HEIL=1
# Diese Reihen gehören zum Regelstand vor der zweiten Zusage (Lager ohne Lohn, Senta schiebt 2, Küche mit Handlung, Gerberei auf die Gelegenheit).
export HV_LAGER=0 HV_SCHIEB=2 HV_KUECHE=0 HV_GERB=0
cd "$(dirname "$0")"
OUT="${1:-/tmp/sommerherbst}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | grep -q "^TESTS OK 216/216" || { echo "Tests nicht bestanden"; exit 1; }
lauf() {
  i=0
  while IFS='|' read name envs modus; do
    i=$((i+1)); [ $((i % 2)) -eq "$1" ] || continue
    env $envs "$OUT/sim" $modus > "$OUT/$name.csv"
  done <<'L'
so_a|X=1|sommer 6 0 2
so_b|X=1|sommer 6 1 2
he_a|X=1|herbst 8 0 2
he_b|X=1|herbst 8 1 2
so_ohnefeuer|HV_OHNEFEUER=1|sommer 4
he_ohnefeuer|HV_OHNEFEUER=1|herbst 4
so_act3|HV_ACT=3|sommer 4
he_act3|HV_ACT=3|herbst 4
f_lager0|HV_ACT=3|fruehling 8
f_lager2|HV_ACT=3 HV_LAGER=2|fruehling 8
f_lager3|HV_ACT=3 HV_LAGER=3|fruehling 8
f_schieb3|HV_ACT=3 HV_SCHIEB=3|fruehling 8
f_lager2_schieb3|HV_ACT=3 HV_LAGER=2 HV_SCHIEB=3|fruehling 8
w_schieb2|HV_MEHR=3|winterkurz 30
w_schieb3|HV_MEHR=3 HV_SCHIEB=3|winterkurz 30
k_basis|HV_MEHR=3|einhaus 0 40
k_nurhandlung|HV_MEHR=3 HV_KUECHE=1|einhaus 0 40
k_nurrueckkehr|HV_MEHR=3 HV_KUECHE=2|einhaus 0 40
g_basis|HV_MEHR=3|einhaus 2 40
g_essen|HV_MEHR=3 HV_GERB=1|einhaus 2 40
g_felle|HV_MEHR=3 HV_GERB=2|einhaus 2 40
L
}
lauf 0 & lauf 1; wait
python3 sommerherbst.py "$OUT" > "$OUT/sommerherbst.md"
echo "Fertig: $OUT/sommerherbst.md (Zahlenproben: siehe ergebnisse/zahlenproben.md für die Auswertungsschritte)"
