# Wer kommt mit über den Pass?

Entwurfsrunde 11 · 16.12.2026 · [Begegnungen](ENTWURF_BEGEGNUNGEN.md) · [Spielweisen](ENTWURF_SPIELWEISEN.md) · [Jahreslauf](ENTWURF_JAHRESLAUF.md)

**Am Wegweiser liegen zwei Angebote.** Am Speicher können wir die Saat für den Herbst retten. Am Viehweg können wir einen Ochsen gewinnen, der unsere Wagen bis in den Winter zieht. Hedda könnte an beiden Orten helfen. Falk schafft den Viehweg zusammen mit einem Knecht. Wen nehme ich mit, wenn ich im Herbst mehr Essen brauche, aber schon jetzt die halbe Hand für einen Bau ausgebe?

Das ist die Frage, die im Sommer schon vor dem ersten Zug entstehen soll. Die bisherigen Versuche mit Gegnerfristen liefern dafür allein zu wenig. Hier stehen eine nachrechenbare Probe und der Vorschlag für die nächste Partie getrennt.

## 1 · Wie viel Eigenleben braucht ein Gegner?

| Ansatz | Was ich vor dem ersten Zug entscheide | Risiko |
|---|---|---|
| Gleiche Aufgaben, andere Gegnerabsicht | Wer zuerst spielt und wann ich eine Fähigkeit zünde | Eine starke Eröffnung löst mehrere Gegner unverändert. |
| Andere Verteilung der Arbeit und Gefahr | Welchen Weg mein Stapel schafft und welche Rolle mir fehlt | Der Weg kann schon beim Ziehen entschieden sein. |
| Eigenes Vorhaben mit einem Gewinn für beide Seiten | Was ich den Gegner mitnehmen lasse, um etwas anderes zu bekommen | Zu viele Folgen machen aus der Wegwahl eine Textaufgabe. |

**Empfehlung** · An der Gabelung unterschiedliche Aufgaben und ihren Gewinn zeigen. Innerhalb des gewählten Ortes hat die Gegenseite ein einziges sichtbares Vorhaben. Wer es zulässt, kann weiterkommen. Besonders gute Hände dürfen alles retten. Für gewöhnliche Orte genügt oft schon die Verteilung der Aufgaben.

## 2 · Der kontrollierte Versuch

Vier bezahlte Handlungen, eine Gefahr G und zwei Arbeiten A und S. Alle fünf Menschen sind gesund. Keine Gebäude, Kerben oder Folgetage. Ziel der Rechnung ist der vollständige Erfolg mit beiden Ortsgewinnen. Wer nur eine Belohnung verpasst, verliert im Spiel deshalb nicht den Lauf.

| Versuch | Wann ein Ortsgewinn verloren geht |
|---|---|
| R · Ruhiger Vergleich | Keine zusätzliche Bedingung. |
| P · Plünderer | Nach Einsatz zwei, falls die Gefahr noch steht, nehmen sie jede Ladung ohne Arbeitsfortschritt mit. |
| F · Flut | Nach Einsatz zwei, falls der Dammbruch als Gefahr noch offen ist und keine der beiden Ladungen fertig ist, geht eine Ladung verloren. |
| T · Viehtreiber | Nach Einsatz zwei treiben sie eine offene Herde fort. Das entfällt, wenn die Gefahr erledigt ist, beide Herden fertig sind oder beide Einsätze auf die Gefahr gingen. |
| S · Scheue Pferde | Beim Abschluss der Gefahr scheuen die Pferde. Ist der Stall S dann noch offen, sind sie weg. |

Ein kostenlos gespielter Mensch zählt mit. Erst den Einsatz vollständig auflösen, dann prüfen. Bei T zählt auch Ablenkung mit Kampfwert null, bei P braucht es mindestens einen Punkt. Welche offene Ladung bei F oder T verschwindet, spielt für den Vollerfolg keine Rolle. Für eine Partie immer das betroffene Ziel vorab markieren.

[Rechenprobe](gegnerprobe.py) mit `python3 docs/gegnerprobe.py`. Alle 56 Kombinationen aus fünf verschiedenen Personen unter Knecht, Tagelöhnerin, Hedda, Falk, Kuno, Ilse, Berta und Ottilie. Gefahr 4, 6 oder 8, beide Arbeiten jeweils 2, 3 oder 4. Neun Tische ergeben 504 Hand-Tisch-Paare. Das Modell vergleicht alle vollständigen Folgen aus Person und Ziel. Werte aus [Menschen](../game/content/menschen.json), ausgewählte Effekte aus [Einsätzen](../game/core/play.gd). Essen, Schutz vor Wunden und spätere Folgen zählen hier nicht. Keine Zufallsziehung und keine Schätzung von Siegquoten.

| Vergleich mit Plünderern | Beide vollständig lösbar | Kein gemeinsamer vollständiger Zugablauf | Schon der erste Zug muss wechseln |
|---|---:|---:|---:|
| Flut | 262 | 0 | 0 |
| Viehtreiber | 216 | 8 | 8 |
| Scheue Pferde | 262 | 3 | 0 |

Ohne Zusatzbedingung waren 274 Fälle lösbar, bei P 262, bei T 222. Bei 8/4/4 bleibt von sieben lösbaren Händen gegen die Treiber nur eine übrig. Damit wäre die Frist als allgemeine Steigerung im späteren Jahr schlecht geeignet. Die Flut entfällt als eigener Gegner in dieser Form. Die Pferde bieten ein verständliches Ortsmotiv, das selten einen anderen Plan erzwingt. Gemeinsame Lösungen bedeuten nicht, dass Spieler sie immer finden oder wegen des Essens auch wählen.

### Wo wirklich der erste Zug wechselt

G 4, A 4, S 4. Knecht, Tagelöhnerin, Hedda, Kuno, Berta. Die vier bezahlten Einsätze sind knapp. Berta kann Kuno zurückholen, der auf Gefahr wieder kostenlos ist.

- **Plünderer** · Hedda beginnt A, die Tagelöhnerin vollendet S mit 4. Beide sind geschützt. Knecht und Kuno bringen G auf 1. Berta vollendet A und holt Kuno für den letzten Punkt zurück.
- **Viehtreiber** · Knecht und Kuno stellen sich ihnen sofort entgegen. Berta beginnt A und holt Kuno zurück. Hedda vollendet A, die Tagelöhnerin erledigt S. Kuno schließt G kostenlos ab.

Diese Hand hat 18 erfolgreiche Folgen gegen P und sechs gegen T. Kein erster Zug passt zu beiden. Wer nur den letzten Treffer vergleicht, übersieht den Unterschied.

### Wo die Anwerbung wechselt

Knecht, Tagelöhnerin, Berta und Ottilie sind gesetzt. Eine fünfte Person hinzunehmen. Beide Wege haben zwölf offene Punkte. Im Versuch ist die Wahl sofort auf der Hand, im normalen Jahr kommt die Person in den Stapel.

| Weg | Mit Hedda | Mit Falk |
|---|---|---|
| Speicher · P 4/4/4 | Hedda auf A, Berta vollendet S und holt Hedda zurück. Hedda vollendet A und der Knecht erledigt G mit 4. | Kein Vollerfolg. |
| Viehweg · T 8/2/2 | Kein Vollerfolg. | Berta und Tagelöhnerin sichern je eine Herde. Knecht und Falk erledigen G mit 2 und 6. |

Über alle Hände finden sich neun Paare, bei denen genau eine Person wechselt und jede Hand nur ihren jeweiligen Weg vollständig löst. **Alle neun Wechsel bleiben ohne Gegnerregel erhalten.** Auf 4/3/3 gegen 6/2/2 gibt es keinen solchen Wechsel. Auch die erste Gabelung ist ungleich verteilt. Drei Hände schaffen nur den Speicher, 26 nur den Viehweg. Ohne einen begehrenswerten Gewinn oder eine gute Teillösung wäre der Speicher für viele Stapel eine Falle.

## 3 · Der Sommerpass als zusammenhängende Spielprobe

**Ab hier neue Entwurfsregeln, noch nicht gerechnet.** Die sechs Tage ersetzen für die Probe einen Teil des Sommerwegs. Die Begegnungen dürfen früh enden. Kein zusätzliches Kapitel und keine neuen Währungen. Für den ersten Durchgang die vorbereiteten Hände verwenden, dann mit regulärem Ziehen, Feuer, Wunden und Ablage wiederholen.

### Tag 1 · Unter dem Vordach

Die beiden Wege und ihre Gewinne liegen offen. Die letzte Anwerbung ist Hedda oder Falk, sofern beide im Versuch noch fehlen. Wer schon mit seiner Hand zufrieden ist, kann ablehnen. Bei normaler Ziehung die nächste Hand nicht garantieren. Im vorbereiteten Durchgang vier bezahlte Handlungen pro Tag. An Tag 2 die vier gesetzten Menschen aus Abschnitt 2 plus Neuzugang nehmen, bei Verzicht eine zweite Tagelöhnerin. Ab Tag 3 regulär aus dem eigenen Stapel ziehen. Erst den vorgesehenen Weg festhalten, dann anwerben, dann endgültig losziehen. So wird sichtbar, ob das Angebot die Route verändert.

### Tag 2 · Speicher oder Viehweg

Am **Speicher** stehen die Plünderer aus der Rechnung. A ist die Saat, S das Mehl. Pro geretteter Ladung entscheidet der Spieler, ob er sie sofort öffnet oder versiegelt mitnimmt. Öffnen gibt drei Essen. Die versiegelte Saat macht die erste Ernte im Herbst zweimal abrechenbar, das versiegelte Mehl ermöglicht am nächsten Feuer zusätzlich zur normalen Wahl eine Heilung. Den Ernteertrag verdoppeln, keine zweite Abschlussfähigkeit auslösen. Die Herbsternte muss auf dieser Route garantiert sein.

Am **Viehweg** stehen die Treiber. A ist der Zugochse, S die Milchkuh. Ein geretteter Ochse beginnt den ersten Bau jeder folgenden Begegnung mit zwei Fortschritt, höchstens bis zum letzten offenen Punkt. Die Kuh liefert vor jeder verbleibenden Mahlzeit ein Essen. Beide Gewinne vor der Wahl mit der Zahl der verbleibenden Mahlzeiten und bekannten Baustellen zeigen. Das Tier erscheint am Hof, keine weitere Karte im Ziehstapel.

Für beide Orte gilt nach dem zweiten Einsatz der jeweilige Versuchstext. Die Treiber nehmen zuerst die offene Kuh, sonst den offenen Ochsen. Eine am Abend offene Gefahr verursacht eine Wunde. Nicht abgeschlossene Ladungen oder Tiere bleiben zurück. Ein leerer Tisch beendet den Ort sofort. Auch wer nur einen Gewinn sichert, zieht weiter.

### Tag 3 · Die ausgewaschene Straße

Ein kurzer Tag ohne Gegner. Drei Arbeiten mit 1, 2 und 4 Punkten geben je zwei Essen bei Abschluss. Der Spieler verteilt die Hand frei. Ottilie kann den kleinen Abschluss für eine Handlung nutzen, Oswin zum Nachziehen. Wer alles schafft, darf einmal kostenfrei einen Menschen für morgen ans Feuer legen. Wenn die Hand leer ist, stattdessen eine Person aus der Ablage für morgen sichern. Den Gewinn direkt am letzten Abschluss zeigen. Der leichte Tag soll eine gelungene Kette sichtbar auszahlen.

### Tage 4 und 5 · Die Zollfrau am Engpass

Die Zollfrau kauft uns die Zeit ab, die unser bester Mensch sonst im Dorf verbringen würde. Ihr Angebot liegt vor dem Ziehen offen aus.

> „Leih mir einen von euch bis morgen. Dann lasse ich den Wagen durch.“

**Tag 4** · Gefahr 6, Wagen 4. Vor dem ersten Einsatz darf ein gesunder, spielbarer Mensch aus der Hand als Pfand auf den Wagen. Der Wagen ist dann sofort fertig, ohne Abschlussfähigkeit. Der Mensch fehlt bis morgen früh und bleibt außerhalb von Hand, Ablage und Ziehstapel. Ohne Pfand kann man den Wagen selbst flottmachen. Eine offene Gefahr kostet am Abend eine Wunde. Ein offener Wagen kostet zwei Essen, mindestens bis null. Beide Lagen verlassen danach den Tisch.

**Tag 5** · Aus dem Pfand wird ein Vorteil. Die ausgeliehene Person kehrt zu Tagesbeginn zusätzlich zur gezogenen Hand zurück und muss als Erstes auf eine frei gewählte Lage gehen. Dieser Einsatz kostet keine Handlung. Danach gelten alle normalen Fähigkeiten. Ohne Pfand beginnt man frei. Heute stehen der Rückweg mit 5 Arbeit und die Nachhut mit 6 Gefahr an. Ein offener Rückweg kostet zwei Essen, eine offene Nachhut eine Wunde. Wer beides löst, darf am nächsten Abend zusätzlich einen Menschen für die Saisonprüfung sichern. Ein bereits am Feuer gesicherter Mensch darf kein zweites Mal gewählt werden.

**Warum die Leihgabe eine Frage ist** · Hedda fehlt heute, kann aber morgen kostenlos die nächste Karte verdoppeln. Falk beginnt morgen ohne vorbereitete Gefahr. Lässt man ihn heute hier, kann ihn Kuno vorbereiten. Eine isolierte Handrechnung würde nur den gesparten Wagen sehen. Für die Probe darauf achten, ob Spieler das Pfand trotz eines locker lösbaren Wagens freiwillig geben. Wird immer dieselbe Person verliehen, die morgigen Aufgaben variieren, bevor man den Bonus kürzt.

### Tag 6 · Die Raubritter an zwei Ufern

Zwei Gruppen, zwei offene Absichten. Die Reiter bedrohen mit 7 Gefahr den Vorrat. Bleiben sie stehen, gehen drei Essen verloren. Die zweite Gruppe mit 5 Gefahr blockiert den Heimweg. Bleibt sie stehen, erleidet das Dorf zwei Wunden. Eine Arbeit mit 4 Punkten öffnet den Nebenweg und verhindert beide Wunden. Sie zählt nicht als Sieg über die zweite Gruppe. Wer den Vorrat bewusst opfert, darf alle Handlungen auf den Heimweg konzentrieren.

Die Probe ist geschafft, wenn mindestens eine Gruppe besiegt oder der Nebenweg geöffnet ist und die Siedlung die Folgen überlebt. Wer beide Gruppen besiegt, darf zusätzlich den kleinsten noch offenen Bau fertigstellen. Ohne Bau stattdessen eine Wunde heilen, ohne Wunde drei Essen. Das wird vor dem ersten Einsatz gezeigt. Keine zweite Welle. Für die Papierprobe zählen nur tatsächlich eingetretene Verluste, die Belohnung folgt danach.

## 4 · Wie die Gegenseite übers Jahr wächst

| Ort und sichtbare Absicht | Was sich am Tisch ändert | Andere Antwort und bleibende Folge |
|---|---|---|
| Frühling · Menschenjäger vertreiben den Fremden nach zwei Einsätzen | Den Zuzug sofort holen oder zuerst die Gefahr schließen | Wer den Stapel klein halten will, darf die Gelegenheit zugunsten der Versorgung ziehen lassen. |
| Frühling · Räuberhauptmann fordert sechs Essen | Vor jedem Einsatz ein Essen gegen einen Punkt seiner anfänglich sechs Punkte tauschen | Rest mit Kampf lösen. Nur ein persönlicher Abschluss löst Ilse aus. Vor der ersten Abgabe die nächste Mahlzeit zeigen. |
| Sommer · Zollfrau und Raubritter | Eine Person für den Folgetag binden und den Eröffnungszug planen | Wer keine Leihgabe will, löst den Wagen selbst. Die Wahl bleibt am nächsten Morgen sichtbar. |
| Herbst · Im kranken Dorf braucht ein Bett bis zum Abend einen Helfer | Eine gesunde Person bleibt am Bett und fehlt beim nächsten Ziehen | Mit vier Arbeit die Pflege übernehmen. In beiden Fällen gibt es am nächsten Feuer eine zusätzliche Heilung. Wer weiterzieht, behält die Hand. |
| Herbst · Belagerer räumen nachts den Speicher | Am ersten Abend werden bis zu vier Essen in den gegnerischen Tross verschoben. Jeder Punkt Reparatur schützt ein Essen. | Am zweiten Tag den Tross als optionale Gefahr mit vier Punkten zurückholen oder die Einsätze für das Tor sparen. Ohne Beute entfällt der Tross. |
| Winter · Eingeschlossene am Fluss | Die alte Fähre hilft bei zwei offenen Arbeiten. Wer keine Fähre hat, kann drei Essen für den Umweg einsetzen. | Wer beide Arbeiten selbst abschließt, sichert einen zusätzlichen Menschen für den Pass. Keine notwendige Ortsbelohnung aus dem Frühling. |
| Winter · Winterheer | Ein angekündigtes Hauptziel und eine freiwillige Rettung gemäß [Winterfinale](ENTWURF_WINTERFINALE.md) | Ein starker Abschluss darf sofort gewinnen. Wer die zusätzliche Rettung schafft, sieht die Geretteten im eigenen Dorf. |

Die Jahresübersicht ist ein Vorrat an Begegnungen für Wegvarianten. Keine feste Reihenfolge aller Sonderregeln. Vor einer Saisonprüfung die entscheidende Frage rechtzeitig einmal mit geringem Einsatz zeigen. Die einfache Ernte oder Straße bleibt auch in späten Kapiteln möglich.

## 5 · Was die nächste Partie klären muss

1. **Ohne Erklärung spielen lassen.** Vor dem zweiten Einsatz zeigen lassen, was gleich verschwindet. Bei Irrtum zuerst die Vorschau korrigieren. Ein einzelnes Ziel markieren, bei Plünderern gegebenenfalls beide. Kein weiterer Textkasten.
2. **Den Weg gegen seinen Lohn testen.** In der Wiederholung die Gewinne der beiden Sommerwege tauschen, Aufgaben und Hand gleich lassen. Danach nur die Hand wechseln. Notieren, ob der Weg dem Gewinn, der Hand oder immer der leichteren Gefahr folgt.
3. **Den Preis der Leihgabe beobachten.** Festhalten, wer auf den Wagen kommt, wen man stattdessen am Feuer hält und ob der freie erste Zug morgen wie geplant wirkt. Wenn die Leihgabe automatisch ist, denselben Tisch ohne freien Einsatz wiederholen.
4. **Eine starke Partie zulassen.** Bei einem Durchmarsch festhalten, ob der Spieler die entscheidende Kette selbst benennen kann und ob er die freiwillige Belohnung verfolgt hat. Bei früh gelöstem Ort keine Restzüge verlangen.
5. **Mit echten Ziehungen wiederholen.** Wählt man bereits vor der Gabelung andere Menschen, sichert jemanden am Feuer oder nimmt bewusst einen Verlust in Kauf? Wenn nur die Reihenfolge der ersten zwei Karten wechselt, reicht das für ein einzelnes Tagesrätsel. Für ein ganzes Kapitel fehlt dann noch eine Entscheidung mit Folgen.

Zuerst den Speicher, den Viehweg und die Zollfrau prüfen. Bei einem zu einseitigen Weg die Teilerfolge und ihre künftige Verwendung untersuchen. Die Vorschau darf keinen garantierten Vollerfolg versprechen. Die Modellrechnung prüft weder die sechs Tage als zusammenhängenden Lauf noch die Balance der Gewinne, die Spielzeit oder den Spielspaß.
