# Entwurfsrunde · Warum der Tag langweilig ist

18.12.2026 · Auslöser: Probe des Auftraggebers am Frühling (Commit 49c873c) · Noch nichts gebaut, nichts entschieden.

## 1 · Die Rückmeldung

"Es ist schlechter geworden." Auf Nachfrage: schlechter als das alte Spiel, und zwar weil **der Tag langweilig ist**. Die Oberfläche ist nicht der Grund.

## 2 · Was die Aufzeichnung zeigt

`proben/lauf_2026-12-18T22-41-19.jsonl`, Scheune, Ottilie und Senta.

| Tag | Dauer | Was geschah |
|---|---:|---|
| 1 | 53 s | beide Ziele ganz geschafft, keine Wunde |
| 2 | 63 s | Gefahr und Leine geschafft, Senta hat geschoben, keine Wunde |
| 3 | 17 s | Fährfrau geholt, Fähre fast fertig, keine Wunde. Ilse aufgenommen, Fischwehr gewählt |
| 4 | 0 s | aufgehört |

- **Nach gut zwei Minuten Spielzeit war Schluss.** Tag 3 dauerte 17 Sekunden: Da gab es nichts zu überlegen.
- **Nie stand etwas auf dem Spiel.** Keine Wunde, kein Hunger, kein Ziel, das wehtat.
- **Feuer und Scheune wurden nie benutzt,** obwohl die Scheune der gewählte Hof war. Es gab keinen Grund dafür: Niemand war verwundet, und wer morgen kommt, war egal.
- **Nichts hat sich verändert.** Drei Tage lang dieselben acht Karten, derselbe Zug.

## 3 · Das Problem dahinter

Es ist dieselbe Klage wie zur allerersten Fassung ("einfach nur Personen irgendwo hinziehen und Tag beenden"). Sie kam damals wieder weg, weil mehr Inhalt dazukam, und ist jetzt wieder da. Der neue Entwurf hat das Drumherum verändert, den Kern nicht. Vier Ursachen, nach Gewicht:

1. **Ein Tag ist ein einziger Zug.** In einem Deckbuilder besteht ein Kampf aus vier bis acht Runden: ziehen, spielen, der Gegner antwortet, wieder ziehen. Die Lage entwickelt sich, der Stapel dreht sich, ein Fehler in Runde 2 rächt sich in Runde 5. In Handvoll zieht man einmal, legt drei Karten, und der Tisch ist weg. Es gibt kein Hin und Her. Darum fühlt es sich wie Abhaken an.
2. **Die Lösung ist sofort sichtbar.** Kleine Zahlen, drei Handlungen, zwei bis drei Ziele: Meist geht genau eine Verteilung auf. Der Bot des Rechenmodells schafft den Frühling praktisch immer, und ein Mensch sieht dasselbe in Sekunden.
3. **Es baut sich nichts auf.** Ein Deckbuilder gibt alle zwei bis drei Minuten eine Wahl, die den Stapel verändert. Handvoll gibt im ganzen Frühling eine (den Zuzug). Häuser und Märkte beginnen erst im Sommer.
4. **Die Gegenseite tut nichts.** Die Gefahr ist eine Zahl, die wartet. Sie handelt nicht, sie überrascht nicht, sie wird nicht schlimmer, während man spielt.

Dazu ein Fehler im Vorgehen: Drei Tage lang wurde am Rechenmodell geprüft, ob ein Bot gewinnt. Das misst Schwierigkeit und Ausgewogenheit, nicht ob ein Zug eine Entscheidung ist. Das Risiko stand im Plan an erster Stelle und ist eingetreten.

## 4 · Was vom Entwurf trägt

Menschen als Karten mit zwei Werten, Essen und Wunden als Druck, das Feuer, Häuser statt besserer Karten, angekündigte Mahlzeiten, die Begegnungen als Inhalt, der Bildstil. Nichts davon ist das Problem. Es fehlt die Form des Zuges.

## 5 · Fünf Wege

| Weg | Idee | Für | Wider |
|---|---|---|---|
| **A · Schneller Aufbau** | Der Tag bleibt. Nach jedem Tag eine Wahl aus drei: ein Mensch, eine Ausbildung für eine Karte, ein Haus | billig, behebt Ursache 3 | Ursache 1 und 2 bleiben: der Zug selbst ist weiter ein Abhaken, nur mit mehr Karten |
| **B · Karten mit Wirkung** | Jeder Mensch bekommt eine Wirkung beim Spielen (ziehen, zurückkehren, verschieben), Starke kosten zwei Handlungen | mehr Kombinationen im Zug | viel Inhalt für einen Zug, der weiter nur einmal stattfindet. Ohne Runden zünden Kombinationen kaum |
| **C · Risiko am Tisch** | Die Gefahr ist nicht fest: Nach jedem Einsatz wird eine Karte vom Bedrohungsstapel aufgedeckt und kann sie vergrößern | Spannung, Abwägen "noch einer oder aufhören" | schwächt die Säule "alles ist angekündigt". Zufall statt Entscheidung, wenn es schlecht gemacht ist |
| **D · Die Gegenseite spielt mit** | Jede Begegnung hat zwei bis drei eigene Karten. Nach jedem Einsatz deckt sie eine auf und handelt (angekündigt wie eine Absicht) | Reihenfolge und Zeitpunkt zählen | allein noch immer nur ein Zug je Tag |
| **E · Begegnung in Runden** | Eine Begegnung ist ein kleiner Kampf über mehrere Runden an einem Stück: fünf ziehen, drei spielen, **die Begegnung antwortet** (mit angekündigter Absicht), wieder ziehen. Der Stapel dreht sich in der Begegnung. Danach eine Belohnung aus drei | behebt alle vier Ursachen. Das Feuer bekommt Sinn (wen halte ich für die nächste Runde). Es ist die bewährte Form des Genres mit der eigenen Abwandlung (Menschen, die essen und verwundet werden) | größter Umbau. Kapitel werden neu geschnitten. Das Rechenmodell und der Godot-Kern passen nur noch in Teilen |

## 6 · Vergleich

| | Zug hat Hin und Her | Lösung nicht sofort klar | Aufbau alle paar Minuten | Gegenseite handelt | Aufwand |
|---|:-:|:-:|:-:|:-:|---|
| A | nein | nein | ja | nein | klein |
| B | nein | teils | nein | nein | mittel |
| C | teils | ja | nein | teils | mittel |
| D | teils | ja | nein | ja | mittel |
| E | ja | ja | ja (mit Belohnung) | ja | groß |

## 7 · Empfehlung: E, mit der Belohnung aus A und der Absicht aus D

So sähe das aus:

- **Eine Begegnung dauert drei bis fünf Runden** und zwei bis vier Minuten. Sie hat eine Gefahr mit Lebenspunkten und eine Absicht für die nächste Runde, die offen daliegt ("greift an: 2 Wunden", "plündert: −2 Essen", "wächst um 3"). Daneben liegen ein bis zwei Dinge, die man holen kann (Essen, ein Lohn), solange die Begegnung läuft.
- **Jede Runde:** fünf ziehen, drei Handlungen, dann handelt die Begegnung. Gespielte Karten gehen auf die Ablage, der Stapel dreht sich. Die Frage jeder Runde: drücke ich die Gefahr, blocke ich ihre Absicht ab, oder hole ich Essen, solange es noch daliegt?
- **Kampf wird zweigeteilt:** Ein Mensch auf der Gefahr schlägt zu oder stellt sich davor. Wer davorsteht, fängt die Wunde der Absicht ab. Das ist Kunos Idee als Grundregel und macht "wen schicke ich vor" zur eigentlichen Entscheidung über Menschen.
- **Feuer:** Eine Karte bleibt für die nächste Runde auf der Hand.
- **Nach jeder Begegnung:** eine Wahl aus drei (Mensch, Ausbildung, Haus) und alle paar Begegnungen die Mahlzeit. Ein Kapitel sind vier bis fünf Begegnungen, die letzte ein Hauptgegner.
- **Was bleibt:** Menschen, Werte, Wunden, Essen, Unterhalt, Hälfte-Regel, Häuser, die Orte und ihre Bilder, die Kapitel als Jahreszeiten.

**Strukturell tragfähig, unbewiesen.** Ob es sich gut spielt, zeigt nur ein Mensch.

## 8 · Der billigste Versuch

Nicht wieder ein ganzes Kapitel bauen und dann fragen. **Eine einzige Begegnung** (die Wölfe am Karren, vier Runden, etwa drei Minuten) mit den vorhandenen Karten und Bildern, danach eine Belohnung und eine zweite, härtere Begegnung. Zehn Minuten Spielzeit. Daran entscheidet sich, ob der Zug jetzt trägt. Erst danach Regeln fürs Kapitel, Modell und Zahlen.

Davor schreibe ich die Regeln der Begegnung auf einer Seite aus (Absichten, davorstehen, Belohnungen) und lege drei Absichten je Gegner fest, damit du sie vor dem Bau lesen kannst.

## 9 · Was das kostet

- Das Rechenmodell (`docs/kapitelsim`) und die Vergleichsläufe gelten für den alten Tag. Sie bleiben als Beleg stehen, die Zahlenrunden vom 16. bis 18.12. sind für E nur noch in Teilen brauchbar (Werte der Menschen, Unterhalt, Häuser als Ideen).
- Vom Godot-Kern bleiben Lauf, Stapel, Wunden, Mahlzeit. Tag und Abend werden zu Runde und Antwort umgebaut. Der Bildschirm bleibt im Aufbau, bekommt die Absicht der Gefahr und den Platz "davor".
- Das Leitblatt ändert sich im Kernsatz. Das ist ein Stufentor.

## 10 · Zur Entscheidung

1. Richtung E ja oder nein? Wenn nein: Welcher andere Weg, oder was fehlt in der Liste?
2. Wenn ja: Regeln der Begegnung zuerst lesen, oder direkt die eine Begegnung bauen und spielen?

## 11 · Gebaut am 18.12.2026: der Versuch mit zwei Begegnungen

Zusage des Auftraggebers: "direkt bauen ja". Der Titel startet jetzt diesen Versuch (der Frühling bleibt im Code, ist aber nicht mehr erreichbar). Regeln in `game/core/begegnung.gd`, Zahlen in `game/content/begegnungen.json`.

**Regeln, wie gebaut:**

- Acht Karten (sechs Einfache, zwei gewählte Besondere), 2 Essen. Jede Runde auf fünf Karten auffüllen, drei Handlungen.
- Ein Mensch geht **auf die Gefahr** (sein Kampf senkt ihre Stärke), **davor** (sein Kampf hält ihren Angriff auf) oder **auf ein Ziel** (Arbeit).
- Am Rundenende greift die Gefahr mit ihrer offenen Absicht an. Je volle 3 Punkte, die durchkommen, eine Wunde: erst die Wachen, dann die Angreifer, dann die Hand. Manche Absichten rauben Essen, wenn etwas durchkommt, oder lassen die Gefahr wachsen.
- **Feuer:** Eine ungespielte Karte ist geschützt, wird geheilt und bleibt für die nächste Runde auf der Hand.
- Stärke 0: Begegnung gewonnen, Beute an Essen. Offene Ziele sind dann weg.
- Danach eine Wahl aus drei (ein Besonderer, Waffen für die Knechte, Schmiede), dann die Mahlzeit (eine Portion je zwei Menschen). Sind alle satt, erholen sich zwei Verwundete.
- Fähigkeiten für den Versuch: Hedda verdoppelt den Nächsten. Ilse bringt beim Angriff 1 Essen. Ottilie ist kostenlos, wo diese Runde schon jemand steht. Kuno ist als Wache kostenlos und doppelt so stark. Falk greift doppelt an, wenn schon jemand angegriffen hat. Senta zieht nach ihrem Einsatz eine Karte.
- Gegner: Wölfe am Karren (Stärke 17, Angriffe 3, 6, 5 mit Raub, 9, danach steigend) und Räuberhauptmann (26, Angriffe 3, 6 mit Raub, 7, 3 und wächst um 4, 9).

**Belege:** `tools/kampfsim.gd` meldet `KAMPF OK` (drei schlichte Bots, kein Hänger; wer nur angreift, schafft die Wölfe immer und beide Begegnungen in 121 von 300 Läufen). Durchlauf mit echten Mausereignissen (`tools/kampflauf.gd`): `KLICKTEST zuege=42 runden=12 fehler=0`, `FOTOS OK 13`, Bilder angesehen (`docs/bilder/begegnung_*.jpg`). `check.sh` für den Kern des Frühlings bleibt grün.

**Nicht gemacht:** keine unabhängige Abnahme (es ist ein Versuch, keine Stufe), keine Feinabstimmung der Zahlen, keine Messung am Rechenmodell. Strukturell tragfähig, unbewiesen.
