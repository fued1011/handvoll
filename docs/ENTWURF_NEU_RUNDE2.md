# Neubau · zweite Regelrunde

19.12.2026 · Anlass: unabhängige Prüfung (`docs/pruefung/BEFUNDE_1912.md`). Der Kern war fehlerfrei, trug aber als Deckbuilder nicht: Menschenkarten waren oft tot, und der Stapel zählte zu wenig. Dieses Dokument hält die Entwurfsrunde fest (Wege, Messung, Entscheidung) und was daraus gebaut wurde. Alle Zahlen stammen aus `spiel/tools/sim.gd`; die Politiken des Prüfers stehen jetzt in `spiel/tools/sim_politik.gd`.

Leitgedanke: Jede Karte ist ein Mensch deines Dorfes. Neue Leute aufzunehmen muss sich lohnen. Eine Menschenkarte in der Hand darf nie tot sein.

## 0 · Ausgangslage, nachgemessen

Politiken mit Kampf wie Bot "voraus", 120 Läufe, Stand vor dieser Runde:

| Politik | Sieg |
|---|---|
| basis (normale Wahl) | 55,0 % |
| menschen (nimmt immer den Menschen) | 19,2 % |
| befehle (nie Menschen) | 75,8 % |
| nichts (keine Beutekarte, kein Zuzug) | 45,8 % |
| verz (sammelt Fangnetz und Stolperdraht) | 67,5 % |

Läufe mit zwei oder mehr Verzögerungskarten: 87,8 %, der Rest 45,8 %. Unspielbare Handkarten zu Rundenbeginn (volle Kraft, kein gültiges Ziel): 28,2 % beim Faustregel-Bot, 30,4 % bei "voraus". Je Lauf 6,1 Kämpfe, 33,9 Runden, 5,4 neue Karten.

Das bestätigt den Prüfer: Wer Menschen nimmt, verliert; wer nichts nimmt, gewinnt fast jeden zweiten Lauf.

## 1 · Tote Menschenkarten

**Das Problem dahinter:** Drei Bahnen, Menschen bleiben stehen. Ab dem dritten Menschen ist jede weitere Menschenkarte nur noch Ballast, und jeder neue Mensch kostet dazu eine Portion. Die Kernidee wird bestraft.

### Wege

**A · Ablösen.** Mensch auf besetzte Bahn, der Stehende geht auf die Ablage.
- Für: Die Karte ist immer spielbar. Angeschlagene lassen sich herausnehmen, das spart Wunden. Auftrittswirkungen (Lene, Oswin) werden wiederholbar.
- Wider: Der Neue ist frisch und schlägt nicht, alle Stärkungen des Alten sind weg. Meist will man gar nicht tauschen: Die Karte ist spielbar, aber selten sinnvoll. Mehr Leute im Stapel bringen nur mehr Ersatz, keine Stärke.

**B · Zweite Reihe je Bahn.** Hinten steht ein Helfer, der nachrückt oder von hinten wirkt.
- Für: Mehr Platz, Stützen hinten und Kämpfer vorn ist eine schöne Ordnung.
- Wider: Sechs Plätze sind bei 3 Kraft nach etwa vier Runden ebenfalls voll, das Problem ist nur verschoben. Das Feld wird doppelt so groß, alle Angreifer müssten neu gestellt und der Bildschirm neu aufgebaut werden.

**C · Hilfe.** Menschenkarte auf einen Stehenden gespielt: eine kleine, je Mensch eigene Wirkung, dann geht die Karte auf die Ablage.
- Für: Keine Karte ist je tot, und zwar sinnvoll, nicht nur formal. Jeder Mensch im Stapel ist zugleich Körper und Handgriff, mehr Leute heißt mehr und bessere Handgriffe. Jeder Besondere bekommt eine zweite, eigene Seite (Hedda schärft, Ottilie heilt, Runa legt Dornen).
- Wider: Jede Menschenkarte trägt eine zweite Zeile Text. Ist die Hilfe zu gut, braucht man keine Befehle mehr; ist sie zu schwach, bleibt die Karte gefühlt tot.

**D · Menschen bleiben nicht stehen.** Am Rundenende gehen alle auf die Ablage.
- Für: Der Stapel dreht sich, keine Karte staut sich.
- Wider: Das Schlachtfeld mit stehenden Leuten ist das, was der Auftraggeber sehen soll (Einheiten vor dem Dorf, Angriff auf den, der dasteht). Stärkungen, Wunden im Kampf und "wer steht wo" verlören ihren Sinn. Widerspricht dem Bauauftrag.

### Messung

A und C wurden gebaut und bei gleichen Gegnern gemessen (120 Läufe je Politik, 300 beim Faustregel-Bot). B und D sind nur auf dem Papier geprüft.

| | vorher | A · Ablösen | C · Hilfe |
|---|---|---|---|
| unspielbare Handkarten | 28,2 % | 6,5 % | 7,1 % |
| basis | 55,0 % | 69,2 % | 88,3 % |
| menschen | 19,2 % | 45,0 % | 82,5 % |
| befehle | 75,8 % | 80,0 % | 90,8 % |
| Abstand befehle − menschen | 57 Punkte | 35 Punkte | 8 Punkte |

Vorbehalt: Bei C lagen alle Politiken nahe an der Decke, weil die Gegner noch die alten waren. Der Abstand ist trotzdem klar: Ablösen macht die Karte spielbar, Hilfe macht sie wertvoll.

### Entscheidung: C · Hilfe

Ablösen beseitigt den grauen Rand, aber nicht die Strafe für neue Leute. Hilfe beseitigt beides. B verschiebt das Problem und kostet am meisten, D gibt das Schlachtfeld auf. Ablösen und Hilfe zugleich geht nicht, weil beide dieselbe Geste belegen (Karte auf besetzte Bahn).

**Gebaut:** Jeder der 20 Menschen hat eine Hilfe (Kosten 0 oder 1, Daten in `content/karten.json`). Die Startleute helfen schwach (Knecht +1 Angriff, Tagelöhnerin 3 Schild), die Besonderen etwa so stark wie ein Befehl. Opfer-Wirkungen treffen nur, wer sie überlebt (auch als Antwort auf den Befund "Blutzoll tötet Verwundete").

## 2 · Der Stapel zählt zu wenig

**Das Problem dahinter:** Zu wenige Wahlen, und die gewählten Karten waren kaum besser als die Startkarten (Steinwurf 3 Schaden gegen Zuschlagen 2 bis 3). Ein dünner Startstapel zieht seinen Anführer oft und bekommt jede Aufwertung. Die Gegner wuchsen nicht so, dass er später scheitert.

### Wege

**a · Mehr Kämpfe je Weg.** Längerer Weg mit festen Kampfreihen.
- Für: Mehr Wahlen, längerer Lauf, kein Weg ohne Kampf zwischen hartem Gegner und Hauptgegner.
- Wider: Allein ändert es nichts daran, ob die Wahl zählt.

**b · Abschnitte 2 und 3 deutlich härter.** Dieselben Angreifer mit mehr Leben und mehr Angriff.
- Für: Der Startstapel reicht dort nicht mehr.
- Wider: Trifft alle gleich, wenn die gewählten Karten nicht entsprechend stärker sind. Mehr Leben allein trifft dünne Stapel kaum (gemessen, siehe unten), mehr Angriff schon, weil Leute fallen und Ersatz fehlt.

**c · Stärkere Wahlen.** Besondere Karten klar über den Startkarten, späte Beute aufgewertet, seltene Karten nach harten Gegnern.
- Für: Jede Wahl ist ein spürbarer Sprung.
- Wider: Höhere Zahlen überall, die Balance muss neu gestellt werden.

**d · Kleinerer Startstapel.**
- Für: Jede neue Karte hat mehr Anteil.
- Wider: Der Bauauftrag nennt 10 bis 12 Karten; weniger als 10 geht nicht.

### Messung (Politiken wie oben, 80 bis 100 Läufe je Stufe, alle mit Hilfe)

| Stufe | basis | menschen | befehle | nichts |
|---|---|---|---|---|
| a + milde Staffel (Leben ×1,3 / ×1,6, Angriff +1 / +2) | 50 % | 53 % | 58 % | 39 % |
| + schwächere Start-Hilfen, Staffel ×1,4 / ×1,8, +1 / +3 | 46 % | 40 % | 45 % | 29 % |
| Staffel vor allem über Leben (×1,5 / ×2,2, +1 / +2), Start 10 Karten | 44 % | 22 % | 41 % | 34 % |
| c: Besondere deutlich stärker, Staffel ×1,6 / ×2,2, +2 / +3 | 44 % | 36 % | 40 % | 25 % |
| + Abschnitt 3 ×2,6 / +4, späte Beute meist aufgewertet | 38 % | 36 % | 30 % | 5 % |

Lesart: Mehr Kämpfe allein ändern wenig. Leben staffeln hilft dem dünnen Stapel sogar (dritte Zeile). Erst stärkere Karten zusammen mit mehr Angriff in den späten Abschnitten trennen "nichts" von der normalen Wahl.

### Entscheidung: a + b + c + d zusammen

- **Weg:** 14 Reihen. Fest: Kampf in Reihe 0, 1, 3, harter Gegner in Reihe 5, Kampf in Reihe 7, 9, 11, Rast in Reihe 12, Hauptgegner in Reihe 13. Die Reihen 2, 4, 6, 8, 10 sind frei (Ereignis, Zuzug, Schmiede, Händler, Rast, auch Kampf, ab Reihe 8 auch ein harter Gegner). Jeder Pfad hat also mindestens drei normale Kämpfe vor und drei nach dem ersten harten Gegner.
- **Staffel:** Abschnitt 2 Leben ×1,5 und Angriff +1, Abschnitt 3 Leben ×2,8 und Angriff +3, Hauptgegner ×2,3 und +3 (`content/zahlen.json`, `abschnitt_staerke`).
- **Karten:** alle Besonderen und die meisten Befehle angehoben (Steinwurf 5, Ansporn +3, Pfeilhagel 4, Verbinden 6, Schildwall 5, Kriegsrat 3 Karten). Beute kommt in Abschnitt 1 zu 30 %, in Abschnitt 2 zu 70 %, in Abschnitt 3 immer aufgewertet. Nach einem harten Gegner stehen drei seltene Karten zur Wahl (auch die anderen Anführer). In späteren Abschnitten sind seltene Karten häufiger.
- **Startstapel:** 10 Karten (vier Knechte, zwei Tagelöhnerinnen, Anführer, einmal Zuschlagen, zweimal Schilde hoch).
- **Mahlzeit:** Beute an Essen um 1 bis 2 je Kampf angehoben. Zwei neue Leute trägt das Dorf, bei vier bis fünf wird es knapp.

## 3 · Die übrigen Befunde

- **Verzögerung:** Wer aufgehalten wurde, ist "gehemmt" und lässt sich erst wieder aufhalten, wenn er gehandelt hat. Harte Gegner und Hauptgegner sind "standhaft": Betäubung wirkt nicht, Verzögerung zählt nur 1. Fangnetz kostet 2 und ist je Kampf verbraucht, Stolperdraht verzögert um 1 (aufgewertet 2), zieht eine Karte und ist ebenfalls verbraucht. Eine allgemeine Regel statt Sonderfällen je Karte.
- **Phasenwechsel:** Die neue Gestalt setzt in der Runde des Wechsels aus und ist gehemmt. Ihre Absicht steht eine volle Runde sichtbar da. Brand bleibt erhalten.
- **Raubritter:** Panzer entfernt, 22 Leben, Angriff wächst nur noch um 2 je Durchgang. Wucht und Standhaft bleiben.
- **Brand:** höchstens 8 auf einer Einheit.
- **Balken holen:** kostet 3 Essen.
- **Begegnungen:** Entlang keines Pfades folgt dieselbe Begegnung zweimal aufeinander, auch nicht mit Stationen dazwischen. Abschnitt 1 hat sieben statt vier Begegnungen (neu: Wegelagerer, Feuerteufel, Trommeln am Waldrand).
- **Blutzoll auf Verwundete:** Opfer hat nur noch Ziele, die es überleben.

## 4 · Ergebnis

Letzter Prüflauf: `spiel/tools/check.sh /home/claude/tools/godot 200` → `TESTS OK 1020/1020`, `SIM OK laeufe=200 bots=7`, `PRUEFUNG BESTANDEN`. Bots je 200 Läufe, Politiken je 100 Läufe (Kampf wie "voraus").

| Messlatte | vorher | jetzt | erfüllt |
|---|---|---|---|
| "nie Menschen" nicht vor der normalen Wahl | 75,8 % gegen 55,0 % | 34,0 % gegen 57,0 % | ja |
| Menschen-Politik mindestens gleichauf mit der normalen Wahl | 19,2 % gegen 55,0 % | 53,0 % gegen 57,0 % | knapp nicht (4 Punkte darunter, bei 100 Läufen innerhalb der Streuung) |
| "keine Beutekarte, kein Zuzug" unter 15 % | 45,8 % | 10,0 % | ja |
| Läufe mit 2+ Verzögerungskarten höchstens 10 Punkte über dem Rest | 87,8 % gegen 45,8 % | 66,1 % gegen 53,9 % (12 Punkte) | knapp nicht, siehe unten |
| zufall unter 3 % | 0,0 % | 0,0 % | ja |
| faust 25 bis 50 % | 42,0 % | 34,0 % | ja |
| voraus höchstens 60 % | 52,0 % | 54,5 % | ja |
| unspielbare Handkarten zu Rundenbeginn | 28,2 % (faust), 30,4 % (voraus) | 5,9 % (faust), 6,6 % (voraus) | ja |

Zur Verzögerung: Die Politik, die gezielt Verzögerungskarten sammelt, gewinnt 58 % gegen 57 % der normalen Wahl, der gezielte Griff bringt also nichts mehr. Der Abstand von 12 Punkten zwischen Läufen mit und ohne zwei solche Karten steckt zum Teil in der Auswahl: Wer lange überlebt, hat mehr Karten. Die Gegenprobe mit zwei gewöhnlichen Befehlen (Verbinden, Schildwall) zeigt 9 Punkte Abstand, allerdings nur bei 11 Läufen.

Die Menschen-Politik nimmt den Menschen, solange das Dorf alle ernähren kann und 4 Essen Reserve bleiben. Sie endet mit 13,1 Menschen im Stapel (normale Wahl 9,7) und hungert in 0,05 Mahlzeiten je Lauf.

Umfang eines Laufs: 8,2 Kämpfe und 7,2 Kartenwahlen bei "voraus" (vorher 6,3 und rund 5), 7,5 Kämpfe beim Faustregel-Bot. Je Lauf 37 bis 38 Runden, in gewonnenen Läufen mehr, weil sie alle Kämpfe sehen. Bei 25 bis 35 Sekunden je Runde und zehn Stationen dazwischen sind das geschätzt 20 bis 28 Minuten; gemessen ist die Dauer nicht.

Kampflänge beim Faustregel-Bot: 4,6 Runden normal, 6,7 gegen harte Gegner, 8,1 gegen den Hauptgegner. Zermürbung greift in 1,2 % der Kämpfe.

## 5 · Offen

- **Bauweisen laufen auseinander.** Die Build-Bots gewinnen: breit 42,5 %, opfer 27,5 %, stark 19,5 %, mauer 17,0 %, bei 34 % des Faustregel-Bots. Hilfe und die härteren späten Abschnitte belohnen viele Leute; "wenige Starke plus Befehle" und die Mauer sind zurückgefallen. Die Mauer macht zu wenig Schaden gegen das gestaffelte Leben.
- **Der erste harte Gegner ist zu weich geworden.** Der Faustregel-Bot verliert dort 6,5 % der Läufe bei 10,7 Dorfschaden, "voraus" nie. Der Raubritter ohne Panzer ist keine echte Hürde mehr; die Schwierigkeit sitzt jetzt in Abschnitt 3.
- **Die ersten vier Reihen kosten wenig Leute:** 0,7 Gefallene beim Faustregel-Bot (vor dieser Runde 1,6), Dorfleben danach 24,5.
- **Anführer:** Falk liegt beim Faustregel-Bot bei 26 % gegen 38 % der beiden anderen.
- **Staffel über Zahlen:** Derselbe Wolf hat in Abschnitt 3 fast dreimal so viel Leben. Das ist ein Stellrad, kein Inhalt; eigene Angreifer für die späten Abschnitte wären die sauberere Lösung.
- **Zweite Reihe und "Menschen bleiben nicht stehen"** sind nur auf dem Papier geprüft, nicht gemessen.
- **Die Bahn bedeutet weiter wenig** (Befund des Prüfers unter "Sollte"); diese Runde hat daran nichts geändert.
- **`core/kampf_regeln.gd`** ist auf 392 Zeilen gewachsen und gehört geteilt.
- Ob das Spaß macht, entscheidet nur der spielende Mensch.
