#!/bin/sh
# Baut die Windows-Fassung als ZIP. Aufruf: ./bauen_windows.sh [pfad-zu-godot] [zielordner]
# Braucht Godot 4.3 mit Exportvorlagen. Für das Symbol in der .exe zusätzlich rcedit (und unter Linux wine) in den Editor-Einstellungen.
GODOT="${1:-godot}"
ZIEL="${2:-$PWD/bau}"
cd "$(dirname "$0")" || exit 1
rm -rf "$ZIEL/Lebende Fracht" "$ZIEL/Lebende_Fracht_Windows.zip"
mkdir -p "$ZIEL/Lebende Fracht" || exit 1
"$GODOT" --headless --path spiel --import >/dev/null 2>&1
"$GODOT" --headless --path spiel --export-release Windows "$ZIEL/Lebende Fracht/Lebende Fracht.exe" 2>&1 | grep -E "ERROR|WARNING"
[ -s "$ZIEL/Lebende Fracht/Lebende Fracht.exe" ] || { echo "Bau gescheitert."; exit 1; }
sed 's/$/\r/' LIESMICH_WINDOWS.txt > "$ZIEL/Lebende Fracht/LIESMICH.txt"
cd "$ZIEL" && zip -qr Lebende_Fracht_Windows.zip "Lebende Fracht" && echo "BAU OK $(du -h Lebende_Fracht_Windows.zip | cut -f1)"
