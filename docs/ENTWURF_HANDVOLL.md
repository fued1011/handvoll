# Handvoll · Wie aus einem knappen Tag ein eigener Spielstil wird

Entwurfsrunde für Stufe 3 · 15.12.2026 · Grundlage [5321576](https://github.com/fued1011/handvoll/commit/5321576b3ef001305e32ed833d6cefccd2e596a8) · Vorschlag zur Diskussion, keine Abnahme oder Bauzusage

## 1. Der Moment, den das Spiel öfter erzeugen soll

„Mit denen schaffe ich das nie. Warte mal. Was, wenn ich die Tagelöhnerin zuerst zu den Wölfen schicke?“

Die Freude kommt in zwei Schritten. Heute entdecke ich eine Lösung. Beim nächsten Zuzug erkenne ich jemanden, mit dem sich daraus ein Plan für den Winter machen lässt. Später darf der Plan so stark werden, dass ich einen eigentlich schweren Tag mühelos abräume. Dafür muss ich mich an die Entscheidungen erinnern können, die ihn möglich gemacht haben.

**Leitfrage für neue Inhalte:** Wann freue ich mich über diese Karte, die ich im letzten Jahr liegen gelassen hätte? Die Antwort sollte eine Situation am Tisch beschreiben.

## 2. Ein Tag zum Selberlösen

Konstruiertes Rätsel mit heutigen Kartenwerten, bewusst unabhängig vom Kalender. Vier Handlungen, sechs Essen fehlen zur Mahlzeit. Wölfe 8, Fischgrund 4, Wanderhändler 5. Für die Wölfe gibt es ein Essen. Jeder Punkt am Fischgrund gibt ein Essen. Wer den Händler schafft, erhält eine Ausbildung. Ziel für die volle Belohnung ist, alle satt zu bekommen, die Wölfe zu vertreiben und den Händler zu erreichen.

| Hand | Kampf | Arbeit | Fähigkeit |
|---|---:|---:|---|
| Tagelöhnerin | 1 | 2 | — |
| Knecht | 2 | 1 | — |
| Falk | 3 | 0 | Doppelter Kampf, wenn heute schon jemand an dieser Gefahr war |
| Hedda | 2 | 2 | Verdoppelt den nächsten Einsatz |
| Ilse | 3 | 1 | Schließt sie eine Gefahr ab, gibt es drei zusätzliche Essen |

**Einzige neue Regel im Rätsel** · Gerberei. Einmal am Tag zählt der überzählige Kampf beim Abschluss einer Gefahr als Fortschritt für eine Gelegenheit. Es gibt hier nur eine. Die Ausbildung wird erst nach dem Rätsel verteilt.

<details>
<summary>Auflösung und sichere Alternative</summary>

| Zug | Einsatz | Ergebnis |
|---|---|---|
| 1 | Tagelöhnerin gegen Wölfe | 8 → 7. Sie bereitet Falk vor. |
| 2 | Falk gegen Wölfe | 7 → 1. Genau ein Punkt bleibt. |
| 3 | Hedda am Fischgrund | Zwei Essen. Die nächste Person zählt doppelt. |
| 4 | Ilse gegen Wölfe | Sechs Kampf auf einen Restpunkt. Fünf gehen an den Händler. Ein Essen für die Wölfe und drei für Ilse ergeben mit dem Fisch sechs. |

Der Knecht ist hier **zu stark**. Nach ihm würde Falk die Wölfe sofort vertreiben. Dann entfielen Ilses drei Essen. Die sichere Lösung ohne Gebäude beginnt mit Hedda gegen die Wölfe, Ilse direkt danach für sechs und der Tagelöhnerin am Fischgrund. Sechs Essen, keine Wunde, eine Handlung frei. Der Händler bleibt außer Reichweite.

Damit ist der knifflige Zug freiwillig. Wer ihn übersieht, verliert eine Ausbildung. Wer ihn entdeckt, hat im nächsten Zug eine stärkere Siedlung.

</details>

### Was daran überprüft ist

Ich habe die Zugfolgen im vereinfachten Rätsel vollständig aufgezählt. Je Person höchstens ein Einsatz, keine Meister, Kerben, Abendhilfe oder zusätzlichen Karten. Bei Gelegenheiten zählt der höhere Wert. Keine Züge mit null Grundwirkung, keine Züge auf geschlossene Lagen. Stopp beim Erreichen aller drei Ziele. Reihenfolgen sind einzeln gezählt, auch wenn sie spielerisch gleichwertig sind.

| Wölfe / fehlendes Essen | Ohne Gebäude | Räucherhaus | Gerberei | Gemeinschaftsküche |
|---|---:|---:|---:|---:|
| 5 / 6 | 24 | 33 | 82 | 72 |
| 5 / 7 | 0 | 33 | 0 | 48 |
| 8 / 6 | 0 | 0 | 1 | 0 |
| 8 / 7 | 0 | 0 | 0 | 0 |

Räucherhaus gibt beim ersten Arbeitseinsatz zwei Essen zusätzlich. Die Küche erstattet beim ersten Abschluss einer Arbeit eine Handlung. Im dritten Fall eröffnet die Gerberei genau eine Folge. Im zweiten hilft sie gar nicht. Das ist der gewünschte Unterschied. Die erste Zeile warnt zugleich vor einem zu großzügigen Bonus. Mehr Lösungen beweisen weder mehr Tiefe noch mehr Spielspaß.

**Zweiter Tag zum Gegenprüfen** · Bei Wölfen 5 und sieben fehlenden Essen eröffnet die Küche eine andere Lösung. Hedda auf Wölfe (Rest 3), Tagelöhnerin auf Fischgrund (vier Essen, Handlung zurück), Ilse schließt die Wölfe ab (vier Essen), Falk und Knecht schaffen mit 3 + 2 den Händler. Diesmal braucht man den Knecht. Wer zuvor beide einfachen Leute pauschal aussortiert hätte, müsste anders planen.

## 3. Was der aktuelle Stand bereits leistet

- In der [Probe um 19:43](../proben/lauf_2026-12-15T19-43-54.jsonl) nahm Yrsa dem Winterheer an Tag 23 mit einem Zug 26 Punkte. An fünf der sechs Wintertage blieb abends keine Lage übrig. Das war eine ältere Fassung. Der letzte Datensatz meldet 48 Essen nach der Mahlzeit. Yrsa trug bereits früh ihre selbst zugefügte Wunde. „Keine Wunde“ in der Zusammenfassung darf man daher nicht wörtlich auf alle Wundquellen beziehen.
- [Tage](../game/content/tage.json) und [Regeln](../game/core/rules.gd) bieten inzwischen elf Bündel und meist zwei Wege. „Am Fluss“ und „Auf der Jagd“ haben beide Wölfe und einen Fremden. Im Winter wird Fischgrund zu Jagd. Ohne weitere Modifikatoren liegen dann auf beiden Wegen dieselben Karten. Auch „Erntetag“ verliert die zweite Arbeit. Verglichen werden müssen die fertigen Angebote.
- Ein Markttag ohne Arbeit oder Bau kann die Werkstatt völlig stilllegen. Das kann ein guter Preis für zwei Gelegenheiten sein, sofern er vor der Wahl erkennbar ist. Bei sechs belegten Plätzen können neue Lagen entfallen. Eine versprochene Belohnung muss einen Platz haben.
- Laut [Stand](STAND.md) schafft der Bot 56 % von 150 Jahren. Seine Wegwahl folgt einer Faustregel. Aus dem Ergebnis lässt sich nicht ablesen, ob er einen Weg wegen einer bestimmten Kombination gewählt hat. Die neue Fassung hat noch keine dokumentierte menschliche Probe.

## 4. Drei Richtungen für das ganze Spiel

| Richtung | Was sie besonders gut kann | Was sie kostet |
|---|---|---|
| Mehr Menschen und Ruf ab drei Mitgliedern einer Gruppe | Schnelle Orientierung, offensichtliche Ziele beim Zuzug | Ein Gruppenzeichen kann die Entscheidung vorwegnehmen. Gemischte Kombinationen verlieren an Wert. |
| Jeder Tag als eigenes, sorgfältig gebautes Rätsel | Überraschende Situationen und eine klare Lernkurve | Zufällige Hände können die vorgesehene Lösung vereiteln. Bekannte Rätsel nutzen sich ab. |
| Wiederkehrende Aufgaben mit wechselnden Beziehungen und frei kombinierbaren Gebäuden | Spieler lernen wenige Regeln gründlich und entdecken neue Anwendungen. Ein anderer Stapel verändert die Bewertung desselben Weges. | Wechselwirkungen brauchen genaue Vorschauen und Tests. Manche Hände sind stärker als geplant. |

**Empfehlung für die nächste Probe** · Richtung drei mit einzelnen besonderen Tagen aus Richtung zwei. Den Rufbonus zurückstellen. Menschen bleiben der häufigste Fund. Erst wenn die Beziehungen tragen, gezielt Lücken im Angebot füllen.

## 5. Der Tag am Tisch

**Morgen** · Fünf Karten und vier Handlungen im Frühling bleiben der Ausgangspunkt. Alle Folgen des Nichtstuns sind sichtbar. Das Feuer erlaubt, eine ungespielte Person für morgen zu sichern. Die Hand füllt sich um sie herum auf. Diese vorhandene Regel verdient einen prominenten Platz, weil sie das Planen über zwei Tage ermöglicht.

**Einsatz** · Menschen bleiben auf dem Tisch. Beim Ziehen über eine Lage zeigen kleine Zahlen den Restwert, verbrauchtes Essen und ausgelöste Folgeeffekte direkt am Ziel. Im Beispiel leuchten bei Ilse Wölfe und Händler gleichzeitig auf. Eine Vorschau für den aktuellen Zug genügt. Die richtige Reihenfolge entdeckt der Spieler.

**Abend** · Zuerst die bekannten Folgen prüfen, dann mit Blick auf die Wege jemanden ans Feuer setzen und den nächsten Tag bestätigen. Die Reihenfolge der beiden Eingaben bleibt frei. Wenn kein Effekt mehr die Entscheidung ändern kann, dürfen leere Zwischenschritte entfallen.

**Beispiel über zwei Tage** · Nach der sicheren Drei-Zug-Lösung bleiben Knecht und Falk übrig. Morgen warten entweder zwei Rudel oder ein Markt ohne Arbeit. Falk am Feuer sichert den starken zweiten Einsatz gegen ein Rudel. Bei einem Markt mit zwei Gelegenheiten kann sein hoher Kampfwert ebenfalls nützen, aber die Werkstatt bleibt ohne Bau aus. Ein neuer Mensch, eine Verletzung oder die nächste Mahlzeit kann die Wahl kippen.

Drei Varianten für die Hand waren denkbar. Automatisches Nachziehen nach jedem Einsatz erhöht die Zahl der Überraschungen, erschwert aber die Planung. Eine komplett bekannte Hand ohne Nachziehen ist gut lesbar, lässt Ziehfähigkeiten verschwinden. Daher bleibt die aktuelle Mischform mit gezieltem Nachziehen durch Menschen. Als erstes prüfen, ob Spieler das Feuer freiwillig für gesunde Leute nutzen.

## 6. Begegnungen, die unterschiedliche Fragen stellen

Die beiden Wege zeigen Ort, tatsächliche Lagen, besondere Regel und erreichbare Beute. Die Kennzeichnung „ruhig“ oder „riskant“ dient intern zur Auswahl. Am Tisch soll der Spieler erkennen, welcher Weg für *seine* Siedlung leichter ist. Ein Weg mit zwei Gefahren kann die beste Nahrungsquelle sein.

| Begegnung | Eine besondere Regel | Was sich an der Hand ändert |
|---|---|---|
| Fellmarkt | Beim ersten besiegten Rudel zählt der Überschuss für den Händler. | Günstiger Vorgeschmack auf die Gerberei. Wer sie besitzt, erhält hier stattdessen einen normalen Händlerweg, keine doppelte Verwertung. |
| Fähre bei Hochwasser | Zwei verschiedene Personen zusammen bringen den Fremden ans Ufer. Jede zählt einmal, unabhängig vom Wert. | Berta kann denselben Menschen anderswo erneut einsetzen. Zwei Fahrgäste ersetzt er nicht. |
| Letztes Licht | Der Händler geht nach dem dritten ausgespielten Menschen. Gratiszüge zählen mit. | Jetzt kann Kuno als Erster zu teuer sein. |
| Ernte vor dem Frost | Heute keine neue Gefahr. Zwei Arbeiten stehen offen. Eine abgeschlossene Arbeit sichert morgen eine zusätzliche Handkarte, höchstens einmal. | Nahrung sammeln oder den letzten Punkt für morgen investieren? Offene Gefahren bleiben relevant. |
| Geteilte Herde | Zwei Rudel. Ist nur eines besiegt, zieht das andere abends nach seinem Angriff ab. | Eine kalkulierte Wunde kann sich lohnen. |
| Nachbarschaftshilfe | Heute freiwillig drei Essen abgeben, um morgen einen von drei bereits sichtbaren Menschen aufzunehmen. | Vorrat, Essensabend und künftige Hand gemeinsam abwägen. |

Ein gewöhnlicher Tag braucht keine Sonderregel. Für den ersten Versuch nur die Fähre und das letzte Licht mit vorhandenen Bildern verwenden. Den Fellmarkt als separates Lehrrätsel einsetzen. Ein Rätsel mit fester Hand gehört nicht in jeden Lauf.

**Auswahl der Wege** · Erst Winter, Bau, Altlasten und verfügbare Plätze einrechnen. Dann inhaltlich identische Angebote ersetzen. Falls zwei unterschiedliche Namen dasselbe Ergebnis liefern, zählt es einmal. Bei Platzmangel einen kleineren Tag anbieten. Bei voller Tafel nur die bestehenden Lagen zeigen, keine leere Wahl. Die nächste feste Bedrohung darf nie wegen Platzmangel ausfallen. Für sie ab Tag vier einen Platz reservieren. Wenn mehrere Belohnungen gleichzeitig entstehen, alle in Auslösereihenfolge anbieten.

## 7. Was am Stapel wächst

| Entscheidung | Vorschlag | Warum sie bestehen bleibt |
|---|---|---|
| Zuzug | Zwei Startwahlen behalten. Später einen Menschen dazunehmen, einen Einfachen ersetzen oder verzichten. Beim Angebot anzeigen, wer von den vorhandenen Fähigkeiten profitiert. | Große Auswahl gegen zusätzlichen Hunger und selteneres Ziehen bestimmter Personen. |
| Kerben | Im ersten Vergleich unverändert lassen. Später beim Aufstieg auch Verzicht erlauben, falls ein exakter Wert wichtig ist. | Das Rätsel zeigt, warum ein Kampfpunkt mehr gelegentlich schadet. |
| Ausbildung | Erlernbare Fähigkeiten verändern die Rolle einer Person. Einen frühen Bonus wie „Flink“ auch auf einem Knecht testen. | Der zunächst überflüssige Mensch kann zum kostenlosen Vorbereiter für Falk werden. |
| Meister | Eine Person dauerhaft aus der Hand nehmen, um ihre Fähigkeit verfügbar zu machen. Wechselwirkung mit Arbeit erhalten. | Diese Entscheidung verändert gleichzeitig den Stapel und den Tagesplan. |
| Gebäude | Eine gemeinsame Auswahl aus Werkstatt und spezialisierten Gebäuden. Gleiche Bauarbeit und derselbe knappe Platz. Im ersten Rätselvergleich Gebäude fest vorgeben. | Ein Gebäude verändert eine Beziehung zwischen Aufgaben. Die Werkstatt bleibt die Alternative für eine bestimmte Person. |

**Drei Bauformen** · Freie passive Boni wären schnell zu verstehen und könnten sich grenzenlos stapeln. Ein Meister in jedem Bau würde die Siedlung rasch entleeren und zusätzliche Zuordnungsfragen schaffen. Empfohlen sind die bisherigen drei Bauplätze mit konkurrierenden Angeboten. Nur die Werkstatt bindet einen Meister. Am Stufentor über die Abweichung vom Leitblatt entscheiden. Für den Vergleich zunächst nur einen Platz verwenden.

**Drei spielbare Ideen für den Test**

| Plan | Erster Fund und weitere Entscheidungen | Wo der Plan schwächelt |
|---|---|---|
| Beute verwerten | Gerberei. Mit Falk oder Hedda überschüssigen Kampf erzeugen. Ilse kann stattdessen die Ernährung sichern. Gezielt Wege mit Gelegenheiten wählen. | Kein Abnehmer auf dem Tisch. Eine frühe Erledigung kann den besseren Abschluss verhindern. |
| Gemeinsam arbeiten | Küche. Kurze Arbeiten suchen. Oswin schließt ab, zieht nach und die Küche gibt die Handlung zurück. Berta kann ihn für eine zweite Arbeit zurückholen. | Ohne Arbeit fehlt die zusätzliche Handlung. Eine lange Arbeit bindet die halbe Hand. |
| Eine Person mehrfach einsetzen | Berta als Meisterin. Arbeit eröffnet die Werkstatt. Eine starke Person erledigt eine Lage und kehrt durch den folgenden Einsatz mit Bertas Hilfe zurück. | Die zurückgeholte Person braucht noch eine Handlung. Der Preis ist der Verzicht auf Berta als normale Karte. |

Die Namen dienen nur zur Auswertung. Keine Klasse bei Spielbeginn wählen. Eine spätere Mischform soll ausdrücklich möglich sein. Das Räucherhaus ist im Versuch eine Vergleichsgröße für einen einfachen Zahlenbonus.

**Grenzfälle** · Gerberei nur beim ersten positiven Überschuss mit gültigem Ziel, bei mehreren Gelegenheiten wählt der Spieler. Höchstens bis zum Restwert des Ziels. Keine weitere Übertragung, keine zweite Kerbe, kein zweiter persönlicher Abschluss. Küche einmal täglich, nur bei Arbeit, nie beim Bau. Wiederholte Einsätze verbrauchen ihre normale Handlung. Bei Fähre und Tageslimits zählen Personen beziehungsweise Einsätze exakt wie auf der Karte angegeben. Ein bereits ausgelöster Tagesbonus bleibt verbraucht.

## 8. Risiko und Jahr

Essen bleibt die einzige lagerbare Grundressource. Den Dreitagesrhythmus im ersten Versuch einfrieren. Vor dem Ausgeben steht sichtbar „nach der Mahlzeit fehlen 2“. Wer eine Wunde hinnimmt, sieht vor dem Loslassen, wer zuerst gefährdet ist. Bei zufälligen Treffern die mögliche Gruppe zeigen. Zweite Wunden bleiben gefährlich. Das Feuer konkurriert zwischen Heilung und dem Sichern einer gesunden Person. Keine weitere Leiste.

| Abschnitt | Entwicklung des Stapels | Saisonprüfung als späterer Versuch |
|---|---|---|
| Frühling, Tage 1–6 | Zwei Menschen entdecken, erste Kombination planen, einen Bau sehen | Räuberhauptmann fordert Nahrung. Einmalig einen sichtbaren Vorrat abgeben oder ihn mit Kampf vertreiben. Nur der Sieg bringt die Ausbildung. |
| Sommer, 7–12 | Den ersten Plan ausnutzen und den passenden Weg suchen | Raubritter mit zwei getrennten Gruppen. Jede beseitigte Gruppe verhindert ihren eigenen Angriff. Ein großer Einzelzug reicht nur für eine. |
| Herbst, 13–18 | Schwachstelle erkennen, zweiten Plan ergänzen | Bei der Belagerung verhindert eine abgeschlossene Reparatur den Vorratsverlust, Kampf verhindert die Wunden. Beides ist möglich. |
| Winter, 19–24 | Die gewachsene Siedlung in wenigen entscheidenden Händen ausspielen | Vor dem Winterheer stehen zwei sichtbare Aufgaben, Menschen in Sicherheit bringen und den Angriff abwehren. Jede gerettete Gruppe senkt die Abendfolgen. |

Die vier Vorschläge ersetzen zunächst nichts. Den Unterschied zwischen einer einzelnen großen Zahl und zwei Teilzielen zuerst am Raubritter prüfen. Angriffe ab Tag vier ankündigen. Der Spieler darf früh gewinnen. Ist am letzten Tag das Heer besiegt, die Mahlzeit gesichert und keine weitere Gefahr offen, einen freiwilligen direkten Jahresabschluss mit korrekter Abendabrechnung anbieten. Wer noch Punkte sammeln will, darf weiterspielen.

## 9. Wann genug Inhalt vorhanden ist

Die bisherige Rechnung in [Entwurf Inhalt](ENTWURF_INHALT.md) beantwortet, wie oft drei Menschen einer Gruppe erscheinen. Sie misst nicht, ob die dritte Person den besten Zug verändert. Deshalb zwei verschiedene Prüfungen nutzen.

1. **Begegnungen:** Pro Lauf mitschreiben, welche fertigen Tage zur Wahl standen und welche Belohnungen tatsächlich erreichbar waren. Wiederholungen nach wirksamer Regel und Lagen zählen. Ein vertrauter Tag ist wertvoll, wenn ich ihn mit einer neuen Kombination anders lösen kann.
2. **Menschen:** Für jeden neuen Menschen zwei vorhandene Partner und einen Tag nennen, an dem ich ihn bewusst liegen lasse. Nach drei Läufen vergleichen, wen ich neu bewertet habe. Die bereits entworfenen Porträts und Karten dafür nutzen. Erst häufige Lücken auffüllen, beispielsweise fehlende Partner für kurze Arbeiten.
3. **Umfang:** Die 40-Inhalte-Grenze aus [Stufe 3](STUFEN.md) ist bereits ein Konflikt mit dem vorhandenen Umfang. Für die Probe vorhandene Auswahl beschränken, Varianten getrennt testen. Ein höheres Inhaltsbudget ausdrücklich am Stufentor entscheiden. Keine automatische Freigabe weiterer 15 Karten.

## 10. Der kleinste aussagekräftige Vergleich

**Erste Baueinheit nach Zustimmung** · Nur die Gerberei als Versuchsregel und zwei feste Teststände aus Abschnitt 2, jeweils mit und ohne Übertragung. Die vorhandenen Karten, Textelemente und Vorschauen verwenden. Keine parallele Änderung an Bedrohung, Essen, Werten oder Zuzug. Keine neue Vollpartie zum Testen verlangen.

- Automatisch prüfen, dass die sichere Lösung auf beiden Seiten funktioniert. Die schwierige Lösung muss genau fünf Punkte übertragen und genau eine Ausbildung geben. Im zweiten Rätsel darf die Gerberei keine volle Lösung erzeugen. Danach zwei Ziele, fehlendes Ziel, Übertrag null, bereits benutzter Bonus, letzte Handlung und zwei gleichzeitige Belohnungen prüfen.
- Erst nach diesem Nachweis weitere Hände ohne fest vorgeschriebene Reihenfolge ausprobieren. Jeweils dieselbe Hand und denselben Tisch mit und ohne Effekt vergleichen. Das Rätsel ist ein absichtlich ausgewählter Grenzfall. Wenn der Effekt sonst kaum vorkommt, als Besonderheit des Fellmarkts behalten und als Gebäude verwerfen.
- Nächste getrennte Versuche wären Küche und bestehende Meisterwerkstatt, dann die Begegnungen Fähre und letztes Licht. Erst anschließend sechs Tage am Stück. Alle Auswertungen müssen schlechte Hände und verlorene Läufe enthalten.
- Für das Jahr gleiche Zufallsstarts mit drei Entscheidungsweisen vergleichen. Welche Menschen, Wege und Abschlüsse wählt jede? Was ändert sich, wenn man das prägende Gebäude entfernt? Siegquoten und Verluste getrennt ausweisen. Ein gemeinsamer Bot mit fester Wegregel kann diese Frage nicht beantworten.

**Entscheidung nach einer kurzen Blindprobe** · Der Spieler bekommt die Regel und die Folgen, keine Musterlösung. Fragen erst danach. „Wann hast du deinen Plan geändert? Wen hättest du morgen gern gezogen? Was würdest du im nächsten Lauf anders versuchen?“ Wer die sichere Lösung nimmt, hat vernünftig gespielt. Wenn niemand die Wechselwirkung sieht, Vorschau und Verständlichkeit untersuchen. Wenn alle sofort dieselbe Reihenfolge abarbeiten, ein anderes Problem anbieten. Wenn dieselbe Belohnung in fast jeder Lage gewinnt, den Entwurf erneut prüfen.

**Arbeitsregel gegen endlose Überarbeitung** · Vor jeder Änderung einen beobachtbaren Unterschied aufschreiben. Bleibt er aus, den Versuch verwerfen oder genau einmal gezielt korrigieren. Ist er da, die Regel für den nächsten Vergleich einfrieren. Das Stufenziel bleibt der freiwillige Wunsch nach einem weiteren Jahr.

---

### Rechenanhang · Python 3

Eigenständiges, kleines Modell für die Tabelle in Abschnitt 2. Die Buchstaben stehen für die fünf Menschen. Die Zielindizes sind Wölfe, Fischgrund und Händler. Die Funktion zählt geordnete Folgen bis zum ersten vollständigen Erfolg. Sie simuliert kein Godot-Jahr.

```python
HAND = (("T", 1, 2), ("K", 2, 1), ("F", 3, 0), ("H", 2, 2), ("I", 3, 1))

def solve(wolves, need, building):
    def visit(hand, actions, left, food, double, path):
        if left[0] == left[2] == 0 and food >= need:
            yield path
            return
        if actions == 0:
            return
        for person in hand:
            name, fight, work = person
            for target, rest in enumerate(left):
                value = (fight, work, max(fight, work))[target]
                if not rest or not value:
                    continue
                if double:
                    value *= 2
                if name == "F" and target == 0 and rest < wolves:
                    value *= 2
                new = list(left)
                new[target] = max(0, rest - value)
                stock, turns = food, actions - 1
                if target == 0 and not new[0]:
                    stock += 4 if name == "I" else 1
                    if building == "Gerberei":
                        new[2] = max(0, new[2] - (value - rest))
                if target == 1:
                    stock += min(rest, value)
                    if building == "Räucherhaus" and rest == 4:
                        stock += 2
                    if building == "Küche" and not new[1]:
                        turns += 1
                remaining = tuple(p for p in hand if p != person)
                yield from visit(remaining, turns, new, stock, name == "H",
                                 path + [(name, target)])
    return list(visit(HAND, 4, [wolves, 4, 5], 0, False, []))

for enemy, missing in [(5, 6), (5, 7), (8, 6), (8, 7)]:
    print([len(solve(enemy, missing, b))
           for b in ("ohne", "Räucherhaus", "Gerberei", "Küche")])
print(solve(8, 6, "Gerberei"))
```
