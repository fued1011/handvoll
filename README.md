# Lebende Fracht

Ein fahrender Laden mit Werkstatt im Wagen. Leute kommen ans Fenster und wollen etwas Bestimmtes, du stellst es im Wagen her.
Alles hat seine wahre Größe in einem feinen Raster. Geräte haben Kammern, in die man die Zutaten legt.
Eine Reise: drei Gegenden mit je vier Halten, dann verlangt der Eintreiber seine Rate (400, 1500, 4200), danach auf Wunsch ohne Ende weiter. Nach jeder Fahrt darf eins von drei Tieren im Wagen bleiben; Tiere, Güte der Ware, Andrang und Lage der Orte ergeben zusammen die Strategie. Entwürfe mit den verworfenen Wegen: `docs/ENTWURF_LADEN.md`, `docs/ENTWURF_PASSAGIERE.md`.

- Spielen: `./spielen.sh [godot]` (Godot 4.3). Proben schicken: `./probe_senden.sh`
- Windows: `./bauen_windows.sh [godot] [ziel]` baut die ZIP mit der .exe (Exportvorlagen 4.3 nötig, rcedit und wine für das Symbol). Aufzeichnungen landen dort neben der .exe.
- Tasten: siehe `LIESMICH_WINDOWS.txt`
- Regeln: `spiel/core/raster.gd` (Formen, Kammern, Herstellen), `spiel/core/laden.gd` (Leute, Stand, Fahrt, Raten, Speichern). Kein Zufall außer dem Startwert, keine Knoten.
- Inhalte: `spiel/daten/dinge.json` (Waren und Geräte mit Form), `spiel/daten/spiel.json` (Rezepte, Orte, Leute, Gegenden, Ausbau)
- Tiere: Zeilen mit `tier` in `dinge.json`. `wirkt` nennt die Wirkung, `st` die Werte der drei Stufen, `text` den Satz mit Platzhalter. Gewirkt wird in `Raster` (Herstellen) und `Laden.rechnung()` (Preis; Vorschau und Verkauf nutzen dieselbe Rechnung).
- Bildschirm: `spiel/ui/spielbild.gd` (Halt, Fahrt, Planung, Zahltag), `haupt.gd` (Titel, Brief, Karten, Ende, Menü), `ware.gd`, `wagenbild.gd`, `hinweis.gd`
- Tests: `godot --headless --path spiel -s tools/test.gd`, erwartet `TESTS OK 142/142`
- Passen alle Sätze auf den Zettel: `godot --headless --path spiel -s tools/saetze.gd`, erwartet `SAETZE OK`
- Klicktest, eine ganze Reise mit echten Mausereignissen (ohne Grafikkarte rund 20 Minuten): `xvfb-run -a -s "-screen 0 1920x1080x24" godot --path spiel --rendering-driver opengl3 --audio-driver Dummy --resolution 1920x1080 -- --fotos <ordner>`, erwartet `KLICKTEST ... fehler=0`. `HILFE` heißt: Der Test hat sich am Zahltag Gold zugesteckt, damit er alles sieht.
- Standbilder: derselbe Aufruf mit `-- --stand <ordner> t,a,0,1,2`
- Raten eichen: `godot --headless --path spiel -s tools/eichen.gd -- <startwert> <reisen> <sekunden je griff>`. Der Bot ist kein Maßstab für einen Menschen.
- Werkbank-Regel: Kein Rezept der Werkbank besteht aus nur einer Zutat, sonst frisst sie Eisen, das für etwas anderes gedacht war.
- Aussehen: **lebender Holzschnitt**. Die Welt ist schwarze Tinte, Licht schneidet Farbe hinein. Jedes Bild gibt es doppelt: `name.png` (flache Druckfarbe) und `name_s.png` (Schnittplan: ab welcher Helligkeit eine Stelle Farbe zeigt, dazu die Normale). `ui/licht/druck.gdshader` rechnet daraus mit bis zu acht Lichtern das Bild; `Wagenbild._beleuchte()` setzt sie. Hintergrund dunkel und ruhig, Ware hell und klar. Kein weiches Leuchten, keine Verläufe, im Stand springt nichts.
- Zeichen und Zettel brauchen kein Licht: `d_*.png` und `j_*.png` sind fertige Drucke derselben Dinge.
- Bilder bauen, in `spiel/px/quelle/` (`pip install bpy`): `holzschnitt.py dinge|wagen|orte|rahmen [namen]` macht aus den 3D-Modellen vier Blätter nach `/tmp/hs`, `schneiden.py [namen]` schneidet sie, `druck_ui.py` macht Zettel, Knöpfe, Logo, Rauch und Porträts. Druckpalette in `holzschnitt.py` (`P0`, `F`). Landschaft: `landschaft.py`, die Farben je Gegend stehen in `ui/szene.gd`. Tiere: `tiere.py` (gezeichnete Formen, dieselbe Schnitzmaschine). Geräusche und Musik: `spiel/sfx/erzeuge.py` (nachgebaute Saiten, Drehleier, Trommel; Musik als ogg). Schriften Grenze und Grenze Gotisch (SIL OFL) in `spiel/px/schrift/`.
