# Wenn der Winter schon gewonnen ist

Entwurfsrunde 5 · Stufe 3 · [Regelstand 546417e](https://github.com/fued1011/handvoll/tree/546417e02b5bee946a85e087328a37f51a03f6bf) · Papierprobe mit separatem Rechenmodell

## Ziel

Ein gelegentlicher Durchmarsch ist ausdrücklich erwünscht. Der Spieler soll erkennen, welche früheren Entscheidungen den großen Zug ermöglicht haben, und seine Stärke selbst einsetzen können. Ein außergewöhnlicher Spielzug darf eine Aufgabe vollständig erledigen. Die Gegner erhalten dafür keine zusätzlichen Punkte.

**Wichtigste Entscheidung:** Ein großer Erfolg darf das Spiel früh und zufriedenstellend beenden. Nur wer ausdrücklich noch etwas ausprobieren möchte, braucht ein weiteres Ziel. Ein neues Pflichtprogramm am Ende würde die Belohnung wieder wegnehmen.

## 1. Was in den Aufzeichnungen passiert ist

Ich habe die Handlungen beim Tagesende in den Proben [15:38](../proben/lauf_2026-12-15T15-38-15.jsonl), [16:25](../proben/lauf_2026-12-15T16-25-44.jsonl) und [19:43](../proben/lauf_2026-12-15T19-43-54.jsonl) mit dem letzten Einsatz des jeweiligen Tages abgeglichen. In 60 Tagen war der Tisch neunmal vollständig leer. Viermal zeigte der Zähler dann Resthandlungen. Alle vier Fälle gehören zum letzten Lauf.

| Tag | Resthandlungen | Letzter Mensch | Letztes Ziel |
|---|---:|---|---|
| 18 | 3 | Bolko | Hof |
| 19 | 1 | Bolko | Wanderhändler |
| 20 | 2 | Bolko | Jagd |
| 24 | 3 | Bolko | Jagd |

[Bolko sperrt weitere Einsätze](https://github.com/fued1011/handvoll/blob/546417e02b5bee946a85e087328a37f51a03f6bf/game/core/play.gd). Die Restzahl belegt keine ungenutzten Züge. Sie zeigt auch nicht, ob der Spieler Bolko früher oder später hätte spielen wollen. Ein nachträglich aufgedecktes Ziel käme in allen vier Fällen zu spät. Bolkos Vorschau sollte „Letzter Einsatz heute“ anzeigen, der Zähler danach „Tag beendet“.

Am 23. Tag fiel das Winterheer von 28 auf 2 durch Yrsa und wurde noch am selben Tag besiegt. Am nächsten Morgen blieben Jagd und Wanderhändler. Im Lauf um 16:25 stand am letzten Morgen dagegen noch das Winterheer mit 11, außerdem Brand, Jagd und Wanderhändler. Dieselbe zusätzliche Pflicht würde diese beiden Enden sehr unterschiedlich treffen. Die Aufzeichnungen stammen aus älteren Spielversionen.

## 2. Drei Antworten auf einen überlegenen Lauf

| Entwurf | Belohnung | Schwäche |
|---|---|---|
| Früher Abschluss mit persönlichem Jahresbild | Das Jahr endet auf dem Höhepunkt, die entscheidenden Menschen bleiben sichtbar. | Wer den Motor noch einmal erleben will, hat kein Ziel. |
| Nach dem Sieg eine härtere zweite Welle aufdecken | Die volle Stärke kann sich noch einmal zeigen. | Bestraft verbrauchte Züge und Bolko. Eine überraschende Verlängerung entwertet den Sieg. |
| Eine freiwillige Rettungsaktion früh ankündigen, dazu den sicheren Abschluss anbieten | Der Spieler plant seinen großen Zug selbst und sieht, wem er geholfen hat. | Ein überall sichtbarer unerfüllter Balken kann sich wie eine Niederlage anfühlen. |

**Empfehlung** · Den ersten Weg als Standard nehmen, den dritten als freiwillige Abzweigung prüfen. Keine überraschende zweite Welle. Keine drei leeren Sterne, keine fehlenden Prozent im Siegbild. Ein normales gewonnenes Jahr bekommt sein vollständiges eigenes Ende.

## 3. Ein letzter Tag zum Nachspielen

Ein bewusst günstiger Zwischenstand, kein regulär gezogener Tag. Winterheer mit sechs Restpunkten, Mahlzeit gesichert, sechs Handlungen. Sieben Menschen ohne Meister, Kerben oder Ausbildung. Das Heer ist heute noch unberührt. Am verschneiten Pass warten drei Schlitten. Je sechs Fortschritt erreicht ein weiterer das Dorf. Wer direkt am Pass hilft, nutzt Arbeit. In der Variante „Durchbruch“ zählt außerdem der überzählige Kampf des abschließenden Einsatzes gegen das Winterheer. Die Vorschau zeigt beide Folgen.

| Einsatz | Auswirkung | Handlungen übrig |
|---|---|---:|
| Kuno gegen das Heer | Kostenlos, 6 → 5 | 6 |
| Ilse gegen das Heer | 5 → 2. Sie verzichtet auf ihren Abschluss. | 5 |
| Tagelöhnerin gegen das Heer | 2 → 1. Der Knecht wäre zu stark. | 4 |
| Hedda am Pass | 2 Fortschritt. Der nächste Einsatz zählt doppelt. | 3 |
| Falk gegen das Heer | 3 × 2 durch Vorbereitung × 2 durch Hedda = 12. Ein Punkt besiegt das Heer, elf öffnen den Weg. Jetzt 13 Fortschritt, zwei Schlitten kommen an. | 2 |
| Knecht am Pass | 14 Fortschritt | 1 |
| Bolko am Pass | 18 Fortschritt. Der letzte Schlitten erreicht das Dorf. | 0 |

Der interessante Teil ist die Umkehrung. Bei den üblichen Regeln wäre der Knecht als dritter Einsatz eine einfache Lösung. Jetzt rettet der einzelne Kampfpunkt der Tagelöhnerin das Potenzial des nächsten Zugs. Der Spieler darf das Heer auch einfach mit dem Knecht erledigen und sein Jahr gewinnen.

## 4. Wo der Versuch scheitert

[Python-Modell](wintervergleich.py) · Ausführen mit `python3 docs/wintervergleich.py`. Alle 120 Siebenerhände aus zehn unterschiedlichen Menschen, jeweils sechs Handlungen. Drei Restwerte des Heeres und zwei Essensbedarfe ergeben 720 konstruierte Situationen je Regel. Jede Zeile vergleicht dieselben Hände. Gezählt wird, ob mindestens eine passende Zugfolge existiert.

- **Grundziel der Rechnung:** Heer besiegt und Essen gedeckt. Im echten Spiel kann man auch einen Angriff überleben. Das Modell prüft keine Siege im Spiel.
- **Arbeit:** Allein Arbeit am Pass zählt.
- **Durchbruch:** Zusätzlich zählt der Überschuss des letzten Treffers.
- **Proviant:** Anstelle des Überschusses bringt eine vollständig erledigte Jagd vier zusätzliche Fortschrittspunkte.
- Der Pass ist ein eigenes Projekt ohne Nahrung, Werkstattaktivierung oder persönliche Abschlussfähigkeit. Jagd liefert bis zu sechs Essen. Keine weiteren Gefahren, Verletzungen, ausgebildeten Menschen, Meister, Bauten oder Nachzüge. Die Helfer werden einmal eingesetzt. Direkter Fortschritt wird ohne Obergrenze gezählt und erst bei der Auswertung in Schlitten übersetzt. Es gibt keinen Zufall im Modell.

| Heer / fehlendes Essen | Grundziel | Zwei Schlitten mit Arbeit | Mit Durchbruch | Mit Proviant |
|---|---:|---:|---:|---:|
| 6 / 0 | 120 | 62 | 98 | 62 |
| 6 / 4 | 120 | 28 | 67 | 42 |
| 12 / 0 | 119 | 14 | 47 | 14 |
| 12 / 4 | 113 | 0 | 0 | 0 |
| 18 / 0 | 80 | 0 | 0 | 0 |
| 18 / 4 | 56 | 0 | 0 | 0 |

Bei 6 / 0 schaffen mit Durchbruch 42 Hände alle drei Schlitten. Sämtliche 42 enthalten Hedda und Falk. In den fünf anderen Ausgangslagen kommt im Modell keine Hand auf 18 Fortschritt. Bei 12 / 0 enthalten auch alle 33 Hände, die erst durch den Durchbruch den zweiten Schlitten schaffen, dasselbe Paar. Die Proviantregel ist bei bereits gedecktem Hunger zu schwach. Sie bezahlt vier Fortschritt für eine Jagd, die sechs Punkte bindet. In der schwierigsten Lage hilft sie hingegen sieben zusätzlichen Händen beim ersten Schlitten (17 statt 10).

**Urteil** · Als besonderer Moment für Falk funktioniert die Rechnung. Als allgemeines Qualitätsmaß für ein Jahr ist sie ungeeignet. Die Auswahl von zehn Karten begünstigt genau diese Kombination. Daraus folgt kein Urteil über Falk im ganzen Spiel. Auch ist die Rechenaufgabe mit vollständiger Information leichter zu durchsuchen als eine echte Partie.

## 5. Bessere Fassung für die erste Spielprobe

**Nur eine Rettung mit einem eigenen Schlussbild.** Schon mit dem Auftauchen des Winterheers an Tag 22 ist ein kleines Zeichen für den Pass sichtbar. Wer es öffnet, sieht die Möglichkeiten und entscheidet sich freiwillig für eine. Eine einzelne Karte am Rand, kein zusätzlicher Platz auf der normalen Tafel. Freigabe und Platzierung im Spiel sind offen. Keine Belohnung verändert den regulären Sieg.

| Vorhaben | Plan für den Spieler | Zu prüfende Schwäche |
|---|---|---|
| Den Pass öffnen | Arbeit und Überschuss des letzten Heertreffers gemeinsam nutzen. | Das Heer absichtlich am Leben lassen könnte zu stark sein. |
| Ein Dorf versorgen | Einen eigenen Vorrat für den Treck zurücklegen. Die Versorgung der eigenen Leute bleibt sichtbar. | Alte Überschüsse allein könnten jede Entscheidung ersetzen. |
| Den Treck begleiten | Unterschiedliche Menschen übernehmen nacheinander Aufgaben. Ein kostenloser Einsatz kann einen Platz füllen, dieselbe Person zählt auch nach Rückkehr nur einmal. | Kann zum bloßen Abzählen werden, wenn jede Person gleich gut passt. |

Diese drei Vorhaben sind Alternativen für den Entwurf. Nur der Pass ist oben berechnet. Die konkreten Zahlen 6/12/18 gehören zum isolierten letzten Tag. Für ein dreitägiges Vorhaben gelten sie nicht. Für die erste Probe genügt derselbe letzte Tag mit und ohne Pass. Erst wenn die Entscheidung trägt, weitere Wege testen. Auch kein dauerhaftes Freischalten stärkerer Karten allein durch diese Enden.

**Früher Sieg** · Wenn der Pass aktiv ist, muss der Überschuss beim tatsächlichen Sieg einmal verbucht werden, auch an Tag 22 oder 23. Ein früh vertriebenes Heer lässt danach das Arbeiten am Pass zu. Kein erneutes Erscheinen, kein zweiter Überschuss. Frühzeitiges Besiegen gegen das Aufsparen des letzten Punkts gezielt vergleichen. Wenn Aufschieben immer gewinnt, früheren freien Tagen einen sichtbaren Nutzen geben oder den Überschuss durch die beste einzelne Leistung am Pass ersetzen.

**Sicher abschließen** · Auf dem letzten Tag erst anbieten, wenn die reguläre Abendrechnung inklusive Feuer, Hunger und offener Folgen eindeutig einen Sieg ergibt und keine Wahl mehr aussteht. Für einen Abschluss schon an Tag 23 muss zusätzlich der letzte Morgen sicher sein. Eine Vorschau nur über den heutigen Abend reicht dafür nicht. Für die erste Probe daher ausschließlich Tag 24. Vor einer freiwilligen Fortsetzung alle Kosten anzeigen. Keine nachträgliche Aberkennung eines bereits verbuchten Siegs.

## 6. Was sich auf dem Bildschirm auszahlen soll

1. **Vor dem Einsatz** zeigt Falk seine 3, die vorbereitete Gefahr und Hedda. Beim Ziehen sind 12, davon 1 am Heer und 11 am Pass, separat sichtbar. Keine Lösung anderer Züge verraten.
2. **Beim Ausspielen** reagiert der bereits dort stehende Helfer, dann Hedda, dann Falk. Zahl 3 → 6 → 12. Ein Schlag beendet das Heer. Der Rest wandert zum Pass. Eine Spur im Schnee öffnet sich, zwei Schlitten kommen an. Keine drei Dialoge. Mit Klick beschleunigbar.
3. **Nach dem Zug** bleibt sichtbar, was sich geändert hat. Im Beispiel stehen zwei Schlitten am Feuer, einer noch oben. Bolko holt den letzten. Der Schluss zählt auch, wenn er jede weitere Eingabe sperrt.
4. **Im Jahresbild** sieht man seine eigene Siedlung mit den Menschen, die den entscheidenden Zug getragen haben. Beispielsatz für genau diesen Lauf: „Hedda bereitete Falk den Weg. Bolko brachte den letzten Schlitten heim.“ Ohne Rettungsaktion zeigt das Bild den normalen Wintererfolg. Namen und Ereignisse aus dem Lauf ableiten. Keine erfundene Beteiligung.

## 7. Der nächste Test und die Abbruchregel

Den Ausgangszustand aus Abschnitt 3 mit unveränderter Hand anbieten. Durchbruch ankündigen, Reihenfolge offenlassen. Zweite Hand ohne Falk, dafür mit Ansgar. Kuno, Knecht und Ilse schaffen zusammen sechs gegen das Heer, dann liefern Tagelöhnerin, Ansgar, Hedda und der verdoppelte Bolko zusammen 2 + 3 + 2 + 8 = 15 am Pass. Das reicht für zwei Schlitten. Dritter Fall mit bereits besiegtem Heer. Auch eine knappe Partie ohne freiwillige Teilnahme beobachten. Die Varianten einzeln spielen lassen, den Beispielzug vorher nicht erklären.

Beobachten, ob der Spieler freiwillig vor Bolko umplant, nachher von selbst die beteiligten Menschen nennt, oder gleich zum Jahresende möchte. Der normale Sieg muss sich vollständig anfühlen. Wenn der Pass nur zum Abarbeiten der letzten Arbeitswerte führt, die Zusatzaufgabe streichen und zunächst das persönliche Jahresbild sowie die sichtbare Auflösung großer Kombinationen behalten.

Entwurf und isolierte Rechnung. Keine Änderung an Spielcode, keine Godot-Spielprobe und keine Aussage über menschlichen Spielspaß.
