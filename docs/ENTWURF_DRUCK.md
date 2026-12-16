# Entwurfsrunde · Wann steht das Dorf auf dem Spiel?

16.12.2026 · Folgt auf den [Versuchsbericht](VERSUCH_KAPITEL.md) · Tabellen in [kapitelsim/ergebnisse/strecke.md](kapitelsim/ergebnisse/strecke.md) · Vorschlag zur Entscheidung, nichts davon ist im Spiel gebaut

Nur Rechenmodell mit demselben Sucher und denselben drei Plänen wie im Versuchsbericht. Keine menschliche Probe. `./sim test` meldet mit allen Schaltern in Grundstellung weiter `TESTS OK 142/142`.

## 1 · Das Problem hinter dem Befund

Im Versuchsbericht war der Winter nicht zu verlieren und das Feuer nichts wert. Beides hat dieselbe Wurzel: **Nichts, was das Dorf hat, wird knapp.** Wunden bleiben folgenlos, weil die Niederlage unerreichbar ist. Eine bestimmte Karte fehlt nie lange, weil neun Menschen ständig wiederkommen. Deshalb kostet es nichts, jemanden zurückzuhalten, und es bringt auch nichts.

Die Runde prüft drei Dinge: eine neue Teststrecke, die Niederlagenregel und Sentas Tausch. Dazu vier reine Zahlen.

## 2 · Neue Teststrecke

**Frühling mit drei Handlungen, Winter mit zwölf Menschen** (die neun aus dem Spielblatt und drei weitere Einfache). Alles andere wie im Spielblatt.

| | Entwurf | Neue Strecke |
|---|---|---|
| Frühling: überlebt (Versorgung / Baugewinn / Schonung) | 100 / 98 / 99 % | 100 / 92 / 95 % |
| Frühling: Ortsgewinne von 5 | 4,6 / 4,5 / 4,1 | 3,4 / 3,2 / 2,9 |
| Frühling: Hungerwunden je Kapitel | 0,5 | 1,3 |
| Winter ohne Haus, ohne Senta: Heer vertrieben mit / ohne Feuerplatz | 50 % / 44 % | 27 % / 13 % |
| Winter ohne Haus, ohne Senta: Tote mit / ohne Feuerplatz | 0,03 / 0,12 | 0,52 / 1,14 |
| Winter, drei Häuser: Hungerwunden | 0,2 | 1,8 |

Im Frühling muss man jetzt auf etwas verzichten. Im Winter wird Essen knapp und das Feuer bekommt Gewicht. **Verlieren kann man den Winter mit der alten Regel trotzdem nicht** (100 % in allen Zellen mit Feuerplatz).

**Im Frühling bleibt das Feuer wertlos,** auch bei drei Handlungen und mit allen Änderungen unten. Bei acht bis neun Menschen ist es dort ein Heilplatz und sonst nichts. Das halte ich für richtig so: Der Wert des Feuers wächst mit dem Dorf, und das ist eine Entwicklung, die der Spieler über das Jahr spüren kann.

## 3 · Erste Frage: Wann ist das Dorf verloren?

Winter mit zwölf Menschen, Start gemischt, je Zelle 180 Läufe. "Schwach" ist das Dorf ohne Häuser und ohne Senta, "mittel" hat Küche, Topf und Tanzboden ohne Senta, "stark" hat alle zehn Häuser und Senta. Überlebt in Prozent je Plan (Versorgung / Baugewinn / Schonung).

| Weg | stark | mittel | schwach | schwach ohne Feuerplatz | Für | Wider |
|---|---:|---:|---:|---:|---|---|
| **A · Heute:** unter vier Gesunde | 100 | 100 / 100 / 100 | 100 / 100 / 100 | 97 | bekannt, einfach | bei neun und mehr Menschen unerreichbar |
| **B · Die Hälfte:** weniger als die Hälfte aller Dorfbewohner gesund | 100 | 100 / 98 / 100 | 95 / 98 / 90 | 83 | wächst mit dem Dorf, ein Satz, viele Leute schützen nicht mehr von selbst | allein noch mild |
| **C · Wachsende Wunden:** eine offene Gefahr verwundet einen mehr je volle vier Restpunkte | 100 | 100 / 100 / 100 | 98 / 98 / 98 | – | eine große Gefahr zu ignorieren kostet endlich mehr als eine kleine | allein kaum Niederlagen, nur mehr Tote (1,3 statt 0,5) |
| **D · Schwärende Wunden:** wer am Mahlzeitabend noch eine alte Wunde hat, stirbt | 100 | 100 / 100 / 100 | 100 / 100 / 100 | 97 | macht Heilung wichtig | fast wirkungslos, dazu ein Zähler mehr im Kopf |
| **E · Prüfung bestehen:** Heer muss vertrieben sein | 86 | 43 | 27 | 13 | klares Ziel | widerspricht dem Gesamtkonzept ("Überleben gewinnt"), belohnt nur Kampfzahlen. Aus Weg A abgelesen, nicht eigens gespielt |
| **B + C zusammen** | 100 | 100 / 93 / 100 | **83 / 90 / 73** | **67** | Pläne trennen sich, das Feuer rettet Dörfer, ein starkes Dorf marschiert weiter durch | zwei Regeln statt einer |

Mit B + C sinkt das mittlere Dorf ohne Feuerplatz auf 78 % (mit Feuer 93 bis 100 %). Das ist der erste Stand, in dem beide Bedingungen aus dem Versuchsbericht erfüllt sind: Ein Plan kann scheitern, und ohne Feuerplatz wird es messbar schlechter.

**Empfehlung: B + C.** "Verloren, wenn weniger als die Hälfte deiner Leute gesund ist" und "eine stehengelassene Gefahr verwundet einen, dazu einen weiteren je volle vier Punkte Rest". Beide Sätze passen auf eine Karte. C sagt außerdem etwas, das am Tisch stimmt: Wer das Winterheer mit 13 stehen lässt, soll mehr bluten als jemand, dem ein Punkt fehlt. D streichen. E nicht als Regel, das Schlussbild darf "Heer vertrieben" weiter als eigenen Erfolg zeigen.

Im Frühling senkt B allein das Überleben auf 100 / 87 / 90 %. C ist dort nicht eigens gerechnet.

## 4 · Zweite Frage: Was darf Sentas Griff?

Heute tauscht sie zwei offene Restwerte. Damit landet eine große Gefahr auf einem Ziel, dessen Rest folgenlos verfällt. Winter mit zwölf Menschen, alte Niederlagenregel, "Heer vertrieben" in Prozent.

| Weg | alle Häuser | drei Häuser | keine Häuser | freiwillige Erfolge (alle Häuser) | Für | Wider |
|---|---:|---:|---:|---:|---|---|
| Vergleich: Tagelöhnerin an ihrem Platz | 69 | 43 | 27 | 2,82 | | |
| **A · Heute:** freier Tausch | 86 | 78 | 67 | 2,98 | spektakulär | löscht jede große Gefahr, ersetzt im Finale den Tanzboden |
| **B · Gefahr ausgenommen:** nur Arbeit und Gelegenheit tauschen | 64 | 42 | 26 | 2,89 | kein Missbrauch möglich | Senta ist dann schwächer als eine Tagelöhnerin. Im Frühling schlechteste Startwahl (2,5 Ortsgewinne, 4,5 Wunden), über alle Dörfer fällt ein Plan auf 79 % Überleben |
| **C · Schieben:** zwei Punkte von einem offenen Ziel auf ein anderes legen | 71 | 51 | 41 | 2,71 | leicht zu lesen, baut genaue Treffer für den Tanzboden, löscht nichts | mit zwei Punkten etwa so stark wie eine Tagelöhnerin |
| **D · Nur ähnliche Reste:** Tausch nur bei höchstens drei Punkten Unterschied | 74 | 59 | 43 | 2,74 | der große Moment bleibt möglich | die Grenze ist willkürlich und muss am Tisch nachgerechnet werden |

**Empfehlung: C, Schieben.** Der Griff bleibt ein Werkzeug für Reihenfolgen, statt eine Gefahr verschwinden zu lassen. Mit zwei Punkten ist Senta im starken Dorf nicht besser als eine Tagelöhnerin (2,71 gegen 2,82 Erfolge). Die nächste Zahlenprobe wäre deshalb "drei Punkte schieben". Mit der neuen Niederlagenregel zusammen gerechnet (B + C aus Abschnitt 3): schwaches Dorf mit Senta 88 / 82 / 85 % überlebt, ohne sie 83 / 90 / 73 %.

## 5 · Vier Zahlen (Frühling mit drei Handlungen, je 11 340 Läufe)

| Stellschraube | Was sich ändert |
|---|---|
| Ilse gibt 2 statt 3 Essen | Mit Ilse 3,44 Ortsgewinne bei 0,5 Wunden, mit Kuno 3,35 bei 2,7. Ilse bleibt die sicherste Wahl, der Abstand wird kleiner. Bei 1 Essen kippt es (3,24 bei 1,7 Wunden) und das ganze Kapitel hungert |
| Falk Kampf 2 statt 3 | Beste Anwerbung in 15 statt 23 von 36 Fällen, Kuno in 17. Dafür fällt das ganze Kapitel ab (Baugewinn überlebt 89 %). **Nicht empfohlen** |
| Ottilie Arbeit 2 statt 1 | Erstmals beste Anwerbung (4 von 36 statt 0). Ortsgewinne steigen überall um rund 0,4 |
| Gesichertes Lager gibt 3 Essen (heute nichts), zusammen mit Ilse 2 gerechnet | Hungerwunden fallen von 1,3 auf 0,35, alle Pläne überleben zu 100 %. Schließt die Lücke im Spielblatt, nimmt dem Frühling aber fast den ganzen Hunger |

**Der eigentliche Grund für Ilses Vorsprung ist die Strecke, nicht ihre Zahl.** Zwischen der ersten und zweiten Mahlzeit gibt es im Frühling keine einzige Versorgungsarbeit. Wer Ilse nicht hat, kann die zweite Mahlzeit kaum bezahlen (2,7 bis 3,0 Wunden je Kapitel). Das gehört am Spielblatt behoben, nicht an Ilse.

**Alles zusammen** (Ilse 2, Lager 3, Ottilie 2, Senta schiebt, Hälfte-Regel) macht den Frühling wieder zu leicht: 100 % überlebt, 3,6 bis 3,9 Ortsgewinne, 0,2 Hungerwunden. Die drei Startwahlen liegen dann enger beieinander (3,95 / 4,06 / 3,52 Ortsgewinne), aber niemand verzichtet mehr.

**Empfehlung:** Ilse auf 2 und Ottilie auf 2. Für das Lager einen kleineren Lohn prüfen (zwei Essen oder eine kleine Versorgungsarbeit an Tag 6), immer nur eine Schraube je Probe. Falk lassen.

## 6 · Was ich zur Entscheidung vorlege

| | Vorschlag | Art |
|---|---|---|
| Teststrecke | Frühling drei Handlungen, Winter zwölf Menschen | Zahl und Aufbau der Probe |
| Niederlage | weniger als die Hälfte aller Dorfbewohner gesund | Regel |
| Offene Gefahr | eine Wunde, dazu eine je volle vier Punkte Rest | Regel |
| Senta | schiebt zwei Punkte zwischen zwei offenen Zielen, einmal am Tag | Regel |
| Ilse | zwei statt drei Essen | Zahl |
| Ottilie | Arbeit 2 | Zahl |
| Lager an Tag 7 | bekommt einen eigenen kleinen Lohn, Höhe noch offen | Spielblatt |
| Falk | bleibt | – |

Nichts davon ist im Godot-Spiel. Es sind Regeln für die Papierstrecke und das Modell.

## 7 · Grenzen

- Derselbe Bot wie im Versuchsbericht. Er schaut einen Tag voraus. Wo er verliert, verliert ein Mensch nicht zwingend, und umgekehrt.
- 180 Läufe je Winterzelle. Unterschiede von wenigen Prozentpunkten beim Überleben sind nicht belastbar, die großen Abstände (100 gegen 73, 93 gegen 78, 83 gegen 67) schon.
- Der Winter ist weiter ein vorbereiteter Stand. Die drei zusätzlichen Menschen sind Einfache. Wie ein Dorf aus einem echten Jahr dort ankommt, ist offen.
- Weg E ist abgelesen, nicht gespielt. Ein Spieler, der weiß, dass das Heer fallen muss, spielt anders.
- "Schieben" ist im Frühling nur im Paket gerechnet, nicht einzeln.
- Hausproben mit der neuen Niederlagenregel fehlen noch. Die Einordnung der zehn Häuser aus dem Versuchsbericht gilt für die alte Regel.

## 8 · Nächster Schritt

Nach Zusage: die empfohlenen Regeln als neue Grundstellung ins Modell und ins Spielblatt übernehmen, die zehn Häuser auf der neuen Strecke noch einmal einzeln prüfen und dann Sommer und Herbst in derselben Tiefe aufs Papier bringen. Danach ist die erste zusammenhängende Godot-Fassung planbar.
