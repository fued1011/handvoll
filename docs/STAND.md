# Stand

Diese Datei wird überschrieben, nicht verlängert. Die Geschichte steht in den Dokumenten `ENTWURF_*.md` und in der Git-Geschichte.

## Wo wir stehen (19.12.2026, abends)

- **Neubau in `spiel/`**, komplett neu, nur die Kernidee ist geblieben ("jede Karte ist ein Mensch deines Dorfes"). Auftrag: `docs/ENTWURF_NEU.md`. Zweite Regelrunde nach unabhängiger Prüfung: `docs/ENTWURF_NEU_RUNDE2.md`.
- **Das Spiel:** Drei Bahnen vor dem Dorf. Menschenkarten werden zu Einheiten mit Angriff und Leben, Befehle wirken einmal. Angreifer zeigen Zähler und Absicht, bei Rundenende schlagen erst die eigenen Leute, dann die Angreifer. Wer fällt, ist für den Lauf verwundet, beim zweiten Mal tot. Weg mit 14 Reihen und Abzweigungen, nach jedem Kampf Essen, eine Karte aus drei, Mahlzeit. Harte Gegner, Hauptgegner in drei Gestalten.
- **Alles unter `game/` ist Archiv** der verworfenen Fassungen.

## Probe vom 19.12.2026, 19:14 (Aufzeichnung `proben/lauf_2026-12-19T19-14-26.jsonl`)

- **Urteil des Auftraggebers:** "Richtung gefällt mir, aber ist noch nicht gut genug." Auf Nachfrage alle vier: zu leicht, Runden zu flach, Karten zu ähnlich, Aussehen und Gefühl. Bleiben soll: Leute als Karten.
- **Beobachtung aus der Aufzeichnung:** erster Lauf gewonnen in 16,4 Minuten, 42 Runden, 8 Kämpfe. Dorfleben nie unter 20, bis Reihe 9 kein Verwundeter, erster harter Gegner 8 Dorfschaden und niemand gefallen. 6 von 7 Beutewahlen ein Mensch, nie Hunger. Viele Runden nach 1 bis 2 Sekunden beendet.
- **Vermutete Ursache:** (1) Die Schwierigkeit ist an Bots geeicht, die schlechter spielen als ein Mensch (voraus 47 %). (2) Menschen stehen dauerhaft und schlagen von selbst; stehen drei, gibt es kaum noch Züge mit Gewicht. (3) Die Menschen unterscheiden sich fast nur in Zahlen, es gibt keine Familien, die zusammenwirken, also keinen Grund, eine Karte abzulehnen. (4) Acht Gegner sind Wappen, Bewegung und Ton sind nur ohne echten Bildschirm entstanden.
- **Woran die Behebung erkannt wird:** Der Auftraggeber verliert einen der ersten Läufe. In der Aufzeichnung dauert eine Runde im Mittel deutlich länger als heute und enthält mehr gespielte Karten. Bei der Beute nimmt er nicht fast immer den Menschen. Sein Urteil zu Aussehen und Gefühl.
- **Nächster Schritt:** Entwurfsrunde `docs/ENTWURF_NEU_RUNDE3.md` (Regel 13), Vorschlag an den Auftraggeber liegt vor, Bau nach Zusage.

## Rückmeldung, Ursache, Erkennung (Regel 9)

- **Beobachtung (Auftraggeber, 19.12. mittags):** fühlt sich nicht wie ein Deckbuilder und nicht wie ein Roguelike an, keine Spannung, keine Schwierigkeit, man merkt nicht, dass ein Angriff kommt, sieht aus wie vorher.
- **Vermutete Ursache:** Alle Fassungen davor waren Zuteilungsrätsel ohne das Gerüst des Genres (sichtbar handelnder Gegner, Stapel, der sich nach jedem Kampf ändert, Weg mit Wahl, Kämpfe, die man verlieren kann), und sie standen alle auf demselben Tisch.
- **Woran die Behebung erkannt wird:** Der Angriff ist ohne Erklärung zu sehen. Der Stapel ändert sich nach jedem Kampf und zählt. Der erste harte Gegner kann den Lauf beenden. Der Auftraggeber verliert und will noch einmal. Die ersten drei sind unten belegt, das vierte entscheidet nur er.

## Belege

- `spiel/tools/check.sh` (200 Läufe): `TESTS OK 1020/1020`, `SIM OK laeufe=200 bots=7`, `PRUEFUNG BESTANDEN` (Lauf des Kern-Agenten nach dem letzten Zahlendurchgang).
- Bots: zufall 0,0 %, faust 26,0 %, voraus 47,0 %. Am ersten harten Gegner verliert faust 17,5 % und voraus 11,0 % der Läufe, im Mittel 1,4 bis 2,0 Verwundete dort.
- Der Stapel zählt: "keine Beutekarte, kein Zuzug" gewinnt 5 % (vor der zweiten Runde 46 %). "Nie Menschen nehmen" 29 % gegen 48 % der normalen Wahl (vorher 76 % gegen 55 %). Unspielbare Handkarten zu Rundenbeginn rund 6 % (vorher rund 29 %).
- Umfang: rund 8 Kämpfe und 7 Kartenwahlen je Lauf, 37 bis 38 Runden; Dauer geschätzt 20 bis 28 Minuten, nicht gemessen.
- Durchlauf mit echten Mausereignissen gegen die letzten Regeln (eigener Lauf des leitenden Agenten): `KLICKTEST klicks=158 zuege=116 runden=48 fehler=0`, `FOTOS OK 53`, keine Fehlermarke. Geklickt auch Kartenkauf, Hauskauf, Fortschicken, Zuzug mit Kauf, Karte auf besetzte Bahn. Der Sieg darin ist ein Schonlauf und belegt nur den Ablauf. Bilder: `docs/bilder/neu/`.
- **Unabhängige Prüfung** (frischer Kontext, kein Schreibrecht, Commit e765489): Regelkern fehlerfrei, Angriff sichtbar, keine Regelsätze; zehn Muss-Punkte, Liste in `docs/pruefung/BEFUNDE_1912.md`. Alle zehn sind in der zweiten Runde bearbeitet. **Die zweite Runde selbst ist nicht noch einmal unabhängig geprüft.**

## Was offen ist

| Punkt | Stand |
|---|---|
| Bauweisen | Breit 35,5 %, Opfer 26,5 %, Stark 17,0 %, Mauer 16,0 % bei 26 % des Faustregel-Bots. Mauer und Stark sind zu schwach |
| Menschen sammeln | 41 % gegen 48 % der normalen Wahl, also noch leicht im Nachteil |
| Verzögerungskarten | gezieltes Sammeln bringt nichts mehr (49 % gegen 48 %); das Maß "Läufe mit zwei solchen Karten" ist bei der Stichprobe nicht belastbar |
| Späte Abschnitte | dieselben Angreifer mit mehr Leben und Angriff. Eigene Angreifer wären sauberer |
| Die Bahn bedeutet wenig | eigene Leute schlagen schräg, eine leere Bahn ist oft richtig. Nicht angefasst |
| Gegnerbilder | acht Arten sind Wappen statt Figuren. Aufträge in `docs/BILDAUFTRAEGE.md` |
| Echter Bildschirm | Ton, Bildrate, Hinweis-Verzögerung nur unter xvfb gesehen |
| Dateigrößen | `core/kampf_regeln.gd` 392 Zeilen, `tools/fotolauf.gd` 577 Zeilen |
| `docs/ENTWURF_NEU_RUNDE2.md` | nennt die Zahlen vor dem letzten Durchgang (Raubritter 22 Leben, Abschnitt 3 ×2,8). Es gelten die Daten in `spiel/content` und die Zahlen oben |
| `docs/LEITBLATT.md`, `docs/STUFEN.md` | beschreiben noch den Tagesentwurf. Neu schreiben, wenn der Auftraggeber die Grundform bestätigt |
| Browser-Fassung für den Arbeitslaptop | offen, Wahl des Hostings steht aus |

## Nächster Schritt

Der Auftraggeber spielt einen Lauf (`git pull`, `./spielen.sh`) und schickt die Aufzeichnung (`./probe_senden.sh`). Danach: erst die Aufzeichnung lesen, dann sein Urteil zu den vier Erkennungsmerkmalen.
