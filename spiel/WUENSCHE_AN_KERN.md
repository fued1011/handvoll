# Wünsche des Bildschirms an den Kern

Stand 19.12.2026, nach Runde 2. Die Wünsche 1 bis 6 der ersten Runde sind mit "Änderungen Runde 2" in `API.md` erfüllt (eigene Zeichen je Haus, `hungern`, `naechster_zug`, `pruef_setze`, `schlagziel`, Schlagwort `zermuerbung`). Der Bildschirm nutzt sie; wo ein Feld fehlt, fällt er auf das alte Verhalten zurück.

Offen, nichts davon hält auf:

1. **`bild` der Angreifer.** Acht Arten haben kein Figurenbild; der Bildschirm zeigt dafür ein Wappen (`ui/wappen.gd`, Liste `FIGUR` nennt die Arten mit Bild). Sobald Bilder nach `docs/BILDAUFTRAEGE.md` geliefert sind: `bild` in `content/angreifer.json` setzen und die id in `FIGUR` aufnehmen. Schöner wäre ein Feld `"figur": true` am Angreifer, dann braucht der Bildschirm keine eigene Liste.
2. **Stimmung der Begegnung.** Die Szene des Schlachtfelds leitet Nacht, Feuer, Schnee, Wald, Seuche aus dem Dateinamen von `hintergrund` ab (`ui/szene.gd`, `ZU_STIMMUNG`). Wunsch: `"stimmung"` an der Begegnung (`nacht`, `feuer`, `schnee`, `abend`, `wald`, `seuche`).
