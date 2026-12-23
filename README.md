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
- Aussehen: echte Pixel in 480x270 oder 640x360, ganzzahlig vergrößert; `ui/licht/palette.gdshader` legt jeden Punkt auf 50 feste Farben.
- Bilder: `spiel/px/quelle/`. `teile.py`, `waren.py`, `wagen.py`, `orte.py` rendern in Blender (`pip install bpy`), dann `packen.py`, `landschaft.py`, `oberflaeche.py`. Geräusche: `spiel/sfx/erzeuge.py`. Porträtvorlagen stammen aus Handvoll. Schriften mit freier Lizenz in `spiel/px/schrift/`.
