# Messung der Regelschicht

Stand: 14.12.2026. Je 200 Läufe mit festen Startwerten über `game/core/`, ohne Bildschirm. Die Zahlen zeigen, ob das Spiel kaputt oder einseitig ist. Sie zeigen nicht, ob es trägt.

## Ergebnis mit der Grenze fünf Spielbare (Entwurf)

| Bot | Geschafft | Wertung | Tote je Lauf | Hauptmann erledigt |
|---|---|---|---|---|
| zufällig | 0 % | 14,4 (±4,9) | 2,32 | 0 % |
| gierig | 97 % | 24,7 (±3,5) | 0,51 | 17 % |
| rechnend | 100 % | 33,2 (±3,0) | 0,02 | 42 % |

Befund: Reihenfolge und Ziel zählen (Wertung 14, 25, 33), aber wer halbwegs vernünftig spielt, verliert nie. Das Kriterium "alle schaffen es fast immer" aus dem Entwurf war erfüllt.

## Ergebnis mit der Grenze sechs Spielbare (jetzt gültig)

| Bot | Läufe | Geschafft | Wertung | Hauptmann erledigt |
|---|---|---|---|---|
| gierig | 200 | 16 % | 24,7 (±3,5) | 17 % |
| rechnend | 100 | 99 % | 33,3 (±2,9) | 40 % |

Fast alle Niederlagen des gierigen Bots fallen auf Tag 6. Das ist der Räuberhauptmann und so gewollt, muss sich im Spiel aber angekündigt anfühlen, nicht wie eine Falle.

## Weitere Beobachtungen (Grenze fünf, rechnender Bot, 200 Läufe)

- **Eröffnung:** 35 verschiedene erste Züge an Tag 1, keiner über 7 %. Keine feste beste Eröffnung.
- **Handlungen:** Jeder Mensch wird gespielt. Am seltensten Gret (249-mal) und Yrsa (429-mal), am häufigsten Jorn, Oswin, Hedda (je rund 660-mal). Gret ist schwach, aber nicht tot.
- **Neuankömmlinge:** Wertung mit Wenzel 33,5, Bolko 33,5, Ilse 33,5, Kuno 32,8. Kein dominanter, kein toter. Ohne Neuankömmling 30,1.
- **Essen:** Der rechnende Bot hungert praktisch nie. Ob Essen zu locker ist, zeigt erst die Spielprobe.

## Was die Messung nicht hergibt

- Die Kennzahl "Tage mit naher Zweitwahl" (1000 von 1200) ist so nicht brauchbar: Die Bewertung des Bots unterscheidet viele fast gleiche Tagesenden, deshalb liegt fast immer eines nah am besten. Sie muss durch den Abstand zwischen bestem und mittlerem Tagesende ersetzt werden.
- Der rechnende Bot plant nur einen Tag voraus und wählt Neuankömmling zufällig. Ein Mensch liegt irgendwo zwischen gierig und rechnend.
- Die Grenze sechs ist an 100 statt 200 Läufen des rechnenden Bots geprüft.

## Fehler, den die Tests gefunden haben

Der Essenstag wurde anfangs nie ausgelöst (Vergleich einer ganzen Zahl mit Kommazahlen aus der Datendatei). Die ersten Probeläufe davor sind deshalb verworfen; alle Zahlen oben stammen aus Läufen nach der Korrektur.

## Nachtrag 15.12.2026: Wie offensichtlich ist ein Tag, und zwei Versuchsregeln

Anlass: Der Auftraggeber fand nach zwei Läufen, es sei "relativ schnell klar, wo ich die hinmache", und es komme nur auf die Starthand an. Neue Kennzahl statt "nahe Zweitwahl": Anteil der Tagesabschnitte, in denen der gierige Zug so gut ist wie der beste. Rechnender Bot, je 80 Läufe, gieriger Bot je 40. Die Regeln für Oswin waren bei diesen Läufen noch die alten.

| Regeln | Rechnend geschafft | Wertung | Gierig geschafft | Gierig so gut wie bester | Züge je Tag |
|---|---|---|---|---|---|
| Gebaut: Hand 5, 3 Handlungen | 99 % | 33,5 | 16 % (200 Läufe) | 9 % | 3,9 |
| Zwei Abschnitte: je Hand 4 und 2 Handlungen | 98 % | 45,6 | 98 % | 31 % | 5,4 |
| Nachzug: Hand 4, nach jedem Zug eine Karte nachziehen | 100 % | 44,2 | 65 % | 8 % | 5,2 |

Lesart:
- Nach der Kennzahl ist der gebaute Tag nicht offensichtlich: Stumpfes Spielen trifft nur an jedem zehnten Tag das Beste. Das widerspricht dem Eindruck des Auftraggebers nicht, es misst etwas anderes. Ein Mensch spielt klüger als der gierige Bot und kann die gute Lösung trotzdem schnell sehen. Die Kennzahl zeigt nur, dass Nachdenken sich lohnt, nicht, wie lange es dauert.
- Zwei Abschnitte mit kleinen Händen machen den einzelnen Abschnitt offensichtlicher (31 %) und das Spiel so leicht, dass auch der gierige Bot fast immer gewinnt. In dieser Form verworfen.
- Nachzug hält die Kennzahl (8 %), bringt mehr Züge je Tag und lässt den gierigen Bot noch scheitern. Er ist mit diesen Zahlen leichter als der gebaute Stand und müsste nachgestellt werden. Der rechnende Bot kennt dabei die Reihenfolge des Stapels, seine Zahlen sind also eine Obergrenze.
- Keine dieser Zahlen beantwortet, ob sich ein Tag für einen Menschen besser anfühlt. Das kann nur eine Vergleichsprobe.

## Nachtrag 15.12.2026: das ganze Jahr

Bot `klug` (ein Zug Vorausschau, Rest gierig), 300 Läufe, zwölf Leute mit Bild, Werte aus `regeln.json` und `lagen.json`, Befehl `sim.gd -- 300 klug 0 "" 0 <zwölf Leute>`:

- Geschafft: 35,0 %. Gescheitert im Frühling 29, Sommer 12, Herbst 59, Winter 95.
- Gegner erledigt: Räuberhauptmann 67 %, Raubritter 80 %, Belagerung 51 %, Winterheer 29 %.
- Wunden je Lauf: Plünderer 4,3, Wölfe 2,3, Seuche 1,2, Hunger 1,1, alle anderen unter 1.
- Züge je Tag 4,2; Tote 2,1; Leute am Ende 9,6; Ausbildungen 2,0; Werkstätten 0,24.
- Zum Vergleich mit 30 Läufen: `gierig` 0 %, `zufall` 0 %.

Mit den Zahlen des Entwurfs gewann `klug` kein Jahr; die jetzigen Werte sind in rund zwanzig Messläufen zu je 100 bis 150 Jahren eingestellt.

Was das nicht hergibt:

- Der Bot baut fast keine Werkstatt (0,24 je Lauf). Wie stark Werkstätten in Menschenhand sind, ist ungemessen. Ein Mensch, der sie nutzt, gewinnt vermutlich öfter als 35 %.
- Der Winter ist für den Bot die Wand. Ob das für einen Menschen Spannung oder Frust ist, zeigt nur die Probe.
- Die Plünderer verursachen fast die Hälfte aller Wunden. Auffällig, noch nicht untersucht.
- Die Dauer eines Jahres in Menschenhand ist ungemessen. Ziel sind 45 bis 60 Minuten; das Spiel schreibt die Dauer je Lauf nach `user://proben.jsonl`.
- Die sechs Menschen ohne Bild sind in keiner Messung enthalten.

## Nachtrag 15.12.2026, abends: neuer Kern, Bot repariert

Bis zum Abend rechnete die gierige Reihenfolge des Bots mit dem höheren der zwei Werte statt mit dem, der auf der Lage zählt. Alle Bot-Zahlen vom 15.12. zwischen 13:00 und 18:30 sind deshalb zu niedrig und nicht vergleichbar.

Repariert, Zahlen vom Abend (Essen alle drei Tage, Stufen 0/1/2/3, Gegner 15/20/27/34, Wölfe und Plünderer geben 1 Essen), 300 Jahre, 16 Besondere: geschafft 30,7 %; gescheitert Frühling 27, Sommer 101, Herbst 55, Winter 25; Gegner erledigt 36/37/24/24 %; Wunden je Lauf vor allem Plünderer 4,7 und Wölfe 3,8, Hunger 0,8; Tote 4,5.

Menschenmaß dagegen (drei Aufzeichnungen in `proben/`): bei schwächeren Gefahren gewonnen ohne Tote; bei den jetzigen Gefahren und altem Lohn gewonnen mit einem Toten und vier Wunden; bei Essen jeden zweiten Tag an Tag 12 verhungert.

Wirkung der einen Stellschraube vom 17:05 (Wölfe und Plünderer geben 1 Essen statt 2 und 3), repariert gemessen, je 300 Jahre: vorher 36,7 % geschafft, nachher 30,7 %; im Sommer scheitern 101 statt 67 Läufe. Eine spürbare, aber keine umstürzende Änderung.
