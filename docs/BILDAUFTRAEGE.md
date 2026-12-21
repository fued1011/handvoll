# Bildaufträge für ChatGPT

> **Bildlieferung 21.12.2026** – 40 JPGs auf `art/bildauftraege-40`. Im Neubau liegen die Gegner 1–8, Wolf, Plünderer, Vorhut, Wolfspelz und das Tor bereit. Im Archiv liegen 17 Porträts und zehn Frühlingsszenen. Der optionale Patch `docs/Bildpfade.patch` ist für 4de0b08 vorbereitet, noch nicht im Spiel angewendet. Offen sind 9–17, Schwarzer Ritter und Feldherr.

> **Stand 15.12.2026, mittags:** Die Aufträge 1 bis 13 sind geliefert und eingebaut. Auch 14 und 15 (Knecht, Tagelöhnerin) sind seit 11:45 eingebaut. Es ist kein Auftrag mehr offen.

> **Stand 17.12.2026 (neuer Entwurf, Frühling):** Kein Bild ist zwingend offen. Senta nutzt das vorhandene Bild der Botin (`lene.jpg`). Die Ziele des Frühlings leihen sich vorhandene Ortsbilder. Wer eigene Bilder will, findet die Wunschliste am Ende dieser Datei. Bauten bekommen vorerst gezeichnete Zeichen statt gemalter Bilder (Zusage vom 17.12.2026).

Stand 15.12.2026. Dreizehn Bilder fehlen: sechs Menschen und sieben Lagen. Die sechs Menschen sind im Spiel erst wählbar, wenn ihr Bild da ist. Die sieben Lagen leihen sich bis dahin ein vorhandenes Bild.

**Ablegen:** Bild als JPG unter dem genannten Dateinamen speichern, dann `./spielen.sh`. Mehr ist nicht nötig, das Spiel findet die Datei selbst.

**So vorgehen:** In dem ChatGPT-Verlauf weiterarbeiten, in dem die bisherigen Bilder entstanden sind, damit der Stil hält. Je Bild einen Auftrag schicken. Der Stilblock steht in jedem Auftrag, damit er nicht verloren geht.

## Stilblock (in jedem Auftrag enthalten)

> Gemalte Illustration im selben Stil wie die bisherigen Bilder dieser Reihe: dicke, unregelmäßige schwarze Tuschekontur, flache erdige Farbflächen (Ocker, Rost, Oliv, Steingrau, gebrochenes Weiß), kantige, leicht holzschnittartige Formen, sichtbare grobe Schraffur in den Schatten. Kein Text, keine Schrift, kein Rahmen, kein Wasserzeichen.

## Menschen (Hochformat 3:4, Brustbild, heller einfarbiger Grund in gebrochenem Weiß)

1. `game/art/menschen/ansgar.jpg`
   > [Stilblock] Brustbild eines Zimmermanns um die fünfzig, Hochformat 3:4, heller einfarbiger Grund. Breite Schultern, kurzer grauer Bart, Lederschürze, ein Bleistiftstummel hinter dem Ohr, ruhiger prüfender Blick leicht zur Seite.
2. `game/art/menschen/runa.jpg`
   > [Stilblock] Brustbild einer Fallenstellerin um die dreißig, Hochformat 3:4, heller einfarbiger Grund. Schmal, wettergegerbt, dunkles Haar unter einer Fellkappe, eine Drahtschlinge über der Schulter, wacher, misstrauischer Blick.
3. `game/art/menschen/berta.jpg`
   > [Stilblock] Brustbild einer Köchin um die sechzig, Hochformat 3:4, heller einfarbiger Grund. Kräftig, rote Wangen, Kopftuch, hochgekrempelte Ärmel, ein Holzlöffel in der Hand, resolutes Lächeln.
4. `game/art/menschen/lene.jpg`
   > [Stilblock] Brustbild einer jungen Botin, etwa siebzehn, Hochformat 3:4, heller einfarbiger Grund. Drahtig, zerzaustes kurzes Haar, Umhängetasche mit Riemen quer über der Brust, außer Atem, grinst.
5. `game/art/menschen/falk.jpg`
   > [Stilblock] Brustbild eines Raufbolds um die fünfundzwanzig, Hochformat 3:4, heller einfarbiger Grund. Gebrochene Nase, Zahnlücke, kurz geschorenes Haar, aufgeschürfte Fingerknöchel am Kragen, herausforderndes Grinsen.
6. `game/art/menschen/ottilie.jpg`
   > [Stilblock] Brustbild einer Predigerin um die fünfundfünfzig, Hochformat 3:4, heller einfarbiger Grund. Hager, strenges Gesicht, dunkles schlichtes Gewand mit hohem Kragen, erhobener Zeigefinger, brennender Blick.

### Einfache Leute (neu, 15.12.2026)

Knecht und Tagelöhner tragen vorerst die Gesichter von Tam und Jorn. Eigene Bilder, gleiche Vorgaben wie die Menschen oben, aber bewusst unauffällig:

14. `game/art/menschen/knecht.jpg`
    > [Stilblock] Brustbild eines jungen Knechts, Hochformat 3:4, heller einfarbiger Grund. Schlichtes Leinenhemd, Strohhalm im Mundwinkel, müder, gutmütiger Blick. Kein auffälliges Merkmal.
15. `game/art/menschen/tageloehner.jpg`
    > [Stilblock] Brustbild einer Tagelöhnerin um die vierzig, Hochformat 3:4, heller einfarbiger Grund. Kopftuch, geflickte Jacke, verschränkte Arme, abwartender Blick. Kein auffälliges Merkmal.

Danach in `game/content/menschen.json` bei `knecht` und `tageloehner` den Eintrag `"bild"` löschen.

## Lagen (Querformat 3:2, volle Szene ohne Rand)

7. `game/art/lagen/jagd.jpg`
   > [Stilblock] Szene im Querformat 3:2: ein Hirsch am Rand eines verschneiten Waldes in der Dämmerung, im Vordergrund Spuren im Schnee und ein gespannter Bogen, der ins Bild ragt.
8. `game/art/lagen/wanderhaendler.jpg`
   > [Stilblock] Szene im Querformat 3:2: ein Wanderhändler mit hoch beladenem Karren und Maultier auf einem Feldweg, an den Seiten des Karrens hängen Werkzeuge, Töpfe und Bündel.
9. `game/art/lagen/seuche.jpg`
   > [Stilblock] Szene im Querformat 3:2: eine Hütte mit einem aufgemalten Kreuz an der verschlossenen Tür, davor ein abgestelltes Bündel und eine rauchende Räucherschale, fahles grünliches Licht.
10. `game/art/lagen/frost.jpg`
    > [Stilblock] Szene im Querformat 3:2: ein Dorf in einer klirrend kalten Nacht, Eiszapfen an den Dächern, ein fast erloschenes Feuer im Vordergrund, blaugraue Farben mit einem kleinen Rest Orange.

## Gegner (Hochformat 3:4, Figur groß im Bild, bedrohlich, dunkler Grund)

11. `game/art/lagen/raubritter.jpg`
    > [Stilblock] Hochformat 3:4: ein Raubritter zu Pferd in verbeulter, rostiger Rüstung, von unten gesehen, Streitkolben in der Faust, hinter ihm ein brennendes Feld im Sommer. Dunkler Grund.
12. `game/art/lagen/belagerung.jpg`
    > [Stilblock] Hochformat 3:4: eine Palisade von außen gesehen, davor ein Belagerungsturm und ein Kreis aus Zelten und Lagerfeuern, Herbstnebel, rostrote und braune Farben. Dunkler Grund.
13. `game/art/lagen/winterheer.jpg`
    > [Stilblock] Hochformat 3:4: eine lange Reihe vermummter Krieger mit Speeren und Fackeln, die durch Schneetreiben auf den Betrachter zumarschiert, vorn ein Anführer mit Wolfsfell. Dunkelblau und Grau, Fackeln als einzige warme Farbe.

## Danach

Wenn die sechs Menschen da sind, kommen sie von selbst in die Auswahl beim Zuzug. Ob sie gut zu den anderen passen, ist dann noch einmal mit dem Bot zu messen (`game/tools/check.sh`), weil die Zahlen bisher nur mit den zwölf gemalten Leuten eingestellt sind.

## Fünfzehn neue Besondere (vorbereitet am 15.12.2026, abends)

Gehört zu `ENTWURF_INHALT.md`, Abschnitt 3. Noch nicht zugesagt; die Bilder schaden aber nicht, das Spiel nimmt nur Menschen auf, die in `menschen.json` stehen.

**Wichtig für den Stil:** Knecht und Tagelöhnerin sind feiner schraffiert und blasser geraten als Oswin und Hedda. Deshalb bei jedem Auftrag das Bild `game/art/menschen/oswin.jpg` mit hochladen und den Satz davor setzen: "Exakt der Stil des angehängten Bildes: gleiche dicke Kontur, gleiche kräftige, flache Farbflächen, gleiche Sättigung, wenig Schraffur." Das hält besser als jede Beschreibung. Wenn Zeit ist, Knecht und Tagelöhnerin so noch einmal machen lassen.

Alle: Brustbild, Hochformat 3:4, heller einfarbiger Grund in gebrochenem Weiß, kein Text.

1. `harm.jpg`: Veteran um die fünfzig, kahl, viele alte Narben im Gesicht, ein Ohr fehlt halb, abgewetzter Lederkoller, ruhiger Blick.
2. `wibke.jpg`: Totengräberin um die vierzig, blass, dunkles Kopftuch, Spaten über der Schulter, schmaler Mund, wache Augen.
3. `ludger.jpg`: Bader um die sechzig, rundes Gesicht, weiße Haarkränze, Schürze mit Flecken, Tuch über dem Arm, freundlich.
4. `jost.jpg`: Geselle um die zwanzig, Sommersprossen, Lederschurz, Wanderhut mit Feder, neugieriger Blick zur Seite.
5. `agnes.jpg`: Antreiberin um die fünfundvierzig, straffer Zopf, Hände in die Hüften gestemmt, offener Mund im Ruf, strenge Brauen.
6. `kord.jpg`: Fuhrmann um die fünfzig, breiter Hut, grauer Schnauzbart, Peitsche lose in der Hand, müde und gelassen.
7. `benno.jpg`: Schankwirt um die vierzig, dick, Halbglatze, Tuch über der Schulter, zwei Krüge in einer Hand, lacht.
8. `tebbe.jpg`: Wilderer um die dreißig, hager, Stoppelbart, Kapuze, ein toter Hase am Gürtel, Blick über die Schulter.
9. `sibille.jpg`: Zahlmeisterin um die fünfzig, hochgestecktes graues Haar, Schlüsselbund und kleines Buch, prüfender Blick über eine Brille.
10. `ortrud.jpg`: Glöcknerin um die sechzig, kräftige Arme, kurzes weißes Haar, Seil in beiden Händen, Kopf im Nacken.
11. `frido.jpg`: Handlanger um die achtzehn, zu große Jacke, Sack über der Schulter, verschwitzt, grinst verlegen.
12. `gesa.jpg`: Kundschafterin um die fünfundzwanzig, kurzes dunkles Haar, Umhang, eine Hand über den Augen gegen die Sonne.
13. `eilert.jpg`: Nachtwächter um die fünfundfünfzig, Laterne in der Hand, hochgeschlagener Kragen, Augenringe, wachsam.
14. `momme.jpg`: Sämann um die vierzig, Saattuch quer über der Brust, sonnenverbrannt, Strohhut im Nacken, Blick nach unten auf die Hand.
15. `thea.jpg`: Dachdeckerin um die dreißig, Kopftuch, Hammer im Gürtel, Schindeln unter dem Arm, kneift ein Auge zu.

Ablegen unter `game/art/menschen/<name>.jpg`.


## Wunschliste Frühling (17.12.2026, nicht dringend)

Querformat 3:2 wie die bisherigen Ortsbilder, Dateien nach `game/art/lagen/`, danach den Namen in `game/content/fruehling.json` beim Ziel als `bild` eintragen.

| Ziel | leiht sich heute | Wunsch |
|---|---|---|
| Achse richten (Tag 1) | `schmiede` | ein gekippter Karren am Wegrand, gebrochene Achse, Werkzeug im Gras |
| Flussräuber (Tag 2), Felddiebe (Tag 5), Nachzügler (Tag 7) | `pluenderer` | je ein eigenes Bild, damit sich die Tage unterscheiden |
| Leine sichern (Tag 2) | `hof` | ein altes Fährseil über den Fluss, ein Pfahl am Ufer |
| Fähre flicken (Tag 3) | `schmiede` | eine flache Holzfähre am Ufer, halb an Land gezogen |
| Die Fährfrau (Tag 3) | `fremder` | eine alte Frau mit Stake auf einer Sandbank |
| Rudel am Wehr (Tag 4) | `woelfe` | Wölfe am Wasser bei Dämmerung |
| Wegelagerer (Tag 6) | `raubritter` | zwei Vermummte hinter einem umgestürzten Baum auf dem Weg |
| Karren der Nachbarn (Tag 8) | `wanderhaendler` | ein beladener Bauernkarren mit Familie |
| Senta | `lene` (Botin) | passt, kein Auftrag nötig |


## Angreifer des Neubaus (19.12.2026, dringend für das Aussehen)

**Reihenfolge nach Dringlichkeit (Stand Runde 3b).** Die Nummern verweisen auf die Aufträge unten. Solange ein Bild fehlt, zeichnet das Spiel eine Figur im Code (`spiel/ui/figur.gd`); das ist ein Behelf, kein Ersatz.

1. Zuerst (stehen in fast jedem Lauf früh auf dem Feld, vom Prüfer ausdrücklich genannt): **Eiswolf** (12), **Winterkrieger** (4), **Söldner** (9), **Wilderer** (1).
2. Danach (häufig in Abschnitt 1 und 2): Brandstifter (2), Trommler (6), Schildknecht (10), Kopfjäger (11), Leitwolf (8).
3. Dann (Abschnitt 3 und seltener): Frostriese (13), Fackelträger (14), Henker (15), Eisenwand (16), Kriegstrommler (17), Geharnischter (7), Seuchenträger (3), Feldscher (5).
4. Zuletzt (haben heute ein brauchbares Bild, teilen es sich aber): einzelner Wolf, einzelner Plünderer, Schwarzer Ritter, Feldherr, Vorhut, Wolfspelz, Tor.

Im Neubau (`spiel/`) stehen Angreifer als Figur auf dem Schlachtfeld. Sechs Arten haben ein passendes Figurenbild (Wolf, Plünderer, Raubritter, Hauptmann, Winterheer, Rammbock). Für die übrigen acht zeigt das Spiel bis dahin ein gezeichnetes Wappen (`spiel/ui/wappen.gd`: Bogen, Fackel, Helm ...). Sobald ein Bild unten geliefert ist: unter `spiel/art/gegner/<name>.jpg` ablegen, in `spiel/content/angreifer.json` als `bild` eintragen und die id in `FIGUR` in `spiel/ui/wappen.gd` aufnehmen.

Bei jedem Auftrag `spiel/art/menschen/oswin.jpg` mit hochladen und davor setzen: "Exakt der Stil des angehängten Bildes: gleiche dicke unregelmäßige schwarze Tuschekontur, gleiche kräftige, flache erdige Farbflächen, gleiche Sättigung, wenig Schraffur."

Alle: Brustbild oder Halbfigur, Hochformat 3:4, die Figur füllt das Bild und blickt nach links (zum Dorf), **dunkler einfarbiger Grund** in der genannten Farbe (damit sich Gegner auf einen Blick von den eigenen Leuten auf hellem Grund unterscheiden), kein Text, keine Landschaft.

1. `wilderer.jpg` (id `schuetze`): hagerer Wilderer um die dreißig, Kapuze, Stoppelbart, gespannter Langbogen im Anschlag, Pfeil zeigt nach links, ein Auge zugekniffen. Grund: dunkles Waldgrün.
2. `brandstifter.jpg` (id `brandstifter`): grinsender Brandstifter, rußverschmiertes Gesicht, brennende Fackel hoch erhoben in der rechten Hand, Pechtopf am Gürtel, Funken um den Kopf. Grund: dunkles Rostrot.
3. `seuchentraeger.jpg` (id `seuchentraeger`): gebeugter Seuchenträger in Lumpen, Kapuze tief im Gesicht, Tuch vor Mund und Nase, Beulen am Hals, hält eine Räucherpfanne an einer Kette, grünlicher Rauch. Grund: fahles Olivgrün.
4. `winterkrieger.jpg` (id `winterkrieger`): Krieger des Winterheers, Spangenhelm mit Nasenschutz, Reif im Bart, Fellkragen, Rundschild auf dem Rücken, Axt geschultert. Grund: dunkles Eisblau.
5. `feldscher.jpg` (id `wundarzt`): Feldscher des Heerlagers um die fünfzig, blutige Lederschürze, Knochensäge in der einen und Verbandsrolle in der anderen Hand, müder harter Blick. Grund: dunkles Braun.
6. `trommler.jpg` (id `trommler`): junger Trommler, zu großer Helm, große Kriegstrommel vor dem Bauch, beide Schlägel erhoben, Mund offen im Ruf. Grund: dunkles Violett.
7. `geharnischter.jpg` (id `geharnischter`): schwer Gepanzerter, Topfhelm mit Sehschlitz, Plattenschultern, Streitkolben in der Faust, kein Gesicht zu sehen. Grund: dunkles Stahlgrau.
8. `leitwolf.jpg` (id `leitwolf`): einzelner großer Leitwolf, Narbe über der Schnauze, gefletschte Zähne, helles Auge, Kopf und Schultern bildfüllend nach links. Grund: dunkles Blutrot.

Wünschenswert, nicht dringend (heute nutzen sie eine Menschenmenge oder ein Gerät als Bild, das geht): je ein eigenes Bild für den einzelnen `wolf.jpg` (ein Wolf statt Rudel), `pluenderer.jpg` (ein Plünderer mit Sack statt dreier Köpfe), sowie für die drei Gestalten des Hauptgegners `vorhut.jpg` (Reiter mit Banner), `winterheer.jpg` (Heerführer in Pelz und Eisen, vorhanden) und `wolfspelz.jpg` (Hüne mit Wolfsfell über Kopf und Schultern, zweihändige Axt), alle auf dunklem Eisblau.

Für das Schlachtfeld selbst (heute im Code gezeichnet, `spiel/ui/szene.gd`): ein Bild `spiel/art/lagen/tor.jpg`, Hochformat 1:2, Dorftor mit Palisade von außen schräg gesehen, links im Bild das Tor, davor festgetretener Boden, Abendhimmel; ersetzt den heutigen Ausschnitt aus `wache.jpg`.


### Nachtrag Runde 3 (19.12.2026, abends): neue Angreifer der Abschnitte 2 und 3

Gleiche Vorgaben wie oben (Halbfigur, Hochformat 3:4, Blick nach links, dunkler einfarbiger Grund, `oswin.jpg` als Stilvorlage mitschicken). Bis die Bilder da sind, zeigt das Spiel je Art ein eigenes Wappen.

9. `soeldner.jpg` (id `soeldner`): Söldner mit zerbeultem Brustharnisch, Langschwert über der Schulter, Narbe quer über die Lippe, gieriger Blick. Grund: dunkles Ocker.
10. `schildknecht.jpg` (id `schildknecht`): Schildknecht hinter einem mannshohen Setzschild, nur Helm und Augen schauen darüber, Speer daneben. Grund: dunkles Stahlblau.
11. `kopfjaeger.jpg` (id `kopfjaeger`): Kopfjäger mit Armbrust im Anschlag, Lederkappe, Kette mit Zähnen um den Hals, kalter Blick am Bolzen entlang. Grund: dunkles Waldgrün.
12. `eiswolf.jpg` (id `eiswolf`): einzelner weißer Wolf mit Eis im Fell, helle blaue Augen, Atemwolke, Kopf und Schultern bildfüllend. Grund: dunkles Eisblau.
13. `frostriese.jpg` (id `frostriese`): Hüne mit Eiszapfen im Bart, Fell über den Schultern, Baumstamm als Keule, Kopf stößt an den oberen Bildrand. Grund: dunkles Eisblau.
14. `fackeltraeger.jpg` (id `fackeltraeger`): Fackelträger mit zwei brennenden Fackeln, Kapuze, Gesicht halb im Schatten, Funkenflug. Grund: dunkles Weinrot.
15. `henker.jpg` (id `henker`): Henker mit schwarzer Kapuze mit Augenschlitzen, breites Richtbeil vor der Brust, nackte Unterarme. Grund: fast Schwarz mit rotem Stich.
16. `eisenwand.jpg` (id `eisenwand`): Gepanzerter mit Turmschild aus Eisenplatten, der fast das ganze Bild füllt, dahinter ein geschlossener Helm. Grund: dunkles Grau.
17. `kriegstrommler.jpg` (id `kriegstrommler`): Kriegstrommler mit zwei Kesselpauken am Gurt, Knochen als Schlägel, Kriegsbemalung, brüllt. Grund: dunkles Blutrot.

Harte Gegner und Hauptgegner (heute teilen sie sich je ein Bild): `schwarzer_ritter.jpg` (Ritter in schwarzem Harnisch auf Rappen, Lanze gesenkt), `feldherr.jpg` (Feldherr mit Federhelm und Kommandostab), dazu weiter `vorhut.jpg` und `wolfspelz.jpg` für die Gestalten des Winterheers.
