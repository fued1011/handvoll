# Was probiere ich im nächsten Jahr?

Entwurfsrunde 14 · 16.12.2026 · [Jahreslauf](ENTWURF_JAHRESLAUF.md) · [Seltenheiten](ENTWURF_SELTENHEITEN.md) · [Winterhände](ENTWURF_TANZBODEN.md)

**Der Spieler hat gerade mit Senta sein Rettungsziel verfehlt. Am Ergebnistisch liegt noch seine Hand.** Er möchte wissen, ob er zu früh mit Hedda angefangen hat. In einem anderen Jahr hätte auch die beste Reihenfolge mit Senta die Reisenden zurücklassen müssen. Diesen Unterschied muss Handvoll ernst nehmen. Sonst lädt es zum Grübeln über eine Entscheidung ein, die längst vorher gefallen ist.

Mein Vorschlag für den nächsten Test hat zwei Teile. Im laufenden Jahr kann ich einen erkennbaren Plan verfolgen, obwohl wichtige Funde unsicher bleiben. Nach dem Jahr kann ich genau eine interessante Hand freiwillig noch einmal legen. Ein neues Jahr beginnt jederzeit direkt. Die Siedlung startet wieder bei null.

## 1 · Was nach zehn Jahren noch neu ist

Die beiden früher ausgewerteten vollständigen Proben zeigten alle 16 besonderen Menschen bereits bis Tag 16. [Runde 6](ENTWURF_DECKBAU.md) verglich größere Vorräte mit gleich häufigen Namen. Jetzt die Gegenprobe mit den drei Seltenheiten aus Runde 9.

[Zeitleiste nachrechnen](zehnjahre.py) mit `python3 docs/zehnjahre.py`. Je Variante 2.000 Serien aus zehn unabhängigen Jahren. 24 häufige, 24 ungewöhnliche und 12 seltene Modellpersonen. Zwölf Dreierangebote einschließlich Gründung. Seltenheit pro Angebot 15 %, nach vier Fehlschlägen ist das nächste Angebot garantiert selten. Die beiden übrigen Plätze folgen Runde 9. Ein zufällig gewählter Mensch tritt bei, angenommene Namen scheiden für dieses Jahr aus, die letzten beiden abgelehnten pausieren ein Angebot. Ohne Begrenzung der Dorfgröße, Heilung, Tod, Tausche, Ortsfunde oder Verzicht. Die 60 sind eine Modellannahme und kein Auftrag für neue Porträts.

| Jahr | Erstmals im Angebot | Erstmals aufgenommen | Davon aus früheren Jahren bekannt | Kein neues Gesicht im ganzen Jahr |
|---|---:|---:|---:|---:|
| 1 | 29,96 | 12,00 | 0 | 0 % |
| 2 | 13,86 | 9,37 | 3,86 | 0 % |
| 3 | 6,82 | 7,38 | 4,72 | 0 % |
| 5 | 1,93 | 4,60 | 3,86 | 10,9 % |
| 10 | 0,26 | 1,50 | 1,40 | 76,5 % |

Die ersten drei Spalten sind Mittelwerte pro Jahr. Wer in jedem Versuch nur sechs Angebote erreicht, sieht im zehnten Versuch im Schnitt noch 0,94 neue Namen. 37,25 % sehen keinen neuen Namen. Frühe Niederlagen und vollständige Jahre separat auswerten. Weniger Angebote als Mittel zur Streckung würde zugleich die bewusste Entwicklung des Decks bremsen.

**Die stärkste Chance liegt bei Leuten, die man schon mehrfach abgelehnt hat.** Eine erste Aufnahme ist noch kein gelungener Einsatz. Für die Spielprobe je Person getrennt erfassen, wann sie zum ersten Mal angeboten, genommen und für eine vom Spieler beschriebene Kombination genutzt wurde. Die letzte Frage nur nach der Partie stellen.

## 2 · Wie planbar darf eine Traumkombination sein?

| Modell | Wofür es gut ist | Wo es scheitern kann |
|---|---|---|
| Jedes Jahr weitere Namen freischalten | Regelmäßige Überraschungen am Ergebnisbildschirm | Wer den Anfang langweilig findet, erreicht die interessanten Funde spät. Dauerhafter Fortschritt ist im aktuellen Stufenplan ohnehin zurückgestellt. |
| Zu Beginn einen bestimmten Bau reservieren | Man kann eine offene Idee sofort weiterverfolgen. | Der stärkste bekannte Bau bestimmt bereits die Gründung. Frühe Funde ändern den Plan kaum. |
| Zwei konkrete Ortsgewinne vor einer Anwerbung zeigen | Ich kann auf einen Fund hinarbeiten und mich nach der Anwerbung umentscheiden. | Bei zu hoher Verlässlichkeit werden beide Wege zu einer wiederholbaren Einkaufsliste. |

**Erste Wahl für die Probe** · Im Sommer zwei erreichbare, unterschiedliche Orte aus sechs zeigen. Die Aufgaben und den tatsächlichen Gewinn auf die Wegkarten drucken. Dazwischen liegt ein ohnehin geplanter Zuzug. Danach erst den Weg festlegen. Kein Neuwürfeln durch Schließen, keine heimliche Anpassung an die gerade gewählte Person. Den Bau am Ort verdienen. Die übrigen Wege, Märkte und Saisonprüfungen bleiben im Jahreslauf erhalten. Die zwei Karten sind kein Gebäudelimit.

### Beispielrechnung mit Senta und Tanzboden

Wie häufig könnte ein Spieler wenigstens einmal beide im selben Jahr besitzen? In der Simulation wird Senta bei zufälliger Wahl in 8,07 % der Jahre aufgenommen. Wer sie immer nimmt, sobald sie auftaucht, erreicht 23,56 %. Der Tanzboden ist einer von sechs Ortsgewinnen. Die Auswahl der Orte ist unabhängig von den Menschen. In dieser günstigen Rechnung wird der Tanzboden immer angesteuert und verdient, sobald er sichtbar ist. Senta darf auch erst später kommen.

| Verschiedene sichtbare Orte | Zufällige Anwerbung, mindestens einmal in zehn Jahren | Senta bevorzugt, mindestens einmal in zehn Jahren |
|---|---:|---:|
| 1 von 6 | 12,7 % | 33,0 % |
| 2 von 6 | 23,9 % | 55,9 % |
| 3 von 6 | 33,7 % | 71,4 % |

Für die Rechnung gilt mit jährlicher Aufnahmechance p und Zahl sichtbarer Orte k die Wahrscheinlichkeit `1 − (1 − p × k/6)^10`. Das ist eine Hochrechnung aus den geschätzten Anteilen. Weder gemeinsame Ziehung noch erfolgreicher Einsatz werden damit vorhergesagt. Wenn die Person in der zweiten Jahreshälfte kommt, kann der passende Tisch längst vorbei sein.

**Folge für den Inhalt** · Selbst wer Senta immer nimmt und den Ort stets schafft, verpasst bei zwei sichtbaren Wegen in rund 44 % der Zehnerserien die Kombination ganz. Sie darf ein persönlicher Glücksfall bleiben. Jeder Ort braucht auch mit gewöhnlichen Karten eine interessante Wendung. Wer die zwei Funde unbedingt gemeinsam ausprobieren möchte, kann das im vorbereiteten Papiertest tun.

## 3 · Sechs Sommerorte mit je zwei Plänen

Diese sechs Gewinne bilden den Vergleichsvorrat für die Rechnung. Die genauen Aufgaben sind neue Papierregeln. Vor der Wahl jeweils nur Aufgabe, Gewinn und Preis des Verzichts zeigen. Der Ort ersetzt einen bestehenden besonderen Weg. Ein Fehlschlag kostet den Ortsgewinn, das Jahr läuft weiter.

| Ort | So verdient man den Bau | Ein naheliegender Plan | Warum ein früher abgelehnter Mensch plötzlich passt |
|---|---|---|---|
| Kirchweih · Tanzboden | Zwei verschiedene Lagen am selben Tag genau schließen. | Kleine Restwerte für Ottilie vorbereiten. | Ein Knecht schafft 1 Arbeit und passt später wieder auf 2 Gefahr. Mehr Stärke wäre manchmal zu viel. |
| Gerbersteg · Gerberei | Eine Gefahr mit mindestens 3 Punkten Überschuss schließen, während der Händler noch wartet. | Hedda und Falk gemeinsam aufheben. | Ein kleiner Helfer wie Kuno bereitet Falk kostenlos vor und lässt den Händler offen. |
| Suppenhof · Gemeinschaftsküche | Zwei Arbeiten am selben Tag mit verschiedenen Menschen abschließen. | Oswin als ersten Abschluss nutzen und nachziehen. | Mit Berta kann Oswin auch schon vor dem Erwerb zweimal helfen. Den zweiten Abschluss muss jemand anders machen. |
| Backhaus · Gemeinschaftstopf | Vor der Mahlzeit vier Essen freiwillig abgeben. Den danach fehlenden Bedarf zeigen. | Überschuss einer Jagd investieren. | Mit der Tagelöhnerin kann ein bezahlter Arbeitseinsatz später seine eigenen Kosten decken. |
| Furt · Fährhaus | Den Übergang für sechs Arbeit instand setzen. Die Rettung der Fährleute bleibt zusätzlich möglich. | Zwei Arbeiten vom ersten Abschluss profitieren lassen. | Ein einfacher Arbeiter kann den kleinen Abschluss übernehmen, damit der stärkere Mensch für die zweite Arbeit frei bleibt. |
| Wachtfeuer · Lehrfeuer | Einen gesunden Einfachen am Feuer lassen und heute Ilse oder Rik persönlich einsetzen. | Eine Fähigkeit für morgen vorbereiten. | Derselbe Knecht kann jagen oder für Essen kämpfen. Der Feuerplatz fehlt dann beim Heilen. |

**Schwachstelle am Wachtfeuer** · Fehlen beide Lehrer, wäre das Angebot leer. Deshalb steht dort als zweiter, vorher sichtbarer Weg die Aufnahme eines ortsansässigen Lehrers für diese Nacht offen. Für die Probe gibt er einmalig Ilses Fähigkeit an einen Einfachen und verbraucht die sonst mögliche Heilung. Fehlt auch ein Einfacher, bietet der Ort vorab einen Knecht an, der einen normalen Platz benötigt. Bei vollem Stapel die Tauschfolge vor der Route zeigen. Der Gast bleibt außerhalb des regulären Angebots und verändert Marits Gäste nicht.

### Gleiche Gabelung, drei Jahre

**Gerbersteg und Kirchweih** liegen aus. Vor der Entscheidung kommen Ilse, Berta und Senta. Dieses Angebot ist eine vorbereitete Probe, keine garantierte Ziehung.

- **Erstes Dorf** · Hedda und Falk sind schon da. Die nächste Mahlzeit ist gedeckt. Der Spieler nimmt Berta, um Falk später zurückzuholen, und setzt auf den großen Überschuss. Beim Händler muss er diesmal eine Belohnung bewusst liegen lassen, bis der Treffer sitzt.
- **Zweites Dorf** · Mit mehreren Einfachen und kleinen Restwerten wird die Kirchweih attraktiv. Senta tauscht die Werte so, dass zwei Abschlüsse passen. Falls es auch ohne Tausch reicht, könnte Ilse wertvoller sein.
- **Drittes Dorf** · Vor der Mahlzeit fehlen drei Essen. Ilse kann diese Lücke schließen. Die Gefahr mit ihr abzuschließen verbraucht aber die Gelegenheit für Falks großen Überschuss auf demselben Ziel. Vielleicht lohnt sich diesmal die sichere Versorgung mehr als der Bau.

Für diese Probe darf man auch die Anwerbung ablehnen. Bei der Wiederholung zuerst nur den Vorrat verändern, anschließend nur die bereits vorhandenen Menschen. Wenn alle trotz dieser Änderungen immer den Tanzboden wählen, gewinnt seine Stärke gegen die Wegentscheidung. Dann die Festvariante aus Runde 13 prüfen.

## 4 · Vom ersten Frühling bis zum zehnten Versuch

Das sind Beobachtungsfenster. Alle Regeln können vom ersten Jahr an auftauchen. Kein Zähler schaltet nach der dritten Niederlage etwas frei.

| Zeitraum | Was der Spieler selbst herausfinden könnte | Woran wir erkennen, dass es fehlt |
|---|---|---|
| Erster Frühling | „Wenn ich ihn ans Feuer setze, habe ich ihn morgen sicher.“ | Menschen verschwinden für den Spieler ohne nachvollziehbaren Grund. |
| Erster Sommer | „Ich nehme heute den schwächeren Menschen, weil ich den Steg erreichen will.“ | Die Wahl folgt ausschließlich dem größten Wert. |
| Herbst und Winter | „Der Mensch vom Anfang hat gerade die ganze Kette ermöglicht.“ | Der Spieler sieht nur den letzten Treffer oder wartet lange auf automatische Abläufe. |
| Versuche 2–3 | „Diesmal nehme ich den anderen Weg.“ | Trotz neuer Angebote wird dieselbe Reihenfolge abgespult. |
| Versuche 4–6 | „Für dieses Dorf brauche ich jemanden, den ich sonst immer wegschicke.“ | Alle gewöhnlichen Menschen werden sofort ersetzt. |
| Versuche 7–10 | „Ich wollte den Tanzboden, aber mit dieser Hand lasse ich ihn ziehen.“ | Ein bekanntes Ziel bestimmt jede Gründung und jede Route. |

Die erste vollständige Partie behält das [Ziel um 90 Minuten](ENTWURF_JAHRESLAUF.md). Die Wegwahl ersetzt eine bestehende Wahl. Das freiwillige Nachspiel zählt getrennt. Kurze Siege mit starkem Dorf und frühe Niederlagen bleiben zulässig.

## 5 · Nach dem letzten Zug

Am Ergebnisbildschirm bleibt die Szene des entscheidenden Abends stehen. Direkt darunter steht die tatsächliche Folge, etwa „Am Pass blieben drei Reisende zurück.“ Das Beispiel gehört zu einem gewonnenen Jahr mit entgangener Rettung. Bei einer Niederlage stattdessen den tatsächlich eingetretenen Verlust zeigen. Keine Behauptung, eine bessere Lösung sei möglich gewesen.

**Neues Jahr** ist sofort angewählt. Ein Tastendruck beginnt eine neue Gründung mit neuer Zufallsfolge. Keine Pflichtauswertung und kein zusätzlicher Belohnungsschirm. Mit **Hand noch einmal legen** öffnet sich auf Wunsch der Morgen vor dem letzten Zugtag. Die Partie ist bereits abgeschlossen. Eine kleine Beschriftung „Nachspiel“ bleibt sichtbar. Ein Versuch verändert weder den Ausgang noch das nächste Jahr. Verlassen und direkt neu anfangen bleibt jederzeit möglich.

Für eine spätere Umsetzung den vollständigen Morgen nach dem Ziehen und vor dem ersten Einsatz übernehmen, einschließlich Ablage, Feuer, Wunden, Gebäudenutzungen, Reihenfolge und Zufallszustand. Ein anderes Spiel kann andere Folgekarten auslösen. Keine neuen Zufallswürfe beim bloßen Zurücksetzen. Wenn die entscheidende Niederlage bereits vor einer Hand eintrat, nur die tatsächlich verfügbare letzte Hand anbieten, ohne sie zur Ursache zu erklären.

### Warum kein automatischer Rat erscheint

[Nachspiel prüfen](nachspiel.py) mit `python3 docs/nachspiel.py`. Das Skript benutzt die Suche aus [Runde 13](seltenprobe.py). Jede der fünf Karten geht zuerst auf eines von vier offenen Zielen. Auch Falk auf Arbeit mit null Fortschritt zählt als ein möglicher erster Einsatz. Angegeben ist die Zahl der Eröffnungen unter 20, nach denen noch mindestens eine Folge alle vier Ziele schließt.

| Winterhand mit Tanzboden | Senta | Ilse | Tagelöhnerin |
|---|---:|---:|---:|
| Erstes Tal · 13 / 4 / 8 / 3 | 6 | 0 | 0 |
| Zweites Tal · 13 / 3 / 6 / 7 | 0 | 0 | 3 |

Im ersten Tal kann Senta nach Heddas Eröffnung nicht mehr alles retten. Ein anderer erster Einsatz kann es richten. Im zweiten Tal verspricht dieselbe Aufforderung mit Senta etwas Unmögliches. Dort hätte die Wahl der Tagelöhnerin den Unterschied gemacht. Die Zahlen betreffen die freiwillige Vollrettung. Sie belegen weder eine unvermeidbare Niederlage noch die Lösbarkeit einer beliebigen echten Partie.

**Für die Papierprobe** · Im ersten Tal Hedda eröffnen lassen und den Tisch danach frei zurückgeben. Im zweiten Tal Senta festhalten und beobachten, wann jemand von sich aus die frühere Anwerbung anspricht. Erst dann die damalige Wahl als separate Gegenprobe öffnen. Das ist eine Versuchsfrage für die Spielleitung. Im normalen Nachspiel bleiben Entscheidungen aus dem Jahr bestehen.

## 6 · Was wir als Erstes testen

1. Zwei vergleichbare kurze Abschnitte mit derselben Gabelung. Einmal die Belohnungen erst nach der Anwerbung enthüllen, einmal davor. Die Reihenfolge zwischen Spielern wechseln. Notieren, ob sich die gewählte Person oder der Weg wegen der sichtbaren Belohnung ändert.
2. Nach dem ersten Abschnitt keine Aufforderung zum Wiederholen. Getrennt zählen, wer aussteigt, wer nur die Hand wiederholt und wer freiwillig eine neue Gründung beginnt. Ein Nachspiel ist kein zweiter Run. Erst nach der Entscheidung fragen, was beim nächsten Mal anders werden sollte.
3. Führt der zusätzliche Knopf zu wiederholtem Frust mit einer unlösbaren Hand, die Alternative ohne Nachspiel gegen denselben Ergebnistisch prüfen. Die Zielzeit für den Neustart bleibt unter fünf Sekunden. Der freiwillige Weg zurück darf den direkten Start nicht bremsen.
4. Erst bei freiwilligen Wiederholungen längere Serien verfolgen. Jahre bis zum Abbruch, verlorene und gewonnene Partien getrennt berichten. Wer nach zwei Jahren aufhört, gehört zur Auswertung. Für die erste vollständige Partie die aktive Zeit getrennt messen.
5. Falls nach zwei Proberunden niemand freiwillig ein neues Jahr beginnt, zum Kern des Spiels zurückkehren. Die erste Frage lautet dann, welche Entscheidung während der Partie wiederholenswert war. Ein größerer Vorrat allein behebt das nicht.

**Empfehlung für die nächste Einheit** · Zuerst Kirchweih gegen Gerbersteg und die beiden Winterhände mit dem vorhandenen Kartensatz auf Papier spielen. Keine zusätzlichen Porträts, dauerhaften Boni oder neue Kampagne dafür einplanen. Die Rechnungen prüfen Sichtbarkeit und legale Folgen. Ob jemand nach einer Niederlage noch ein Jahr spielen will, bleibt eine offene Spielerfrage.
