# Lebende Fracht, Stufe 1

Der Wagen ist Lager und Werkstatt zugleich: Was nebeneinanderliegt, wirkt während der Fahrt aufeinander.
Frage dieser Stufe: Trägt das Packen allein? Markt, Schulden, Strecken und Umbauten fehlen bewusst.

- Spielen: `./spielen.sh [godot]` (Godot 4.3). Proben schicken: `./probe_senden.sh`
- Regeln: `spiel/core/ladung.gd` (kein Zufall, keine Knoten). Waren: `spiel/daten/stoffe.json`. Fahrten: `spiel/daten/fahrten.json`, Reihe ohne Ende: `endlos.json`
- Tests: `godot --headless --path spiel -s tools/test.gd`, erwartet `TESTS OK`
- Klicktest mit echten Mausereignissen und Fotos: `xvfb-run -a -s "-screen 0 1920x1080x24" godot --path spiel --rendering-driver opengl3 --audio-driver Dummy --resolution 1920x1080 -- --fotos <ordner>`, erwartet `KLICKTEST ... fehler=0`
- Schnelle Standbilder zum Ansehen: derselbe Aufruf mit `-- --stand <ordner> t,0,1,2,3,4` (t = Titel, Zahl = Fahrt)
- Aussehen: echte Pixel. Alles läuft in 480x270 (kleine Wagen) oder 640x360 (große) und wird ganzzahlig vergrößert; `ui/licht/palette.gdshader` legt am Ende jeden Punkt auf eine feste Palette aus 50 Farben. Licht kommt live aus der Ware.
- Im Wagen: `ui/wagen.gd` (Ablauf der Verwandlungen, Lampen), `ui/koerner.gd` (jeder Funke, Tropfen, Splitter ist ein Korn), `ui/ding.gd` (Ware; ihr Material zeigt Hitze, Frost, Nässe, Alter)
- Ganze Fahrt filmen: `--write-movie x.avi --fixed-fps 30 -- --stand <ordner> 3 --ganz` (`--knall` packt absichtlich gefährlich)
- Packungen suchen (Messwerkzeug): `tools/eichen.gd -- <runden> [fahrten.json]`, neue Fahrten: `tools/erzeugen.gd`
- Bilder: `spiel/px/quelle/`. `waren.py` und `wagen.py` modellieren und rendern in Blender (`pip install bpy`), dann `packen.py` (auf Pixelgröße), `landschaft.py`, `oberflaeche.py` (Palette, Rahmen, Logo, Porträts). Geräusche: `spiel/sfx/erzeuge.py`. Porträtvorlagen stammen aus Handvoll. Schriften mit freier Lizenz in `spiel/px/schrift/`.
