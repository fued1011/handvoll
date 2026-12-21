# Stand

Diese Datei wird überschrieben, nicht verlängert. Die Geschichte steht in den Dokumenten `ENTWURF_*.md` und in der Git-Geschichte.

## Wo wir stehen (20.12.2026, nachts)

- **Das Spiel ist `spiel/`**, Stand Runde 3c. Entwurf: `docs/ENTWURF_NEU.md`, `ENTWURF_NEU_RUNDE2.md`, `ENTWURF_NEU_RUNDE3.md`. Alles unter `game/` ist Archiv.
- **Das Spiel:** Drei Bahnen vor dem Dorf. Menschenkarten werden zu Einheiten mit Angriff, Ausdauer und Leben. **Schichtwechsel:** Nach so vielen Runden, wie die Ausdauer sagt, tritt ein Mensch ab und geht auf die Ablage; eine Menschenkarte auf einer besetzten Bahn löst ab. Wirkungen bei Antritt, Abtritt und jede Runde, dazu Erbe für den Nachfolger in der Bahn. **Vier Familien** (Jäger, Schmiede, Bauern, Raufbolde), Beute nach Familie gewichtet. Kraft 4, Hand 6. Eigene Leute schlagen nur gegenüber. Wer fällt, ist verwundet; stirbt ein Verwundeter, verliert das Dorf dauerhaft 3 Höchstleben. Hunger kostet je fehlender Portion eine Wunde und 2 Dorfleben. Weg mit 14 Reihen, harte Gegner, Hauptgegner in drei Gestalten, vier härtere Stufen nach einem Sieg.

## Probe vom 19.12.2026, 19:14 und was daraus wurde (Regel 9)

- **Urteil des Auftraggebers:** "Richtung gefällt mir, aber ist noch nicht gut genug": zu leicht, Runden zu flach, Karten zu ähnlich, Aussehen und Gefühl. Bleiben soll: Leute als Karten. Aufzeichnung `proben/lauf_2026-12-19T19-14-26.jsonl`: erster Lauf gewonnen in 16,4 Minuten, Dorf nie unter 20, 6 von 7 Beutewahlen ein Mensch.
- **Vermutete Ursache:** Schwierigkeit an Bots geeicht, die schlechter spielen als er; Menschen standen dauerhaft und schlugen von selbst; Menschen unterschieden sich fast nur in Zahlen; Gegner als Wappen, Bewegung und Ton ohne echten Bildschirm entstanden.
- **Behebung:** Runde 3 (Schichtwechsel, Familien, neue Angreifer, Stufen, Wucht, Ton), dann zwei Prüfrunden von Hand. Prüfung 1 (Commit 4d71c0d): Prüfer gewinnt alle drei Läufe, Fassung nicht hinausgegeben; Befunde in `docs/pruefung/BEFUNDE_1912_RUNDE3.md`. Runde 3b behebt sie und eicht an einem stärkeren Bot. Prüfung 2 (Commit e8f4fc3): ein Sieg mit Dorf 7 von 27, eine Niederlage in Reihe 11, beide mit Dorf 2 aus dem ersten harten Gegner; fünf Punkte offen. Runde 3c bearbeitet diese fünf. **Runde 3c selbst ist nicht mehr von Hand geprüft.**
- **Woran die Behebung erkannt wird:** Der Auftraggeber verliert einen der ersten Läufe. Eine Runde dauert in der Aufzeichnung deutlich länger als 1 bis 2 Sekunden und enthält mehr gespielte Karten. Bei der Beute nimmt er nicht fast immer den Menschen. Sein Urteil zu Aussehen und Gefühl, zuerst zum Ton, den noch niemand gehört hat.

## Belege

- `spiel/tools/check.sh` (100 Läufe, Lauf des Kern-Agenten nach Runde 3c): `TESTS OK 1382/1382`, `SIM OK laeufe=100 bots=4`, `PRUEFUNG BESTANDEN`.
- Starker Bot (gewinnt auf dem Stand, den der Prüfer dreimal gewann, 81,7 %): Grundstufe 26 % (Ziel war 30 bis 40). Läufe enden: 14 am ersten harten Gegner, 24 in den Reihen 7 bis 11, 36 am Hauptgegner. Dorfleben je Reihe: 30, 30, 28, 27, 25, 17, 20, 18, 17, 15, 17, 14, am Ende 4.
- Kartenwahl (40 Läufe): normale Wahl 25,0 %, jeden Menschen nehmen 27,5 %, nur Befehle 5,0 %.
- Familien (40 Läufe je Anführer): Schmiede 37,5 %, Jäger 35,0 %, Bauern 22,5 %, Raufbolde 17,5 %.
- Zufallslauf des Prüfers (178 Kämpfe, 2054 Züge): Vorschau gleich Ausführung, keine Karte verschwunden oder verdoppelt (Stand 4d71c0d).
- Durchlauf mit echten Mausereignissen gegen den Endstand (eigener Lauf des leitenden Agenten, nach der letzten Bildschirmänderung): `KLICKTEST klicks=163 zuege=175 runden=46 fehler=0`, `FOTOS OK 68`, keine Fehlermarke. Der Sieg darin ist ein Schonlauf und belegt nur den Ablauf. Bildfolgen (`FOLGEN OK 30 fehler=0`) stammen vom Lauf des Bildschirm-Agenten vor der letzten kleinen Änderung. Bilder: `docs/bilder/neu/`.

## Was offen ist

| Punkt | Stand |
|---|---|
| Ton | 38 Geräusche und drei Klangflächen sind erzeugt, aber nie gehört worden. Zwei Schalter oben rechts stellen sie ab |
| Echter Bildschirm | Bildrate, Stillstand beim Aufprall, Hinweise nur unter xvfb und in Bildfolgen gesehen |
| Schwierigkeit | eher zu hart als zu leicht: starker Bot 26 %. Die Stufen 1 bis 4 sind mit den letzten Zahlen nicht neu gemessen |
| Erster harter Gegner | kostet beim Bot noch 4 Verwundete (Ziel 2 bis 3) |
| Familien | Bauern und Raufbolde klar schwächer als Schmiede und Jäger |
| Mahlzeit | "jeden Menschen nehmen" liegt nicht unter der normalen Wahl (bei 40 Läufen nicht belastbar) |
| Gegnerbilder | 17 Arten sind im Code gezeichnete Figuren, einfacher als die gemalten Porträts. Aufträge nach Dringlichkeit in `docs/BILDAUFTRAEGE.md` |
| Bildlieferung 21.12. | 23 Gegner und Tor bereit, Einbindung noch offen. Siehe `docs/BILDAUFTRAEGE.md`. |
| Hinweistafel | verdeckt in der Beute einen Teil der Nachbarkarte; in Zuzug, Händler, Schmiede, Stapelansicht, Anführerwahl, Ende derselbe Code, aber nicht im Bild geprüft |
| Nur mit erfundenem Stand gesehen | Vorschau mit Tod, Mahlzeit-Warnung in Rot, Zermürbung |
| Dateigrößen | `tools/fotolauf.gd` rund 880 Zeilen, `ui/kampf.gd` rund 370 |
| Angreiferdaten | wurden mit einem Skript außerhalb des Projekts erzeugt; gültig ist `spiel/content/angreifer.json` |
| `docs/ENTWURF_NEU_RUNDE3.md` | Tabellen in Abschnitt 4 und 5 sind die von Runde 3, kein Abschnitt zu 3c. Es gelten die Daten und die Zahlen oben |
| `docs/LEITBLATT.md`, `docs/STUFEN.md` | beschreiben noch den Tagesentwurf |
| Browser-Fassung für den Arbeitslaptop | offen |

## Nächster Schritt

Der Auftraggeber spielt (`git pull`, `./spielen.sh`), zuerst mit Ton, und schickt die Aufzeichnung (`./probe_senden.sh`). Danach: Aufzeichnung lesen, dann sein Urteil zu den vier Punkten. Wenn es zu hart ist: zuerst den ersten harten Gegner und den Hauptgegner nachstellen, nicht alles zugleich.
