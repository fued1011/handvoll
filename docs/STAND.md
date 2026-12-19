# Stand

Diese Datei wird überschrieben, nicht verlängert. Die Geschichte der Entwurfsrunden steht in den Dokumenten `ENTWURF_*.md` und `VERSUCH_*.md` und in der Git-Geschichte.

## Wo wir stehen (19.12.2026, mittags)

- **Drei Versuche in zwei Tagen sind durchgefallen:** der Frühling nach dem Tagesentwurf ("der Tag ist langweilig"), die Begegnung in Runden (Richtung gefiel nicht) und "Das Dorf ist die Maschine" (gespielt: "noch schlechter als davor").
- **Rückmeldung zum Dorf-Versuch, wörtlich zusammengefasst:** fühlt sich nicht wie ein Deckbuilder an und nicht wie ein Roguelike, keine Spannung, keine Schwierigkeit, man merkt nicht einmal richtig, dass ein Angriff kommt. Davor: Es packt schon beim Ansehen nicht, sieht aus wie vorher.
- **Ursache (Vermutung):** Alle Fassungen seit dem 14.12. sind Zuteilungsrätsel: Leute auf Ziele oder Plätze legen, dann abrechnen. Es fehlt das Gerüst des Genres: ein Gegner, der sichtbar handelt, Karten mit Kosten und eigener Wirkung, eine Belohnung nach jedem Kampf, ein Weg mit Abzweigungen, die Möglichkeit, wirklich zu verlieren. Dazu wurden die Versuche in je etwa einer Stunde gebaut und auf denselben Tisch mit denselben Karten gelegt.
- **Woran eine Behebung erkannt würde:** Der Auftraggeber verliert einen Kampf und will ihn noch einmal spielen. Der Angriff des Gegners ist ohne Erklärung zu sehen. Nach jedem Kampf ändert sich der Stapel.
- **Auftrag:** komplett neu, nur die Kernidee bleibt ("jede Karte ist ein Mensch deines Dorfes"). Regeln, Bildschirm, Aussehen und Code beginnen neu.
- **Nächster Schritt:** Zusage zur vorgeschlagenen Grundform (Menschen als Einheiten mit Leben auf einem Feld gegen Überfälle, Weg mit Knoten, Belohnung nach jedem Kampf). Danach ein längerer Bau, keine Fassung zum Spielen vor einem Kampf, der die drei Merkmale oben hat.

Alles darunter beschreibt den Stand des Frühlings, wie er geprüft und abgegeben wurde.

## Was in dieser Einheit gebaut wurde

- Entwurfszweig nach `main`, altes Spiel auf dem Zweig `archiv/altes-spiel-24-tage`.
- Neuer Regelkern in `game/core` (Lauf, Tag, Abend), Inhalte als Daten in `game/content` (8 Menschentypen, 8 Frühlingstage mit Abendregeln, Dinge, Häuser).
- Neuer Bildschirm: Titel, Gründung (Hof und zwei Besondere), Tisch mit bis zu vier Zielen, Ziehen mit der Maus, Feuer und Scheune, Vorschau des Abends (auf einer Kopie durchgerechnet), Abend, Halt mit Zuzug und Wegwahl, Ergebnis, Neustart. "Tag neu beginnen" setzt den Tag zurück.
- Senta ist dabei, mit dem vorhandenen Bild der Botin (`lene.jpg`). Ihr Schieben zieht man mit der Maus von Ziel zu Ziel.

## Belege

- `game/tools/check.sh`: `TESTS OK 1113/1113` (33 Regelprüfungen, 120 Startprüfungen, 960 Tage aus 120 Frühlingen des Rechenmodells, Tag für Tag gleich), `SIM OK laeufe=200`, `PRUEFUNG BESTANDEN`.
- Durchlauf mit echten Mausereignissen, fester Startwert: `FOTOS OK 27`, `KLICKTEST zuege=26 schuebe=2 tage=12 fehler=0` (nach dem Umbau vom 18.12. erneut gelaufen). Ein Lauf mit dem schlichten Bot (er verliert bei diesem Startwert an Tag 8 gegen den Hauptmann), ein Lauf ohne Züge bis zur Niederlage. Bilder angesehen, Auswahl in `docs/bilder/`. Was der Durchlauf nicht klickt, steht in `AGENTS.md`.
- Der schlichte Bot schafft 116 von 200 Frühlingen, der Sucher des Rechenmodells praktisch alle. Das sagt nichts über Spaß, nur: Wer planlos spielt, verliert den Frühling öfter.
- **Unabhängige Abnahme** (frischer Kontext, kein Schreibrecht, Commit 4cf4cd5): **bestanden mit Mängeln.** Kern rechnet wie das Modell (eigene Randfälle, 22 von 26 absichtlichen Fehlern fallen in den Tests auf), Darstellungsboden eingehalten, erste Handlung ohne Vorwissen auffindbar. 13 Befunde, keiner verfälscht Regeln. Behoben: Vorschau und Text der Händlerwahl, Hinweis auf den zweiten Weg, Abend in der Reihenfolge des Geschehens, Legende für Kampf und Arbeit, Vorschau kennt Kuno, Brunnen und verlorene Ziele, "Morgen" rechnet die heute gesicherte Leine ein, Merker für Ottilie, Hängertest kann durchfallen, fester Startwert im Durchlauf, Zuzug wird im Kern gewürfelt, vier neue Prüfungen (Tod, Schutz vor Hunger, Händlerwahl, abgelehnter Zug). Nicht behoben: Fähigkeiten hängen im Kern an Buchstaben statt an Daten (Regel 7, beim Bau des Jahres), `table.gd` ist zu lang, Ortsbilder passen im Motiv nicht immer.

## Rückmeldung vom 18.12.2026: "nicht jede Regel hinschreiben"

- **Beobachtung:** Der Auftraggeber hat die Zeile "Gelb: heute auf der Hand · hell: kommt noch · dunkel: war schon dran" in der Kopfleiste als Beispiel geschickt: So baut kein Spiel seine Oberfläche, Regeln gehören nicht als Sätze auf den Tisch.
- **Ursache:** Ich habe die Säule "alles ist angekündigt" als "alles ist hingeschrieben" umgesetzt. Die ganze Klasse: Legenden, Regelsätze auf Feldern und Karten, ein Textkasten für die Folgen des Abends, Hinweiszeilen, Fülltext auf einfachen Karten.
- **Behoben (Commit dieser Einheit):** Der Tisch zeigt Zahlen und gezeichnete Zeichen (`ui/icon.gd`): Tropfen je drohender Wunde auf der Gefahr und über "Tag beenden", Brot mit "Vorrat / Portionen", ein Feld je Dorfbewohner mit Marke für die Niederlage, Stapel und Ablage als Stapelzeichen mit Köpfen, Feuer als Flamme, Lohn als ein Wort, Häuser und Dinge als Namensschild. Jeder Regelsatz steht nur noch im Hinweis beim Darüberfahren (im Stil des Spiels). Einfache Karten sind Bild und Name. Geblieben ist ein einziger Satz: "Zieh einen Menschen auf ein Ziel." am ersten Morgen, bis zum ersten Zug.
- **Woran die Behebung erkannt wird:** Auf den Bildern in `docs/bilder/` steht am Tisch kein erklärender Satz mehr außer den Fähigkeiten der Besonderen. Ob der Tisch ohne die Sätze verständlich bleibt, zeigt nur die Probe.
- **Regel für künftige Bildschirme:** Zustand zeigen (Zahl, Zeichen, Farbe, Platz), Regel in den Hinweis, kein Satz am Tisch.

## Was offen ist (bewusst, nicht vergessen)

| Punkt | Stand |
|---|---|
| Wer eine frei verteilte Wunde bekommt | Das Spiel wählt den Entbehrlichsten (wie das Modell). Der Auftraggeber fand die freie Wahl früher seltsam. Entscheidung nach der Probe |
| Brunnen, Fährfrau | lösen von selbst aus (Brunnen am ersten Abend mit Verwundeten, Fährfrau wenn Essen fehlt oder an Tag 7) |
| Fährhaus | im Frühling nie nutzbar (ab Tag 4 liegt nie mehr als eine Arbeit). Regel steckt im Kern, am Tisch gibt es noch keinen Knopf |
| Bilder | Orte leihen sich vorhandene Bilder, Senta das der Botin. Aufträge in [BILDAUFTRAEGE.md](BILDAUFTRAEGE.md) |
| Ottilie | im Modell weiter die schwächste erste Wahl (64 %). Erst die Probe am Tisch, dann die Zahl |
| Sommer, Herbst, Winter, Märkte, 19 Bauten | Schritt 3b, erst nach dem Urteil zum Frühling |

## Nächster Schritt

Der Auftraggeber spielt den Frühling (`./spielen.sh`, 10 bis 15 Minuten) und schickt die Aufzeichnung (`./probe_senden.sh`). Danach: Aufzeichnung lesen, Urteil zum Tag am Tisch, dann entweder den Tag überarbeiten oder Schritt 3b nach [PLAN_GODOT.md](PLAN_GODOT.md) bauen.
