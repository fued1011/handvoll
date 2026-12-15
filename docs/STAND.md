# Stand

Diese Datei wird überschrieben, nicht verlängert.

- **Stufe:** 3 (ein ganzer Lauf). Das Jahr ist gebaut und liegt auf `main`. Es wartet auf die Probe des Auftraggebers.
- **Gebaut in der Nacht zum 15.12.2026:** vier Jahreszeiten zu je sechs Tagen mit eigener Regel, vier Gegner (liegen ab Tag 4, schlagen an Tag 6 zu), Zuzug zu Beginn jeder Jahreszeit, bis zu drei Werkstätten mit Meister, drei Ausbildungen, sieben neue Lagen, zwölf spielbare Menschen (sechs weitere warten auf ihr Bild), neue Kartentexte nach festem Wortschatz, Titel mit Anleitung und Laufzähler, Ergebnis mit den Köpfen der Leute, Nacht und Morgen, Jahreszeitenwechsel, 16 Geräusche.
- **Tagesregel:** wie in der ersten Probe, ohne Nachziehen (Entscheidung des Auftraggebers). Fassung Nachziehen: Branch `fruehling-vergleich`.
- **Belege (15.12.2026):**
  - `game/tools/check.sh`: `TESTS OK 69/69`, `SIM OK laeufe=120`, `PRUEFUNG BESTANDEN`.
  - Fotolauf: `ZIEHTEST gespielt=1`, `KLICKTEST neuankoemmling pending=''`, `ENDETEST tag=2 busy=false`, `OSWINTEST hand 4->4`, `WERKSTATTTEST gefahr 5->1`, `JAHRTEST tag=25 gewonnen=true`, `FOTOS OK`, 87 Bilder. Auswahl in `docs/bilder/`.
  - Frischer Klon: Import ohne Fehlermarke, Tests grün.
  - Messung: kluger Bot 35 % von 300 Jahren, Einzelheiten in `MESSUNG.md`.
- **Einheit Wirkung (15.12.2026, vormittags):** Rückmeldung des Auftraggebers: zu wenig Wirkung, und die Nacht wurde nicht durchgearbeitet (Arbeit endete 02:20). Gebaut: Ausruf bei Kombos (DOPPELT!, WIE HEDDA!, WERKSTATT!, BRÜDER!), Bildschirmwackeln nach Stärke des Treffers, Zahlen von Lage und Vorrat zählen, besiegter Gegner mit Blitz, großem Ausruf und Funken, Wunden und Tode des Abends schlagen einzeln mit Kopf, Blitz und Wackeln ein, bevor der Bericht kommt, Funken beim Jahressieg. Belege: `TESTS OK 69/69`, `FOTOS OK`, Bilder `30_saft_doppelt`, `31_saft_gegner_besiegt`, `33_saft_einschlag` im Fotolauf. Ungeprüft: wie es sich in Bewegung und mit Ton anfühlt; kein Prüfer hat diese Einheit gesehen.
- **Abgabeprüfung (frischer Prüfer):** bestanden mit Mängeln. Behoben: Winterheer versprach den Sieg (Text); Yrsa-Text ("erste Wunde einer GEFAHR"), Yrsa nach Bertas Rückruf; Werkstatt Yrsa zeigte den falschen Text; Rik ohne Essen und Milas Ausnahmen stehen jetzt auf der Karte; Falk zählte Kuno als Senkung; Unruhe-Text nennt die Ausnahme Gegner; Merker auf Karten ohne Handlung; Meisterwahl konnte vom Zuzug überschrieben werden (jetzt mit Test); "1 aus 3" bei kleinerem Angebot; Brand-Text. Die Behebungen hat kein Prüfer nachgesehen.
- **Offene Mängel:** Das Banner zum Jahreszeitenwechsel und zum Gegner liegt gut eine Sekunde über den Lagen. Runa wirkt nicht auf den Gegner von morgen, der Text sagt GEFAHR (Runa ist ohne Bild nicht im Spiel).
- **Nicht geprüft:** Ton (nie gehört, nur erzeugt). Spielen von Menschenhand über ein ganzes Jahr. Dauer eines Jahres (Ziel 45 bis 60 Minuten). Andere Fenstergrößen als 1920×1080. Ein Gegner, der im Bildschirm wirklich zuschlägt (der Bot hat im Fotolauf alle besiegt; die Regel ist getestet). Stärke der Werkstätten in Menschenhand. Die Entwurfsprüfung nach Teil B steht aus, siehe `ENTSCHEIDUNGEN.md`.
- **Rückmeldung als Symptom, Stand:**
  - "Immer die gleichen acht, nichts Neues": Antwort ist Zuzug je Jahreszeit, Fremder, Wanderhändler, Werkstätten. Erkannt als behoben, wenn er es in der Probe nicht mehr nennt.
  - "Texte verwirrend": alle Texte neu, Lagenarten in Großbuchstaben. Behoben, wenn er keine Karte falsch versteht.
  - "Drei Handlungen etwas wenig": Sommer und Herbst vier, Winter fünf. Der Bot macht 4,2 Züge je Tag.
  - "Schnell klar, zack, Tag fertig": nicht gezielt behoben. Das Jahr stellt die Frage neu (Gegner über drei Tage, Werkstatt einmal am Tag, größere Hand). Wichtigste Frage der Probe.
  - Oswins Nachziehen: Regel unverändert, im Bildschirm nachgestellt, Ursache bei ihm ungeklärt.
- **Frage der Probe:** Trägt ein ganzes Jahr, oder wird der Tag wieder "zack, fertig"? Dazu: Wie lange dauert ein Jahr, und in welcher Jahreszeit kippt es?
- **Nächster Schritt:** Auftraggeber spielt ein Jahr (`git pull`, `./spielen.sh`) und gibt die dreizehn Aufträge aus `docs/BILDAUFTRAEGE.md` an ChatGPT. Danach Stufentor: Rückmeldung auswerten, Parkliste ansehen, Entwurfsprüfung Teil B.
- **Bekannte Widersprüche zwischen Dokumenten und Code:** `ENTWURF_JAHR.md` weicht in Zahlen und drei Regeln vom Code ab; die Liste steht in `ENTSCHEIDUNGEN.md` (15.12.2026), der Code gilt.
