# Wünsche des Bildschirms an den Kern

Stand 19.12.2026, nach Runde 3b. Alle früheren Wünsche sind erfüllt (Zeichen je Haus, `hungern`, `naechster_zug`, `pruef_setze`, `schlagziel`, `stimmung`, `figur`, `naechste_gestalt`).

Offen, nichts davon hält auf:

1. **`figur` an allen Angreifern setzen** (heute nur bei denen mit Figurenbild `true`, sonst fehlt das Feld). Der Bildschirm zeichnet für Arten ohne Bild eine Figur im Code (`ui/figur.gd`); sobald ein Bild nach `docs/BILDAUFTRAEGE.md` geliefert ist, genügt `figur: true` und `bild`.
2. **Erbe als Daten statt Text:** `bahnen[i].erbe` ist eine Liste fertiger Texte. Für Zeichen statt Wörtern wäre `[{"art": "angriff", "wert": 2}]` besser.
