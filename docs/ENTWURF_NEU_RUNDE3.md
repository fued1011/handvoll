# Neubau · dritte Regelrunde

19.12.2026, abends · Anlass: Probe des Auftraggebers (`proben/lauf_2026-12-19T19-14-26.jsonl`). Urteil: "Richtung gefällt mir, aber noch nicht gut genug": zu leicht, Runden zu flach, Karten zu ähnlich, Aussehen und Gefühl. Bleiben soll: Leute als Karten. Er hat der Richtung dieser Runde zugestimmt ("Go"). Dieses Dokument hält die Entwurfsrunde fest und was daraus gebaut wurde. Zahlen aus `spiel/tools/sim.gd`.

## 0 · Das Problem hinter der Rückmeldung

Aus der Aufzeichnung: erster Lauf gewonnen, 42 Runden in 16 Minuten, Dorfleben nie unter 20, bis Reihe 9 niemand gefallen, 6 von 7 Mal den Menschen genommen. Er spielte 3,05 Karten je Runde und beendete viele Runden nach ein bis zwei Sekunden.

Drei Ursachen:

1. **Wer steht, bleibt.** Stehen drei Leute, schlägt das Feld von selbst. Die Runde besteht dann aus "Runde beenden". Reihenfolge und Zeitpunkt spielen keine Rolle.
2. **Menschen unterscheiden sich nur in Zahlen.** Es gibt keinen Grund, eine Karte abzulehnen, also nimmt man immer den Menschen.
3. **Die Schwierigkeit war an Bots geeicht, die schwächer spielen als er.** Nachgemessen auf den alten Regeln, 60 Läufe ab seinem Startwert: "voraus" gewinnt 45 %, ein neuer Bot mit Suche über ganze Zugfolgen 72 %. So glatt wie er (nie unter 20 Dorfleben, niemand gefallen bis Reihe 8) war von 60 Läufen des starken Bots einer. Er spielt also besser als jeder Bot, den es gab.

## 1 · Schichtwechsel

Menschen stehen nicht mehr für immer. Die Frage ist, wie sie gehen.

### Ausprägungen

**A · Feste Ausdauer je Mensch.** Eine Zahl an der Einheit, sinkt am Rundenende um 1, bei 0 tritt er ab.
- Für: eine Zahl, jederzeit vorhersehbar, planbar ("Runa geht nach dieser Runde"). Je Mensch verschieden: kurzer Bursche, langer Wächter.
- Wider: allein hat der Spieler keinen Einfluss auf den Zeitpunkt.

**B · Ausdauer sinkt nur bei Tat** (wenn er schlägt oder getroffen wird).
- Für: wer in einer leeren Bahn steht, hält länger; die Aufstellung beeinflusst die Dauer.
- Wider: ob die Zahl sinkt, hängt an Ereignissen der Runde. Das ist die Buchhaltung, die vermieden werden soll. In der Praxis schlägt fast jeder jede Runde, der Unterschied zu A ist klein.

**C · Freiwilliges Abtreten gegen Kraft.**
- Für: der Spieler bestimmt den Zeitpunkt und damit, wann Abtritts-Wirkungen auslösen.
- Wider: allein dreht sich der Stapel nicht, wenn Abtreten sich nicht lohnt; man lässt stehen.

**D · Alle treten am Rundenende ab, nur Standfeste bleiben.**
- Für: der Stapel dreht sich am schnellsten, jede Runde wird neu aufgestellt.
- Wider: nichts baut sich auf. Wirkungen "solange er steht" und "jede Runde" haben keinen Sinn mehr, Stärkungen verfallen sofort.

### Messung

A, B und D wurden gebaut und mit dem starken Bot gemessen (40 Läufe je Ausprägung, alte Karten ohne Familien, Kraft 3, Hand 5). Messgrößen: gespielte Karten je Runde, Runden ohne Karte, Runden mit zwei wesentlich verschiedenen guten Zugfolgen.

| Ausprägung | Karten je Runde | Runden ohne Karte | zwei gute Folgen | Sieg |
|---|---|---|---|---|
| vorher (alles bleibt stehen, Hilfe) | 2,56 | nicht gemessen | 86,2 % | 72 % |
| A · feste Ausdauer 2 | 2,22 | 6,3 % | 77,8 % | 10 % |
| A · feste Ausdauer 3 | 2,14 | 8,7 % | 76,5 % | 20 % |
| B · sinkt nur bei Tat | 2,22 | 6,2 % | 76,1 % | 15 % |
| D · alle 1 | 2,23 | 3,7 % | 79,8 % | 0 % |

Lesart, ehrlich: Die Messgrößen trennen die Ausprägungen nicht. Karten je Runde hängen an der Kraft, nicht an der Art des Abtretens. Die Messgröße "zwei gute Folgen" ist gesättigt (schon vorher 86 %) und taugt in dieser Fassung nicht als Maß für Gewicht. Die Entscheidung fällt deshalb über den Entwurf, nicht über diese Zahlen.

### Entscheidung: A mit C, also feste Ausdauer plus Ablösen

- Jeder Mensch hat eine **Ausdauer** von 1 bis 4 (Rik 1, Knecht 2, Tagelöhnerin 3, Kuno 4). Eine Zahl an der Einheit, mehr nicht.
- **Ablösen:** Eine Menschenkarte auf einer besetzten Bahn lässt den Stehenden sofort abtreten und den Neuen antreten. Das kostet die Kraft der neuen Karte. So bestimmt der Spieler den Zeitpunkt (C), ohne eigene Regel.
- **Drei Arten von Wirkung:** Antritt, Abtritt, Jede Runde. Abtritt löst aus, wenn die Ausdauer endet, beim Ablösen und beim Rückzug, nicht beim Fallen.
- **Nachfolger:** Manche Abtritts-Wirkungen gelten dem Nächsten, der in dieser Bahn antritt (Rik: +2 Angriff, Ansgar: 4 Schild). Das macht "wer wann wo steht" zur Entscheidung.
- B verworfen (Buchhaltung, kaum Unterschied), D verworfen (nichts baut sich auf, 0 % ohne dass die Runden reicher wurden).

### Zusammenspiel, geprüft

- **Hilfe** (Runde 2) geht im Ablösen auf. Beide belegen dieselbe Geste (Karte auf besetzte Bahn), und mit Abtritts-Wirkungen ist Ablösen jetzt sinnvoll statt nur möglich. Tote Menschenkarten gibt es weiter nicht: Jede Menschenkarte hat immer drei Ziele.
- **Frisch entfällt.** Menschen schlagen schon am Ende der Runde zu, in der sie antreten. Bei Ausdauer 1 bis 3 wäre ein verlorener Schlag zu teuer.
- **Verwundung** bleibt: Wer fällt, ist verwundet, beim zweiten Mal tot. Wer rechtzeitig abtritt oder abgelöst wird, kommt heil wieder. Das ist die neue Frage jeder Runde: stehen lassen oder ablösen.
- **Kraft 4, Hand 6** (vorher 3 und 5). Weil die Bahnen sich leeren, muss jede Runde neu aufgestellt werden; mit 3 Kraft blieb dafür und für Befehle zu wenig. Gemessen: 2,2 Karten je Runde bei Kraft 3, rund 3 bei Kraft 4.
- **Rückzug** holt auf die Hand zurück und löst vorher die Abtritts-Wirkung aus. **Feierabend** lässt alle abtreten. **Durchhalten** gibt Ausdauer.
- **Die Bahn zählt wieder:** Eigene Leute schlagen nur noch den Angreifer gegenüber. Das schräge Schlagen aus der ersten Balance-Runde entfällt, weil jetzt ohnehin jede Runde neu gestellt wird. Nur Fernschuss (Jäger) trifft anderswo.

## 2 · Familien statt Zahlen

Vier Familien, jede mit einem Anführer, Ermöglichern, Auszahlern und einer seltenen Karte, dazu passende Befehle und Häuser. Die Grundkarten (Knecht, Tagelöhnerin) bleiben ohne Familie und ohne Text.

| Familie | Wofür | Ermöglicher | Auszahler | Selten | Befehle, Häuser |
|---|---|---|---|---|---|
| **Jäger** | markieren, aus der Ferne treffen | Runa (markiert gegenüber, Falle beim Abtritt), Lene (markiert alle) | Ilse (Fernschuss, Anführerin), jeder Treffer auf Markierte | Wenzel (jede Runde Schaden an jedem Markierten) | Zeichen geben, Pfeilhagel, Rückzug · Jagdhütte, Wachturm |
| **Schmiede** | Schild, Dornen, langer Atem | Hedda (jede Runde Nachbarn Schild und Dornen, Anführerin), Ansgar (Schild für alle, Schild für den Nachfolger) | Tam (Schildschlag: schlägt mit Angriff plus Schild) | Kuno (Wacht, Dornen, Ausdauer 4) | Schilde hoch, Schildwall, Dornenhemd, Durchhalten · Esse, Erdwall, Palisade |
| **Bauern** | billig, kommen und gehen | Rik (kostet 0, Ausdauer 1, stärkt den Nachfolger), Oswin (gibt Kraft, zieht beim Abtritt) | Berta (jeder Abtritt trifft den Schwächsten, Anführerin), Mila (wächst mit jedem Antritt) | Ottilie (heilt jede Runde, zieht bei jedem Abtritt) | Feierabend, Rückzug · Gesindehaus, Backhaus, Kornspeicher, Markt |
| **Raufbolde** | stark und kurz, bluten für Kraft | Gret (Nachbarn verlieren Leben und werden stärker), Blutzoll, Rasender Zorn | Jorn (jeder Treffer macht ihn stärker), Falk (schlägt beim Antritt, Anführer) | Yrsa (Doppelschlag, blutet beim Antritt), Bolko (Hüne, isst für zwei) | Rasender Zorn, Blutzoll, Durchhalten · Schänke, Kapelle, Siechenhaus |

Warum diese vier: Jede hat eine eigene Frage. Jäger: wen markieren, bevor wer schlägt. Schmiede: wer steht neben wem. Bauern: wer geht wann. Raufbolde: wie viel Leben ist die Stärke wert. Und jede nutzt den Schichtwechsel anders: Bauern wollen viele Abtritte, Schmiede wollen lange stehen, Raufbolde stehen kurz und hart, Jäger bereiten vor.

Gründe, eine Karte abzulehnen: Sie gehört zu einer anderen Familie und zahlt ohne deren Karten nicht aus. Sie verwässert den Stapel (der starke Bot lehnt ab neun Menschen und sechs Befehlen zunehmend ab). Das Dorf kann sie nicht ernähren.

Die Anführerwahl zeigt drei der vier Anführer.

## 3 · Härter, am Menschen geeicht

- **Starker Bot** (`core/bot_stark.gd`): Strahlsuche über die Zugfolgen einer Runde (Breite 4, Tiefe 5), jede Folge bewertet mit der Vorschau des Rundenendes. Kartenwahl nach Bauweise (`core/bot_bau.gd`): hält sich an die Familie des Anführers, lehnt Fremdes, Verwässerndes und Unbezahlbares ab.
- **Eichung:** siehe Abschnitt 0. Der Auftraggeber liegt über dem starken Bot. Die Zielspanne von 30 bis 45 % für den starken Bot heißt also: Ein Mensch seiner Stärke gewinnt die Grundstufe öfter als das, aber nicht mehr mühelos.
- **Verlauf:** Die Reihen 0 und 1 sind Lehrkämpfe (zwei bis drei schwache Angreifer). Ab Reihe 2 kostet es, der erste harte Gegner in Reihe 5 ist die Wand.
- **Aufgaben statt Zahlen:** neue Angreifer mit Merkmalen, die ein bestimmtes Aufstellen verlangen. Brecher (trifft das Dorf doppelt, wenn niemand davorsteht), Deckt (Nachbarn nehmen weniger Schaden: zuerst ihn), Jagd (trifft den Stärksten, egal wo: schützen oder ablösen). Harte Gegner und Hauptgegner handeln jede Runde.
- **Eigene Angreifer für spät:** Abschnitt 2 und 3 und der Hauptgegner haben eigene Arten mit eigenen Zahlen (Söldner, Schildknecht, Kopfjäger; Eiswolf, Frostriese, Fackelträger, Henker, Eisenwand, Sturmbock, Kriegstrommler; Schwarzer Ritter, Feldherr). Das Stellrad je Abschnitt steht dort auf 100 %. Es bleibt nur für Abschnitt 1 (Reihen 2 bis 4), der dieselben Wölfe und Plünderer wie die Lehrkämpfe härter nimmt.
- **Stufen** (`content/stufen.json`), je eine zusätzliche Regel: 1 Verstärkung (ein Wartender mehr), 2 Magere Zeit (3 Essen weniger Beute), 3 Kurzer Atem (1 Ausdauer weniger), 4 Keine Ruhe (Rast bessert das Dorf nicht aus).

## 4 · Ergebnis

Prüflauf `spiel/tools/check.sh /home/claude/tools/godot 100`: `TESTS OK 1298/1298`, `SIM OK laeufe=100 bots=4`, `PRUEFUNG BESTANDEN`. Bots je 100 Läufe, Familien und Stufen je 60, Politiken je 60 (Kampf wie der starke Bot).

**Bots, Grundstufe**

| Bot | Sieg | am ersten harten Gegner verloren | Ziel |
|---|---|---|---|
| zufall | 0,0 % | 100 % (von 34, die ihn erreichen) | unter 3 % |
| faust | 14,0 % | 19,0 % | kein Ziel mehr |
| voraus | 16,0 % | 31,9 % | unter 15 %: um einen Punkt verfehlt |
| stark | 35,0 % | 22,2 % | 30 bis 45 % |

**Verlauf beim starken Bot:** Dorfleben nach den Lehrkämpfen in Reihe 0 und 1 je 30 von 30, nach Reihe 2 bis 4 im Mittel 23, 24 und 21, nach dem harten Gegner 14, vor dem Hauptgegner 6 bis 9. Am harten Gegner im Mittel 11,8 Dorfschaden und 1,8 Verwundete. Niederlagen: 22 am harten Gegner, 18 im letzten Kampf vor der Rast, 8 am Hauptgegner.

**Stufen (starker Bot):** Grundstufe 35,0 %, Stufe 1 30,0 %, Stufe 2 16,7 %, Stufe 3 1,7 %, Stufe 4 0,0 %.

**Familien (starker Bot mit dem Anführer der Familie, wenn er zur Wahl steht):** Schmiede 48,3 %, Raufbolde 40,0 %, Bauern 36,7 %, Jäger 33,3 %.

**Kartenwahl (Politiken):** normale Wahl 45,0 %, "nimmt Menschen, solange das Dorf sie ernährt" 50,0 %, "nie Menschen" 23,3 %, "keine Beutekarte, kein Zuzug" 6,7 %.

**Runden mit Gewicht**

| Messgröße | vorher | jetzt |
|---|---|---|
| gespielte Karten je Runde (starker Bot) | 2,56 | 3,03 |
| gespielte Karten je Runde (Auftraggeber, Probe) | 3,05 | noch keine Probe |
| Runden ohne Karte (starker Bot) | nicht gemessen (Auftraggeber: 0 von 39) | 4,8 % |
| Runden mit zwei wesentlich verschiedenen guten Zugfolgen | 86,2 % | 84,0 % |
| Runden je Lauf (starker Bot, alle Läufe) | 40 in gewonnenen Läufen | 29,9 über alle, rund 34 in einem vollen Lauf |
| Kampflänge: normal / hart / Hauptgegner | 3,8 / 6,8 / 6,8 (voraus) | 3,3 / 6,5 / 8,0 |

Laufdauer, geschätzt: Ein voller Lauf hat rund 34 Runden. Der Auftraggeber brauchte 23 Sekunden je Runde samt Stationen, bei drei Karten je Runde und ohne Aufstellen. Mit Aufstellen in jeder Runde sind 35 bis 45 Sekunden anzunehmen, also 20 bis 26 Minuten. Gemessen ist das nicht.

## 5 · Offen

- **Die Messgröße "zwei gute Zugfolgen" taugt so nicht.** Sie lag schon vor dieser Runde bei 86 % und trennt nichts. Sie zählt Folgen, die sich in zwei Karten oder Bahnen unterscheiden und weniger als ein Dorfleben auseinanderliegen; das trifft fast immer zu. Ein schärferes Maß (verschiedenes Ergebnis statt verschiedener Weg) steht aus.
- **Runden ohne Karte: 4,8 % statt gegen null.** Meist letzte Runden eines Kampfes, in denen nichts mehr zu tun ist; nicht einzeln untersucht.
- **"voraus" liegt bei 16 % statt unter 15 %.**
- **Stufe 3 und 4 sind für den starken Bot kaum zu gewinnen** (1,7 % und 0 %). "Kurzer Atem" ist zu hart oder gehört weiter nach hinten.
- **Normale Kämpfe sind kurz** (3,3 Runden). Die Aufgaben der Angreifer wirken in so kurzen Kämpfen wenig.
- **Familien liegen 15 Punkte auseinander** (Schmiede 48 %, Jäger 33 %, je 60 Läufe).
- **Abschnitt 1 läuft noch über das Stellrad** (dieselben Wölfe mit Leben ×1,5 und Angriff +3). Dort stehen keine eigenen Angreifer.
- **Neue Angreifer haben keine eigenen Bilder** und leihen sich vorhandene.
- **Der Auftraggeber spielt besser als der starke Bot.** Ob 35 % für den Bot für ihn "verlieren können" heißt, zeigt erst die nächste Probe.
- Variante B und D sind gemessen, C nur als Teil der gewählten Lösung. Kraft 4 und Hand 6 sind gegen Kraft 3 und Hand 5 nur an den Karten je Runde gemessen, nicht an den Siegquoten.
- Ob das Spaß macht, entscheidet nur der spielende Mensch.

## 6 · Runde 3b: nach der unabhängigen Prüfung

19.12.2026, nachts · Anlass: `docs/pruefung/BEFUNDE_1912_RUNDE3.md`. Der Prüfer hat drei Handläufe im ersten Versuch gewonnen. Schichtwechsel und Runden tragen, aber es war zu leicht, und es gab Fehler und Schlupflöcher. Dieser Abschnitt hält fest, was geändert wurde. Zahlen stehen im Bericht des Kern-Agenten und in `spiel/API.md`, Abschnitt "Änderungen Runde 3b".

**Der Maßstab war falsch.** Der starke Bot aus Runde 3 gewann auf dem geprüften Stand 35 bis 38 %, der Prüfer drei von drei. Ursache war vor allem die Wertung: Der Bot scheute Wunden viel stärker, als sie im Lauf kosten, und suchte zu flach für Ablösen-Ketten. Mit nüchterner Wundenwertung, tieferer Suche (Breite 6, Tiefe 7), bevorzugtem Wachturm und der Wahl der stärksten Anführer gewinnt derselbe Bot auf dem geprüften Stand 81,7 % (60 Läufe). Damit ist er dem Prüfer vergleichbar, und die Grundstufe wurde an ihm neu geeicht.

**Regeln, die sich geändert haben**

- **Phasenwechsel:** Die neue Gestalt handelt ohne Pause mit ihrer ersten Absicht. Die Ansicht zeigt diese Absicht schon vorher an der alten Gestalt. Ein Wechsel im eigenen Zug schenkt keine Runde mehr. Brand und Markierung bleiben.
- **Schleifen:** Jede Karte tritt höchstens einmal je Runde an (danach erschöpft). Jede Fähigkeit löst höchstens dreimal je Runde aus. Rückzug löst keine Abtritts-Wirkung aus. Keine Karte vermehrt Kraft in derselben Runde.
- **Gleichzeitige Abtritte** (Feierabend, Rundenende) zählen für alle, die vorher standen, unabhängig von der Bahn.
- **Tod:** Stirbt ein Mensch, verliert das Dorf dauerhaft 3 Höchstleben. Verwundete sind damit keine Wegwerfblocker mehr.
- **Hunger:** Jede fehlende Portion kostet immer 2 Dorfleben, zusätzlich zur Verwundung.
- **Rundenende:** erst abwerfen, dann Abtritte. Was ein Abtritt zieht, liegt in der nächsten Hand.
- **Trommeln:** Wer getrommelt wurde, zählt in derselben Runde nicht noch selbst.
- **Wachturm** wirkt nur noch auf Nachrückende. **Markierung** ist bei 6 gedeckelt. **Übungsplatz** gilt einmal je Kampf.
- **Weg:** Auf keinem Pfad kommt eine Begegnung oder ein harter Gegner zweimal vor. Mindestens acht Begegnungen je Abschnitt.
- **Grundarten wachsen mit:** Wolf, Plünderer, Wilderer, Brandstifter und Trommler sind in jedem späteren Abschnitt mindestens so stark wie im früheren.

**Familien geschärft**

- Die Beute bevorzugt die Familie des Stapels (sechsfach) und schon gesammelte Familien (dreifach). Häuser, die nur einer Familie nützen, kommen nur, wenn der Stapel sie hat.
- Karten, die in jedem Stapel gut waren, zählen jetzt ihre Familie: Oswin (+1 Angriff je anderem Bauern), Yrsa und Bolko (je anderem Raufbold), Kuno (Dornen je anderem Schmied). Ilse markiert, worauf sie schießt.
- Berta trifft weiter bei jedem Abtritt, ist aber durch die Obergrenze je Runde und die Erschöpfung begrenzt.

**Stufen neu:** 1 Verstärkung, 2 Magere Zeit (1 Essen weniger), 3 Keine Ruhe, 4 Morsche Palisade (5 Höchstleben weniger). "Kurzer Atem" entfällt, weil er für den Bot nicht zu gewinnen war.

