#!/bin/sh
# Startet Handvoll (Neubau in spiel/). Aufruf: ./spielen.sh [pfad-zu-godot]   (Godot 4.3)
# Erst importieren (Bilder, Schrift, Geräusche), dann starten. Fester Lauf zum Nachspielen: ./spielen.sh godot -- --startwert 4711
GODOT="${1:-godot}"
[ $# -gt 0 ] && shift
cd "$(dirname "$0")/spiel" || exit 1
"$GODOT" --headless --path . --import >/dev/null 2>&1
exec "$GODOT" --path . "$@"
