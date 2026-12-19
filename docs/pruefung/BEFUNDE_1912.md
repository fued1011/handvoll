# Unabhängige Prüfung des Neubaus (19.12.2026, Commit e765489)

Urteil des Prüfers: Angriff sichtbar, sieht anders aus, keine Regelsätze: klar besser. Als Deckbuilder trägt es noch nicht. Regelkern fehlerfrei (182 Zufallskämpfe, Randfälle).

Messwerkzeug des Prüfers: `docs/pruefung/meinsim.gd` (120 Läufe, Kampf wie Bot "voraus", Politiken für die Kartenwahl).

## Regeln und Balance (MUSS)

1. **Tote Menschenkarten.** Stehen drei Menschen, ist jede weitere Menschenkarte unspielbar. 7 von 11 Startkarten sind Menschen, oft 3 bis 4 von 5 Handkarten grau. Anführer und Heilerin kamen nicht aufs Feld. Jeder neue Mensch ist doppelt schlecht (tote Karte, eine Portion mehr). Messung: "nie Menschen nehmen" gewinnt 76 %, normale Wahl 55 %. Das bestraft die Kernidee (neue Leute).
2. **Der Stapel zählt zu wenig.** "Keine Beutekarte, kein Zuzug" gewinnt 46 %. Ein Lauf hat im Mittel nur 6 Kämpfe, also etwa 5 Kartenwahlen. Wege ohne Kampf zwischen hartem Gegner und Hauptgegner kommen vor.
3. **Fangnetz und Stolperdraht übermächtig.** Harte Gegner und Hauptgegner haben Zähler 1; Stolperdraht (+2) setzt sie zwei Runden aus, Fangnetz alle eine Runde, beliebig oft. Mit zwei oder mehr dieser Karten 88 % Siege, ohne 47 %. Hauptgegner mit Grundknechten ohne Schaden besiegt.
4. **Phasenwechsel unfair.** Stirbt eine Gestalt am Rundenende, handelt die nächste sofort mit nie gesehener Absicht. Wechsel löscht Betäubung, Brand, Verzögerung (`core/kampf_regeln.gd:249-253`).
5. **Raubritter zäh.** Panzer 1 gegen 2er-Knechte, 24 Leben, Angriff wächst 7, 10, 13: Zermürbung statt Kampf.

Sollte: Mahlzeit nach Punkt 1 neu einstellen (heute nur 6 von 120 Läufen mit Hunger, aber ein Mensch mehr kippt es). Brand stapelt additiv am Panzer vorbei, deckeln. Ereignis "Balken holen" ohne Preis. Dieselbe Begegnung zweimal hintereinander auf einem Weg (`core/weg.gd:113` sperrt nur in Erzeugungsreihenfolge); Abschnitt 1 hat nur vier Begegnungen. Blutzoll auf Verwundeten mit 1 Leben tötet endgültig (Warnung nötig). Laufdauer geschätzt 12 bis 20 Minuten, unter dem Ziel. Leere Bahn ist oft richtig, die Bahn bedeutet wenig.

## Bildschirm (MUSS)

6. **Eigene Schlagziele unsichtbar.** Dünner heller Pfeil vom Menschen zum Ziel, auch schräg und Fernschuss.
7. **Panzer, Wucht, Wacht, Dornen nur im Hinweisfenster** (`ui/einheit.gd:42-48`). Als Marken mit Wert an die Einheit. Wucht-Pfeil bis zum Dorf, Fläche als drei Pfeile, Trommeln als Zeichen an Betroffenen. Flächenschaden, Wucht-Überschuss, Stehlen haben keinen Pfeil.
8. **Drumherum wirkt wie Prototyp.** Hintergrund überall weichgezeichneter brauner Matsch, Schlachtfeld drei graue Balken, Dorf eine Kachel. Angreifer sind Landschaftsbilder (Scheune, Dorf im Schnee, Waldstück) und lesen sich nicht als Gegner. Stationen: Titel und drei Tafeln auf Matsch. Wegkarte: kleine Knoten auf Matsch. Doppelte Angriffszahl am Angreifer (Absicht und "Schwert N", Plünderer "stiehlt 3" und "Schwert 5", Brandstifter "Schwert 0").
9. **Sichtbare Fehler:** Porträtecken ragen in der Mahlzeit aus den Kreisen (Bild 28), Schmiede dritte Reihe abgeschnitten ohne Rollbalken (42), Endbild-Fächer verdeckt Namen (49), Hand mit 8 Karten verdeckt Texte (02), fliegende Zahlen überlagern sich (39), "Startwert 4711" sichtbar (16), Wartende mit leuchtendem Zähler 1 und Absicht, obwohl sie nicht zählen (11, 36), Endstatistik fünf Zeichen ohne Beschriftung.
10. **Nicht belegt:** Kauf beim Händler, Fortschicken, Zuzug mit Kauf, Meldung der Folgen (Bilder 08, 17, 27, 31 zeigen nur die Wegkarte), Bild 21 gleich 20.

Sollte: `ui/kampf.gd:184` nutzt `_input` ohne Prüfung, ob die Stapelansicht offen ist (unsichtbar Karte greifen). `tools/fotolauf.gd:66` speist unskalierte Koordinaten ein (bei 1366×768 `fehler=10`).
