# Handvoll: Leitblatt

Stand: 17.12.2026, neu gefasst am Stufentor vor Stufe 3. Dieses Blatt ist der Filter für alles, was ins Spiel kommt. Es wird nur an einem Stufentor geändert. "Handvoll" ist ein Arbeitstitel.

> **Zur Bestätigung:** Der Auftraggeber hat am 17.12.2026 den Regelstand zugesagt und mit "Mach einfach weiter bis wieder ne testbare Version vorliegt" auf eine Einzelbestätigung dieses Blatts verzichtet. Es fasst nur zusammen, was er in den Entwurfsrunden vom 16. und 17.12. zugesagt hat. Er kann es jederzeit zurückweisen. Die Fassung vom 14.12. (24 Tage, Lagen, Werkstatt) steht in der Git-Geschichte, das zugehörige Spiel auf dem Zweig `archiv/altes-spiel-24-tage`.

## Kernsatz

**Dein Dorf ist ein Stapel Menschen. Jeden Tag liegen vier Dinge auf dem Tisch, und deine Hand reicht nicht für alle.**

Handvoll ist ein Karten-Roguelite über ein Dorf. Jede Karte ist ein Mensch mit zwei Werten, Kampf und Arbeit. Jeden Tag zeigt der Tisch bis zu vier Ziele: eine Gefahr, Versorgung, eine Arbeit und eine Gelegenheit. Der Spieler zieht fünf Menschen und hat drei oder vier Handlungen. Ein Lauf ist ein Jahr aus vier Kapiteln zu je acht Tagen. Wer den Winter übersteht, gewinnt.

## Zielerlebnis

- **Am Tag:** ein kleines Rätsel mit sichtbaren Zahlen. Wen schicke ich wohin, in welcher Reihenfolge, und was lasse ich heute liegen? Wen halte ich am Feuer für morgen zurück?
- **Im Kapitel:** eine Begegnung über mehrere Tage, deren Ausgang ein Haus, einen Vorrat oder eine Last für später bringt. Zwei Mahlzeiten, die angekündigt sind.
- **Im Jahr:** Aus sechs Einfachen und zwei Besonderen wird ein Dorf mit sieben bis acht Häusern, das zu einer Spielweise passt. Jeder weitere Besondere ist Kraft und Hunger zugleich.
- **Nach dem Scheitern:** "Noch ein Lauf", weil man weiß, welchen Tag man anders gespielt hätte.

Ein Lauf dauert für Anfänger etwa 90 Minuten, für Geübte etwa eine Stunde (Vorgabe des Auftraggebers vom 16.12.2026).

## Säulen

Jede Säule ist eine Frage, mit der eine Idee abgelehnt wird.

| Säule | Ablehnungsfrage |
|---|---|
| **Jeder Mensch ist Kraft und Hunger zugleich.** | Macht die Idee einen Menschen zum reinen Gewinn, oder die Frage "wen füttere ich durch" leichter oder egal? Dann raus. |
| **Menschen handeln, sie zählen nicht nur.** | Verändert die Idee, wer wohin geht oder in welcher Reihenfolge? Eine bloß höhere Zahl ohne Bedingung kommt nicht hinein. |
| **Alles ist angekündigt.** | Sieht der Spieler Wert, Folge und den morgigen Tisch, bevor er entscheidet? Verliert er durch eine Entscheidung und nicht durch die gezogene Hand? Wenn nicht, raus oder ankündigen. |

Dazu gilt für jeden Bildschirm: Alles Wichtige ist am Tisch ablesbar, ohne Textwand und ohne Extra-Fenster.

## Bezugskern

- **Bewährt übernommen:** das Gerüst der Deckbuilder (Stapel, Hand, Ablage, neu mischen), Karten mit eigener Wirkung, deren Reihenfolge zählt, und Gegner, die ihre Absicht vorab zeigen.
- **Die eine eigene Abwandlung:** Die Karten sind Menschen. Sie essen, werden verwundet und sterben. Der Stapel wird nicht ausgedünnt, sondern muss ernährt und geschont werden. Stärker wird das Dorf vor allem durch Häuser, nicht durch bessere Karten.

## Regeln

Der Regelstand steht in `KAPITEL.md` (Grundregeln, Frühling, Winter) und `KAPITEL_SOMMER_HERBST.md` (Sommer, Herbst, das verbundene Jahr). Maßgeblich für Zahlen ist `game/content/`. Das Rechenmodell in `docs/kapitelsim/` rechnet denselben Stand und ist die Messlatte für den Regelkern.

In Kürze: fünf ziehen, drei Handlungen im Frühling und vier danach. Offene Gefahr verwundet am Abend, die zweite Wunde tötet. Eine ungespielte Karte darf ans Feuer: geschützt, geheilt, morgen wieder auf der Hand. Mahlzeiten an Abend 4 und 7. Verloren ist, wenn nach einem Abend weniger als die Hälfte aller Dorfbewohner gesund ist.

## Umfang der ersten zusammenhängenden Fassung

Festgelegt am 17.12.2026. Bis zur Abnahme von Stufe 3 kommt nichts dazu.

| Was | Budget |
|---|---|
| Systeme | 5: Tag am Tisch, Abend mit Wunden und Feuer, Mahlzeit und Unterhalt, Häuser, Kapitelwechsel mit Zuzug und Markt |
| Bildschirme | 4: Titel mit Gründung, Tisch, Halt (Zuzug, Weg, Markt), Ergebnis mit schnellem Neustart |
| Inhalte | 59 Datenzeilen: 8 Menschentypen, 32 Tage, 19 Bauten |
| Grafik | Tischbild, Porträts für 8 Menschentypen, ein Bild je Ort (mehrtägige Begegnungen teilen sich eines), Bauten als gezeichnete Zeichen. Gemalte Bilder liefert der Auftraggeber |
| Ton | vorhandene Geräusche, keine Musik vor Stufe 4 |

**Zuerst gebaut wird der Frühling** (8 Tage, etwa 10 bis 15 Minuten) als früher Blick des Auftraggebers auf den neuen Tag am Tisch. Zugesagt am 17.12.2026.

## Nicht-Ziele

- Eine Karte, Wegfindung, Figuren, die herumlaufen, Kamera. Das Spiel findet an einem Tisch statt.
- Ein eigener Kampfbildschirm. Der Tag am Tisch ist der Kampf.
- Freies Bauen. Häuser sind Zeichen am Dorfrand, kein Grundriss.
- Animierte Figuren. Leben kommt aus Bewegung der Karten, Effekten und Ton.
- Geschichte in Texten, Dialoge, Zwischensequenzen.
- Dauerhafter Fortschritt zwischen Läufen. Frühestens in Stufe 5.
- Mehrspieler, Mobilfassung, Steam-Seite.

## Aussehen

Bildstil bestätigt am 14.12.2026: gemalt, dicke unregelmäßige schwarze Tuschekontur, flache erdige Farbflächen, kantig, heller Papiergrund. Menschen und Orte sind große gemalte Karten. Schrift gibt es fast nur als Zahlen und eine Zeile je Karte.

## Was bewiesen ist und was nicht

- **Gerechnet, nicht gespielt:** Der Regelstand wurde in einem eigenen Rechenmodell mit einem Bot geprüft (rund 69 % geschaffte Jahre, Niederlagen fast nur im Winter, Höfe und Startwahlen in einer Spanne von zehn Punkten, das Feuer zählt). Ein unabhängiger Prüfer hat das Modell gegen die Spielblätter gelesen.
- **Nicht bewiesen:** dass sich der Tag für einen Menschen gut anfühlt. Kein Mensch hat das neue Regelwerk gespielt. Die Fassung vom 14.12. war nach Bot-Zahlen in Ordnung und am Tisch zu leicht und eintönig.

## Größte Risiken und der billigste Versuch dazu

| Risiko | Versuch |
|---|---|
| Der Tag fühlt sich am Tisch nicht gut an | früher Blick auf den Frühling, bevor das Jahr gebaut wird |
| Vier Ziele, Folgen, Fristen und Häuser sind nicht ablesbar | stehendes Bild vom Tisch vor dem Bau, ein Agent ohne Vorwissen muss die erste Handlung finden |
| Der Tag ist ein Rechenrätsel mit einer besten Lösung | Aufzeichnung der Läufe: Wie oft weicht der Mensch vom Bot ab und fährt damit nicht schlechter? |
| Der Bot ist nicht der Spieler, die Schwierigkeit liegt daneben | Zahlen nach den ersten Aufzeichnungen stellen, eine Schraube je Probe |
| 90 Minuten ohne neue Reize | am Tor nach Stufe 3 prüfen, vorher keine Inhalte nachlegen |

## Abbruchregeln

- Fühlt sich der Tag nach zwei Überarbeitungen des Frühlings noch offensichtlich oder mühsam an, wird der Tag neu geprüft, bevor das Jahr gebaut wird.
- Will der Auftraggeber nach zwei Überarbeitungsrunden in Stufe 3 keinen zweiten Lauf freiwillig spielen, wird der Kern neu geprüft. Es werden dann keine Inhalte nachgelegt.
- Kostet eine Grafik in Zielqualität mehr als einen halben Arbeitstag, wird die Bildsprache vereinfacht.
