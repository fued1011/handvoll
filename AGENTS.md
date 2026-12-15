# Handvoll: Arbeitsregeln für Agents

Diese Datei ist kurz gehalten. Sie enthält nur, was sich nicht aus dem Code ergibt.

## Zuerst lesen

1. `docs/LEITBLATT.md`: was das Spiel ist und was nicht hineinkommt.
2. `docs/STAND.md`: aktuelle Stufe, laufende Einheit, nächster Schritt.
3. `docs/STUFEN.md`: was die aktuelle Stufe beweisen muss.

Alles andere nur bei Bedarf. Frühere Spielprojekte des Auftraggebers sind keine Vorgabe. Was aus ihnen weiter gilt, steht in `docs/ERKENNTNISSE.md`.

## Harte Regeln

1. **Der Code gilt.** Widerspricht ein Dokument dem Code, gilt der Code. Melde den Widerspruch und korrigiere das Dokument in derselben Einheit.
2. **Eine Einheit je Sitzung.** Eine Einheit ist klein genug, um sie in einer Sitzung zu bauen und zu prüfen. Am Ende steht ein Commit und ein aktualisiertes `docs/STAND.md`.
3. **Nichts für spätere Stufen.** Gebaut wird nur, was die aktuelle Stufe laut `docs/STUFEN.md` beweisen muss.
4. **Wer baut, nimmt nicht ab.** "Bestanden" setzt nur ein Prüfer in frischem Kontext ohne Schreibrecht am Code, nach `docs/PRUEFLISTE.md`.
5. **Kein Rückgabewert zählt als Beweis.** Godot beendet sich auch nach Fehlern mit Erfolg. Ein Lauf gilt nur als bestanden, wenn das Protokoll keine Fehlermarken enthält (`SCRIPT ERROR`, `Parse Error`, `ERROR:`), die erwartete Erfolgsmarke enthält und die Zahl der ausgeführten Prüfungen der erwarteten Zahl entspricht.
6. **Regeln getrennt von Darstellung.** Spielregeln liegen in `game/core/` ohne Abhängigkeit von Szenen oder Knoten, mit festem Zufallsstartwert. Bots und Tests spielen über diese Schicht, nie über den Bildschirm.
7. **Inhalte sind Daten.** Menschen, Eigenheiten, Orte, Gefahren, Ereignisse, Ausbildungen und Gebäude stehen als Datenzeilen in `game/content/`, nicht als eigener Code je Inhalt.
8. **Neue Ideen parken.** Jede Idee, die nicht zur laufenden Einheit gehört, kommt nach `docs/PARKLISTE.md`. Das gilt auch für Ideen des Auftraggebers. Angeschaut wird die Liste nur an einem Stufentor.
9. **Rückmeldung ist ein Symptom.** Sagt der Auftraggeber "X ist schlecht", such die Ursache und alle verwandten Stellen und behebe die ganze Klasse. Schreib dazu in `docs/STAND.md`: Beobachtung, vermutete Ursache, woran die Behebung erkannt wird.
10. **Darstellungsboden.** Der Auftraggeber bekommt nie einen Stand mit Debug-Text, grauen Kästen, Standardschrift der Engine oder Platzhaltern, die nicht zum Stil passen. Lieber weniger zeigen.
11. **Nach zwei gescheiterten Korrekturen** an derselben Sache: Kontext leeren und neu ansetzen, oder an den Auftraggeber melden. Nicht weiterflicken.
12. **Kein "macht Spaß" in Berichten.** Ob etwas Spaß macht, entscheidet nur der spielende Mensch. Agents urteilen höchstens "strukturell tragfähig, noch unbewiesen".
13. **Erst die Entwurfsrunde, dann der Bau.** Vor jeder Änderung an Regeln oder Systemen steht eine schriftliche Runde in `docs/`: das Problem hinter der Rückmeldung, mindestens drei Wege mit Für und Wider, Vergleich, Empfehlung. Nicht die naheliegendste Lösung nehmen, nur weil sie die einfachste ist. Gebaut wird erst nach Zusage des Auftraggebers. Reine Zahlen dürfen ohne Runde gedreht werden, immer nur eine Stellschraube je Probe.

## Fertig heißt

- Syntaxprüfung, Tests und Protokollprüfung nach Regel 5 sind grün.
- Der Stand wurde wirklich gestartet. Für alles Sichtbare liegen Bildschirmfotos vor und wurden angesehen.
- `docs/STAND.md` ist aktuell, veraltete Dokumente sind gelöscht oder korrigiert.
- Der Bericht nennt Belege (Protokollzeile, Bildpfad) und endet mit dem nächsten Schritt.

## Technik

- Engine: Godot 4.x, reines 2D. GDScript in Godot-4-Schreibweise (keine Godot-3-Namen wie `set_shader_param`, `yield`, `export var`).
- Der Auftraggeber spielt auf Linux.
- Tests und Messlauf mit Protokollprüfung: `game/tools/check.sh <pfad-zu-godot> [läufe]`. Erwartet `TESTS OK 81/81` und `SIM OK`. Jeden Lauf mit `timeout` starten: Ein Skript mit Parse-Fehler beendet sich unter `-s` nicht. Ändert sich die Zahl der Tests, `EXPECT` im Skript anpassen.
- Einzeln: `godot --headless --path game -s tests/tests.gd` und `godot --headless --path game -s tools/sim.gd -- <läufe> [bot] [versatz] [regeln] [zufallsstart] [leute]`. Bots: `zufall`, `gierig`, `klug`. Ein Jahr des klugen Bots dauert rund 0,4 Sekunden.
- Zahlen stehen in `game/content/*.json`, nicht im Code.
- Spielen: `./spielen.sh [pfad-zu-godot]` (importiert erst, startet dann).
- Bildschirmfotos eines automatischen Durchlaufs: `godot --path game -- --fotos <ordner>` (ohne Bildschirm unter `xvfb-run` mit `--rendering-driver opengl3`). Erwartet `FOTOS OK`. Mit `--audio-driver Dummy` starten, wenn der Rechner kein Audiogerät hat. Beim Beenden schreibt die Engine eine Zeile `ERROR: 1 resources still in use at exit`; sie ist bekannt, Ursache ungeklärt, und zählt nicht als Fehlermarke des Laufs. Der Durchlauf zieht eine Karte mit echten Mausereignissen, wählt einen Neuankömmling mit echtem Mausklick (`KLICKTEST ... pending=''` muss leer sein), beendet einen Tag mit echten Klicks (`ENDETEST`), öffnet jede Auswahl einmal und lässt den Bot ein ganzes Jahr über den Bildschirm spielen (`JAHRTEST`). Lehre vom 15.12.2026: Eine Auswahl, die nur automatisch bedient wird, beweist nicht, dass sie klickbar ist.
- Proben des Auftraggebers zeichnet das Spiel selbst auf: eine Datei je Lauf in `proben/`, eine Zeile je Zug, Wahl und Abend (`game/ui/probe.gd`). Er schickt sie mit `./probe_senden.sh`. Auswerten mit `python3 game/tools/auswertung.py proben/*.jsonl`. Erst die Aufzeichnung lesen, dann nachfragen.
- Versuchsregeln für Messläufe als viertes Argument von `sim.gd`, zum Beispiel `"min_spielbar=5,zeit.1.stufe=2,lage.hauptmann.st=14"`. Ohne Argument gelten die Werte aus `regeln.json` und `lagen.json`.
- Menschen ohne Bild in `game/art/menschen/` nimmt das Spiel nicht in die Auswahl. Fehlende Bilder stehen in `docs/BILDAUFTRAEGE.md`.
- Bildschirm: `game/ui/`. `table.gd` führt den Tag, `flow.gd` Morgen, Rückfragen und Abend, `hud.gd` die Kopfleiste, `side.gd` Handlungen, Vorschau und Werkstattleiste, `overlay.gd` jede Auswahl, `title.gd` den Titel, `main.gd` Lauf und Ergebnis. Der Abend wird erst auf einer Kopie des Zustands durchgerechnet, um die Wundenwahl abzufragen, und dann einmal echt ausgeführt.
- Dateien klein halten: eine Aufgabe je Skript, möglichst unter 300 Zeilen.

## Modellwahl

Je Aufgabe abwägen: höchste nötige Qualität bei niedrigsten Kosten. Recherche, Datenpflege und Bot-Läufe brauchen kein starkes Modell. Entwurf, Architektur und Stufenabnahmen schon.
