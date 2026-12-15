# Entwurf: Zwei Werte je Mensch

Stand 15.12.2026, mittags. Ungeprüft, nicht gebaut. Entstanden, während der Auftraggeber die Fassung "Laufebene" spielt. Entscheidung an ihm.

## Auslöser

Rückmeldung 12:02: Knecht (2) und Tagelöhnerin (1) unterscheiden sich nur darin, dass eine Karte schlechter ist. Mit einem Besonderen unter sechs Einfachen fehlen Fähigkeiten und Kombos. Die Werkstatt hat den einzigen Besonderen gekostet. Vorschlag des Auftraggebers: zwei Werte je Mensch, je nach Lage ist einer besser.

## Was dahinter liegt

Eine einzige Stärke ordnet alle Karten auf einer Linie. Dann gibt es immer eine beste Karte, und die Frage "wen wohin" beantwortet sich fast von selbst. Zwei Werte brechen die Linie auf: Karten sind verschieden statt besser oder schlechter.

## Messung vor dem Bauen

Kleines Rechenmodell, `game/tools/modell/zwei_werte.py` (ohne Fähigkeiten, einfache Bewertung: ungeschlagene Gefahr kostet 6, Arbeit bringt bis zur Lagengröße Essen). Gezählt: An wie vielen Tagen setzt der beste Zug mindestens einen Menschen gegen seine Stärke ein?

| Tagesaufbau | gegen die Stärke eingesetzt |
|---|---|
| wie jetzt: 5 Karten, 3 Handlungen, 1 Gefahr, 1 Arbeit | 2 % der Tage |
| 4 Handlungen | 14 % |
| 5 Handlungen (alle spielen) | 58 % |
| 2 Gefahren, 4 Handlungen | 59 % |
| 2 Gefahren, 5 Handlungen | 48 % |
| 1 große Gefahr, große Arbeit, 5 Handlungen | 57 % |

Befund: **Zwei Werte allein ändern am jetzigen Tag fast nichts.** Wer drei von fünf Karten spielt, lässt einfach die zwei unpassenden liegen. Erst wenn fast alle anpacken müssen oder zwei Gefahren zugleich drücken, wird "wer geht wohin" zu einer Abwägung. Das erklärt wahrscheinlich auch einen Teil von "schnell klar, zack, Tag fertig" im bisherigen Spiel: Drei aus fünf heißt, die schwächsten Karten spielt man nie.

Grenzen: Das Modell kennt keine Fähigkeiten, keine Wunden über mehrere Tage, keinen Hunger. Es sagt, wo die Abwägung herkommen kann, nicht, wie sie sich anfühlt.

## Was andere Spiele dazu zeigen

- Slay the Spire startet mit einfachen Karten zweier Sorten (Angriff und Verteidigung) plus wenigen eigenen, und das Loswerden dieser Startkarten ist dort ein eigenes, teures Werkzeug. Beide Sorten werden in fast jedem Zug gebraucht, weil der Gegner jede Runde Druck macht. (Übersicht: https://saschb2b.github.io/game-mechanics/concepts/subtractive-deckbuilding, Leitfaden: https://pcgamer.com/slay-the-spire-guide)
- Der Leitgedanke dort ist Risiko gegen Ertrag an jeder Stelle: sicherer Weg oder lohnender Weg, heilen oder aufwerten. (https://saschb2b.github.io/game-mechanics/games/slay-the-spire/design-tensions)
- Ratropolis ist das nächste Vorbild für "Siedlung als Deck": Start mit acht einfachen Karten, Sorten Wirtschaft, Militär, Bau und Können, Belohnungen sind Karte dazu, Karte weg oder Aufwertung. (https://store.steampowered.com/app/1108370/STEAM, https://saveorquit.com/?p=53284)
- Griftlands trennt Kampf und Verhandlung in zwei eigene Decks. Die Kritik: verwirrend, und wer auf Verhandlung setzt, wird in den Pflichtkämpfen bestraft. Warnung: Zwei Achsen dürfen nicht so weit auseinanderlaufen, dass eine zur Pflicht und die andere zur Kür wird. (https://www.pcgamer.com/uk/griftlands-review/, https://www.pcgamer.com/griftlands-complex-double-deck-building-shows-promise-in-early-access)
- Magic kennt für das Problem Knecht gegen Tagelöhnerin einen festen Begriff: Eine Karte, die in praktisch jeder Lage besser ist als eine andere, gilt als Entwurfsfehler. (https://www.thepopverse.com/gaming-magic-the-gathering-standard-strictly-better-rule-magiccon-las-vegas-2026)

## Vier Wege

**A. Zwei Werte, Tag bleibt wie er ist.** Billig. Laut Messung fast wirkungslos. Verworfen.

**B. Zwei Werte und alle packen an (Empfehlung).**
- Jeder Mensch hat Kampf (gegen GEFAHR und Gegner) und Arbeit (ARBEIT und Bau). Bei GELEGENHEIT zählt der höhere Wert.
- Handlungen steigen auf "fast die ganze Hand": Frühling 4 von 5, Sommer und Herbst 5 von 6, Winter 6 von 7. Wer übrig bleibt, geht ans Feuer oder bleibt liegen.
- Ab Sommer liegen regelmäßig zwei Gefahren zugleich.
- Einfache: Knecht 2/1, Tagelöhnerin 1/2. Besondere bekommen Profile, die zu ihrer Fähigkeit passen (Yrsa 3/0, Oswin 1/3, Hedda 2/2 ...).
- Ausbildungen und Werkstätten setzen an den Werten an ("Arbeit zählt heute auch als Kampf", "+1 Kampf für alle Einfachen").
- Dafür: Jeder Tag hat die Frage "wer kämpft, wer schafft Essen ran", die Zusammensetzung der Siedlung wird eine Achse des Laufs. Dagegen: zwei Zahlen je Karte, alle Texte und Zahlen neu, Fähigkeiten "kostet keine Handlung" verlieren Gewicht, wenn Handlungen reichlich sind.

**C. Merkmale statt zweiter Zahl.** Eine Stärke bleibt, dazu Merkmale (Kämpfer, Arbeiter, Handwerker), an denen Lagen und Fähigkeiten ansetzen ("Handwerker zählen am Bau doppelt"). Dafür: viel Raum für Bauweisen, eine Zahl bleibt lesbar. Dagegen: mehr Text, und das Grundproblem "drei aus fünf sortiert sich selbst" bleibt bestehen, solange der Tag gleich bleibt.

**D. Kosten statt Werte.** Besondere kosten zwei Handlungen, Einfache eine. Macht Einfache nützlich statt Ballast. Dagegen: beantwortet "wen wohin" nicht, nur "wie viele".

Empfehlung: **B, mit einem Baustein aus D als spätere Option.** B ist der einzige Weg, bei dem die Messung eine Abwägung an etwa jedem zweiten Tag zeigt.

## Dazu, unabhängig vom Weg

1. Start mit zwei Besonderen aus zwei Wahlen statt einem. Die Probe um 12:02 zeigt: Einer ist zu wenig, und er darf nicht verloren gehen.
2. Meisterwahl freiwillig, Werkstatt darf leer stehen und später besetzt werden.
3. Leute fortschicken können (einmal je Jahreszeit oder beim Wanderhändler). Ohne das ist "ablehnen" die einzige Entscheidung gegen eine Karte.

## Fristen statt "jetzt oder nie" (Rückmeldung 12:17, Auftraggeber dafür)

Heute gilt starr: ARBEIT und GELEGENHEIT verfallen immer in derselben Nacht, GEFAHR und Bau nie. Folge: Alles, was über Nacht wirkt, hat nur bei Gefahren und am Bau ein Ziel. Das trifft Ansgar ("sinkt am nächsten Morgen um 2"), die Ausbildung Verbissen ("doppelt auf Lagen, die seit gestern liegen") und jede künftige Karte dieser Art. Beobachtung des Auftraggebers an Ansgar.

Vorschlag: Jede Lage bekommt eine Frist als Datenwert, sichtbar als kleine Marken auf der Karte.

- Acker, Fischgrund: 2 Tage. Was du heute nicht erntest, steht morgen noch, übermorgen nicht mehr.
- Jagd: 1 Tag. Das Wild ist weg. Passt zum knappen Winter.
- Fremder am Waldrand: 2 Tage. Verlassener Hof: 3 Tage. Wanderhändler: 1 Tag, er zieht weiter.
- Gefahr, Bau, Gegner: wie bisher.

Dafür: "Heute oder morgen?" wird eine Frage, die es bisher nicht gibt. Ansgar und Verbissen bekommen Ziele bei Arbeit und Gelegenheit. Der Tisch ist voller, also mehr Auswahl je Tag. Passt zu Weg B, weil dort mehr Leute anpacken und mehr Plätze brauchen.

Dagegen und zu lösen:
- Mehr liegengebliebene Arbeit heißt mehr Essen. Entweder kommt keine neue Arbeit, solange noch eine liegt, oder die Werte der Arbeit sinken.
- Der Tisch fasst sechs Lagen. Mit Fristen wird die Grenze öfter erreicht; dann muss klar sein, was nicht mehr dazukommt (Vorschlag: neue Gelegenheit entfällt zuerst, neue Gefahr nie).
- Eine dritte Angabe auf der Lagenkarte neben Zahl und Sorte. Muss als Bild geprüft werden.

Wertung: sinnvoll und klein genug, um es zusammen mit Weg B zu bauen. Allein gebaut würde es das Spiel eher leichter machen.

## Wachstum verliert gegen Überleben (Rückmeldung 12:23)

Beobachtung des Auftraggebers: Man kommt selten dazu, Gelegenheiten zu machen und zu bauen. Er vermutet seinen Spielstil, weil er Wunden auch hinnehmen könnte.

Es liegt nicht nur am Spielstil. Messung vom Vormittag (kluger Bot, 300 Jahre): 1,1 Ausbildungen und 0,5 Werkstätten je Lauf. Ursache: Gelegenheit und Bau kosten dieselben drei Handlungen wie Gefahr und Essen. Mit Einfachen der Stärke 1 bis 2 braucht eine Gefahr zwei Handlungen, das Essen die dritte. Wachstum ist das, was übrig bleibt, und es bleibt nichts übrig. In Slay the Spire kommt die neue Karte aus dem gewonnenen Kampf; hier muss man sie sich zusätzlich zum Überleben leisten.

"Wunde hinnehmen, dafür bauen" ist als Abwägung gewollt und gut (Risiko gegen Ertrag). Sie darf aber nicht der einzige Weg zu Wachstum sein, und das Spiel zeigt sie bisher nicht als Möglichkeit.

Wege:
- Ein Teil des Wachstums hängt am Überleben: Wer eine Gefahr erledigt, bekommt neben Essen einen Schritt Richtung Belohnung (zum Beispiel jede dritte erledigte Gefahr eine Ausbildung zur Wahl).
- Mehr Handlungen (Weg B) und Fristen: Die Gelegenheit ist morgen noch da.
- Die Abendvorschau sagt ausdrücklich, was die Wunde kostet, damit "hinnehmen" als Zug erkennbar wird.

Empfehlung: alle drei, der erste ist der wichtigste.

## Wer wird verwundet (Rückmeldung 12:24 und 12:31)

Heute wählt der Spieler bei jeder Wunde selbst: bei Gefahren unter Hand und Gespielten, bei Hunger und Seuche unter allen. Beobachtung des Auftraggebers: wirkt komisch, und er hat die Wunde immer der Tagelöhnerin gegeben. Damit ist die Wahl keine Entscheidung, die schwächste Karte ist ein Wundenschwamm, und Gefahren verlieren ihr Gewicht. Das macht auch "Wunden hinnehmen" billiger, als es sein soll.

Vorschlag:
- Eine ungeschlagene GEFAHR verwundet zuerst die Leute, die heute auf sie gespielt wurden. Stand niemand dort, trifft es jemanden von der Hand; wen, zeigt die Abendvorschau vorher an (fester Zufallsstartwert, also kein Nachwürfeln).
- Nur beim Hunger wählt der Spieler selbst. "Wer bekommt nichts" ist eine Entscheidung der Siedlung.
- Yrsa (trägt die erste Wunde) und Kuno (fängt eine ab) werden damit zu den Karten, mit denen man steuert, wer getroffen wird.

Folge für die Abstimmung: Hinnehmen wird teurer. Zusammen mit "Wachstum hängt am Überleben" neu einstellen.

## Was offen ist

- Ob zwei Zahlen auf der Karte bei 7 Handkarten noch auf einen Blick lesbar sind. Muss als Bild geprüft werden, bevor Regeln gebaut werden.
- Ob "fast alle spielen" den Tag länger und zäher macht statt dichter.
- Die ganze Abstimmung muss neu. Der Bot ist keine gute Messlatte für den Auftraggeber (Lehre vom Vormittag).
- Dieser Entwurf braucht eine Prüfung nach Teil B der Prüfliste, bevor gebaut wird.

## Frage an die laufende Probe

Gab es Tage, an denen du jemanden bewusst an die falsche Stelle schicken musstest, oder war immer klar, wer wohin gehört? Und: Hast du Karten auf der Hand regelmäßig einfach nie gespielt?
