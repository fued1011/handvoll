#!/bin/sh
# Startet Lebende Fracht. Aufruf: ./spielen.sh [pfad-zu-godot]   (Godot 4.3)
GODOT="${1:-godot}"
[ $# -gt 0 ] && shift
cd "$(dirname "$0")/spiel" || exit 1
"$GODOT" --headless --path . --import >/dev/null 2>&1
exec "$GODOT" --path . "$@"
