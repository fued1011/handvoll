#!/bin/sh
# Rechnet die Proben zu den fünf offenen Punkten neu (ENTWURF_FUENF_PUNKTE.md). Aufruf: sh fuenf.sh [ordner]   Dauer auf zwei Kernen rund 65 Minuten.
# Stand des Modells: der Commit dieses Skripts. Jede Reihe 300 Dörfer mal drei Pläne, gepaart mit ihrer Grundreihe.
set -e
export HV_STAND=1612   # die Proben vergleichen gegen den Stand vor der Zusage
cd "$(dirname "$0")"
OUT="${1:-/tmp/fuenf}"; mkdir -p "$OUT"
gcc -O3 -march=native -Wall -o "$OUT/sim" sim.c
"$OUT/sim" test | grep -q "^TESTS OK 229/229" || { echo "Tests nicht bestanden"; exit 1; }
cat > "$OUT/reihen.txt" <<'R'
basis
wald10 HV_WALD=10
wald11 HV_WALD=11
wald13 HV_WALD=13
vor15 HV_VORHUT=15
vor15_wald10 HV_VORHUT=15 HV_WALD=10
vor14_wald11 HV_VORHUT=14 HV_WALD=11
s_basis HV_P2=S
s_leer1 HV_P2=S HV_SLEER=1
s_leer2 HV_P2=S HV_SLEER=2
s_gef HV_P2=S HV_SGEF=1
s_eigen HV_P2=S HV_SEIGEN=1
s_eigen_leer1 HV_P2=S HV_SEIGEN=1 HV_SLEER=1
s_eigen_leer2 HV_P2=S HV_SEIGEN=1 HV_SLEER=2
s_schieb2 HV_P2=S HV_SCHIEB=2
o_basis HV_P1=O
o_vor HV_P1=O HV_OTTIF=1
o_hilf HV_P1=O HV_OTTIF=2
o_arbeit HV_P1=O HV_OTTIF=3
o_33 HV_P1=O HV_OTTIK=3 HV_OTTI=3
o_23 HV_P1=O HV_OTTI=3
o_hilf_23 HV_P1=O HV_OTTIF=2 HV_OTTI=3
sch_basis HV_HOF=2
sch_2 HV_HOF=2 HV_SCHN=2
sch_immer HV_HOF=2 HV_SCHN=99
g_web HV_GABE2=4
g_webk HV_GABE2=4 HV_WEBK=1
g_schm HV_GABE2=3
g_schmt HV_GABE2=3 HV_SCHMT=1
g_schmk HV_GABE2=3 HV_SCHMT=2
g_schm3 HV_GABE2=3 HV_SCHMT=3
g_schm4 HV_GABE2=3 HV_SCHMT=4
g_back HV_GABE2=2
g_backex HV_GABE2=2 HV_BACKEX=1
g_back2 HV_GABE2=2 HV_BACKEX=2
g_back3 HV_GABE2=2 HV_BACKEX=3
g_wacht HV_GABE2=1
g_wacht6 HV_GABE2=1 HV_WACHTAB=6
g_wacht8 HV_GABE2=1 HV_WACHTAB=8
g_kap HV_GABE2=9
g_kap1 HV_GABE2=9 HV_KAP=1
g_saege HV_GABE=11
g_gerb HV_GABE=3
g_kueche HV_GABE=1
komb HV_VORHUT=14 HV_WALD=11 HV_SLEER=1 HV_OTTIF=2 HV_OTTI=3 HV_SCHN=99
komb135 HV_VORHUT=14 HV_WALD=11 HV_SLEER=1 HV_OTTIF=2 HV_OTTI=3 HV_SCHN=99 HV_GMUL=135 HV_GFRUEH=0
komb140 HV_VORHUT=14 HV_WALD=11 HV_SLEER=1 HV_OTTIF=2 HV_OTTI=3 HV_SCHN=99 HV_GMUL=140 HV_GFRUEH=0
R
cd "$OUT"
xargs -P 2 -L 1 sh -c 'n=$0; env "$@" ./sim jahr 300 > $n.csv' < reihen.txt
cd - > /dev/null
python3 fuenf.py "$OUT" > "$OUT/fuenf.md"
echo "Fertig: $OUT/fuenf.md"
