# Übergabe an Claude · Handvoll · 16.12.2026

**Dein nächster Auftrag ist die vergleichende Simulation von Frühling und Winter.** Finde heraus, wann ein anderes Dorf tatsächlich andere Entscheidungen trifft, ob ein Plan fast immer gewinnt und welche der zehn Wintergebäude ihren Platz verdienen. Arbeite selbstständig bis zur ausgewerteten, reproduzierbaren Probe. Die nächste Ausgabe an Eddi soll eine begründete Designentscheidung enthalten.

## Einstieg ohne Kontextverlust

Repository [fued1011/handvoll](https://github.com/fued1011/handvoll). Alle neuen Entwürfe liegen auf **`entwurf/handvoll-tagesraetsel`**, letzter Fachstand `8aa4f57`. Der spielbare Godot-Stand auf `main` war bei Übergabe `546417e`. Die Zweige sind auseinandergegangen. Auf dem Entwurfszweig fehlt ein Commit von main mit Korrekturen am Spiel. Für den Istzustand den neuesten Hauptzweig lesen. Für die Simulation die Regeln der Papierkapitel verwenden. Bei späterer Godot-Arbeit von aktuellem main ausgehen und die Entwurfsarbeit erhalten. Kein blindes Überschreiben der unterschiedlichen STAND-Dateien.

```bash
git fetch origin
git status --short --branch
git log -1 --oneline origin/main
git log -1 --oneline origin/entwurf/handvoll-tagesraetsel
git diff --stat origin/main...origin/entwurf/handvoll-tagesraetsel
```

Falls der aktuelle Arbeitsbaum von jemand anderem genutzt wird, für die Probe einen separaten Worktree vom aktuellen Entwurfszweig anlegen. Prüfe neuere Commits vor dem Schreiben. Lies AGENTS.md, [Leitblatt](LEITBLATT.md), [Stand](STAND.md) und [Stufen](STUFEN.md). Dann genügen zum Einstieg diese drei Dokumente in dieser Reihenfolge.

1. [Gesamtkonzept](GESAMTKONZEPT.md) bündelt 14 Entwurfsrunden. Abschnitt 7 verweist auf die Originale. Historische Varianten sind keine gleichzeitig gültigen Regeln.
2. [Kapitel](KAPITEL.md) enthält die für diesen Test maßgeblichen Tageswerte, Kartentexte, Entscheidungen und Abendfolgen.
3. [Auflösung](KAPITEL_AUFLOESUNG.md) beschreibt zwei bekannte erfolgreiche Wege. Mit `python3 docs/kapitel.py` reproduzieren. Das Skript spielt nur die angegebenen Züge nach. Es ist kein allgemeiner Simulator.

## Was Eddi erreichen will

Ein Roguelike-Deckbuilder, in dem das Dorf der eigene Stapel ist. Menschen auf Aufgaben verteilen, Kombinationen entdecken und die Folgen über viele Hände spüren. Die Siedlung gibt den Entscheidungen Gewicht. Zusätzliche Verwaltung muss eine Kartenentscheidung verändern. Eddi priorisiert die strategische Tiefe und Abwechslung. Die Orientierung an Slay the Spire betrifft vor allem die Entwicklung eines Builds, stark unterschiedliche Gegner und die Freude an neuen Entdeckungen.

- Rund 90 Minuten für das erste abgeschlossene Anfängerjahr. Vier Kapitel. 24 Begegnungen, acht Halte und rund 56 Hände sind Rechenannahmen. Keine Mindestdauer für Niederlagen oder übermächtige Läufe.
- Viele Häuser ohne starre Dreiergrenze. Zehn bis vierzehn aktive Gebäude sind eine Testspanne. Menschen und Gebäude können selten sein. Auch einfache Leute sollen im Winter die richtige Wahl sein.
- Anspruchsvolle Situationen und gelegentliche Durchmärsche gehören zusammen. Eine verdiente starke Kette darf den Tisch abräumen. Vermeide pauschale Kombolimits, zähe Zusatzwellen und automatische Verstärkung als Antwort auf jeden guten Fund.
- Eddi empfand frühere Runs ab der zweiten bis dritten Partie als zu ähnlich. Keine weitere unveränderte Spielprobe an ihn zurückgeben. Kurz auf Deutsch berichten, konkret benennen, was sich am Spieltisch ändert. Eine Simulation kann Spielspaß nicht nachweisen.

## Was bereits belegt ist

Die Entwürfe wurden dokumentiert und mit isolierten Python-Modellen untersucht. Keine dieser neuen Regeln ist damit als Godot-Funktion umgesetzt oder menschlich abgenommen. Die beiden Kapitel sind getrennte Papierstände mit jeweils acht Händen, sechs Begegnungen und zwei Halten. Der Winter ist kein aus dem Frühling hochgerechneter Spielstand. Sommer und Herbst sind im Jahresplan beschrieben, noch nicht in derselben Tiefe durchgespielt.

- [Zwei verbundene Hände](PROBE_ZWEI_TAGE.md) zeigen, dass der Mensch, der einen Bau verdient, beim nächsten Ziehen fehlen kann. Ein leichterer Erwerb der Gerberei änderte Falks Ergebnis kaum. Feuer und Verfügbarkeit getrennt betrachten.
- [Bauweisen](ENTWURF_BAUWEISEN.md) und [Tanzboden](ENTWURF_TANZBODEN.md) liefern gezielte Vergleichsfälle. Der Dorfplatz war zu universell. Der Tanzboden ermöglicht acht Einsätze mit fünf Menschen. Die Kapitelprobe nutzt die Festvariante einmal pro Kapitel. Senta tauscht einmal am Tag offene Restwerte. In einem zweiten Winterrätsel schlägt die gewöhnliche Tagelöhnerin beide besonderen Alternativen.
- Beide Referenzwege starten mit einem Essen. Nach den Mahlzeiten an Tag 4 und 7 bleiben im Frühling 3 und 3, im Winter 0 und 2. Endvorräte 4 und 7. Winter nutzt Küche, Topf und Tanzboden. Das beweist weder, dass die sieben weiteren Gebäude überflüssig sind, noch dass alle gebraucht werden.
- Kleine Tische aus Runde 12 waren ohne Gebäude bei 5 Menschen und 4 Handlungen zu 22,5 % vollständig lösbar, bei 7 und 6 zu 89,6 %. Kein Schwierigkeitswert des echten Winters. Für beide Papierkapitel zuerst bei 5 und 4 bleiben.
- Im Modell mit 60 Namen sahen 76,5 % der zehnten vollständigen Jahre keinen neuen Namen. Langfristige Entdeckung braucht neue Rollen vertrauter Menschen. Die 60 sind keine Bestandszahl.

## Nächste Einheit · So würde ich den Vergleich aufziehen

1. **Regeln absichern.** Ein eigenständiges, deterministisches Modell neben den bisherigen Proben anlegen. Die Referenzwege als Regression übernehmen. Teste auch Wunden, Tod, Feuer, Hunger, Erwerb und Tausch, Fristen, die Reihenfolge der Hausfähigkeiten sowie kostenlose Einsätze bei null Handlungen. Kein Haus darf eine Person doppelt auf die Hand legen. Verbleibende Unklarheiten im Versuchsbericht mit der gewählten Auslegung protokollieren.
2. **Kartenglück trennen.** Erst die offene Reihenfolge reproduzieren. Dann die Ablage erst bei leerem Stapel mischen. Die in den Kapiteln vorgegebene Startreihenfolge und eine zusätzlich gemischte Starthand als getrennte Varianten ausweisen. Benutze gepaarte Zufallsstarts und trenne Zufallsströme für Ziehung und Entscheidungen. Bots dürfen keine verdeckten Folgekarten kennen. Eine Suche mit vollständiger Voraussicht nur als separat bezeichnete Obergrenze.
3. **Verschiedene Dörfer und Pläne.** Die erlaubten Gründungen, Zuzüge, Wege und Winterumstellungen variieren. Vergleiche zum Beispiel Versorgung zuerst, Baugewinn zuerst und Schonung für morgen. Jede Strategie muss echte Zielkonflikte anders lösen. Ergebnisse getrennt je Kapitel und Strategie zeigen. Gleiche Handlungsbudgets und vergleichbare Suchkosten einhalten.
4. **Gebäudewirkung messen.** Im Winter mit allen zehn Häusern, ohne Häuser, mit den drei Referenzhäusern und jeweils ohne genau einen Bau vergleichen. Für Küche und Topf zusätzlich beide gemeinsam weglassen. Bei gleichem Start neu planen lassen. Pro Bau ausweisen, wie oft er möglich war, wie oft er genutzt wurde und ob seine Entfernung eine Wahl oder ein Ergebnis verändert. Prüfe erst, ob ein Auslöser im Kapitel überhaupt vorkommt. Ein im Referenzweg ungenutzter Brunnen kann beispielsweise nach einer Verletzung entscheidend sein.
5. **Auswertung.** Überleben, Ortsgewinne, freiwillige Rettungen, Wunden, Essensmangel, Todesfälle, Feuerwahl, tatsächliche Ketten und routeabhängige Anwerbung getrennt erfassen. Bei fast identischen Siegquoten prüfen, ob Verlust und Verzicht überhaupt möglich sind. Keine Gesamtnote, die heimlich das Abräumen jedes Tisches belohnt. Erst kleine Testserie, anschließend genügend gepaarte Läufe für stabile Aussagen. Stichprobengröße, Unsicherheit und Grenzen nennen.
6. **Entscheidung treffen.** Zeige mindestens zwei konkrete Verläufe, bei denen ein anderer Plan oder ein anderes Haus die Wahl kippt, sofern vorhanden. Falls keiner auftaucht, das offen festhalten. Je problematischem Bau zwischen ungeeigneter Teststrecke, schwacher Fähigkeit und fehlender Botkompetenz unterscheiden. Die wichtigste vermutete Ursache mit einer isolierten Gegenprobe testen. Keine breite Zahlenkorrektur auf Basis einer einzigen Botstrategie.

## Abgabe

Reproduzierbares Skript mit Tests, kurzer Bericht mit Tabellen und nachspielbaren Beispielen, aktualisierte docs/STAND.md. Änderungen auf dem Entwurfszweig sichern, Commit und Prüfergebnisse nennen. Diese Übergabe betrifft Design und Simulation. Kein vorzeitiger Umbau des Hauptspiels. Bei späteren Regeländerungen die Freigabe und unabhängige Prüfung nach den Projektregeln beachten.

**Nächste Entscheidung für Eddi** · Was behalten wir, was braucht eine andere Begegnung, was lassen wir weg? Anschließend kann die erste zusammenhängende Godot-Fassung geplant werden. Falls die Kernentscheidung um das Feuer noch nicht trägt, dort ansetzen, bevor Sommer und Herbst mit mehr Karten gefüllt werden.
