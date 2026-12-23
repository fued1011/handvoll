# Lebende Fracht

Der Wagen ist Lager und Werkstatt zugleich: Was nebeneinanderliegt, wirkt während der Fahrt aufeinander.
Eine Reise: drei Gegenden mit je vier Fahrten, die vierte ist eine Sonderfracht. Danach will der Eintreiber seine Rate (170, 430, 850).
Wagen, Ware und Gold bleiben über die ganze Reise. Nach jeder Rate gibt es einen von drei Umbauten, der eine Regel ändert.

- Spielen: `./spielen.sh [godot]` (Godot 4.3). Proben schicken: `./probe_senden.sh`
- Windows: `./bauen_windows.sh [godot] [ziel]` baut die ZIP mit der .exe (Exportvorlagen 4.3 nötig, rcedit und wine für das Symbol). Aufzeichnungen landen dort neben der .exe.
- Tasten: Esc Menü, F11 Vollbild, R drehen, Strg+Z rückgängig, Leertaste anhalten
- Regeln: `spiel/core/ladung.gd` (was im Wagen passiert), `spiel/core/lauf.gd` (Markt, Preise, Ziele, Raten, Speichern). Kein Zufall außer dem Startwert, keine Knoten.
- Inhalte: `spiel/daten/stoffe.json` (Waren, Geräte), `spiel/daten/lauf.json` (Rezepte, Orte, Gegenden, Umbauten, Startwagen)
- Tests: `godot --headless --path spiel -s tools/test.gd`, erwartet `TESTS OK`
- Klicktest: spielt eine ganze Reise mit echten Mausereignissen, dazu Speichern und Verlieren. `xvfb-run -a -s "-screen 0 1920x1080x24" godot --path spiel --rendering-driver opengl3 --audio-driver Dummy --resolution 1920x1080 -- --fotos <ordner>`, erwartet `KLICKTEST ... fehler=0`. `HILFE` heißt: Der Test hat sich am Zahltag Gold zugesteckt, damit er alles sieht.
- Standbilder: derselbe Aufruf mit `-- --stand <ordner> t,s,f,b,k,0,1,2` (Zahl = Gegend, `--boss` Sonderfracht, `--ganz` ganze Fahrt)
- Raten eichen: `godot --headless --path spiel -s tools/reise.gd -- <startwert> <reisen> <suchschritte>`. Der Bot plant keine zwei Fahrten voraus, er ist kein Maßstab für einen Menschen.
- Aussehen: gemaltes Diorama in voller Auflösung. Gerechnet wird in Einheiten (480x270, große Wagen 640x360), gezeichnet mit vier bzw. drei Bildschirmpunkten je Einheit (`ui/stil.gd`). Kein Raster, kein Bildrauschen; im Stand soll sich fast nichts bewegen (der Pixelstil davor flimmerte und wurde verworfen).
- Einstieg: `ui/lehre.gd` führt durch die erste Fahrt und blendet die Oberfläche nach und nach ein, danach erklärt er Neues je einmal. `merk.gelernt`/`merk.gesagt` in `user://frachtbuch.txt`. Rezepte beim Drüberfahren: `ui/hinweis.gd`, `herstellung()`.
- Standbild `l` spielt die Lehre als Neuling durch (`-- --stand <ordner> l`).
- Bilder: `spiel/px/quelle/`. `waren.py`, `wagen.py`, `orte.py`, `rahmen.py` rendern in Blender (`pip install bpy`) nach `/tmp/px`, dann `packen.py`, `landschaft.py`, `oberflaeche.py`. Geräusche: `spiel/sfx/erzeuge.py`. Porträtvorlagen stammen aus Handvoll. Schriften Grenze und Grenze Gotisch (SIL OFL) in `spiel/px/schrift/`.
