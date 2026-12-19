#!/usr/bin/env bash
# Tests und Bots mit Protokollprüfung. Ein Rückgabewert beweist nichts: Es zählen die Marken im Protokoll.
# Aufruf: spiel/tools/check.sh [pfad-zu-godot] [läufe]
set -u
GODOT="${1:-/home/claude/tools/godot}"
LAEUFE="${2:-100}"
EXPECT=1370                     # Zahl der Tests. Ändert sie sich, hier anpassen.
BOTS=4
ORT="$(cd "$(dirname "$0")/.." && pwd)"
LOG="$(mktemp -d)"
FEHLER=0

pruefe() {  # name, protokoll, erwartete marke
	if grep -E "SCRIPT ERROR|Parse Error|ERROR:" "$2" >/dev/null; then
		echo "FEHLER $1: Fehlermarke im Protokoll"; grep -E -m 5 "SCRIPT ERROR|Parse Error|ERROR:" "$2"; FEHLER=1
	fi
	if ! grep -F -x "$3" "$2" >/dev/null; then
		echo "FEHLER $1: Marke '$3' fehlt"; tail -n 5 "$2"; FEHLER=1
	else
		echo "$1: $3"
	fi
}

timeout 300 "$GODOT" --headless --path "$ORT" -s tests/tests.gd >"$LOG/tests.log" 2>&1
pruefe "Tests" "$LOG/tests.log" "TESTS OK $EXPECT/$EXPECT"

timeout 2400 "$GODOT" --headless --path "$ORT" -s tools/sim.gd -- "$LAEUFE" >"$LOG/sim.log" 2>&1
pruefe "Sim" "$LOG/sim.log" "SIM OK laeufe=$LAEUFE bots=$BOTS"
grep -E "^=== BOT|^Siegquote" "$LOG/sim.log" | paste - - | sed 's/=== BOT //; s/ ===//'
grep -E "^Runden:|^Erster harter" "$LOG/sim.log"
grep -E "^POLITIK" "$LOG/sim.log"

echo "Protokolle: $LOG"
if [ "$FEHLER" -eq 0 ]; then
	echo "PRUEFUNG BESTANDEN"
else
	echo "PRUEFUNG DURCHGEFALLEN"
	exit 1
fi
