# Prüfliste für den unabhängigen Prüfer

Du prüfst in frischem Kontext und ohne Schreibrecht am Code. Du weißt nicht, wer gebaut hat. Dein Auftrag ist, Mängel zu finden, nicht zu loben. Jedes Urteil braucht einen Beleg: Protokollzeile, Bildpfad oder Stelle im Dokument. Ohne Beleg zählt ein Punkt als nicht bestanden.

Du urteilst nie, ob etwas Spaß macht oder gut aussieht. Das entscheidet der spielende Mensch. Dein stärkstes Urteil lautet "strukturell tragfähig, noch unbewiesen".

## A. Abgabeprüfung vor jeder Übergabe an den Auftraggeber

- [ ] Protokoll des Laufs enthält keine Fehlermarken und die erwartete Erfolgsmarke. Zahl der Prüfungen stimmt.
- [ ] Der Stand startet und lässt sich vom ersten Bildschirm bis zum Ende der vorgesehenen Probe durchspielen.
- [ ] Bildschirmfotos aller Bildschirme liegen vor und wurden einzeln angesehen.
- [ ] Kein Debug-Text, kein grauer Kasten, keine Standardschrift der Engine, kein stilfremder Platzhalter.
- [ ] Texte sind lesbar: ausreichender Kontrast, nichts abgeschnitten, nichts überlappt. Karten sind in Handgröße lesbar.
- [ ] Ein Neuling erkennt in den ersten zehn Sekunden, was er als Erstes tun kann.
- [ ] Jede Handlung des Spielers bekommt eine sichtbare und hörbare Antwort.
- [ ] Der Zustand ist ablesbar: Vorrat, Esser im Stapel, Tage bis zur Wochenabrechnung, angekündigte Gefahr mit Stärke, Summe je Ort, Wunden.
- [ ] Vor dem Beenden des Tages ist sichtbar, was der Abend bringt: reicht die Wache, wer wird verwundet, wie viel Essen kommt.
- [ ] Jede Eigenheit ist auf der Karte erklärt und zeigt ihre Wirkung, wenn sie greift.
- [ ] Die Probe prüft genau eine Frage, und diese Frage steht im Übergabetext.

## B. Entwurfsprüfung

Faustregeln mit bekannten Ausnahmen. Ein Verstoß ist erlaubt, wenn der Entwurf benennt, was der Kern dafür bekommt. Ein Verstoß ohne benannten Nutzen ist ein Mangel.

1. **Kern in einem Satz.** Passt der Entwurf zum Kernsatz im Leitblatt?
2. **Jedes System hat einen Abnehmer.** Braucht ein anderes System das Ergebnis?
3. **Wenige Verben.** Lässt sich die Kernhandlung in ein bis zwei Sätzen erklären?
4. **Entscheidungen tragen.** Gibt es mindestens zwei brauchbare Optionen, hängt die beste von der Lage ab, wirkt sie nach, ist sie überlegbar aber nicht ausrechenbar, wird die Folge gezeigt?
5. **Kein Erzwingen.** Kann der Spieler jeden Lauf dieselbe Bauweise durchziehen? Dann Mangel.
6. **Eigenheiten verstärken einander.** Verändert die Mehrheit der Inhalte den Wert anderer Inhalte?
7. **Lesbare Folgen.** Sieht der Spieler, warum etwas geschah?
8. **Zufall stellt die Frage, er fällt nicht das Urteil.** Kommt das Glück (die gezogene Hand) vor der Entscheidung, und gibt es bei schlechter Hand noch eine vertretbare Wahl?
9. **Steigender Druck mit Ausweg.** Gibt es eine wachsende Gefahr und einen Weg aus schlechter Lage?
10. **Übermacht in Grenzen.** Sind spielsprengende Bauweisen möglich, aber selten und verdient?
11. **Scheitern ist billig.** Neustart schnell, und der Spieler weiß, woran es lag?
12. **Fortschritt verändert das Spielen.** Neue Optionen statt höherer Werte?
13. **Thema erklärt die Regel.** Passt, was die Mechanik belohnt, zu einer Siedlung aus Menschen, die essen, sich verletzen und sterben?
14. **Handlung statt Bonus.** Gibt jede Eigenheit dem Spieler etwas zu tun? (Lehre aus `ERKENNTNISSE.md`)
15. **Spürbar in wenigen Tagen.** Zeigt sich eine Belohnung innerhalb der nächsten zwei bis drei Tage?
16. **Größe kostet.** Ist ein großer Stapel wirklich teurer, und ist ein kleiner wirklich verletzlicher?
17. **Nachweis des Streichens.** Listet der Entwurf, was bewusst weggelassen wurde?
18. **Testplan statt Spaßbehauptung.** Nennt der Entwurf den kleinsten Prototyp, der ihn widerlegt, und was gemessen wird?

## C. Kennzahlen aus Bot-Läufen

Die Zahlen zeigen kaputte und einseitige Spiele an. Sie zeigen nicht, ob das Spiel Freude macht. Wer nur auf sie hin baut, baut ein Spiel für Bots.

| Kennzahl | Zeigt | Startwert |
|---|---|---|
| Siegquote je Bot-Stufe (zufällig, vorsichtig, rechnend) | Ob Entscheidungen den Ausgang bestimmen | Jede stärkere Stufe gewinnt klar öfter |
| Anteil der Tage mit mindestens zwei vertretbaren Verteilungen | Ob das Verteilen lebt | Deutliche Mehrheit |
| Anteil der Niederlagen, die auch der rechnende Bot nicht vermeiden konnte | Ziehpech | Kleine Minderheit |
| Wie oft jeder Inhalt gewählt wird | Tote und zwingende Inhalte | Keiner nahe nie, keiner nahe immer |
| Beteiligung jedes Inhalts an Siegen | Zu starke Inhalte | Ausreißer prüfen, nicht blind ändern |
| Zahl verschiedener siegreicher Bauweisen | Vielfalt | Mindestens drei |
| Stapelgröße siegreicher Läufe | Ob Größe wirklich eine Abwägung ist | Breite Streuung, kein einzelner bester Wert |
| Immer gleiche beste Eröffnung | Gelöstes Spiel | Darf es nicht geben |
| Wo Läufe enden | Schwierigkeitswände | Keine einzelne Stelle mit Häufung |
| Läufe je Messung | Verlässlichkeit | Mindestens 200 je Einstellung, mit Streuung |

## D. Bericht

Der Bericht ist kurz und hat drei Teile: Mängel mit Beleg, nach Schwere geordnet. Was geprüft wurde und was nicht. Urteil: bestanden, bestanden mit Mängeln, durchgefallen.
