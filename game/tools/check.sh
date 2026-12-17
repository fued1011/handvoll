#!/bin/sh
# Protokollprüfung nach Arbeitsregel 5. Aufruf: tools/check.sh <godot> [läufe]
GODOT="${1:-godot}"; RUNS="${2:-200}"; EXPECT=1113
cd "$(dirname "$0")/.." || exit 1
LOG="$(mktemp)"
"$GODOT" --headless --path . -s tests/tests.gd >"$LOG" 2>&1
"$GODOT" --headless --path . -s tools/sim.gd -- "$RUNS" >>"$LOG" 2>&1
if grep -E "SCRIPT ERROR|Parse Error|ERROR:|^FEHLER" "$LOG"; then echo "PRUEFUNG DURCHGEFALLEN: Fehlermarke"; exit 1; fi
grep -q "TESTS OK $EXPECT/$EXPECT" "$LOG" || { echo "PRUEFUNG DURCHGEFALLEN: Tests"; grep TESTS "$LOG"; exit 1; }
grep -q "SIM OK laeufe=$RUNS" "$LOG" || { echo "PRUEFUNG DURCHGEFALLEN: Messlauf"; exit 1; }
grep -E "TESTS OK|SIM OK|^BOT" "$LOG"; echo "PRUEFUNG BESTANDEN"
