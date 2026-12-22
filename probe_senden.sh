#!/bin/sh
# Schickt die aufgezeichneten Proben ins Repo, damit sie ausgewertet werden können.
# Darf beliebig oft laufen: holt erst den neuen Stand, sichert dann neue Aufzeichnungen, schickt am Ende alles.
cd "$(dirname "$0")" || exit 1
ls proben/*.jsonl >/dev/null 2>&1 || { echo "Keine Aufzeichnungen in proben/."; exit 1; }
git add proben
git diff --cached --quiet || git commit -q -m "Proben des Auftraggebers" || exit 1
git pull -q --rebase || { echo "Holen des neuen Stands ist gescheitert. Ausgabe oben bitte weitergeben."; exit 1; }
git push -q || { echo "Senden ist gescheitert. Ausgabe oben bitte weitergeben."; exit 1; }
echo "Gesendet: $(ls proben/*.jsonl | wc -l) Läufe im Repo."
