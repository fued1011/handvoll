# Bildaufträge für ChatGPT

> **Stand 15.12.2026, mittags:** Die Aufträge 1 bis 13 sind geliefert und eingebaut. Auch 14 und 15 (Knecht, Tagelöhnerin) sind seit 11:45 eingebaut. Es ist kein Auftrag mehr offen.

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
