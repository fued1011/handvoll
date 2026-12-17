# Die fünf offenen Punkte vor dem Bau

17.12.2026 · Folgt auf [ENTWURF_GRUENDUNG.md](ENTWURF_GRUENDUNG.md) und [PLAN_GODOT.md](PLAN_GODOT.md) · Tabellen in [kapitelsim/ergebnisse/fuenf.md](kapitelsim/ergebnisse/fuenf.md)

Ganze Jahre im Modell, je Reihe 300 Dörfer mal drei Pläne, gepaart. `TESTS OK 216/216`. Kein Godot-Code, keine menschliche Probe. **Nichts hiervon ist schon Grundstellung:** Das Modell rechnet ohne Schalter weiter den zugesagten Stand, alle Vorschläge sind Schalter. Die Reihen zu Senta, Ottilie und Scheune sind auf Dörfer mit diesem Menschen oder Hof festgelegt, damit jede Reihe 900 betroffene Jahre hat.

## 1 · Ergebnis in einem Satz

Mit allen Vorschlägen liegen Höfe, Startwahlen und Winterwege erstmals fast gleichauf (je 66 bis 70 %), bei unverändert rund 68 % geschaffter Jahre.

| Stand | Jahr | Hof Speicher / Brunnen / Scheune | erste Wahl Hedda / Ottilie / Falk | zweite Wahl Ilse / Kuno / Senta | Winter Vorhut / Waldweg |
|---|---:|---:|---:|---:|---:|
| heute | 70 % | 76 / 70 / 63 | 75 / 64 / 73 | 71 / 70 / 70 | 63 / 78 |
| alle Vorschläge, Gefahren ab Sommer ×1,4 statt ×1,3 | 68 % | 68 / 68 / 69 | 70 / 66 / 67 | 70 / 68 / 66 | 69 / 67 |

Jede Gruppe hat rund 300 Jahre, einzelne Werte sind auf etwa drei Punkte genau.

## 2 · Senta

**Problem.** Senta schiebt drei Punkte von einem offenen Ziel auf ein anderes. Hat das erste weniger als drei, ist es leer und gilt als geschlossen, mit Lohn. Sie schließt also Ziele, an denen sie nie war, und der Tisch braucht dafür einen Sonderfall.

| Weg | Senta-Dörfer (heute 67 %) | Für | Wider |
|---|---:|---|---|
| A · lassen | 67 % | nichts zu tun | Sonderfall bleibt, Lohn ohne Arbeit |
| **B · ein Punkt muss stehen bleiben** | 68 % (+0,7 ± 1,1) | einfachste Regel, kein Sonderfall, kostet nichts | eine Gefahr mit Rest 1 lässt sich nicht kleiner schieben |
| C · leergeschobenes Ziel gibt keinen Lohn | 67 % (+0,3 ± 1,0) | kostet nichts | ein dritter Zustand am Tisch: weg, aber nicht geschafft |
| D · Gefahr ist ausgenommen | 47 % (−20) | sauber | nimmt ihr den Beruf |
| E · nur von dem Ziel weg, an dem sie gerade war | 64 % (−2,9 ± 1,6) | eine Wahl statt zwei | macht die schwächste Startwahl schwächer |
| F · zwei statt drei Punkte | 59 % (−7,7) | | reine Schwächung |

**Was die Zahlen sagen:** Das Leerschieben ist für ihre Stärke bedeutungslos (B und C kosten nichts). Ihr Wert liegt darin, Gefahr kleiner zu machen (D). Dass sie Gefahr auf ein Ziel schiebt, das man heute ohnehin liegen lässt, ist damit kein Schlupfloch, sondern ihr Beruf: Sie macht aus einem Menschen mit 1/1 einen, der eine Gefahr um vier drückt, wenn man dafür ein anderes Ziel teurer macht oder aufgibt.

**Empfehlung: B.** Neuer Kartentext: "Direkt nach ihrem Einsatz einmal heute bis zu drei Punkte von einem offenen Ziel auf ein anderes schieben. Mindestens ein Punkt bleibt stehen."

## 3 · Ottilie

**Problem.** "Ein persönlicher Abschluss erstattet eine Handlung" verlangt, dass ein Mensch mit Wert 2 den letzten Schlag setzt. Das gelingt zu selten, und wenn, dann an kleinen Zielen. Sie liegt als erste Wahl elf Punkte hinter Hedda und Falk.

| Weg | Ottilie-Dörfer (heute 63 %) | Für | Wider |
|---|---:|---|---|
| A · lassen | 63 % | | bleibt die schwächste erste Wahl |
| B · auch der nächste Abschluss nach ihr erstattet | 64 % (+1,0 ± 1,0) | belohnt Vorarbeit | wirkt nicht |
| **C · kostenlos an einem Ziel, an dem heute schon jemand war** (statt der Erstattung) | 68 % (+5,6 ± 1,4) | Reihenfolge zählt, am Tisch ablesbar | allein zu wenig |
| D · kostenlos auf Arbeit | 60 % (−2,9) | Spiegel zu Kuno | schwächer und ohne Entscheidung |
| E · Werte 3/3 | 79 % (+16) | | zu stark, löst das Problem nur über Zahlen |
| F · Werte 2/3, Fähigkeit wie heute | 68 % (+5,7) | | Fähigkeit bleibt tot |
| **G · C und Werte 2/3** | 73 % (+10,3 ± 1,7) | auf Höhe von Hedda und Falk | |

**Warum C:** Ottilie wird zur Helferin. Sie will als Zweite an ein Ziel, genau wie Falk (verdoppelt an einer Gefahr, an der schon jemand war) und anders als Hedda (verdoppelt den Nächsten, will also zuerst). Mit zwei von ihnen in der Hand entsteht eine echte Frage nach der Reihenfolge. Das ist strukturell tragfähig, am Tisch noch unbewiesen.

**Empfehlung: G.** Neuer Kartentext: "Ottilie · 2 / 3 · Kostet keine Handlung an einem Ziel, an dem heute schon jemand war."

## 4 · Scheune (Zahl)

Einmal im Kapitel ein zweiter Feuerplatz: 62 %. Zweimal: 64 %. **Jeden Abend: 71 %** (+9,1 ± 1,6), auf Höhe des Brunnens. Das ist auch die einfachere Regel: "Die Scheune ist ein zweiter Feuerplatz." Kein Zähler am Tisch.

## 5 · Winterwege (Zahlen)

Den Waldweg anzuheben reicht nicht: Selbst mit Gefahr 13 statt 8 bleibt er sechs Punkte vor der Vorhut. Die Vorhut ist mit ×1,3 auf 17 gewachsen, das ist die größte Gefahr des Jahres zwei Tage vor dem Schluss.

| | Vorhut / Waldweg |
|---|---:|
| heute (17 und 8) | 63 / 78 |
| Waldweg 11 | 63 / 75 |
| Vorhut 15, Waldweg 10 | 69 / 76 |
| **Vorhut 14, Waldweg 11** | 71 / 75 |

Vorhut fest auf 14 (sie wächst nicht mehr mit den übrigen Gefahren), Waldweg auf 11.

## 6 · Bauten (Zahlen und zwei Bedingungen)

Ab dem Sommer geschenkt, gegen dasselbe Jahr ohne Geschenk. Zum Vergleich die Bauten mit Entscheidung: Küche +12, Sägewerk +11, Gerberei +10.

| Bau | heute | Vorschlag | danach |
|---|---:|---|---:|
| Schmiede | +22 | statt "+1 Kampf für alle Einfachen": **der erste Einsatz des Tages auf eine Gefahr zählt eins mehr** | +14 |
| Backhaus | +17 | +1 Essen für die geschlossene Versorgung **nur, wenn die Gefahr des Tages schon geschlossen ist** | +13 |
| Webstube | +16 | +1 Arbeit **nur für Knechte** | +9 |
| Wachturm | +15 | Gefahren beginnen eins kleiner, **aber erst ab Gefahr 8** | +11 |
| Kapelle | +15 | bleibt | +15 |

Verworfen: Schmiede nur für Tagelöhnerinnen (+6, zu schwach) oder nur für Knechte (+18), Schmiede mit +2 auf den ersten Einsatz (+20), Backhaus nur bei genauem Abschluss (+17, der Bot trifft ohnehin genau), Wachturm ab 6 (+14), Kapelle nur ohne Tote (+0, wirkungslos).

Die Kapelle hat keine Zahl, an der sich drehen lässt. Sie bleibt drei Punkte über der Küche. Das liegt im Rahmen dessen, was sich mit 900 Jahren unterscheiden lässt.

Das Backhaus bekommt dabei eine Entscheidung: erst sichern, dann ernten.

## 7 · Gefahren (Zahl)

Senta, Ottilie, Scheune und Vorhut zusammen machen das Jahr leichter: 81 % statt 70 %. Mit Gefahren ab dem Sommer ×1,35 sind es 77 %, **mit ×1,4 wieder 68 %.**

## 8 · Was ich zur Zusage vorlege

Regeländerungen (brauchen deine Zusage):

1. **Senta:** Beim Schieben bleibt mindestens ein Punkt stehen.
2. **Ottilie:** 2/3, kostet keine Handlung an einem Ziel, an dem heute schon jemand war. Die Erstattung beim Abschluss entfällt.
3. **Schmiede und Backhaus** mit den neuen Bedingungen aus Abschnitt 6.

Zahlen (drehe ich mit, wenn du nicht widersprichst): Scheune jeden Abend, Vorhut 14, Waldweg 11, Webstube nur Knechte, Wachturm ab 8, Gefahren ab dem Sommer ×1,4.

## 9 · Grenzen

- Derselbe Bot mit einem Tag Voraussicht. Alle Quoten sind seine.
- Die Bauten sind einzeln als Geschenk gemessen, bei ×1,3 und ohne die anderen Vorschläge. Eine Gegenprobe der Webstube bei ×1,4 mit allen Vorschlägen ergab +6,9 ± 1,9 statt +8,6: gleiche Größenordnung.
- Die Zusammenstellung in Abschnitt 1 enthält die Bauten nicht, weil sie dort nur über den Markt ins Dorf kommen.
- Der Bot plant die Reihenfolge für Ottilie fehlerfrei. Ein Mensch wird ihre Fähigkeit seltener treffen. Ihr Wert am Tisch liegt eher unter den 73 %.
- Nachrechnen: `sh kapitelsim/fuenf.sh`, rund 65 Minuten auf zwei Kernen.

## 10 · Nächster Schritt

Zusage zu Abschnitt 8. Danach stelle ich das Modell und beide Spielblätter um, rechne die neue Grundstellung mit 700 Dörfern nach und lege das Leitblatt für das Stufentor vor.

## 11 · Nach der Zusage (17.12.2026, abends)

Zugesagt ("Passt"). Alle Vorschläge sind jetzt Grundstellung des Modells (`TESTS OK 229/229`), beide Spielblätter sind umgestellt. `HV_STAND=1612` stellt den Stand davor wieder her.

**Eine Berichtigung:** Die Gefahren bleiben bei ×1,3. Mein Vorschlag ×1,4 war falsch gerechnet. Die Zusammenstellung in Abschnitt 1 enthielt die gedämpften Bauten nicht (das steht dort unter Grenzen, ich habe die Folge unterschätzt). Mit ihnen fällt das Jahr bei ×1,4 auf 56 %, bei ×1,35 auf 65 %. Bei ×1,3 liegt es wieder dort, wo es war.

| Grundstellung vom 17.12.2026, 700 Dörfer mal drei Pläne | |
|---|---:|
| Jahr geschafft | 69 % ± 1 |
| Versorgung / Baugewinn / Schonung | 77 / 72 / 60 |
| Hof Speicher / Brunnen / Scheune | 72 / 67 / 70 |
| erste Wahl Hedda / Ottilie / Falk | 70 / 64 / 74 |
| zweite Wahl Ilse / Kuno / Senta | 74 / 66 / 68 |
| schwächste bis stärkste Gründung | 54 bis 84 |
| verloren im Frühling / Winter | 0 / 30 |

**Ehrlich dazu:** Die Höfe liegen jetzt zusammen (vorher 76 / 72 / 61). Ottilie ist besser als vorher (62), bleibt aber die schwächste erste Wahl, zehn Punkte hinter Falk. Die 73 % aus Abschnitt 3 galten ohne die gedämpften Bauten. Ich drehe hier nicht weiter: Ob ihre neue Fähigkeit am Tisch trägt, zeigt erst ein Mensch, und danach lässt sich ihre Zahl gezielter stellen.
