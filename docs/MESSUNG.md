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
