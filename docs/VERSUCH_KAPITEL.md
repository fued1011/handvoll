# Versuch · Frühling und Winter im Vergleich

16.12.2026 · Auftrag aus [UEBERGABE_CLAUDE.md](UEBERGABE_CLAUDE.md) · Regeln aus [KAPITEL.md](KAPITEL.md) · Modell und Tabellen in [kapitelsim/](kapitelsim/LIESMICH.md)

Nur Rechenmodell. Kein Godot-Code geändert, keine menschliche Probe, keine Abnahme. Ob etwas Spaß macht, kann diese Probe nicht sagen.

## 1 · Urteil

**Die beiden Kapitel stellen die Frage "überlebt das Dorf?" nicht. Solange das so ist, lässt sich an ihnen nicht messen, ob Feuer, Hunger und die meisten Häuser tragen.**

- **Der Winter ist nicht zu verlieren.** 14 220 Winterläufe, kein einziger verloren. Das gilt ohne jedes Haus, ohne Senta, mit Gefahren ×1,5 und sogar mit zwei statt vier Handlungen am Tag (99 bis 100 %).
- **Der Frühling ist fast nicht zu verlieren und fast vollständig zu gewinnen.** 99 % überlebt, im Mittel 4,1 bis 4,6 von 5 Ortsgewinnen. Erst mit drei Handlungen entstehen echte Verzichte (3,0 bis 3,3 Ortsgewinne, ein Plan fällt auf 92 %).
- **Das Feuer hat im Dorf mit neun Menschen keinen messbaren Wert.** Ohne Feuerplatz kommen dieselben Ergebnisse heraus. Im Dorf mit zwölf Menschen ändert sich das deutlich. Der Konflikt "heute einsetzen oder für morgen halten" hängt an der Dorfgröße, und die Papierkapitel sind dafür zu klein.
- **Drei Menschen entscheiden mehr als alle Wege und Höfe zusammen:** Ilse im Frühling, Falk beim Zuzug, Senta im Winter.
- **Von zehn Winterhäusern verdienen vier ihren Platz auf dieser Strecke,** drei weitere erst unter anderen Bedingungen, drei nicht.

## 2 · Was gerechnet wurde

| | Frühling | Winter |
|---|---|---|
| Läufe der Hauptreihe | 91 854 | 14 220 |
| Dörfer | 27 Gründungen (Hof × zwei Startwahlen), 10 Zuzugswahlen, 2 Wege | Winterlager, Markt, 2 Wege |
| Häuser | Hof und verdientes Fährhaus | alle zehn, keine, die drei aus dem Referenzweg, jedes einzeln weggelassen, jedes allein |
| Pläne | Versorgung zuerst, Baugewinn zuerst, Schonung für morgen | dieselben |
| Ziehen | offene Folge aus dem Spielblatt · Start fest, Ablage gemischt · Start gemischt | dieselben |
| Startwerte | 40 je Zelle | 60 je Zelle |

**Der Spieler im Modell.** Er durchsucht jeden Tag alle legalen Zugfolgen samt Hausaktionen und wählt den Abend, den sein Plan am höchsten bewertet. Er kennt die Tischzeile von morgen, weil das Spielblatt sie zeigt. Er kennt keine Folgekarten, auch nicht in der offenen Folge. Die drei Pläne unterscheiden sich nur in den Gewichten für Wunden, Hunger, Vorrat, Ortsgewinne und die Karte am Feuer. Entscheidungen sind deterministisch. Zufall gibt es nur beim Mischen, mit demselben Startwert für jede Variante (gepaarte Läufe).

**Prüfung des Modells.** `./sim test` meldet `TESTS OK 142/142`. 82 Prüfungen spielen beide Referenzwege aus der [Auflösung](KAPITEL_AUFLOESUNG.md) nach und vergleichen Essen und Resthandlungen jedes Tages. 60 Prüfungen decken Wunden, Tod, Feuer, Hunger, Niederlage, Zuzug und Tausch, alle drei Fristen, die Reihenfolge der Häuser, kostenlose Einsätze bei null Handlungen und "nie doppelt auf der Hand" ab.

## 3 · Ergebnisse

### Winter · Ausstattung (Start gemischt, je 360 Läufe, drei Pläne und beide Wege zusammen)

| Häuser | überlebt | freiwillige Erfolge (von 4) | Heer vertrieben | Steg | Reisende | Heimkehr | Wunden | längste Kette |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| alle zehn | 100 % | 3,10 | 93 % | 40 % | 92 % | 85 % | 1,6 | 6,3 |
| Küche, Topf, Tanzboden | 100 % | 2,92 | 93 % | 22 % | 95 % | 82 % | 2,2 | 6,4 |
| ohne Küche und Topf | 100 % | 2,79 | 89 % | 27 % | 91 % | 72 % | 2,0 | 6,0 |
| keine | 100 % | 2,03 | 78 % | 22 % | 74 % | 29 % | 2,7 | 4,9 |

Häuser bringen rund einen freiwilligen Erfolg mehr, vor allem die versorgte Heimkehr. Am Überleben ändern sie nichts. In keinem Lauf waren am Ende weniger als vier Menschen gesund.

### Winter · Jedes Haus einzeln (gepaart, 360 Paare; rechte Spalten im Dorf mit zwölf Menschen, 240 Paare)

| Haus | Tage möglich | Tage genutzt | Verlauf anders ohne | Erfolge verloren ohne | Wunden mehr ohne | mit zwölf Menschen: Erfolge verloren | Wunden mehr |
|---|---:|---:|---:|---:|---:|---:|---:|
| Tanzboden | 2,4 | 0,7 | 74 % | **+0,64 ± 0,03** | +0,49 | +0,40 ± 0,04 | +0,23 |
| Küche | 7,9 | 4,0 | 100 % | **+0,29 ± 0,05** | +0,37 | +0,42 ± 0,07 | +0,45 |
| Fährhaus | 1,5 | 0,8 | 67 % | **+0,13 ± 0,02** | +0,37 | +0,10 ± 0,03 | +0,13 |
| Gerberei | 6,1 | 3,6 | 100 % | +0,08 ± 0,03 | +0,02 | +0,08 ± 0,03 | +0,20 |
| Fährschuppen | 1,0 | 0,2 | 21 % | −0,01 ± 0,02 | +0,02 | **+0,26 ± 0,06** | **+0,75** |
| Speicher | 0,4 | 0,4 | 84 % | −0,03 ± 0,05 | +0,06 | +0,07 ± 0,05 | **+0,41** |
| Lehrfeuer | 0,6 | 0,4 | 36 % | +0,02 ± 0,03 | +0,08 | −0,07 ± 0,05 | +0,13 |
| Brunnen | 0,7 | 0,7 | 21 % | +0,02 ± 0,01 | +0,13 | −0,01 ± 0,01 | +0,02 |
| Topf | 7,4 | 0,2 | 24 % | −0,01 ± 0,01 | −0,02 | 0,00 ± 0,01 | 0,00 |
| Mühle | 0,1 | 0,0 | 3 % | 0,00 | 0,00 | 0,00 | 0,00 |

"Möglich" heißt, dass die Bedingung des Hauses an dem Tag in mindestens einer durchsuchten Zugfolge erfüllt war. Beim Tanzboden zählt ein Tag, an dem das Fest die Tagesbewertung verbessert hätte.

### Winter · Pläne und Dorfvarianten

- **Die Pläne spielen verschieden und landen am selben Ort.** Verlauf verschieden in 92 bis 100 % der Paare, Tag 1 verschieden in 27 bis 93 %. Freiwillige Erfolge: Versorgung 3,33 ± 0,06, Baugewinn 3,08 ± 0,07, Schonung 2,88 ± 0,07. Kein Plan gewinnt klar, keiner scheitert.
- **Winterlager, Markt und Weg sind flach.** Zwölf Kombinationen liegen zwischen 3,08 und 3,17 Erfolgen. Einzige Spur: Wer beide Knechte gegen Tagelöhnerinnen tauscht, vertreibt das Heer seltener (74 % statt 92 bis 94 %). Im Winter ist der Knecht hier die bessere einfache Karte.
- **Senta ist der stärkste einzelne Faktor.** Mit Senta 93 % Heer vertrieben und 1,6 Wunden, mit einer Tagelöhnerin an ihrem Platz 71 % und 2,2. Bei Gefahren ×1,5 sind es 75 % gegen 22 %.

### Frühling (Start gemischt)

| Zweite Startwahl | überlebt | Ortsgewinne (von 5) | Hungerwunden | Essen am Ende |
|---|---:|---:|---:|---:|
| Ilse | 100 % | 4,66 | 0,00 | 8,3 |
| Kuno | 99 % | 4,44 | 0,78 | 2,3 |
| Senta | 99 % | 4,17 | 0,92 | 2,3 |

- **Ilse löst die Versorgung allein.** Mit ihr sind Hof und Weg gleichgültig (0,04 bis 0,06 Wunden bei allen drei Höfen). Ohne sie ist der Speicher klar der beste Hof (0,6 bis 0,8 Wunden gegen 1,3 bis 1,4) und das Fischwehr klar der bessere Weg (0,2 bis 0,6 Wunden weniger).
- **Falk ist beim Zuzug in 48 von 54 Fällen die beste Wahl,** wenn er verfügbar ist (18 Gründungen ohne Falk × 3 Pläne). Ersetzen ist etwas besser als Dazunehmen, niemanden nehmen ist am schlechtesten (4,09 gegen 4,41 bis 4,52 Ortsgewinne).
- **Versorgung zuerst ist im Frühling schlicht besser:** 4,61 Ortsgewinne bei 0,1 Wunden gegen 4,52 bei 1,1 (Baugewinn) und 4,13 bei 0,9 (Schonung). Ortsgewinne und Vorrat stehen sich nicht im Weg.
- **Am Feuer sitzen nur Besondere** (3,6 Nächte je Kapitel), nie ein gesunder Einfacher, selten ein Verwundeter (0,16).

### Gegenproben (Start gemischt, Winter je 180 Läufe, Frühling je 2268)

| Variante | Winter ohne Haus und ohne Senta: überlebt / Heer vertrieben / Tote | Frühling: überlebt je Plan / Ortsgewinne |
|---|---|---|
| Entwurf, 4 Handlungen | 100 % / 50 % / 0,03 | 100, 99, 99 % / 4,2 bis 4,8 |
| 3 Handlungen | 100 % / 44 % / 0,13 | 100, 92, 96 % / 3,0 bis 3,3 |
| 2 Handlungen | 99 % / 40 % / 0,32 | 95, 75, 80 % / 2,0 bis 2,4 |
| Gefahren ×1,5 | 100 % / 5 % / 0,18 | 100, 97, 96 % / 3,2 bis 3,7 |
| ohne Feuerplatz | 100 % / 44 % / 0,12 | 100, 99, 99 % / 4,6 bis 4,8 |
| zwölf Menschen | 100 % / 27 % / 0,52 | – |
| zwölf Menschen, ohne Feuerplatz | 97 % / 13 % / 1,14 | – |

Der Topf wird bei 4 Handlungen an 0,16 Tagen je Lauf genutzt, bei 3 Handlungen an 0,71, bei 2 an 1,19. Vollständige Tabellen: [Hauptreihe](kapitelsim/ergebnisse/tabellen.md), [Gegenproben](kapitelsim/ergebnisse/gegenproben.md).

## 4 · Vier Verläufe zum Nachspielen

Schreibweise wie in der Auflösung. `!` Küche, `^` Gerberei, `~` Fährhaus, `<GA>` Sentas Tausch. Alle mit `./sim show …` reproduzierbar, Aufrufe in der [Anleitung](kapitelsim/LIESMICH.md).

**A · Ein Haus kippt den Tag.** Winter, Startwert 3, Plan Baugewinn, Tag 1, Hand H I U T K, Tisch G7 B4 Z1.
Mit Küche: `TB HB! HG KG^`. Hedda schließt das Eis, kommt zurück, verdoppelt sich selbst auf die Gefahr, der Knecht schließt ab, der Überschuss rettet den Boten. Alles geschafft.
Ohne Küche: `HZ TB UG`. Hedda rettet den Boten und verdoppelt die Tagelöhnerin aufs Eis. Für die Gefahr reicht es nicht mehr, sie bleibt mit 6 stehen, Kuno fängt die Wunde ab. Das Dorf verzichtet auf den Jagdlohn und trägt keine weitere Folge.

**B · Drei Pläne, dieselbe Hand.** Winter, Startwert 3, Tag 4 vor der ersten Mahlzeit, Hand I S O H K, Tisch G5 B3 Z2.
Baugewinn: `SB HB! HG KG^`, alles geschafft, aber null Essen nach der Mahlzeit.
Versorgung: `SG OB HB IG^`, Ilse schließt die Gefahr für vier Essen, sechs Essen nach der Mahlzeit.
Schonung: `SG <GB> IG KZ`, Senta tauscht die Gefahr klein, Hedda bleibt am Feuer, der Heimweg bleibt offen und kostet zwei Essen.

**C · Der Tanzboden im Finale.** Winter, Startwert 4, Baugewinn, Tag 8, Hand F I K H T ohne Senta, Tisch G13 A4 B8 Z3.
Mit Fest: `FEST IA KA HA~ TB@ HB HG FG^`. Hedda trifft zweimal genau und kommt zweimal zurück, das Fährhaus trägt ihre Arbeit zum Steg, die Glocke macht die Tagelöhnerin frei, Falk schließt vierfach ab und die Gerberei rettet die Reisenden. Sieben Einsätze, alle vier Erfolge, keine Wunde.
Ohne Tanzboden: `KG FG HA IG^ TA@! TZ`. Heer, Reisende und Heimkehr gelingen, der Steg bleibt mit 8 offen und kostet zwei Wunden.
Gegenbeispiel mit Senta auf der Hand (Startwert 3): Dort gelingen alle vier Erfolge auch ohne Tanzboden in sechs Einsätzen. Senta ersetzt das Fest.

**D · Sentas Tausch nimmt dem Hauptmann die Zähne.** Frühling, Hedda und Senta, Scheune, Startwert 5, Tag 8, Tisch G8 Z2.
`SG <GZ> HG`. Senta setzt einen Punkt, tauscht die verbleibenden 7 gegen die 2 des Karrens, Hedda schließt ab. Der Hauptmann fällt mit zwei Karten. Derselbe Griff macht im Winter aus der Vorhut mit 13 eine Gefahr mit 1 bis 3, weil der weggetauschte Rest auf einer Versorgung ohne Folge verfällt.

## 5 · Einordnung je Haus

| Haus | Befund | Ursache | Entscheidung |
|---|---|---|---|
| Tanzboden | größter Einzelbeitrag, 0,7 Feste je Lauf, 62 bis 72 % im Finale | starke Fähigkeit, einmal je Kapitel ist richtig dosiert | **behalten** |
| Küche | an 4 von 8 Tagen genutzt, in jedem Lauf | starke Fähigkeit. Offene Frage: An 4 von 8 Tagen ist sie eher Grundausstattung als Entscheidung | **behalten**, in der ersten spielbaren Fassung beobachten, ob man je darauf verzichtet |
| Fährhaus | selten möglich (1,5 Tage), dann meist genutzt, klarer Beitrag | braucht zwei offene Arbeiten, das ist eine gute Bedingung | **behalten** |
| Gerberei | 3,6 Tage genutzt, Verlauf immer anders, Ergebnis kaum (+0,08) | glättet, statt etwas zu ermöglichen. Mit Senta wird sie zur Abkürzung | **behalten mit Vorbehalt**, nach der Senta-Korrektur neu messen |
| Fährschuppen | im Dorf mit neun wirkungslos, mit zwölf zweitgrößter Beitrag | ungeeignete Teststrecke: bei neun Menschen kommt ohnehin jede Karte jeden zweiten Tag | **behalten, aber erst im großen Dorf prüfen** |
| Speicher | mit neun ohne Wirkung, mit zwölf 0,4 Wunden weniger | ungeeignete Teststrecke: Essen ist mit neun Menschen nicht knapp | **als Hof behalten, als Winterhaus streichen**: zwei Essen sind eine Zahl, keine Entscheidung |
| Lehrfeuer | 0,4 bis 0,8 Nutzungen, kein Ergebnis | schwache Fähigkeit in dieser Fassung: fest an Ilse gebunden, ihr Lohn ist Essen, und Essen fehlt nicht. Dazu hängt es am Feuer, das hier nichts wert ist | **neu fassen** (beliebige heute gespielte Fähigkeit) und erst nach der Feuer-Entscheidung prüfen |
| Topf | an 7,4 Tagen möglich, an 0,2 genutzt | Handlungen sind bei 5 Karten und 4 Handlungen nicht knapp. Bei 3 Handlungen steigt die Nutzung auf das Vierfache | **zurückstellen**, hängt an der Entscheidung über die Handlungen |
| Brunnen | 0,7 Nutzungen, ändert in 21 % den Verlauf, nie das Ergebnis | eine Wunde ist hier folgenlos, also auch ihre Heilung | **als Winterhaus streichen**, Heilung gibt es über Feuer und Heilerin |
| Mühle | Bedingung an 0,1 Tagen erfüllt | Arbeit scheitert auf dieser Strecke fast nie mit Fortschritt | **streichen** |

Die Botkompetenz ist bei Topf, Mühle, Brunnen und Speicher keine plausible Erklärung: Ihre Bedingungen sind schlicht nicht erfüllt oder ihr Ertrag ist vollständig sichtbar. Bei Lehrfeuer, Fährschuppen und beim Feuer selbst ist sie eine mögliche Teilerklärung, siehe Grenzen.

## 6 · Kritik an den bisherigen Entwürfen

1. **Der Referenzweg unterschätzt die Gerberei und überschätzt den Topf.** Die Auflösung nutzt Küche, Topf und Tanzboden. Der suchende Spieler nutzt die Gerberei an 3,6 Tagen und den Topf fast nie.
2. **"Drei Ergebnisse pro Ort" schrumpft auf eines.** Wenn Überleben sicher ist, bleibt nur die Frage, wie viele Zusatzgewinne man einsammelt. Das Gesamtkonzept warnt selbst davor, den leeren Tisch als Erfolg zu zählen. Die Kapitel belohnen trotzdem genau das.
3. **Der Kernkonflikt aus dem Gesamtkonzept ("heute Falk, morgen Falk") ist auf dieser Strecke nicht vorhanden.** Bei fünf Karten und vier Handlungen bleibt jeden Tag ohnehin jemand übrig, und bei neun Menschen ist jede Karte an gut der Hälfte der Tage auf der Hand.
4. **Kuno macht offene Gefahren kostenlos.** Er spielt gratis und fängt die Wunde ab. Mit ihm ist "Gefahr stehen lassen" an jedem normalen Tag folgenlos.
5. **Lücken im Spielblatt.** Das gesicherte Lager an Tag 7 hat ohne Händler keinen eigenen Gewinn. Beim Brunnen im Frühling ist offen, ob "einmal am Abend" jeden Abend meint. Das Lehrfeuer nennt nur Ilse.

## 7 · Entscheidungsvorschlag

**Behalten:** Tanzboden, Küche, Fährhaus, Gerberei (mit Vorbehalt). **Andere Bedingungen:** Fährschuppen, Lehrfeuer, Topf. **Weglassen als Winterhaus:** Mühle, Brunnen, Speicher.

**Vor Sommer und Herbst, vor jeder Godot-Planung, drei Dinge am Modell klären.** Das Modell steht, jede Variante kostet rund zehn Minuten Rechenzeit.

1. **Druck.** Drei gemessene Wege, damit Überleben wieder eine Frage wird:

   | Weg | Was er im Modell bewirkt | Was er kostet |
   |---|---|---|
   | Drei statt vier Handlungen | Frühling bekommt Verzicht (3,0 bis 3,3 von 5), Pläne trennen sich, Topf wird genutzt. Winter bleibt unverlierbar | weniger Züge je Tag, Ketten müssen aus Häusern kommen. Passt zum Gesamtkonzept, Abschnitt 4: zusätzliche Handlungen kommen aus Menschen und Bauten |
   | Größeres Dorf im Winter (zwölf statt neun) | Feuer, Fährschuppen und Speicher bekommen Gewicht, Hungerwunden und Tote treten auf | mehr Karten zu lesen, braucht mehr verschiedene Menschen |
   | Stärkere Gefahren | Heer wird selten vertrieben (5 bis 75 %), Senta wird noch wichtiger, verloren wird trotzdem nicht | belohnt nur große Kampfzahlen, genau das, wovor das Gesamtkonzept warnt |

   **Empfehlung:** die ersten beiden zusammen als neue Teststrecke, den dritten nicht. Zusätzlich braucht die Niederlagenregel eine eigene Runde: "weniger als vier Gesunde" ist bei neun bis zwölf Menschen und höchstens drei Wunden am Tag nicht erreichbar.
2. **Senta.** Ihr Tausch darf eine Gefahr nicht gegen ein folgenloses Ziel tauschen. Das ist eine Regeländerung und braucht nach Regel 13 eine Runde mit Alternativen.
3. **Ilse und Falk.** Ilses drei Essen und Falks Stellung beim Zuzug sind Zahlen. Je eine Stellschraube prüfen, bis die zweite Startwahl und der Zuzug wieder eine Wahl sind.

Erst wenn auf der neuen Strecke ein Plan scheitern kann und das Feuer etwas kostet, lohnt die Planung der ersten zusammenhängenden Godot-Fassung.

## 8 · Auslegungen unklarer Regeln

- **Hedda** verdoppelt den nächsten persönlichen Einsatz, auch ihren eigenen nach einer Rückkehr (so rechnet auch `kapitel.py`).
- **Sentas Tausch** nur unmittelbar nach ihrem Einsatz, nur zwischen zwei offenen Zielen. A zahlt nie mehr als den gedruckten Wert.
- **Küche und Fährhaus** hängen am ersten persönlichen Arbeitsabschluss des Tages. Wer verzichtet oder kein zweites Ziel hat, verliert das Angebot für heute.
- **Gerberei, Fährhaus, Küche** sind freiwillig, sonst wäre der Referenzweg nicht spielbar.
- **Topf** gilt für den ersten Einsatz eines Einfachen an diesem Tag, einmal täglich.
- **Brunnen** im Frühling wie im Winter einmal je Kapitel. **Scheune** hält die Karte nur zurück, sie schützt und heilt nicht.
- **Lehrfeuer** wörtlich: nur Ilses Lohn, nur beim ersten Einsatz des Einfachen am nächsten Tag.
- **Kuno** fängt eine Wunde der Gefahr ab, auf der er liegt, und wird von ihr selbst nicht getroffen.
- **Freie Wunden** verteilt der Spieler im Modell auf gesunde Einfache, solange sechs oder mehr gesund sind, sonst zuerst auf bereits Verwundete.
- **Einmalige Hilfen** (Brunnen, Speicher, Fährfrau, Heilerin, Mühle, Händlerlohn) nutzt das Modell nach festen Faustregeln, nicht über die Suche. Das Fest, das Rad, die Saat, die Glocke und die Zusatzhandlung gehören zur Suche.
- **Treiber mit Bote:** Die Frist rückt auf den dritten Einsatz. Die Ausnahme gilt, wenn alle Einsätze bis dahin auf die Gefahr gingen.
- **Abgabe an den Hauptmann** ist jederzeit am Tag möglich, nicht nur vor einem Einsatz.

## 9 · Grenzen

- **Ein Bot, drei Gewichtungen.** Die Pläne sind Bewertungen desselben Suchers. Ein Mensch plant über mehrere Tage. Besonders beim Feuer kann das Modell Wert übersehen, weil es die Karte am Feuer nur nach der Tischzeile von morgen bewertet. Die Aussage "Feuer wertlos bei neun Menschen" stützt sich deshalb auf zwei Dinge zusammen: denselben Befund bei allen drei Plänen und den klaren Unterschied bei zwölf Menschen mit demselben Bot.
- **Suchgrenze.** An Tagen mit ausgerufenem Fest bricht die Suche bei 150 000 Stellungen ab. Das betraf in 68 % der Läufe mit allen Häusern mindestens einen Tag, im Mittel 0,8 Tage je Lauf. Der Durchgang ohne Fest ist immer vollständig. Der Tanzboden ist damit eher unter- als überschätzt.
- **Keine Voraussicht-Obergrenze.** Eine Suche mit Kenntnis aller Folgekarten wurde nicht gerechnet.
- **Stichprobe.** 60 Startwerte je Winterzelle, 40 je Frühlingszelle. Die ±-Angaben sind Standardfehler der gepaarten Differenzen. Unterschiede unter 0,1 Erfolgen sind nicht belastbar.
- **Winter ist ein vorbereiteter Stand.** Er beginnt immer mit denselben neun Menschen und einem Essen. Er sagt nichts darüber, wie ein Dorf aus einem echten Jahr dort ankommt.
- **Sommer und Herbst** sind nicht gerechnet.
