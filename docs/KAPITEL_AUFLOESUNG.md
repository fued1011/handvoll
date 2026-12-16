# Auflösung · Zwei mögliche Wege

**Gilt für das erste Spielblatt (8aa4f57).** Mit dem Regelstand vom 16.12.2026 (drei Handlungen im Frühling, Senta schiebt, Ilse zwei Essen) sind beide Wege so nicht mehr spielbar. Sie bleiben als Regressionsprüfung des Modells erhalten: `./sim test` spielt sie mit den alten Regeln nach.

[Zurück zu den Spielblättern](KAPITEL.md) · [Prüfskript](kapitel.py) · `python3 docs/kapitel.py`

Keine Musterstrategie. Beide Wege zeigen den Fall, dass ein hervorragend vorbereitetes Dorf alle Aufgaben löst. Ohne Feuer, ohne Heilung und ohne Zufall beim Nachziehen. Die Hand ist in Ziehreihenfolge angegeben. Erst der Mensch, dann das Ziel. KG bedeutet Knecht auf Gefahr. Das Sternchen bezahlt über den Topf, das Ausrufezeichen nutzt die Küche, <> tauscht B und Z. Gleiche Buchstaben können verschiedene Bewohner bezeichnen.

## Frühling

Brunnen wählen, Hedda und Ilse mitnehmen, nach der Fähre Ottilie zusätzlich anwerben, Waldrand wählen. Rad und Fährfrau nicht verbrauchen, Saat behalten, am Lager die Heilung verfallen lassen, keine Abgabe. Alle Arbeitsabschlüsse ohne Fährhaus.

| Tag | Hand | Einsätze | Essen am Abend | Handlungen übrig |
|---|---|---|---:|---:|
| 1 | KTHKT | HG KG TB TB | 2 | 0 |
| 2 | KTIKT | KG IG TA KZ | 8 | 0 |
| 3 | HKTKT | HB TB KZ | 8 | 1 |
| 4 | OIKTH | HG KG TA OA | 3 | 1 |
| 5 | KTKTO | KG KG TB TB | 4 | 0 |
| 6 | IKTHK | KG IG HZ KZ | 8 | 0 |
| 7 | TKTOI | IG TB TB | 3 | 1 |
| 8 | KTHKT | HG KG KG TZ | 4 | 0 |

## Winter

Knechte behalten, Marktangebot ablehnen, steile Vorhut, Fest erst am letzten Tag. Nur die markierten Hausaktionen und das Fest nutzen. Auch die Gerberei ist freiwillig.

| Tag | Hand | Einsätze | Essen am Abend | Handlungen übrig |
|---|---|---|---:|---:|
| 1 | HUFST | UG HB TB FG SZ | 2 | 0 |
| 2 | IOKKH | HG KG IB KB! KZ | 3 | 0 |
| 3 | UFSTI | UG FG TA IA SA | 8 | 0 |
| 4 | OKKHU | UG KG KG OB HB! HZ | 0 | 0 |
| 5 | FSTIO | FG IG TB OB! OZ | 4 | 2 |
| 6 | KKHUF | KA KA* UG HA! HZ FG | 7 | 1 |
| 7 | STIOK | IG TB KB OB SZ | 2 | 0 |
| 8 | KHUFS | KB UG SZ <> HB HA HZ FG FZ | 7 | 0 |

## Was den Unterschied macht

Im Frühling erledigt Ilse am zweiten Tag die Gefahr nach dem Knecht. Das Dorf hat acht Essen, aber mit Ottilie werden es am ersten Essensabend schon neun Menschen. Der Händler ist an Tag 6 durch die ersten beiden Einsätze rechtzeitig geschützt.

Im Winter schützt Kuno mit Falk am dritten Tag die Jagd. Die erste Mahlzeit verbraucht alle neun Essen. Am sechsten Tag bezahlt der zweite Knecht seinen Einsatz mit dem Vorrat. Hedda schließt die Jagd, kommt wieder, hilft beim Umweg und verdoppelt Falk.

Im Finale stehen nach Knecht, Kuno und Senta noch G 12, A 4, B 7 und Z 2. Der Tausch macht B klein genug für Hedda. Sie trifft zweimal genau und hilft danach bei Z. Falk trifft für zwölf und rettet mit dem freien letzten Einsatz die Reisenden. Acht persönliche Einsätze trotz vier Handlungen.

## Grenze der Prüfung

Das Skript prüft beide genannten Zugfolgen, Stapel, Kosten, persönliche Werte, Rückkehr, volle Abschlüsse und Mahlzeiten. Die Fristen und die Wahl der Wege sind anhand der Reihenfolgen separat geprüft. Es ist kein allgemeiner Regelsimulator. Keine Feuerwahl, Niederlage, andere Marktentscheidung oder beliebige Kombination aller zehn Häuser ist damit abgedeckt. Im Winterweg werden nur drei Häuser tatsächlich aktiviert. Der nächste Vergleich muss prüfen, ob die übrigen Häuser andere Wege ermöglichen oder nur Lesearbeit erzeugen. Der leichte Referenzweg mit offener Reihenfolge erlaubt keine Aussage zur tatsächlichen Schwierigkeit oder Dauer.
