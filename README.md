# Lebende Fracht, Stufe 1

Der Wagen ist Lager und Werkstatt zugleich: Was nebeneinanderliegt, wirkt während der Fahrt aufeinander.
Frage dieser Stufe: Trägt das Packen allein? Markt, Schulden, Strecken und Umbauten fehlen bewusst.

- Spielen: `./spielen.sh [godot]` (Godot 4.3). Proben schicken: `./probe_senden.sh`
- Regeln: `spiel/core/ladung.gd` (kein Zufall, keine Knoten). Waren: `spiel/daten/stoffe.json`. Fahrten: `spiel/daten/fahrten.json`, Reihe ohne Ende: `endlos.json`
- Tests: `godot --headless --path spiel -s tools/test.gd`, erwartet `TESTS OK`
- Klicktest mit echten Mausereignissen und Fotos: `xvfb-run -a -s "-screen 0 1920x1080x24" godot --path spiel --rendering-driver opengl3 --audio-driver Dummy --resolution 1920x1080 -- --fotos <ordner>`, erwartet `KLICKTEST ... fehler=0`
- Schnelle Standbilder zum Ansehen: derselbe Aufruf mit `-- --stand <ordner> t,0,1,2,3,4` (t = Titel, Zahl = Fahrt)
- Aussehen „Nachtfahrt“: Licht kommt aus der Ware. Himmel, Nebel und Ebenen sind Shader in `spiel/ui/licht/`, Farben je Gegend und Tageszeit in `ui/szene.gd`, Flächen und Schrift in `ui/stil.gd`
- Im Wagen: `ui/ding.gd` (federnder Körper, Material zeigt Hitze, Frost, Nässe, Alter), `ui/gesicht.gd` (Augen und Laune), `ui/wirkung.gd` (Flug von Nachbar zu Nachbar, Druckwellen, Zahlen), Ablauf der Verwandlungen in `ui/wagen.gd`
- Ganze Fahrt filmen: `--write-movie x.avi --fixed-fps 30 -- --stand <ordner> 3 --ganz` (`--knall` packt absichtlich gefährlich)
- Packungen suchen (Messwerkzeug): `tools/eichen.gd -- <runden> [fahrten.json]`, neue Fahrten: `tools/erzeugen.gd`
- Bilder: `spiel/bilder/quelle/*.py`, Geräusche: `spiel/sfx/erzeuge.py`. Porträts stammen aus Handvoll. Schriften: Grenze und Grenze Gotisch (freie Lizenz, `spiel/fonts/`).
