# Wünsche des Bildschirms an den Kern

Stand 19.12.2026. Nichts davon hält den Bildschirm auf, alles ist vorerst umgangen.

1. **Häuser brauchen je ein eigenes Zeichen.** Mehrere Häuser teilen sich `schild` oder `herz` (etwa Erdwall und Palisade). In der Kopfleiste stehen Häuser nur als Zeichen, dort sind sie so nicht zu unterscheiden. Wunsch: je Haus ein eigenes `zeichen` (der Bildschirm kennt zusätzlich `haus`, `krone`, `trommel`, `hoch`, `kreuz`, `klauen`, `sack`, `mensch`, `rast`, `uhr`, `tropfen`) oder durchgehend ein `bild`.
2. **Mahlzeit: wer hungert?** `mahlzeit_ansicht()` nennt nur Zahlen. Der Bildschirm markiert deshalb die letzten `fehlt` Menschen der Stapelliste als hungrig, verwundet werden dann aber womöglich andere. Wunsch: `"hungern": [uid]` in der Ansicht (wer verwundet würde).
3. **Öffentlicher Zug des Bots.** Der Durchlauf (`tools/fotolauf.gd`) ruft `BotKampf._voraus(k)` und liest `BotKampf.moeglich`. Wunsch: eine öffentliche Funktion `BotKampf.naechster_zug(k, art) -> {uid, ziel}` (leer = Runde beenden).
4. **Der Durchlauf greift für die Abdeckung in den Lauf:** `lauf.dorf_leben = lauf.dorf_leben_max` vor jedem Kampf und `lauf.neue_karte(id)` für `platzwechsel`, `steinwurf`, `kriegsrat` (im Protokoll als `SCHONLAUF` gemeldet). Falls diese Felder umbenannt werden, bitte Bescheid. Schöner wäre ein eigener Prüfeinstieg, etwa `lauf.pruef_setze({"dorf_leben": n, "karten": [ids]})`.
5. **Schlagziel eigener Menschen.** Seit Punkt 17 der API schlagen Menschen auch schräg. Der Bildschirm zeigt bei Angreifern einen Pfeil auf ihr Ziel (`absicht.ziel`), bei eigenen Menschen fehlt das Gegenstück. Wunsch: `mensch.schlagziel` (uid oder −1) in `ansicht()`.
6. **Erklärung zur Zermürbung** als Schlagwort (`Inhalt.schlagwort("zermuerbung")`), damit der Hinweistext am Dorf aus den Daten kommt statt aus dem Bildschirm.
