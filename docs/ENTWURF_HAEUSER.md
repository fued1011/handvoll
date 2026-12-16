# Runde Häuser · Markt, neue Bauten und die Gegenseite

16.12.2026 · Führt die Zusage zu [ENTWURF_BAUTEN.md](ENTWURF_BAUTEN.md) aus · Tabellen in [kapitelsim/ergebnisse/haeuser.md](kapitelsim/ergebnisse/haeuser.md)

**Nachtrag:** Die Prüfung des Modells hat danach Fehler gefunden, die diese Zahlen berühren, siehe [ENTWURF_GRUENDUNG.md](ENTWURF_GRUENDUNG.md) Abschnitt 2. Der heutige Stand steht dort.

Ganze Jahre im Modell, je Reihe 500 gezogene Dörfer mit drei Plänen, gepaart. `TESTS OK 181/181`. Kein Godot-Code, keine menschliche Probe, keine Abnahme.

## 1 · Stand

**Das Jahr hat jetzt einen Markt an jedem Kapitelwechsel, einundzwanzig entworfene Bauten, von denen neunzehn im Spiel sind, und eine Gegenseite, bei der 70 % der Jahre gelingen.** Ein Dorf hat am Ende rund sieben Bauten. Versorgung zuerst schafft 80 %, Baugewinn 67 %, Schonung 62 %. 28 von 30 Punkten Niederlage fallen im Winter.

Zwei Dinge sind anders gekommen als geplant, und zwei tragen noch nicht:

- **Am Markt gewinnt das Haus immer gegen den Menschen** (74 gegen 63 %, in jeder Dorfgröße). Die Wahl "Haus oder Mensch" ist damit keine. Der Markt bietet im Modell beides an, empfohlen ist: nur Häuser.
- **Die Gefahren sind erst ab dem Sommer größer**, nicht im Frühling. Sonst geht jedes sechzehnte Jahr schon im ersten Kapitel verloren.
- **Die Gründung streut weiter zu stark:** Ilse 82 %, Kuno 59 %. Falk 78 %, Ottilie 53 %. Speicher 75 %, Scheune 56 % (Reihe mit Gefahren ×1,15).
- **Heilhaus bleibt schwach**, auch in der dritten Fassung.

## 2 · Der Markt

Nach Frühling, Sommer und Herbst hält das Dorf an einem Markt. Dort gibt es zwei Häuser zur Wahl, die das Dorf noch nicht hat. Die Halte in der Kapitelmitte bieten wie bisher einen Menschen an.

Im Modell hat jedes Dorf eine Zielgröße (drei, vier oder fünf Besondere) und nimmt Menschen, bis sie erreicht ist. Die Hälfte der Dörfer nimmt am Markt lieber einen Menschen, solange die Zielgröße nicht erreicht ist. Von zwei Häusern nimmt es das mit dem höheren gemessenen Wert.

| Gefahren ×1,15, Unterhalt ab dem vierten Besonderen | Haus am Markt | Mensch am Markt |
|---|---:|---:|
| Ziel drei Besondere | 78 % | 72 % |
| Ziel vier Besondere | 75 % | 63 % |
| Ziel fünf Besondere | 68 % | 53 % |
| gar kein Zuzug (eigene Reihe, alle Dörfer) | 61 % | |

Die beste Dorfgröße liegt bei drei Besonderen, also einem Zuzug. Ohne Zuzug ist es schlechter, mit mehr auch. Mit Unterhalt erst ab dem fünften Besonderen wird die Kurve flach (75 / 77 / 77 %), deshalb bleibt es beim vierten.

## 3 · Einundzwanzig Bauten

Jahreswert: Unterschied im Jahreserfolg, wenn ein Dorf das Haus ab dem Sommer geschenkt bekommt, 1 500 Paare. Die alten Häuser sind in der Runde Bauten gemessen (Grundstellung 63 %), die neuen hier mit Markt (Grundstellung 78 %). Die Zahlen sind deshalb nur grob vergleichbar.

| Bau | Wirkung | Jahreswert | Im Angebot |
|---|---|---:|---|
| Webstube | Einfache zählen 1 Arbeit mehr | +13 | ja |
| Sägewerk | der erste Einsatz auf Arbeit zählt jeden Tag 2 mehr | +13 | Ortsbau im Sommer |
| Backhaus | eine persönlich abgeschlossene Versorgung bringt 1 Essen mehr | +13 | ja |
| Schmiede | Einfache zählen 1 Kampf mehr | +12 | ja |
| Wachturm | die Gefahr beginnt jeden Tag um 1 kleiner, nie unter 1 | +10 | ja |
| Kapelle | die Schwelle für die Niederlage liegt um einen Menschen tiefer | +10 | ja |
| Gerberei | Überschuss an einer Gefahr wird Felle für morgen, höchstens 3 | +9 | ja |
| Küche | beim ersten Arbeitsabschluss kommt die Person zurück auf die Hand | +9 | ja |
| Brunnen | einmal im Kapitel eine Wunde heilen | +9 | ja |
| Herberge | auch der vierte Besondere isst normal | +9 | ja |
| Tanzboden | einmal im Kapitel ein Fest: genaue Treffer kommen zurück | +7 | ja, dazu Ortsbau in der Schlucht |
| Fährschuppen | einmal im Kapitel die obersten zwei Karten gegen die untersten tauschen | +6 | ja |
| Lehrfeuer **neu** | ein gesunder Einfacher am Feuer zählt morgen beim ersten Einsatz doppelt | +6 | ja |
| Speicher | einmal im Kapitel vor einer Mahlzeit 2 Essen | +5 | ja |
| Glockenturm | einmal im Kapitel eine zusätzliche Handlung | +5 | ja |
| Badehaus | wer am Feuer saß, kostet morgen keine Handlung | +5 | ja |
| Fährhaus | beim ersten Arbeitsabschluss hilft die Person einer zweiten Arbeit | +2, untermessen | ja, dazu Ortsbau im Frühling |
| Deichmühle | jede Mahlzeit kostet 1 Essen weniger (vorher 2, das waren +24) | nicht neu gemessen | Ortsbau im Herbst |
| Heilhaus **neu** | verwundete Einfache können weiter eingesetzt werden | etwa +2 bis +5 | Ortsbau im Herbst |
| **Räucherkammer** | jede persönlich abgeschlossene Gefahr bringt 1 Essen mehr | **+20** | **nein, zu stark** |
| **Stall** | an Mahlzeittagen eine Karte mehr ziehen | **+1** | **nein, wirkungslos** |

Gestrichen bleiben Topf und Mühle.

**Was an den Fassungen geprüft wurde:**

- **Lehrfeuer:** Ilses Lohn in fremder Hand war +2,5 Punkte wert und hing an einer einzigen Person. Der doppelte erste Einsatz ist +5,7 wert und braucht niemanden Bestimmtes.
- **Heilhaus:** Die alte Fassung (eine Heilung an Mahlzeitabenden) ist 2,1 Punkte wert. "Jeden Abend heilt eine ungespielte Handkarte" bringt 1,0 mehr. Gewählt ist "verwundete Einfache arbeiten weiter": Als Regel für alle Dörfer war das in der Zuzugsrunde fünf Punkte wert. Als Haus, das erst im Herbst kommt, ist es noch nicht einzeln gemessen. Es bleibt das schwächste tragende Haus.

**Was an der Liste auffällt:** Fünf der sieben stärksten Bauten geben einfach Zahlen (Arbeit, Kampf, Essen, Gefahr, Schwelle). Die Bauten, die eine Entscheidung verlangen (Gerberei, Küche, Tanzboden, Fährschuppen, Lehrfeuer, Badehaus), liegen im Mittel darunter. Das Modell belohnt Dauerwirkung, weil der Bot sie nie vergisst. Am Tisch können die Entscheidungsbauten mehr wert sein, als hier steht. Für die Auswahl am Markt heißt das trotzdem: Die Zahlenbauten dürfen nicht die besseren sein, sonst baut jeder dasselbe Dorf.

## 4 · Die Gegenseite

Mit Markt und neuem Angebot, Start gemischt:

| Gefahren | Jahr geschafft | Versorgung / Baugewinn / Schonung | verloren im Frühling / Winter | Bauten am Ende | Tote |
|---|---:|---:|---:|---:|---:|
| wie im Spielblatt | 87 % | 93 / 86 / 82 | 2 / 11 | 7,7 | 0,5 |
| alle ×1,15 | 68 % | 76 / 67 / 61 | 6 / 25 | 6,5 | 1,3 |
| alle ×1,3 | 44 % | 50 / 44 / 40 | 15 / 39 | 5,4 | 2,1 |
| ab dem Sommer ×1,15 | 74 % | 83 / 71 / 67 | 2 / 24 | | 1,1 |
| **ab dem Sommer ×1,2** | **70 %** | **80 / 67 / 62** | **2 / 28** | | 1,4 |

**Gewählt: ab dem Sommer ein Fünftel mehr.** Das trifft die Spanne von 65 bis 75 %, lässt den Frühling als Lernkapitel in Ruhe und hält die Niederlagen im Winter. Die Spielblätter tragen die neuen Zahlen. Die sicheren Nebenwege (Talweg, Speicherweg, Waldweg) bleiben bei den alten Werten.

Die 70 % gelten für den Bot. Er schaut einen Tag voraus und wählt am Markt nach einer festen Rangliste.

## 5 · Zur Entscheidung

| | Vorschlag | Art |
|---|---|---|
| Markt | bietet nur Häuser an, zwei zur Wahl. Menschen kommen an den Halten | Regel, weicht von der Zusage ab |
| Räucherkammer, Stall | nicht ins Spiel nehmen | Inhalt |
| Die fünf Zahlenbauten (Webstube, Schmiede, Backhaus, Wachturm, Kapelle) | behalten, aber vor dem Bau auf den Wert der Entscheidungsbauten herunterstellen | Zahl, später |

Schon Grundstellung, weil zugesagt oder reine Zahl: Markt, Deichmühle eine Portion, Lehrfeuer und Heilhaus neu, sechzehn Häuser im Marktangebot und drei reine Ortsbauten, Gefahren ab dem Sommer ×1,2.

## 6 · Grenzen

- Die Marktwahl im Modell ist eine Rangliste, keine Abwägung. Ein Mensch wählt nach seinem Dorf.
- Jahreswerte sind einzeln gemessen. Zusammenspiel zwischen Bauten (Schmiede mit Gerberei, Küche mit Sägewerk) ist nicht untersucht.
- Die alten Häuser sind vor dem Markt gemessen, die neuen danach.
- Deichmühle mit einer Portion und das neue Heilhaus sind in den Jahresreihen enthalten, aber nicht einzeln bewertet.
- Die Gründungsspanne (26 bis 92 %) beruht auf rund 55 Jahren je Gründung und ist grob.
- Die ältere Einzelprobe für den Winter und die Versuche zu Sommer und Herbst sind mit den Zahlen vor dieser Runde gerechnet.

## 7 · Nächster Schritt

Die Gründung glätten: Ilse, Ottilie, Kuno und die Scheune. Danach steht ein Regelstand, mit dem sich die erste zusammenhängende Godot-Fassung planen lässt. Vorher lohnt ein Blick von außen: ein unabhängiger Prüfer, der das Modell gegen die Spielblätter liest.
