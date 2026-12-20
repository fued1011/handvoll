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
- **Seit dem 19.12.2026 (abends) ist `spiel/` das Spiel.** Eigenes Godot-Projekt, komplett neu. Entwurf: `docs/ENTWURF_NEU.md`, `docs/ENTWURF_NEU_RUNDE2.md`, `docs/ENTWURF_NEU_RUNDE3.md` (gilt, wo die älteren widersprechen). Menschen als Karten und Einheiten auf drei Bahnen, Schichtwechsel (Ausdauer, Antritt, Abtritt, Ablösen), vier Familien, Weg mit Knoten, Kartenwahl nach jedem Kampf, Stufen. `./spielen.sh` startet es. Alles unter `game/` ist Archiv der verworfenen Fassungen und keine Vorgabe.
- Neubau, Schnittstelle zwischen Regeln und Bildschirm: `spiel/API.md` (spätere Abschnitte "Änderungen Runde ..." gehen vor). Regeln in `spiel/core/`, Inhalte in `spiel/content/*.json`, Bildschirm in `spiel/ui/`.
- Neubau prüfen: `spiel/tools/check.sh <pfad-zu-godot> [läufe]` (100 Läufe, rund 20 Minuten). Erwartet `TESTS OK 1382/1382`, `SIM OK laeufe=100 bots=4`, `PRUEFUNG BESTANDEN`. Maßstab der Schwierigkeit ist der starke Bot (`core/bot_stark.gd`), nicht faust und voraus; noch besser ist ein Handlauf eines Prüfers über den Kern.
- Neubau, Durchlauf mit echten Mausereignissen: in `spiel/` `xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1920x1080 -- --fotos <ordner>` (rund 20 Minuten, `timeout` großzügig). Erwartet `KLICKTEST ... fehler=0` und `FOTOS OK n`. Bildfolgen für Bewegung: derselbe Aufruf mit `--fixed-fps 30` vor `--` und `--folgen` am Ende, erwartet `FOLGEN OK`. Der zweite Lauf darin ist ein Schonlauf (Dorf 150, Essen aufgefüllt, Karten zugesteckt): Er belegt den Ablauf, nicht die Balance.
- Befunde der unabhängigen Prüfungen: `docs/pruefung/`.
- Lehre vom 19.12.2026: Bots, die schlechter spielen als der Auftraggeber, eichen die Schwierigkeit falsch. Vor jeder Probe spielt ein Prüfer von Hand; gewinnt er alle Läufe, geht die Fassung nicht hinaus.
- **Archiv, Stand seit dem 17.12.2026:** neuer Entwurf (`docs/LEITBLATT.md`), gebaut ist der Frühling. Das frühere Spiel steht auf dem Zweig `archiv/altes-spiel-24-tage`.
- **Seit dem 19.12.2026 startet der Titel den Versuch "Das Dorf ist die Maschine"** (`docs/ENTWURF_MASCHINE.md`): Regeln in `game/core/dorf.gd`, Zahlen in `game/content/dorf.json`, Bildschirm `game/ui/dorf.gd`. Hängertest: `godot --headless --path game -s tools/dorfsim.gd` (erwartet `DORF OK`). Der Durchlauf `--fotos` spielt jetzt diesen Versuch (`tools/dorflauf.gd`). Der Versuch vom 18.12. und der Frühling bleiben im Code, sind aber vom Titel aus nicht erreichbar.
- **Am 18.12.2026 gebaut, nicht mehr erreichbar: der Versuch "Begegnung in Runden"** (`docs/ENTWURF_TAG.md`, Abschnitt 11): Regeln in `game/core/begegnung.gd`, Zahlen in `game/content/begegnungen.json`, Bildschirm `game/ui/kampf.gd`. Hängertest: `godot --headless --path game -s tools/kampfsim.gd` (erwartet `KAMPF OK`). Durchlauf dazu: `tools/kampflauf.gd`.
- Tests und Hängertest mit Protokollprüfung: `game/tools/check.sh <pfad-zu-godot> [läufe]`. Erwartet `TESTS OK 1113/1113` und `SIM OK laeufe=200`. Jeden Lauf mit `timeout` starten: Ein Skript mit Parse-Fehler beendet sich unter `-s` nicht. Ändert sich die Zahl der Tests, `EXPECT` im Skript anpassen.
- Einzeln: `godot --headless --path game -s tests/tests.gd` und `godot --headless --path game -s tools/sim.gd -- <läufe>`.
- **Messlatte ist das Rechenmodell** `docs/kapitelsim/sim.c` (Anleitung in `docs/kapitelsim/LIESMICH.md`). `tests/gold_fruehling.jsonl` sind 120 Frühlinge des Modells (`./sim gold 120`), die der Godot-Kern Tag für Tag nachspielen muss. Ändert sich eine Regel: erst im Modell, dann die Vergleichsläufe neu schreiben, dann der Kern.
- Regelkern in `game/core/`: `lauf.gd` (Dorf, Stapel, Morgen, Halt), `tag.gd` (Tisch und Züge), `abend.gd` (Wunden, Mahlzeit, Löhne), `bot.gd` (schlichter Bot für Hängertest und Durchlauf, nicht die Messlatte).
- Zahlen und Texte stehen in `game/content/*.json`: `menschen.json`, `fruehling.json` (Tage, Ziele, Abendregeln als Daten), `dinge.json`, `haeuser.json`.
- Spielen: `./spielen.sh [pfad-zu-godot]` (importiert erst, startet dann).
- Bildschirmfotos eines automatischen Durchlaufs: `godot --path game -- --fotos <ordner>` (ohne Bildschirm unter `xvfb-run` mit `--rendering-driver opengl3`, mit `--audio-driver Dummy`, wenn der Rechner kein Audiogerät hat; dauert unter xvfb rund sieben Minuten). Erwartet `FOTOS OK` und `KLICKTEST ... fehler=0`. Der Durchlauf (fester Startwert 4711) zieht Karten mit echten Mausereignissen auf Ziele und ans Feuer, schiebt einmal mit Senta, klickt Gründung, Halt, Abend und Ergebnis wirklich an und spielt zwei Läufe: einen mit dem Bot und einen, in dem niemand etwas tut (Wunden, Hunger, Niederlage). **Nicht geklickt werden:** Scheunenfeld, "Tag neu beginnen", "Zum Titel", "Weiterziehen lassen", Karte vom Feuer zurückziehen; Saat- und Händlerwahl nur, wenn der Lauf dorthin kommt. Die Zeile `ERROR: ... resources still in use at exit` beim Beenden ist bekannt und zählt nicht als Fehlermarke. Lehre vom 15.12.2026: Eine Auswahl, die nur automatisch bedient wird, beweist nicht, dass sie klickbar ist.
- Proben des Auftraggebers zeichnet das Spiel selbst auf: eine Datei je Lauf in `proben/`, eine Zeile je Zug, Wahl und Abend (`game/ui/probe.gd`). Er schickt sie mit `./probe_senden.sh`. Auswerten mit `python3 game/tools/auswertung.py proben/*.jsonl`. Erst die Aufzeichnung lesen, dann nachfragen.
- Menschen ohne Bild in `game/art/menschen/` nimmt das Spiel nicht in die Auswahl (zurzeit niemand: Senta nutzt `lene.jpg`). Fehlende Bilder stehen in `docs/BILDAUFTRAEGE.md`.
- Bildschirm: `game/ui/`. `main.gd` führt den Lauf, `table.gd` den Tag (Ziehen, Feuer, Vorschau des Abends), `ziel_card.gd` und `person_card.gd` die Karten, `hud.gd` die Kopfleiste, `flow.gd` alles über dem Tisch (Gründung, Abend, Halt, Ergebnis), `overlay.gd` jede Auswahl. Der Abend wird für die Vorschau auf einer Kopie des Zustands durchgerechnet.
- Dateien klein halten: eine Aufgabe je Skript, möglichst unter 300 Zeilen. `ui/table.gd` liegt mit rund 540 Zeilen darüber und wird beim Bau des Jahres geteilt (Ziehen und Vorschau heraus).

## Modellwahl

Je Aufgabe abwägen: höchste nötige Qualität bei niedrigsten Kosten. Recherche, Datenpflege und Bot-Läufe brauchen kein starkes Modell. Entwurf, Architektur und Stufenabnahmen schon.
