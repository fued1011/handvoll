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
- Aussehen: **Buchmalerei**. Das Spiel ist eine mittelalterliche Handschrift: Pigmentfarben, Blattgold, Pergament, feine Sepialinie (`432a1e`, nie Schwarz). Das Raster im Wagen sind die Hilfslinien der Schreiber, die Tiere kommen aus den Seitenrändern. Ware liegt auf hellem Pergament, damit man sie sofort erkennt. Verworfen am 24.12.2026: Holzschnitt (Schwarz war Umriss, Schatten, Muster und Hintergrund zugleich, unlesbar) und glatte Flächen mit Kontur (lesbar, aber austauschbar). Davor schon: 3D-Render, Pixel.
- Licht im Spiel: `ui/licht/licht.gdshader` wärmt die Umgebung von Feuer und Laternen und lässt Glanz über Gold wandern. `himmel.gdshader` malt Rautengrund, Goldscheibe und Wolken, `ebene.gdshader` gibt der Landschaft Tageszeit und Pigmentkorn, `rand.gdshader` ist die Goldleiste.
- Bilder bauen, in `spiel/px/quelle/` (`pip install bpy scipy`): `blaetter.py dinge|wagen|orte|rahmen [namen]` zerlegt die 3D-Modelle nach `/tmp/hs`, `sauber.py [namen]` malt daraus Waren, Wagen und Häuser. `tiere.py` zeichnet die Tiere, `gesichter.py` die Leute, `landschaft.py` die Landschaft in voller Farbe, `oberflaeche.py` (zuletzt) Zettel, Knöpfe, Theke, Logo und Symbole. Pigmente in `palette.py`, Himmel je Gegend und Tageszeit in `ui/szene.gd`.
- Schriften: Alegreya Sans und Alegreya, im Logo Grenze Gotisch (alle SIL OFL, `spiel/px/schrift/`). Geräusche und Musik: `spiel/sfx/erzeuge.py`.
