# Neuanfang · Bauauftrag

19.12.2026 · Auftrag des Auftraggebers: "komplett neu, behalte nur die Kernidee", "go", "gib alles, mach ein geiles Game". Dieses Dokument ist der Bauauftrag für alle Agenten. Es ersetzt für den Neubau die älteren Entwürfe. Der alte Code in `game/` bleibt als Archiv liegen und wird nicht angefasst. Der Neubau entsteht in `spiel/` als eigenes Godot-4.3-Projekt.

## 1 · Warum neu

Fünf Fassungen in fünf Tagen sind beim Auftraggeber durchgefallen. Seine Worte zur letzten: "fühlt sich nicht an wie ein Deckbuilder und auch nicht wie ein Roguelike, überhaupt keine Spannung, keine Schwierigkeit, man checkt nicht mal richtig, dass ein Angriff kommt". Davor: "Regeln nicht als Sätze auf den Bildschirm, das macht kein Spiel", "sieht aus wie vorher, packt mich beim Ansehen nicht". Alle Fassungen waren Zuteilungsrätsel (Leute auf Ziele legen, abrechnen). Gefallen haben ihm früher: entscheiden müssen, wen man wohin spielt, Fähigkeiten und Kombos, neue Charaktere. Er liebt Roguelikes (verrückte Builds, Synergien), Slay the Spire, die Überfälle in RimWorld, Leute managen. Langweilig wird ihm, was zu leicht oder gelöst ist.

## 2 · Die Kernidee, die bleibt

**Jede Karte ist ein Mensch deines Dorfes.** Dein Stapel ist das Dorf. Menschen können verwundet werden und sterben, und sie müssen essen.

## 3 · Das Spiel in einem Absatz

Ein Deckbuilder-Roguelike, in dem deine Karten Menschen sind, die du als Einheiten vor dein Dorf stellst. Ein Lauf ist ein Weg mit Abzweigungen über etwa zwölf Knoten bis zu einem Hauptgegner. Jeder Kampf ist ein Überfall: Angreifer stehen deinen Leuten in drei Bahnen gegenüber, jeder mit sichtbarem Zähler. Du hast jede Runde begrenzte Kraft, spielst Menschen und Befehle aus der Hand, deine Leute schlagen zu, die Zähler laufen ab, die Angreifer treffen deine Leute oder, wenn die Bahn leer ist, das Dorf. Nach jedem Kampf wählst du eine neue Karte aus drei. Wer im Kampf fällt, ist verwundet und beim zweiten Mal tot. Das Dorf isst nach jedem Kampf.

## 4 · Regeln (Vorgabe, Zahlen darf der Balance-Agent stellen)

**Kampf**
- Drei Bahnen. Je Bahn ein Platz für einen eigenen Menschen und ein Platz für einen Angreifer. Weitere Angreifer warten in einer sichtbaren Reihe dahinter und rücken nach.
- Deine Runde: Kraft auffüllen (Start 3), auf fünf Karten ziehen. Karten kosten 0 bis 3 Kraft. **Menschen** werden auf eine freie eigene Bahn gespielt und bleiben dort, bis sie fallen oder der Kampf endet. **Befehle** wirken einmal und gehen auf die Ablage. Menschen dürfen in der Runde, in der sie gespielt wurden, noch nicht zuschlagen (Ausnahmen über Fähigkeiten).
- "Runde beenden": Jeder eigene Mensch schlägt den Angreifer in seiner Bahn. Dann zählen alle Angreifer um 1 herunter. Wer bei 0 ist, handelt nach seiner sichtbaren Absicht (meist Angriff auf den Menschen gegenüber, sonst aufs Dorf) und setzt seinen Zähler zurück. Nicht gespielte Karten gehen auf die Ablage.
- Schaden trifft erst Schild (verfällt am Rundenende), dann Leben. Ein Mensch mit 0 Leben fällt: Er wird für den Rest des Laufs **verwundet** (eigene Marke auf der Karte: weniger Leben, bis eine Rast ihn heilt). Fällt ein Verwundeter noch einmal, ist er **tot** und aus dem Stapel entfernt.
- Das Dorf hat Lebenspunkte für den ganzen Lauf (Start etwa 30). Bei 0 ist der Lauf verloren.
- Sieg: alle Angreifer besiegt. Danach kehren alle eigenen Menschen geheilt in den Stapel zurück (außer Wunden).
- Die Absicht jedes Angreifers ist immer sichtbar: Zähler, Wert, Art (Angriff, trifft das Dorf direkt, stiehlt Essen, ruft Verstärkung, stärkt sich, Flächenschaden).

**Karten** (Startstapel etwa 10 bis 12: vier Knechte, zwei Tagelöhnerinnen, ein gewählter Anführer aus drei, dazu einfache Befehle)
- Menschen haben Kosten, Angriff, Leben und meist eine Fähigkeit mit kurzem Schlagwort. Vorhandene Porträts (alle nutzen): ansgar, berta, bolko, falk, gret, hedda, ilse, jorn, knecht, kuno, lene, mila, oswin, ottilie, rik, runa, tageloehner, tam. Jeder Besondere braucht eine klar andere Rolle (Beispiele: Wächter mit viel Leben, der Angriffe der Nachbarbahnen auf sich zieht; Jägerin, die den schwächsten Angreifer egal in welcher Bahn trifft; Schmiedin, die Nachbarn stärkt; Heilerin; Doppelschläger; Botin, die Karten zieht; einer, der stärker wird, wenn jemand fällt; einer, der beim Ausspielen sofort zuschlägt; einer, der Essen bringt).
- Befehle: sofort zuschlagen, Schild geben, heilen, Plätze tauschen, zurück auf die Hand nehmen, Karten ziehen, Kraft für später, ein Opfer (Mensch nimmt Schaden für starken Effekt).
- Aufwertungen (Schmiede): jede Karte hat eine bessere Fassung.
- Ziel der Kartenmenge für die erste Fassung: etwa 18 Menschen und 14 Befehle, so entworfen, dass erkennbare Builds entstehen (Beispiele: Mauer aus Wächtern und Schilden; viele billige Leute plus Stärkungen; wenige starke plus Befehle; Opfer und Rache).

**Angreifer** (Bilder aus `game/art/lagen/`: woelfe, pluenderer, raubritter, hauptmann, winterheer, belagerung, brand, seuche, frost, jagd und weitere als Hintergründe)
- Mindestens acht Arten mit klar verschiedenem Verhalten (schneller Wolf mit Zähler 1; Plünderer, der Essen stiehlt; Schütze, der das Dorf direkt trifft; Gepanzerter; Brandstifter mit Schaden über Zeit; Trommler, der andere beschleunigt; Rammbock mit langem Zähler und hartem Schlag aufs Dorf), dazu zwei harte Gegner und ein Hauptgegner mit eigenen Phasen.

**Lauf**
- Weg mit Abzweigungen wie in Slay the Spire: etwa zwölf Reihen, zwei bis drei Wege zur Wahl, Knotenarten Kampf, harter Kampf (gibt ein Haus), Zuzug (ein Mensch aus drei, kostet Essen), Schmiede (eine Karte aufwerten), Rast (Dorf heilen oder Verwundete heilen), Ereignis (kurze Wahl mit zwei bis drei Antworten), Händler, am Ende der Hauptgegner.
- Nach jedem Kampf: Essen als Beute, eine Karte aus drei (oder auslassen), dann isst das Dorf (Portionen nach Zahl der Menschen im Stapel). Fehlt Essen, wird jemand verwundet. Essen ist zugleich das Zahlungsmittel. So bleibt "jeder Mensch ist Kraft und Hunger zugleich".
- **Häuser** sind dauerhafte Vorteile (wie Relikte), etwa zwölf, jedes verändert die Spielweise spürbar.
- Ein Lauf dauert 20 bis 30 Minuten. Schwierigkeit: Ein Neuling verliert die ersten Läufe. Der erste harte Gegner muss gefährlich sein.

## 5 · Aussehen und Bedienung

- **Es darf nicht aussehen wie der alte Tisch** (`docs/bilder/dorf_tag1.jpg` zeigt, wie es nicht mehr aussehen soll). Neuer Aufbau: ein Schlachtfeld vor dem Dorf, links das Dorf mit seinen Lebenspunkten, davor drei Bahnen mit den eigenen Leuten, rechts die Angreifer mit großen Zählern, dahinter die Wartenden. Unten die Hand als Fächer, Kraft als Marken, Stapel und Ablage, "Runde beenden".
- Bildstil der vorhandenen Bilder: gemalt, dicke Tuschekontur, erdige Farben. Schriften in `game/fonts/`, Geräusche in `game/sfx/` dürfen kopiert werden. Karten bekommen eine neue Gestalt (Kosten oben links, Angriff und Leben als Marken unten, Bild groß).
- **Der Angriff muss ohne Erklärung zu sehen sein:** Zähler pulsiert bei 1, der Angreifer springt beim Schlag in die Bahn, Schadenszahl fliegt, der Getroffene wackelt, das Dorf erzittert und verliert sichtbar Leben, Bildschirm wackelt bei Dorfschaden. Eigene Schläge ebenso. Tod, Verwundung, Sieg und Niederlage haben je einen deutlichen Moment.
- **Keine Regelsätze auf dem Bildschirm.** Zahlen, Zeichen, Schlagworte. Erklärungen nur im Hinweis beim Darüberfahren (im Stil des Spiels, nicht das graue Standardfenster der Engine). Kartentexte kurz wie in einem Kartenspiel.
- Karten spielt man durch Ziehen mit der Maus auf eine Bahn oder ein Ziel. Gültige Ziele leuchten beim Ziehen.
- Keine Debug-Texte, keine grauen Kästen, keine Standardschrift. 1920×1080, skaliert.

## 6 · Technik

- Godot 4.3, GDScript, reines 2D. Godot liegt unter `/home/claude/tools/godot`. Jeden Lauf mit `timeout` starten.
- Regeln in `spiel/core/` ohne Szenen und Knoten, mit festem Zufallsstartwert, vollständig ohne Bildschirm spielbar. Inhalte (Karten, Angreifer, Begegnungen, Häuser, Ereignisse) als Daten in `spiel/content/*.json`, Fähigkeiten über ein kleines Vokabular von Wirkungen, nicht als eigener Code je Karte.
- Der Kern liefert dem Bildschirm einen fertigen Zustand zum Anzeigen (`ansicht()`) und für jede Handlung eine geordnete Liste von Ereignissen zum Abspielen. Die Schnittstelle steht in `spiel/API.md`.
- Tests: `godot --headless --path spiel -s tests/tests.gd`, Erfolgsmarke `TESTS OK n/n`. Bots: `-s tools/sim.gd`, Erfolgsmarke `SIM OK`. Ein Rückgabewert beweist nichts: Protokoll auf `SCRIPT ERROR`, `Parse Error`, `ERROR:` prüfen.
- Bildschirmfotos ohne Bildschirm: `xvfb-run -a -s "-screen 0 1920x1080x24" /home/claude/tools/godot --path spiel --rendering-driver opengl3 --audio-driver Dummy --resolution 1920x1080 -- --fotos <ordner>`. Bilder wirklich ansehen (vorher auf 1440 Pixel Breite verkleinern).
- Aufzeichnung der Proben des Auftraggebers als JSON-Zeilen nach `proben/` (wie `game/ui/probe.gd`), damit `./probe_senden.sh` weiter geht.
- Niemand committet oder pusht außer dem leitenden Agenten. Jeder Agent bleibt in seinen Dateien.

## 7 · Woran die Fassung gemessen wird

1. Der Angriff ist ohne Erklärung zu sehen und zu spüren.
2. Nach jedem Kampf ändert sich der Stapel, und es gibt erkennbar verschiedene Builds.
3. Man kann verlieren: Ein zufällig spielender Bot gewinnt den Lauf fast nie (unter 3 %), ein ordentlicher Faustregel-Bot in 25 bis 50 % der Läufe, der erste harte Gegner kostet spürbar.
4. Es sieht nicht aus wie vorher und hat keine Regelsätze am Bildschirm.
5. Ein Lauf dauert 20 bis 30 Minuten und läuft von Titel bis Sieg oder Niederlage ohne Fehler, mit echtem Mausklick-Durchlauf belegt.

Kein Agent urteilt, ob es Spaß macht. Höchstens: strukturell tragfähig, unbewiesen.
