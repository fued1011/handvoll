# Plan · Die erste zusammenhängende Godot-Fassung

17.12.2026 · Grundlage: Regelstand aus [KAPITEL.md](KAPITEL.md), [KAPITEL_SOMMER_HERBST.md](KAPITEL_SOMMER_HERBST.md) und [ENTWURF_GRUENDUNG.md](ENTWURF_GRUENDUNG.md) · Rechenmodell in [kapitelsim/](kapitelsim/LIESMICH.md)

Ein Plan, noch nichts gebaut. Er braucht an vier Stellen eine Entscheidung des Auftraggebers (Abschnitt 8).

## 1 · Was gebaut wird

**Ein ganzes Jahr nach dem neuen Regelwerk, spielbar von der Gründung bis zum letzten Winterabend:** vier Kapitel mit je acht Tagen, Halte, Wegwahl, drei Märkte, acht Menschentypen, neunzehn Bauten, Ende und Neustart. Ziel ist Stufe 3 aus [STUFEN.md](STUFEN.md) ("ein ganzer Lauf"), mit dem Rechenmodell als Messlatte.

**Was es nicht wird:** kein Zielqualitäts-Ausschnitt (das ist Stufe 4), keine Meta-Progression, keine neuen Inhalte über den heutigen Regelstand hinaus.

## 2 · Was vom bestehenden Spiel bleibt

Das Spiel auf `main` (24 Tage, Lagen, Werkstatt, Kerben) hat andere Regeln. Bestandsaufnahme:

| Teil | Zeilen | Urteil |
|---|---:|---|
| Regeln (`game/core/rules.gd`, `play.gd`, `evening.gd`) | 863 | **neu schreiben.** Fester Tisch mit vier Zielen, Restwerte, genaue Treffer, Häuser, Mahlzeiten an Abend 4 und 7, Hälfte-Regel, Kapitel und Märkte haben dort keine Entsprechung |
| Bots (`bots.gd`) und Messlauf (`sim.gd`) | 331 | neu, einfacher: Das C-Modell bleibt der starke Sucher, in Godot genügt ein schlichter Bot für Hänger- und Klicktests |
| Tests (`tests.gd`) | 498 | neu, aus dem Modell abgeleitet (Abschnitt 3) |
| Karten für Menschen (`person_card.gd`) mit zwei Werten | 134 | **bleibt**, kleine Anpassung (Wunde, Band, Feuerplatz) |
| Aussehen und Rückmeldung (`theme.gd`, `sfx.gd`) | 311 | **bleibt** |
| Auswahlfenster (`overlay.gd`), Titel, Ergebnis (`title.gd`, `main.gd`) | 402 | **bleibt** im Gerüst, neue Inhalte |
| Tisch, Ablauf, Kopfleiste, Seitenleiste (`table.gd`, `flow.gd`, `hud.gd`, `side.gd`, `lage_card.gd`) | 1 298 | **Umbau.** Vier feste Ziele statt freier Lagen, Häuserleiste, Feuerplatz, Vorschau auf morgen |
| Aufzeichnung der Proben (`probe.gd`, `probe_senden.sh`, `auswertung.py`) | – | **bleibt**, neue Ereignisse |
| Fotolauf mit echten Klicks (`fotolauf.gd`) | 339 | **bleibt** als Gerüst, neue Stationen |
| Bilder | 18 Menschen, 17 Lagen | Hedda, Ilse, Ottilie, Kuno, Falk, Knecht, Tagelöhnerin sind da. **Senta fehlt.** Von den Lagenbildern passen etwa zwölf zu neuen Orten |

Das alte Spiel bleibt in der Git-Geschichte und bekommt eine Marke, bevor der neue Kern es ersetzt.

## 3 · Das Rechenmodell als Messlatte

Das Modell rechnet den Regelstand, hat 189 Prüfungen und wurde unabhängig gegen die Spielblätter gelesen. Der Godot-Kern muss dasselbe rechnen. Zwei Mittel:

1. **Goldene Läufe.** Das Modell schreibt ganze Jahre als Datei heraus: Zustand am Morgen, jede Aktion, Zustand am Abend. Der Godot-Kern spielt dieselben Aktionen nach und muss Tag für Tag denselben Zustand haben. Das prüft Tausende Regelanwendungen, ohne dass jemand Erwartungswerte von Hand schreibt.
2. **Inhalte als Daten, einmal geschrieben.** Menschen, Bauten und Tischzeilen stehen als JSON in `game/content/`. Das Modell bekommt dieselben Zahlen aus einer erzeugten Kopfdatei, damit es keine zwei Wahrheiten gibt.

Für die Regeln der Orte (Löhne, Folgen, Fristen) braucht es ein kleines Vokabular statt eigenem Code je Ort: rund fünfzehn Wirkungen wie "gibt Haus", "gibt Essen", "morgen kostet B zwei mehr", "Frist nach zwei Einsätzen", "eine Wunde". Das verlangt Regel 7 und ist der heikelste Teil des Kerns.

## 4 · Einheiten

Je Einheit eine Sitzung, am Ende ein Commit und ein aktueller Stand. Die Reihenfolge ist so gewählt, dass zuerst steht, was sich automatisch prüfen lässt.

| Nr. | Einheit | Fertig, wenn |
|---|---|---|
| 0 | **Stufentor.** Leitblatt und Stufen auf den neuen Entwurf bringen, Umfang festlegen, Entwurfszweig nach `main`, altes Spiel markieren | Auftraggeber hat das Leitblatt bestätigt |
| 1 | **Daten und goldene Läufe.** Inhalte als JSON, Wirkungsvokabular, Modell schreibt Läufe heraus | Modell liest die JSON-Zahlen, seine 189 Prüfungen bleiben grün, hundert goldene Jahre liegen vor |
| 2 | **Kern: der Tag.** Ziehen, Einsätze, Werte, genaue Treffer, Rückkehr, Tageswirkungen der Häuser | alle goldenen Tage stimmen bis zum Abend |
| 3 | **Kern: Abend und Jahr.** Wunden, Feuer, Mahlzeit, Unterhalt, Niederlage, Halte, Wege, Markt, Kapitelwechsel | alle goldenen Jahre stimmen vollständig, ein schlichter Bot spielt 200 Jahre ohne Hänger |
| 4 | **Tisch.** Vier Ziele mit Restwert und Folge, Hand, Feuerplatz, Vorschau auf morgen, Abend sichtbar abgerechnet. Frühling spielbar | Fotolauf mit echten Klicks durch den Frühling, Bilder angesehen |
| 5 | **Jahr am Bildschirm.** Gründung, Halte, Wegwahl, Markt, Kapitelwechsel, Ende, Neustart, Aufzeichnung | Fotolauf durch ein ganzes Jahr, jede Auswahl einmal mit echtem Klick bedient |
| 6 | **Häuser und Rückmeldung.** Häuserleiste, Hausaktionen am Tisch (Küche, Fährhaus, Gerberei, Fest), Effekte für Ketten und genaue Treffer, Einstieg durch Tun | ein Agent ohne Vorwissen findet die erste Handlung, jede Hauswirkung ist am Tisch ablesbar |
| 7 | **Bilder und Abnahme.** Neue Bilder einbauen, Darstellungsboden, unabhängiger Prüfer nach Prüfliste | Prüfer setzt "bestanden", erst dann geht die Fassung an den Auftraggeber |

Einheit 4 bis 6 sind nach meiner Erfahrung aus der ersten Fassung die, die sich teilen können. Realistisch sind acht bis zehn Sitzungen.

## 5 · Bilder

Der Darstellungsboden verbietet Platzhalter. Was fehlt:

| | vorhanden | fehlt |
|---|---:|---:|
| Menschen | 7 von 8 | Senta |
| Orte (mehrtägige Begegnungen teilen sich ein Bild) | etwa 12 von 27 | etwa 15 |
| Bauten | 0 von 19 | 19 |

Vorschlag, um die Menge klein zu halten: Bauten bekommen kein gemaltes Bild, sondern ein Zeichen im Stil der Wertmarken, gezeichnet im Spiel. Dann bleiben Senta und etwa fünfzehn Orte als Bildaufträge. Die Aufträge schreibe ich in Einheit 1 nach `BILDAUFTRAEGE.md`, damit sie bis Einheit 7 fertig sein können.

## 6 · Offene Regelpunkte

Fünf Punkte aus der Gründungsrunde müssen vor Einheit 1 entschieden oder bewusst mitgenommen werden, weil danach die Daten feststehen:

| Punkt | Vorschlag |
|---|---|
| Senta schließt Ziele durch Wegschieben | vor Einheit 1 klären, eigene kleine Runde am Modell |
| Ottilie (62 %) | eigene kleine Runde, neue Fähigkeit |
| Scheune (61 %) | als Zahl nachstellen oder durch einen anderen Hof ersetzen |
| Waldweg im Winter | Gefahr 8 auf 10, eine Zahl |
| Zahlenbauten zu stark | herunterstellen, je eine Zahl |

Alle fünf lassen sich in einer Sitzung am Modell klären.

## 7 · Risiken

| Risiko | Warum es zählt | Gegenmittel |
|---|---|---|
| **Kein Mensch hat das neue Regelwerk je gespielt.** Alles Wissen stammt von einem Bot mit einem Tag Voraussicht | Das alte Spiel war nach Bot-Zahlen in Ordnung und am Tisch zu leicht und eintönig | früher kurzer Blick des Auftraggebers auf den Frühling (Abschnitt 8, Frage 1) |
| Lesbarkeit: vier Ziele, Folgen, Fristen, bis zu acht Häuser, Feuer, Felle | Die Säule "alles am Tisch ablesbar" ist bei dieser Regelmenge gefährdet | Einheit 4 beginnt mit einem stehenden Bild vom Tisch, bevor Code entsteht |
| Wirkungsvokabular reicht nicht für alle 32 Tage | dann entsteht doch Sondercode je Ort | in Einheit 1 jeden Tag einmal in Daten ausdrücken, bevor der Kern gebaut wird |
| Umfang | 59 Inhalte statt der 40 aus den Stufen, 32 statt 24 Tage, 90 statt 45 bis 60 Minuten | am Stufentor festlegen und danach nichts mehr hinzunehmen |
| Bilder | etwa 16 neue Aufträge | Bauten als Zeichen, Aufträge früh schreiben |
| Der Bot im Modell ist nicht der Spieler | Schwierigkeit und Hauswerte können am Tisch anders liegen | Aufzeichnung der ersten Läufe auswerten, Zahlen danach stellen |

## 8 · Vier Entscheidungen

1. **Ein früher Blick auf den Frühling?** Nach Einheit 4 gäbe es acht Tage in ordentlichem Aussehen, etwa zehn bis fünfzehn Minuten. Das wäre die billigste Stelle, um zu merken, ob sich der neue Tag am Tisch gut anfühlt. Dagegen spricht dein Wunsch, nichts Halbfertiges zu testen. **Meine Empfehlung: ja, einmal, kurz.** Es ist ein anderes Spiel als das, was du kennst, und sieben weitere Einheiten auf einem ungespielten Kern sind das größte Risiko im Plan.
2. **Umfang.** Gilt das Jahr mit 32 Tagen, acht Menschentypen und neunzehn Bauten als Rahmen der ersten Fassung, auch wenn die Stufen 40 Inhalte nennen? **Empfehlung: ja**, mit der Regel, dass bis zur Abnahme nichts dazukommt.
3. **Bilder.** Bauten als gezeichnete Zeichen statt gemalter Bilder, dazu Senta und etwa fünfzehn Orte als Aufträge an dich? **Empfehlung: ja.**
4. **Die fünf offenen Regelpunkte zuerst?** **Empfehlung: ja**, eine Sitzung am Modell vor Einheit 1.

## 9 · Nächster Schritt

Nach deinen Antworten: die fünf Regelpunkte am Modell klären, dann Einheit 0 (Leitblatt zur Bestätigung vorlegen).
