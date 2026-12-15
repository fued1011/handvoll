# Handvoll: Leitblatt

Stand: 14.12.2026. Dieses Blatt ist der Filter für alles, was ins Spiel kommt. Es wird nur an einem Stufentor geändert. "Handvoll" ist ein Arbeitstitel.

> **Hinweis vom 15.12.2026:** Dieses Blatt ist an mehreren Stellen überholt (zwei Werte statt einer Stärke, Start, Handlungen, Umfang). Es wird nur an einem Stufentor geändert; die Abweichungen und die anstehenden Entscheidungen stehen in `TOR_STUFE3.md`. Bis dahin gilt bei Widerspruch der Code.

## Kernsatz

**Deine Siedlung ist ein Stapel Menschen, und jeden Tag entscheidest du, wen du wofür riskierst.**

Handvoll ist ein Karten-Roguelite über eine kleine Siedlung. Jede Karte ist ein Mensch. Jeden Tag liegen Lagen auf dem Tisch: Gefahren, Arbeit, Gelegenheiten. Der Spieler zieht fünf Leute und spielt drei davon aus. Jeder Mensch hat eine eigene Handlung, und die Reihenfolge zählt. Ein Lauf ist ein Jahr. Wer den Winter übersteht, gewinnt.

## Zielerlebnis

- Am Tag: eine knappe Hand und zu viele Lagen. Man sucht die Reihenfolge, in der drei Leute mehr schaffen als drei Leute, und entscheidet, welche Lage man liegen lässt.
- Im Lauf: das Gefühl, dass aus einem Haufen Leute eine eingespielte Truppe geworden ist, die man selbst geformt hat.
- Nach dem Scheitern: "Noch ein Lauf", weil man weiß, wen man nicht hätte durchfüttern oder nicht hätte opfern sollen.

Die erste Probe (Stufe 2) spielt nur den Frühling: sechs Tage, etwa zehn Minuten. Der ganze Lauf (Stufe 3) ist ein Jahr mit vier Jahreszeiten zu je sechs Tagen, Zielwert 45 bis 60 Minuten (Vorgabe des Auftraggebers vom 15.12.2026). Die endgültige Länge wird am Tor nach Stufe 3 entschieden.

## Säulen

Jede Säule ist eine Frage, mit der eine Idee abgelehnt wird.

| Säule | Ablehnungsfrage |
|---|---|
| **Jeder Mensch ist Kraft und Hunger zugleich.** | Macht die Idee einen Menschen zum reinen Gewinn, oder die Frage "wen füttere ich durch" leichter oder egal? Dann raus. |
| **Menschen handeln, sie zählen nicht nur.** | Löst die Idee beim Ausspielen etwas Sichtbares aus und verändert sie, was der Nächste kann? Eine bloß höhere Zahl oder ein Bonus bei Glück kommt nicht hinein. |
| **Gefahr ist angekündigt.** | Sieht der Spieler die Folge, bevor er entscheidet? Verliert er durch eine Entscheidung und nicht durch die gezogene Hand? Wenn nicht, raus oder ankündigen. |

Dazu gilt für jeden Bildschirm: Alles Wichtige ist am Tisch ablesbar, ohne Textwand und ohne Extra-Fenster.

## Bezugskern

- **Bewährt übernommen:** das Gerüst der Deckbuilder (Stapel, Hand, Ablage, neu mischen, Auswahl eins aus drei), Karten mit eigener Wirkung, deren Reihenfolge Kombinationen ergibt, und Gegner auf dem Tisch, die ihre Absicht vorab zeigen.
- **Die eine eigene Abwandlung:** Die Karten sind Menschen. Sie essen, werden verwundet und sterben. Alle drei Tage will jeder im Stapel Essen. Ein großer Stapel ist also stark und teuer zugleich. Verkleinert wird er nicht durch Wegwerfen, sondern indem ein Mensch als Meister für immer in ein Gebäude zieht oder weggeschickt wird.

Mehr als diese eine Abwandlung kommt in die erste Fassung nicht hinein.

## Regeln der ersten Fassung

Startwerte, die in Stufe 1 und 2 geprüft und nachgestellt werden. Einzelheiten und Zahlen stehen in `ENTWURF.md`.

- **Menschen:** eine Stärke und eine Handlung, die beim Ausspielen auslöst. Start mit acht Leuten.
- **Lagen:** Jeden Tag liegen drei auf dem Tisch. Gefahr (richtet abends Schaden an), Arbeit (bringt Essen oder Baufortschritt), Gelegenheit (bringt eine Belohnung, verfällt abends). Jede Lage hat eine Stärke und sagt an, was abends passiert.
- **Tag:** fünf Leute auf der Hand, drei Handlungen. Ein Mensch wird auf eine Lage gespielt: seine Handlung löst aus, dann senkt er die Lage um seine Stärke. Fällt eine Lage auf null, ist sie erledigt.
- **Reihenfolge:** Handlungen verändern, was der Nächste kann. Daraus entstehen Kombinationen.
- **Abend:** Offene Gefahren verwunden Leute und bleiben liegen. Wer verwundet ist, kann nicht gespielt werden. Die zweite Wunde ist der Tod.
- **Feuer:** Ein nicht gespielter Mensch darf ans Feuer. Er ist geschützt, heilt und bleibt für morgen auf der Hand.
- **Hunger:** Jeden dritten Tag isst jeder lebende Mensch. Jedes fehlende Essen ist eine Wunde.
- **Wachstum:** Erledigte Gefahren und Gelegenheiten geben eins aus drei: Neuankömmling, Ausbildung (neue Handlung), Gebäude. Ein Gebäude braucht einen Meister, der den Stapel für immer verlässt, weiter mitisst und dafür jeden Tag wirkt.
- **Jahreszeiten:** Jede hat eigene Lagen und ändert eine Regel.

## Umfang der ersten Fassung

| Was | Budget |
|---|---|
| Systeme | 4: Tag (drei Handlungen auf Lagen spielen), Lagen mit Ansage, Hunger alle drei Tage, Wachstum (eins aus drei, Meister ins Gebäude) |
| Bildschirme | 4: Titel, Tisch, Belohnung, Ergebnis mit schnellem Neustart |
| Inhalte bis Stufe 3 | höchstens 40 Datenzeilen: etwa 12 Menschen mit Handlung, 14 Lagen, 4 Gebäude, 6 Ausbildungen, 4 Jahreszeiten |
| Eigene Grafik | 1 Tischbild, 12 Porträts, 14 Lagenbilder, 2 Kartenrahmen, wenige Symbole. Gemalt wird außerhalb des Repos, die Bilder liefert der Auftraggeber |
| Ton | 1 Musikschleife, etwa 15 Geräusche mit Tonhöhenvarianten |

## Nicht-Ziele

Das kommt in der ersten Fassung nicht vor, egal wie gut die Idee klingt:

- Eine Karte, Wegfindung, Figuren, die herumlaufen, Kamera. Das Spiel findet an einem Tisch statt.
- Figurensteuerung und ein eigener Kampfbildschirm. Der Tag am Tisch ist der Kampf; der Abend zeigt nur, was offen blieb.
- Freies Bauen. Gebäude sind Karten mit Meister, kein Grundriss.
- Animierte Figuren. Leben kommt aus Bewegung der Karten, Effekten und Ton.
- Geschichte in Texten, Dialoge, Zwischensequenzen. Die Erzählung entsteht aus den Leuten und Entscheidungen.
- Dauerhafter Fortschritt zwischen Läufen. Frühestens in Stufe 5.
- Mehrspieler, Mobilfassung, Steam-Seite.

## Aussehen

Bildstil bestätigt an drei Porträts vom 14.12.2026: gemalt, dicke unregelmäßige schwarze Tuschekontur, flache erdige Farbflächen, kantig, heller Papiergrund. Menschen und Lagen sind große gemalte Karten; sie tragen das Bild, Schrift gibt es fast nur als Zahlen und eine Zeile Handlung.

Die erste Aussehensprobe (drei Tische aus Textkästen) fiel durch: "langweilig". Ursache: Kästen und Schrift statt Bilder, Menschen ohne Handlung. Die zweite und letzte Runde ist der spielbare Frühling selbst.

## Was schon bewiesen ist und was nicht

Bewiesen ist nichts. Es gibt keinen Code und keine Spielprobe. Der Auftraggeber hat die Idee anhand eines beschriebenen Beispiel-Laufs gewählt (14.12.2026). Hinweise aus seinen früheren Projekten stehen in `ERKENNTNISSE.md`.

Die Frage von Stufe 2: Ist ein Tag aus drei Handlungen eine echte Entscheidung, und sieht man, was sie auslöst? Die Frage von Stufe 3: Erzeugt ein ganzes Jahr wechselnde Probleme und den Wunsch nach einem zweiten Lauf?

## Größte Risiken und der billigste Versuch dazu

| Risiko | Versuch |
|---|---|
| Der Tag ist offensichtlich: jeden Tag dieselbe beste Reihenfolge | Stufe 2: Bots mit festen Regeln; gewinnt eine einfache Regel fast immer, ist die Entscheidung tot |
| Handlungen sind zu viel Text und werden nicht gelesen | Höchstens eine Zeile je Karte; in Stufe 2 fragt die Probe, welche Handlung unklar war |
| Ziehpech entscheidet: am Angriffstag ist kein Kämpfer auf der Hand | Stufe 2: Bots messen, wie viele Niederlagen trotz bester Entscheidung unvermeidbar waren; Vorwarnung und Wachfeuer danach einstellen |
| Hunger wird Buchhaltung statt Spannung | Stufe 2: zwei Essenstage in der Probe; der Auftraggeber sagt, ob er sie gespürt oder nur abgenickt hat |
| Porträts werden zum Fass ohne Boden | Aussehensprobe vor dem Bau, danach Kosten je Porträt messen; Budget oben gilt |

## Abbruchregeln

Vorab festgelegt, damit sie im Moment nicht verhandelt werden:

- Fühlt sich der Tag nach zwei Überarbeitungen in Stufe 2 noch offensichtlich an, werden Handlungen gestrichen und geschärft, bevor irgendetwas anderes dazukommt.
- Will der Auftraggeber nach zwei Überarbeitungsrunden in Stufe 3 keinen zweiten Lauf freiwillig spielen, wird der Kern neu geprüft. Es werden dann keine Inhalte nachgelegt.
- Kostet eine Grafik in Zielqualität mehr als einen halben Arbeitstag, wird die Bildsprache vereinfacht.
- Die Idee bleibt gesetzt, bis der Auftraggeber eine Stunde gespielt hat. Ein Neustart des Projekts ist keine Option innerhalb dieses Rahmens. Wer neu anfangen will, legt das Projekt weg und beginnt ein kleineres.
