#!/bin/sh
# Rechnet die Entwurfsrunde Zuzug neu (ENTWURF_ZUZUG.md). Aufruf: sh zuzug.sh [ordner]   Dauer auf zwei Kernen rund 100 Minuten.
set -e
# ACHTUNG: Nach diesem Bericht wurden im Modell Fehler behoben (ENTWURF_GRUENDUNG.md, Abschnitt 2). Die Zahlen des Berichts
# erhält man genau nur mit dem Modell seines Commits: git checkout 089c249 -- docs/kapitelsim  (danach wieder zurück).
# Stand dieses Berichts: Deichmühle zwei Portionen.
export HV_MUEHLE=2 HV_LEHR=0 HV_HEIL=1 HV_GMUL=100 HV_NEU=0
# Regelstand dieses Berichts: Ersetzen beim Zuzug noch erlaubt, kein Unterhalt.
export HV_BESESSEN=1 HV_POLSATZ=5
cd "$(dirname "$0")"
OUT="${1:-/tmp/zuzug}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | grep -q "^TESTS OK 189/189" || { echo "Tests nicht bestanden"; exit 1; }
lauf() {
  i=0
  while IFS='|' read name n envs; do
    i=$((i+1)); [ $((i % 2)) -eq "$1" ] || continue
    env $envs "$OUT/sim" jahr $n > "$OUT/$name.csv"
  done <<'L'
basis|3000|X=1
bes2|3000|HV_BESESSEN=2
zaeh|2400|HV_ZAEH=1
hausknecht|2400|HV_HAUSKNECHT=1
zaeh_hausknecht|2400|HV_ZAEH=1 HV_HAUSKNECHT=1
portion3|2400|HV_BESESSEN=2 HV_BESAB=2
portion3_zaeh|2400|HV_BESESSEN=2 HV_BESAB=2 HV_ZAEH=1
p_HVPOL1HVAUSB0|1200|HV_POL=1 HV_AUSB=0
p_HVPOL1HVAUSB1|1200|HV_POL=1 HV_AUSB=1
a_pol0|600|HV_POL=0
a_pol3|600|HV_POL=3
a_pol5|600|HV_POL=5
a_pol1|600|HV_POL=1
u3_pol0|600|HV_BESESSEN=2 HV_BESAB=3 HV_POL=0
u3_pol3|600|HV_BESESSEN=2 HV_BESAB=3 HV_POL=3
u3_pol5|600|HV_BESESSEN=2 HV_BESAB=3 HV_POL=5
u3_pol1|600|HV_BESESSEN=2 HV_BESAB=3 HV_POL=1
L
}
lauf 0 & lauf 1; wait
python3 zuzug.py "$OUT" > "$OUT/zuzug.md"
echo "Fertig: $OUT/zuzug.md"
