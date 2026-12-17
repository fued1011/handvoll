# Gründung glätten und Prüfung des Modells

16.12.2026 · Folgt auf [ENTWURF_HAEUSER.md](ENTWURF_HAEUSER.md) · Tabellen in [kapitelsim/ergebnisse/gruendung.md](kapitelsim/ergebnisse/gruendung.md)

Ganze Jahre im Modell, gepaart. `TESTS OK 189/189`. Kein Godot-Code, keine menschliche Probe. Die Prüfung in Abschnitt 2 ist die erste durch einen unabhängigen Prüfer. Sie betrifft das Rechenmodell, nicht das Spiel, und ist keine Abnahme.

## 1 · Stand

**Mit der neuen Grundstellung gelingen 70 % der Jahre** (Versorgung 77 %, Baugewinn 71 %, Schonung 63 %), bei 7,5 Bauten und knapp elf Menschen je Dorf. Niederlagen fallen praktisch nur noch im Winter.

**Die zweite Startwahl ist geglättet:** Ilse 74 %, Kuno 69 %, Senta 67 %. Vorher lagen zwischen Ilse und Kuno 21 Punkte. **Zwei Dinge bleiben schief:** Ottilie (62 % gegen 75 und 74) und die Scheune (61 % gegen 76 und 72).

Der Markt bietet seit der Zusage nur noch Häuser an.

## 2 · Was der Prüfer gefunden hat

Ein Prüfer in frischem Kontext, ohne Schreibrecht, hat das Modell Zeile für Zeile gegen beide Spielblätter gelesen und eigene Läufe gemacht. Alle Tischzeilen aller vier Kapitel stimmten. 22 Befunde, davon haben sieben Ergebnisse verfälscht:

| Befund | Wirkung | Behoben |
|---|---|---|
| **Scheune wirkte nur im Frühling**, wurde aber in jedem Kapitel neu vergeben | Scheunendörfer hatten ab dem Sommer keinen Hof | ja. Den Fehler hatte ich kurz vorher selbst gefunden |
| **Sägewerk galt nur für B**, das Blatt sagt "Arbeit", also auch Versorgung | Sägewerk unterschätzt | ja |
| **Fährhaus rechnete mit Ottilies altem Arbeitswert 1** statt 2 und ohne Webstube | Ottilie und Fährhaus unterschätzt | ja |
| **Plünderer nahmen nichts, wenn man den Tag früh beendete** | Schlupfloch. Der Bot hat es in 120 geprüften Jahren nie genutzt | ja |
| **Der gerettete Karren hatte keine Wirkung**, der Bot arbeitete trotzdem dafür | verschwendete Züge im Frühling | ja: der wertvollste gesunde Mensch liegt zu Sommerbeginn oben |
| **Der Winterhalt fehlte im Jahr**, Markt und Gutschein im Winter waren wertlos | verschwendete Züge im Winter | ja: Brunnen auffüllen |
| Seuche traf nicht die Helfer am Ziel | klein | ja |

Alle sieben haben jetzt eigene Prüfungen im Modell. Zusammen heben sie das Jahr von 74 auf 79 %. **Die Zahlen in den Runden Zuzug, Bauten und Häuser sind mit diesen Fehlern gerechnet.** Die Richtungen dort halte ich für belastbar, weil die Fehler alle Vergleichsarme gleich trafen. Zwei Einzelwerte sind es nicht: Das Sägewerk ist mehr wert als die gemessenen +13, und alles zur Scheune gilt erst ab hier.

Dazu kamen Lücken zwischen Blatt und Modell, die jetzt im Blatt stehen: der Lohn nach dem Hauptmann (Speicher oder Lehrfeuer statt Gerberei oder Topf), die Löhne nach Rittern und Belagerung, der Speicher-Hof als Haus, was das Dorf über die Kapitelgrenze mitnimmt, die Obergrenze von zwölf Menschen. Der neue Abschnitt "Das verbundene Jahr" im [Spielblatt](KAPITEL_SOMMER_HERBST.md) fasst das zusammen.

**Nicht behoben, aber benannt:**

- Senta kann ein fast fertiges Ziel schließen, indem sie seine letzten Punkte wegschiebt, und bekommt dessen Gewinn. Sie kann Gefahr auch auf ein Ziel ohne Folge schieben. Das ist die alte Schwäche ihres Tauschs in kleiner. Braucht eine Entscheidung.
- Rad und Balken teilen sich einen Vorrat, ebenso Heilerin und Kräuterfrau.
- Einzelne Kapitel spielen ohne Schalter nicht das heutige Blatt (vier Handlungen im Frühling, neun Menschen im Winter, alte Gefahren). Steht jetzt in der Anleitung.

**Nicht geprüft hat der Prüfer:** die Tests selbst, die Suche und Bewertung des Bots, die Auswertungsskripte und alle Zahlen in den Berichten.

## 3 · Gründung

Zuerst jede Schraube einzeln (je 600 Dörfer, vor den Berichtigungen):

| Schraube | Jahr | zweite Wahl Ilse / Kuno / Senta | erste Wahl Hedda / Ottilie / Falk |
|---|---:|---:|---:|
| Ausgang | 74 % | 84 / 65 / 73 | 78 / 66 / 78 |
| Ilse gibt 1 Essen statt 2 | 57 % | 60 / 52 / 60 | 63 / 46 / 63 |
| Ilse Kampf 2 statt 3 | 68 % | 73 / 61 / 69 | 73 / 58 / 72 |
| Kuno Kampf 2 statt 1 | 78 % | 87 / 71 / 75 | 83 / 73 / 78 |
| Ottilie Kampf 2 statt 1 | 77 % | 89 / 69 / 73 | 80 / 72 / 81 |
| Scheune hält jede Karte, ungeschützt | 74 % | | Hof Scheune 65 statt 64 |

Ilses Essen zu kürzen lässt das ganze Jahr einbrechen, auch die Dörfer ohne sie als Startwahl: Sie kommt später oft dazu, und das Jahr braucht ihr Essen. Ihr Kampfwert ist die bessere Schraube.

Dann zusammen, mit den Berichtigungen des Prüfers:

| Stand | Jahr | Hof Speicher / Brunnen / Scheune | erste Wahl | zweite Wahl |
|---|---:|---:|---:|---:|
| nach den Berichtigungen | 79 % | 86 / 81 / 69 | 82 / 73 / 82 | 90 / 69 / 79 |
| Ilse, Kuno, Ottilie mit Kampf 2 | 80 % | 87 / 82 / 71 | 84 / 75 / 82 | 86 / 78 / 77 |
| dazu Scheune als zweiter Feuerplatz | 82 % | 87 / 82 / 76 | 84 / 76 / 85 | 87 / 79 / 79 |
| **neue Grundstellung:** dazu Gefahren ab dem Sommer ×1,3 | **70 %** | 76 / 72 / 61 | 75 / 62 / 74 | 74 / 69 / 67 |

**Neue Grundstellung (alles Zahlen, bis auf die Scheune):** Ilse 2/1, Kuno 2/1, Ottilie 2/2. Die Scheune ist ein zweiter Feuerplatz: einmal im Kapitel bleibt abends eine zweite ungespielte Karte zurück, geschützt und geheilt. Gefahren ab dem Sommer drei Zehntel über dem ersten Blatt statt ein Fünftel, weil die Berichtigungen das Jahr leichter gemacht haben.

**Was die neue Grundstellung sonst zeigt:** Die beste Dorfgröße bleibt bei drei Besonderen (78 %, mit vier 72 %, mit fünf 60 %). Im Winter ist der Waldweg jetzt klar besser als die steile Vorhut (76 gegen 64 %): Die Vorhut ist mit den Gefahren gewachsen, der Waldweg nicht.

## 4 · Offen

| | Befund | Was ich vorschlage |
|---|---|---|
| Ottilie | 62 % gegen 75 und 74, trotz 2/2 | ihre Fähigkeit ist das Problem, nicht ihre Zahlen. Eigene kleine Runde |
| Scheune | 61 % gegen 76 und 72 | zweiter Feuerplatz hilft (plus fünf Punkte), reicht unter Druck nicht. Entweder in jedem Kapitel zweimal oder ein anderer Hof |
| Waldweg im Winter | zwölf Punkte besser als die Vorhut | Waldweg mit anheben (Gefahr 8 auf 10) |
| Senta | schließt Ziele durch Wegschieben | Entscheidung: gewollt oder nicht |
| Zahlenbauten | stärker als die Entscheidungsbauten | vor dem Bau herunterstellen |

## 5 · Grenzen

- Derselbe Bot, ein Tag Voraussicht. Die 70 % sind seine Quote.
- Die Gründungsspanne (37 bis 86 %) beruht auf rund 78 Jahren je Gründung. Einzelne Gründungen sind auf etwa fünf Punkte genau.
- Die neue Grundstellung ist mit 700 Dörfern bestätigt, die Zwischenstände mit je 600.
- Ältere Berichte lassen sich nur mit dem Modell ihres Commits genau nachrechnen. Die Skripte nennen ihn.

## 6 · Nächster Schritt

Die erste zusammenhängende Godot-Fassung planen. Die fünf offenen Punkte aus Abschnitt 4 sind klein genug, um sie nebenher am Modell zu klären. Der Regelstand trägt: Ein Jahr kann scheitern, das Feuer zählt, Pläne und Gründungen unterscheiden sich, das Dorf wächst auf sieben bis acht Bauten.
