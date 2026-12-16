# Versuch · Das verbundene Jahr

16.12.2026 · Spielblätter: [Frühling und Winter](KAPITEL.md), [Sommer und Herbst](KAPITEL_SOMMER_HERBST.md) · Tabellen in [kapitelsim/ergebnisse/jahr.md](kapitelsim/ergebnisse/jahr.md)

**Stand vor der Zusage zum Zuzug:** Hier war das Ersetzen noch erlaubt und es gab keinen Unterhalt. Mit der heutigen Grundstellung gelingen 63 % der Jahre, siehe [ENTWURF_BAUTEN.md](ENTWURF_BAUTEN.md). `jahr.sh` rechnet diesen Bericht weiter mit dem alten Stand nach.

Nur Rechenmodell, derselbe Sucher mit drei Plänen. `./sim test` meldet `TESTS OK 172/172`. Kein Godot-Code, keine menschliche Probe, keine Abnahme. Eine Quote des Bots sagt nicht, wie schwer das Jahr für einen Menschen ist.

## 1 · Urteil

**Zum ersten Mal ist ein ganzes Jahr gerechnet, und es verhält sich wie ein Jahr: Fehler aus dem Frühling kosten im Winter.** 78 % der 18 000 Jahre gelingen, fast alle Niederlagen fallen im Winter (20 von 22 Prozentpunkten). Das Feuer ist über das Jahr 22 Punkte wert. Die Gründung entscheidet zwischen 57 und 99 %.

**Drei Dinge tragen noch nicht:**

1. **Einen Einfachen zu ersetzen ist immer richtig.** Wer an jedem Halt einen Knecht gegen einen Besonderen tauscht, schafft 99 % der Jahre. Wer dazunimmt, 86 %. Wer niemanden nimmt, 51 %. Ein Preis von vier Essen ändert daran fast nichts (95 %). Damit gibt es beim Zuzug keine Entscheidung, und der Satz aus dem Gesamtkonzept, dass man im Winter einen Knecht behalten will, gilt nicht.
2. **Das Dorf bekommt zu wenige Bauten.** Im Mittel 4,5 am Jahresende, höchstens 9. Das Gesamtkonzept will zehn bis vierzehn. Die Kapitel bieten je ein bis zwei Bauten an, und nur ein Viertel der Dörfer besiegt beide Rittergruppen.
3. **Die Wege sind über das Jahr flach.** Kein Weg verschiebt das Gelingen um mehr als drei Punkte. Einzige Spur einer echten Wahl: Im Herbst ist der Deich für "Baugewinn zuerst" besser (83 gegen 76 %), der Speicherweg für "Versorgung zuerst" (84 gegen 80 %).

## 2 · Aufbau

Vier Kapitel hintereinander: Frühling (drei Handlungen), Sommer, Herbst, Winter (je vier). Das Dorf nimmt Menschen, Wunden, Vorrat, Stapel, Häuser und dauerhafte Gewinne mit. Einmalige Hausvorräte füllen sich je Kapitel neu. Wer den Hauptmann besiegt, bekommt Speicher oder Lehrfeuer. Wer beide Rittergruppen besiegt, Küche oder Gerberei. Wer Belagerung und Tor hält, den Fährschuppen. Hereingeholte Nachbarn bringen im Winter einen Knecht.

6 000 Dörfer mit zufällig gezogenem Hof, zwei Startwahlen, Zuzugsregel, vier Wegen und zwei Bauwahlen. Jedes Dorf spielt mit allen drei Plänen und demselben Stapelzufall. Für die Gegenprobe ohne Feuerplatz dieselben 2 000 ersten Dörfer.

## 3 · Ergebnisse

| Plan | Jahr geschafft | verloren im Frühling | im Winter | Tote | Wunden | davon Hunger | Bauten am Ende |
|---|---:|---:|---:|---:|---:|---:|---:|
| Versorgung zuerst | 82 % | 0 % | 18 % | 0,9 | 9,0 | 1,4 | 4,4 |
| Baugewinn zuerst | 79 % | 3 % | 17 % | 1,0 | 10,6 | 2,6 | 5,1 |
| Schonung für morgen | 74 % | 2 % | 24 % | 1,1 | 10,4 | 2,7 | 4,1 |

Sommer und Herbst gehen im Modell nie verloren. Sie entscheiden, in welchem Zustand das Dorf den Winter erreicht: im Mittel mit 9,6 Menschen, 1,2 Verwundeten und 3,6 Essen.

**Mit und ohne Feuerplatz** (dieselben 2 000 Dörfer): 79 % gegen 57 % geschaffte Jahre, 1,0 gegen 1,7 Tote. Schon nach dem Herbst stehen ohne Feuer nur noch 89 % statt 98 %.

**Was die Gründung ausmacht**

| | Jahr geschafft |
|---|---|
| Hof | Brunnen 83 %, Speicher 80 %, Scheune 72 % |
| Erste Startwahl | Hedda 83 %, Falk 83 %, Ottilie 69 % |
| Zweite Startwahl | Ilse 89 %, Senta 76 %, Kuno 70 % |
| Schwächste und stärkste Gründung | Scheune, Ottilie, Kuno 57 % · Brunnen, Hedda, Ilse 99 % |

Ilse bleibt über das Jahr die klar beste zweite Wahl, Ottilie und die Scheune fallen ab. Der Brunnen, im Einzelkapitel wirkungslos, ist über ein Jahr der beste Hof: eine Heilung in jedem Kapitel.

**Wege und Bauwahlen**

| Wahl | Jahr geschafft |
|---|---|
| Frühling: Waldrand / Fischwehr | 77 / 79 % |
| Sommer: Schlucht / Talweg | 80 / 77 % |
| Herbst: Deich / Speicherweg | 79 / 78 % |
| Winter: steile Vorhut / Waldweg | 77 / 80 % |
| Nach dem Hauptmann: Speicher / Lehrfeuer | 81 / 76 % |
| Nach den Rittern: Küche / Gerberei | 78 / 79 % |

Die Schlucht ist über das Jahr leicht besser als der Talweg, obwohl sie im Sommer mehr Wunden kostet: Der Tanzboden zahlt sich später aus. Der Deich hält über das Jahr mit dem Speicherweg mit. Beides war am einzelnen Kapitel nicht zu sehen.

**Zuzug**

| Regel an den drei Halten | Jahr geschafft | Hungerwunden | Menschen am Ende |
|---|---:|---:|---:|
| niemanden nehmen | 51 % | 3,1 | 7,0 |
| immer dazunehmen | 86 % | 3,0 | 10,9 |
| immer einen Knecht ersetzen | 99 % | 0,6 | 9,3 |
| ersetzen kostet 2 Essen | 98 % | 0,9 | |
| ersetzen kostet 4 Essen | 95 % | 1,7 | |

## 4 · Einordnung

- **Was jetzt stimmt:** Niederlage ist möglich und kommt spät. Frühe Entscheidungen wirken bis in den Winter. Das Feuer zählt. Pläne unterscheiden sich um acht Punkte, Gründungen um vierzig.
- **Was zu stark streut:** 57 bis 99 % nur durch die Gründung ist viel. Der größte Teil davon sind Ilse (plus 13 bis 19 Punkte), Ottilie (minus 14) und die Scheune (minus 8 bis 11).
- **Warum Ersetzen gewinnt:** Ein Besonderer statt eines Knechts ist eine bessere Karte ohne zusätzlichen Esser und ohne höhere Schwelle für die Niederlage. Es fehlt der Grund, einen Einfachen zu wollen. Das ist eine Regelfrage und braucht eine eigene Runde.
- **Die Tabelle "Gewinn erreicht oder nicht"** in den Ergebnissen ist kein Experiment. Wer die Deichmühle baut, hatte meist auch sonst das stärkere Dorf.

## 5 · Grenzen

- Derselbe Bot, ein Tag Voraussicht. Er wertet halbfertige Arbeit nicht und verteidigt Vorrat am Kapitelende kaum.
- Zuzug, Wege und Bauwahlen sind gezogen, nicht vom Bot entschieden. Ein Mensch passt sie an sein Dorf an.
- Der Übergang zwischen Kapiteln ist schlicht: kein Halt, kein Markt, keine Erholung dazwischen.
- Die Belohnungen nach den Prüfungen (welches Haus) sind meine Setzung.
- Vier neue Wirkungen (Sägewerk, Heilhaus, Deichmühle, Leihgabe) sind noch nicht einzeln geprüft.

## 6 · Nächster Schritt

Zwei Entwurfsrunden mit dem Jahr als Messlatte, in dieser Reihenfolge:

1. **Zuzug und Einfache.** Warum sollte ich einen Knecht behalten? Mindestens drei Wege vergleichen, jeweils über das ganze Jahr gerechnet. Ziel: Dazunehmen, Ersetzen und Verzichten liegen je nach Dorf vorn.
2. **Mehr Bauten.** Woher kommen zehn Bauten im Jahr, ohne dass jeder Tag eine Baustelle ist? Märkte und Halte zwischen den Kapiteln, wie im Jahreslauf vorgesehen.

Danach die Gründung glätten (Ilse, Ottilie, Scheune) und die erste zusammenhängende Godot-Fassung planen.
