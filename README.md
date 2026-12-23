# Lebende Fracht

Ein fahrender Laden mit Werkstatt im Wagen. Leute kommen ans Fenster und wollen etwas Bestimmtes, du stellst es im Wagen her.
Alles hat seine wahre Größe in einem feinen Raster. Geräte haben Kammern, in die man die Zutaten legt.
Eine Reise: drei Gegenden mit je vier Halten, dann verlangt der Eintreiber seine Rate (170, 480, 950). Der Entwurf mit den verworfenen Wegen steht in `docs/ENTWURF_LADEN.md`.

- Spielen: `./spielen.sh [godot]` (Godot 4.3). Proben schicken: `./probe_senden.sh`
- Windows: `./bauen_windows.sh [godot] [ziel]` baut die ZIP mit der .exe (Exportvorlagen 4.3 nötig, rcedit und wine für das Symbol). Aufzeichnungen landen dort neben der .exe.
- Tasten: siehe `LIESMICH_WINDOWS.txt`
- Regeln: `spiel/core/raster.gd` (Formen, Kammern, Herstellen), `spiel/core/laden.gd` (Leute, Stand, Fahrt, Raten, Speichern). Kein Zufall außer dem Startwert, keine Knoten.
- Inhalte: `spiel/daten/dinge.json` (Waren und Geräte mit Form), `spiel/daten/spiel.json` (Rezepte, Orte, Leute, Gegenden, Ausbau)
- Bildschirm: `spiel/ui/spielbild.gd` (Halt, Fahrt, Planung, Zahltag), `haupt.gd` (Titel, Brief, Karten, Ende, Menü), `ware.gd`, `wagenbild.gd`, `hinweis.gd`
- Tests: `godot --headless --path spiel -s tools/test.gd`, erwartet `TESTS OK 90/90`
- Passen alle Sätze auf den Zettel: `godot --headless --path spiel -s tools/saetze.gd`, erwartet `SAETZE OK`
- Klicktest, eine ganze Reise mit echten Mausereignissen (ohne Grafikkarte rund 20 Minuten): `xvfb-run -a -s "-screen 0 1920x1080x24" godot --path spiel --rendering-driver opengl3 --audio-driver Dummy --resolution 1920x1080 -- --fotos <ordner>`, erwartet `KLICKTEST ... fehler=0`. `HILFE` heißt: Der Test hat sich am Zahltag Gold zugesteckt, damit er alles sieht.
- Standbilder: derselbe Aufruf mit `-- --stand <ordner> t,a,0,1,2`
- Raten eichen: `godot --headless --path spiel -s tools/eichen.gd -- <startwert> <reisen> <sekunden je griff>`. Der Bot ist kein Maßstab für einen Menschen.
- Werkbank-Regel: Kein Rezept der Werkbank besteht aus nur einer Zutat, sonst frisst sie Eisen, das für etwas anderes gedacht war.
- Aussehen: gemaltes Diorama in voller Auflösung, gerechnet in 480x270 Einheiten mit vier Bildschirmpunkten je Einheit (`ui/stil.gd`). Kein Pixellook, kein Flimmern.
- Bilder: `spiel/px/quelle/`. `dinge.py`, `wagen.py`, `orte.py`, `rahmen.py` rendern in Blender (`pip install bpy`) nach `/tmp/px`, dann `packen_dinge.py`, `packen.py`, `landschaft.py`, `oberflaeche.py`. Geräusche: `spiel/sfx/erzeuge.py`. Schriften Grenze und Grenze Gotisch (SIL OFL) in `spiel/px/schrift/`.
