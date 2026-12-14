# Stand

Diese Datei wird überschrieben, nicht verlängert.

- **Stufe:** 2 (Kernprototyp), übergeben zur Spielprobe
- **Erledigt:** Regelschicht mit 33 Tests und Messlauf. Bildschirm: Titel, Tisch (Ziehen oder Anklicken, Vorschau auf der Lage, Feuer, Schmiede), Auswahl für Neuankömmling, Meister und Wunden, Abendbericht mit Ursachen, Ergebnis mit Neustart. Alle 12 Porträts und 9 Lagenbilder, Schrift Bitter, zehn Geräusche. Automatischer Durchlauf mit 46 Bildschirmfotos, sieben davon in `docs/bilder/`. Dauer und Neustarts jeder Probe landen in `user://proben.jsonl`.
- **Abgabeprüfung 1:** knapp durchgefallen. Pflichtmängel: Abend ohne Ursachen, Wundenwahl ohne Zusammenhang, Ketteneffekte unsichtbar, schwebende Zahlen an der falschen Karte, abgeschnittener Text bei "Kommt". Alle fünf und die meisten kleineren Punkte sind eingearbeitet: Die Regelschicht führt jetzt ein Abendprotokoll mit Quelle je Wunde, Handkarten tragen Merker (×2, gratis, wie Hedda), abgelehnte Züge nennen den Grund.
- **Rückmeldung als Symptom:** Beobachtung: "Personen irgendwo hinziehen und Tag beenden ist extrem langweilig." Vermutete Ursache: Menschen waren nur Zahlen ohne eigene Wirkung, der Tisch bestand aus Textkästen. Behoben, wenn der Auftraggeber im spielbaren Frühling freiwillig einen zweiten Durchgang startet.
- **Abgabeprüfung 2:** bestanden mit Mängeln ("strukturell tragfähig, noch unbewiesen"), Übergabe erst nach zwei Korrekturen. Beide sind gemacht und nachgetestet: Ein Neuaufbau mitten in der Zuganimation fror den Tisch ein (Nachtest im Fotolauf: `NACHTEST busy=false`), und bei erledigten Lagen stand die schwebende Zahl an der falschen Karte (jetzt Stempel "ERLEDIGT" auf der Karte, Bild `docs/bilder/10_erledigt.jpg`). Dazu: Hinweis auf Yrsas Tod in der Wundenwahl, Merker bei aktiver Schmiede, Vergleichswert zur Wertung. Der Nachtest ist mein eigener, kein dritter Prüfer.
- **Offen in dieser Stufe:** die Spielprobe des Auftraggebers: zehn Minuten, anschließend die drei Fragen aus `STUFEN.md`. Die Probe prüft eine Sache: ob ein Tag aus drei Handlungen eine echte Entscheidung ist und man sieht, was sie auslöst.
- **Bekannt und nicht behoben:** Der Abendbericht nennt nicht, welche Arbeit und Gelegenheit verfällt. Ab sieben Handkarten überlappen sie. Die Kennzahl "nahe Zweitwahl" ist nicht ersetzt. Essen ist nach den Bot-Läufen wahrscheinlich zu locker.
- **Nicht geprüft:** Ton (der Testrechner hat kein Audiogerät), Fenster in anderen Größen, das Spiel auf dem Rechner des Auftraggebers, Bedienung durch einen Menschen.
- **Nächster Schritt:** Rückmeldung aus der Spielprobe als Symptom auswerten (Regel 9). Bei freiwilligem zweitem Durchgang: Stufentor zu Stufe 3.
- **Bekannte Widersprüche zwischen Dokumenten und Code:** keine, es gibt noch keinen Code.
