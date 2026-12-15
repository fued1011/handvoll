#!/bin/sh
# Schickt die aufgezeichneten Proben ins Repo, damit sie ausgewertet werden können.
cd "$(dirname "$0")" || exit 1
ls proben/*.jsonl >/dev/null 2>&1 || { echo "Keine Aufzeichnungen in proben/."; exit 1; }
git add proben && git commit -q -m "Proben des Auftraggebers" && git push && echo "Gesendet: $(ls proben/*.jsonl | wc -l) Läufe."
