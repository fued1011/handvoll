#!/bin/sh
# Startet Handvoll. Aufruf: ./spielen.sh [pfad-zu-godot]   (Godot 4.3)
GODOT="${1:-godot}"
cd "$(dirname "$0")/game" || exit 1
"$GODOT" --headless --path . --import >/dev/null 2>&1
exec "$GODOT" --path .
