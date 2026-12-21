# Schnittstelle Kern ↔ Bildschirm

Verbindlich. Der Kern liegt in `core/`, kennt keine Szenen und keine Knoten. Der Bildschirm ruft nur die hier genannten Funktionen auf und liest nur die hier genannten Felder. Änderungen stehen am Ende unter "Änderungen".

## 0 · Dateien und Laden

Kein `class_name` (damit `-s`-Skripte ohne Import laufen). Immer per `preload`:

```gdscript
const Inhalt := preload("res://core/inhalt.gd")   # Daten laden, Kartenansicht bauen
const Lauf   := preload("res://core/lauf.gd")     # ganzer Lauf (RefCounted)
const Kampf  := preload("res://core/kampf.gd")    # ein Kampf (RefCounted)
```

Weitere Dateien in `core/` (`wirkungen.gd`, `weg.gd`, `stationen.gd`, `bot.gd` ...) sind intern.

Daten: `content/karten.json`, `angreifer.json`, `begegnungen.json`, `haeuser.json`, `ereignisse.json`, `schlagworte.json`, `zahlen.json`.

### Inhalt (alles `static`)

| Funktion | Rückgabe |
|---|---|
| `Inhalt.karte(id: String) -> Dictionary` | rohe Kartendaten |
| `Inhalt.karten_ansicht(id: String, aufgewertet := false, verwundet := false) -> Dictionary` | Kartenansicht (Abschnitt 1) ohne `uid` (= 0), `spielbar` = false |
| `Inhalt.schlagwort(id: String) -> Dictionary` | `{id, name, text}` für den Hinweis beim Darüberfahren |
| `Inhalt.schlagworte() -> Dictionary` | alle, Schlüssel = id |
| `Inhalt.haus(id: String) -> Dictionary` | `{id, name, text, bild, zeichen}` |
| `Inhalt.angreifer(id: String) -> Dictionary` | rohe Angreiferdaten |
| `Inhalt.alle_karten() -> Array` | alle Karten-ids (für eine Sammlung) |

Kennungen: **Dorf = uid 0** (`Kampf.DORF`). Karten und damit eigene Menschen haben uid ab 1 (die uid eines Menschen auf dem Feld ist die uid seiner Karte). Angreifer haben uid ab 1001. Bahnen sind 0, 1, 2 (oben nach unten).

## 1 · Kartenansicht (überall gleich: Hand, Stapel, Beute, Zuzug, Schmiede, Händler)

```gdscript
{
  "uid": 7,                    # 0, wenn die Karte noch niemandem gehört (Angebot)
  "id": "hedda",
  "art": "mensch",             # "mensch" | "befehl"
  "name": "Hedda",
  "rolle": "Wächterin",        # kurze Unterzeile, bei Befehlen ""
  "bild": "res://art/menschen/hedda.jpg",   # bei Befehlen "" (dann `zeichen` nutzen)
  "zeichen": "schild",         # Symbolname für Befehle und Häuser: schwert, schild, herz, pfeil, horn, brot, feuer, tausch, hand, blitz, schaedel, hammer, auge, karte
  "kosten": 2,
  "angriff": 1,                # bei Befehlen 0
  "leben": 6,                  # Höchstleben der Karte (Wunde schon abgezogen), bei Befehlen 0
  "text": "Wacht.",            # kurzer Kartentext, darf "" sein
  "schlagworte": ["wacht"],    # ids, Erklärung über Inhalt.schlagwort(id)
  "aufgewertet": false,
  "verwundet": false,
  "seltenheit": "selten",      # "start" | "gewoehnlich" | "selten" | "anfuehrer"
  "ziel_art": "bahn",          # siehe Ziele
  "spielbar": true             # nur in der Hand des Kampfes sinnvoll: genug Kraft und mindestens ein gültiges Ziel
}
```

### Ziele

Ein Ziel ist immer ein Dictionary. Der Bildschirm erfindet keine Ziele, er nimmt eines aus `gueltige_ziele(uid)`.

| `ziel_art` der Karte | Zieleintrag | Bedeutung |
|---|---|---|
| `"keins"` | `{"art": "keins"}` | Karte irgendwo aufs Feld ziehen |
| `"bahn"` | `{"art": "bahn", "bahn": 1}` | freie eigene Bahn (Menschen) |
| `"eigener"` | `{"art": "eigener", "bahn": 1, "uid": 7}` | eigener Mensch auf dem Feld |
| `"angreifer"` | `{"art": "angreifer", "bahn": 2, "uid": 1003}` | Angreifer in einer Bahn (nicht die Wartenden) |
| `"eigener_bahn"` | `{"art": "eigener_bahn", "bahn": 0, "uid": 7, "nach": 2}` | zwei Schritte: erst eigener Mensch (`bahn`), dann eine andere eigene Bahn (`nach`, frei oder besetzt = Tausch). `gueltige_ziele` liefert jede Kombination einzeln. |

## 2 · Kampf

Der Lauf erzeugt den Kampf. Der Bildschirm holt ihn mit `lauf.kampf` (nur in Phase `"kampf"` gesetzt).

| Funktion | Rückgabe |
|---|---|
| `kampf.beginne() -> Array` | Ereignisse des Auftakts (Angreifer erscheinen, Runde 1, Kraft, Ziehen). Genau einmal aufrufen. |
| `kampf.ansicht() -> Dictionary` | alles zum Anzeigen (2a) |
| `kampf.gueltige_ziele(karten_uid: int) -> Array` | Liste von Zielen (leer = nicht spielbar) |
| `kampf.kann_spielen(karten_uid: int) -> bool` | genug Kraft und ein Ziel |
| `kampf.spiele(karten_uid: int, ziel: Dictionary = {}) -> Array` | Ereignisse (2b). Ungültig: `[{"art": "ungueltig", "grund": "kraft"|"ziel"|"karte"|"vorbei"}]`, Zustand unverändert |
| `kampf.runde_beenden() -> Array` | Ereignisse: eigene Schläge, Zähler, Handlungen der Angreifer, Nachrücken, Abwerfen, dann schon der Beginn der nächsten Runde (Kraft, Ziehen) oder Sieg/Niederlage |
| `kampf.vorschau(karten_uid: int, ziel: Dictionary = {}) -> Dictionary` | spielt die Karte auf einer Kopie: `{"ok": bool, "ereignisse": Array, "schaden": {uid: verlorenes Leben}, "faellt": [uid], "besiegt": [uid]}` |
| `kampf.vorschau_runde() -> Dictionary` | "Runde beenden" auf einer Kopie, nur bis zum Ende der Angreiferhandlungen: `{"ereignisse": Array, "schaden": {uid: verlorenes Leben}, "dorfschaden": int, "essen_verlust": int, "faellt": [uid eigener], "besiegt": [uid Angreifer]}`. Für Warnzeichen (wer fällt, was das Dorf abbekommt). |
| `kampf.vorbei() -> bool` | |
| `kampf.ausgang() -> String` | `""` (läuft) \| `"sieg"` \| `"niederlage"` |
| `kampf.ergebnis() -> Dictionary` | nach dem Ende: `{"sieg": bool, "runden": int, "dorf_leben": int, "essen": int, "verwundet": [uid], "tot": [uid], "dorfschaden": int}` |

Nach dem Ende ruft der Bildschirm `lauf.kampf_abschliessen()` (Abschnitt 3).

### 2a · `kampf.ansicht()`

```gdscript
{
  "runde": 2,
  "kraft": 2, "kraft_max": 3,
  "kraft_naechste": 0,             # aufgesparte Kraft für die nächste Runde
  "dorf_leben": 26, "dorf_leben_max": 30,
  "essen": 9,
  "name": "Wolfsrudel",            # Name der Begegnung
  "hintergrund": "res://art/lagen/woelfe.jpg",
  "stufe": "kampf",                # "kampf" | "hart" | "haupt"
  "hand": [ <Kartenansicht>, ... ],          # mit uid, spielbar, ziel_art
  "stapel": 6, "ablage": 2,                  # Größen
  "stapel_karten": [ <Kartenansicht>, ... ], # sortiert nach Name (nicht in Ziehreihenfolge)
  "ablage_karten": [ <Kartenansicht>, ... ],
  "bahnen": [                                # immer genau 3
    {
      "bahn": 0,
      "mensch": {                            # oder null
        "uid": 7, "id": "hedda", "name": "Hedda",
        "bild": "res://art/menschen/hedda.jpg",
        "angriff": 1, "leben": 4, "leben_max": 6, "schild": 2,
        "schlagworte": ["wacht"],
        "zustaende": {"brand": 2},           # Zustand -> Wert, nur was > 0 ist
        "frisch": true,                      # diese Runde gespielt, schlägt noch nicht zu
        "schlaegt": false,                   # schlägt bei "Runde beenden" zu (nicht frisch, Angriff > 0, Ziel da)
        "verwundet": false,
        "aufgewertet": false
      },
      "angreifer": {                         # oder null
        "uid": 1003, "id": "wolf", "name": "Wolf",
        "bild": "res://art/lagen/woelfe.jpg",
        "angriff": 3, "leben": 2, "leben_max": 4, "schild": 0,
        "schlagworte": [],
        "zustaende": {},
        "zaehler": 1, "zaehler_max": 1,
        "absicht": {"art": "angriff", "wert": 3, "ziel": 7},
        "hart": false                        # harter Gegner oder Hauptgegner
      }
    }, ...
  ],
  "wartende": [ <Angreifer wie oben, ohne Bahn; vorn = index 0 rückt als Nächster nach> ],
  "vorbei": false,
  "ausgang": ""                              # "" | "sieg" | "niederlage"
}
```

**Absicht** `{"art", "wert", "ziel"}`: `ziel` ist die uid, die nach jetzigem Stand getroffen würde (0 = Dorf, -1 = kein einzelnes Ziel).

| `art` | Bedeutung | `wert` |
|---|---|---|
| `angriff` | schlägt den Menschen gegenüber (oder den, der für ihn wacht), sonst das Dorf | Schaden |
| `dorf` | trifft das Dorf direkt, egal wer davorsteht | Schaden |
| `stehlen` | stiehlt Essen (fehlt Essen: Rest als Schaden am Dorf) | Essen |
| `rufen` | ruft Verstärkung in die Reihe der Wartenden | Anzahl |
| `staerken` | bekommt dauerhaft Angriff | + Angriff |
| `flaeche` | trifft alle eigenen Menschen; ist keiner da, das Dorf | Schaden je Ziel |
| `brand` | legt Brand auf den Menschen gegenüber (sonst Dorfschaden) | Brand |
| `trommeln` | alle anderen Angreifer zählen sofort um `wert` herunter | Zähler |
| `heilen` | heilt alle Angreifer | Leben |

**Zustände** (Schlüssel in `zustaende`): `brand` (verliert am Rundenende so viel Leben, dann −1), `gift` (wie Brand, auf Angreifern), `betaeubt` (Zähler läuft diese Runde nicht), `wut` (nur Anzeige: so viel Angriff ist im Kampf dazugekommen). Erklärungen wie bei Schlagworten über `Inhalt.schlagwort(id)`. Auch jede Absichtsart hat einen Eintrag (`Inhalt.schlagwort("absicht_angriff")` usw.).

### 2b · Ereignisse

Jedes Ereignis ist ein Dictionary mit `"art"`. Die Liste ist in Abspielreihenfolge. uid 0 ist das Dorf. Nach dem Abspielen stimmt der Bildschirm wieder mit `ansicht()` überein (im Zweifel am Ende aus `ansicht()` neu aufbauen).

| `art` | Felder | Bedeutung |
|---|---|---|
| `runde` | `runde` | neue Runde beginnt |
| `kraft` | `kraft`, `kraft_max` | Kraft hat sich geändert (neuer Stand) |
| `ziehen` | `karten: [Kartenansicht]`, `stapel`, `ablage` | Karten kommen auf die Hand |
| `mischen` | `stapel` | Ablage wurde zum Stapel |
| `abwerfen` | `karten: [uid]`, `ablage` | Handkarten gehen auf die Ablage |
| `karte_gespielt` | `karte: <Kartenansicht>`, `ziel` | Karte verlässt die Hand (immer das erste Ereignis von `spiele`) |
| `mensch_gesetzt` | `uid`, `bahn`, `einheit: <Mensch wie in ansicht>` | Mensch steht in der Bahn |
| `angreifer_erscheint` | `uid`, `bahn`, `einheit` | nur im Auftakt: Angreifer steht in der Bahn |
| `wartet` | `uid`, `einheit`, `platz` | Angreifer stellt sich in die Reihe (Auftakt und Verstärkung) |
| `nachruecken` | `uid`, `bahn`, `einheit` | vorderster Wartender betritt eine leere Bahn |
| `angriff` | `von`, `auf`, `von_bahn`, `auf_bahn`, `seite: "eigen"\|"feind"`, `schaden`, `geblockt`, `verlust`, `leben`, `schild` | ein Schlag. `schaden` = geschlagener Wert, `geblockt` = von Schild/Panzer geschluckt, `verlust` = verlorenes Leben, `leben`/`schild` = Stand des Ziels danach. `auf` = 0: Dorf (dann folgt `dorfschaden`). `auf_bahn` = −1 beim Dorf. |
| `schaden` | `auf`, `wert`, `geblockt`, `verlust`, `leben`, `schild`, `quelle` | Schaden ohne Schlag (`quelle`: `"befehl"`, `"brand"`, `"gift"`, `"flaeche"`, `"opfer"`, `"faehigkeit"`, `"hunger"`) |
| `dorfschaden` | `wert`, `dorf_leben`, `von` | Dorf verliert Leben (`von` = uid oder −1) |
| `dorfheilung` | `wert`, `dorf_leben` | |
| `schild` | `auf`, `wert`, `schild` | bekommt Schild (`schild` = neuer Stand) |
| `schild_weg` | `auf` | Schild verfällt am Rundenende |
| `heilung` | `auf`, `wert`, `leben` | |
| `staerkung` | `auf`, `angriff`, `leben`, `angriff_neu`, `leben_neu`, `leben_max_neu` | Änderung an Angriff und/oder Höchstleben (auch negativ) |
| `zustand` | `auf`, `zustand`, `wert` | Zustand hat jetzt diesen Wert (0 = weg) |
| `faehigkeit` | `uid`, `schlagwort` | eine Fähigkeit löst aus (zum Aufblitzen), direkt vor ihren Folgen |
| `fall` | `uid`, `bahn` | eigener Mensch fällt (danach immer `verwundet` oder `tod`) |
| `verwundet` | `uid` | Karte ist jetzt verwundet, für diesen Kampf aus dem Spiel |
| `tod` | `uid`, `name` | Mensch ist tot, Karte endgültig weg |
| `besiegt` | `uid`, `bahn` | Angreifer ist besiegt (`bahn` −1, wenn er wartete) |
| `zaehler` | `uid`, `zaehler` | neuer Zählerstand |
| `absicht` | `uid`, `absicht` | neue Absicht (nach dem Handeln oder Phasenwechsel) |
| `handelt` | `uid`, `absicht` | Angreifer handelt jetzt (direkt vor den Folgen) |
| `phase` | `uid`, `phase`, `name`, `einheit` | Hauptgegner wechselt die Phase |
| `tausch` | `bahn_a`, `bahn_b` | eigene Menschen wechseln die Bahn (eine Seite kann leer sein) |
| `zurueck` | `uid`, `bahn`, `karte: <Kartenansicht>` | Mensch geht vom Feld zurück auf die Hand |
| `essen` | `wert`, `essen`, `grund` | Essen ändert sich um `wert` (negativ = gestohlen), `grund`: `"gestohlen"`, `"faehigkeit"`, `"befehl"` |
| `haus` | `id` | ein Haus löst aus (zum Aufblitzen) |
| `sieg` | `runden` | Kampf gewonnen (letztes Ereignis) |
| `niederlage` | `grund: "dorf"` | Dorf gefallen (letztes Ereignis) |
| `ungueltig` | `grund` | nichts ist passiert |

## 3 · Lauf

```gdscript
var lauf := Lauf.new()
lauf.beginne(startwert)          # startwert: int, gleicher Wert = gleicher Lauf
```

Der Lauf ist immer in genau einer **Phase**: `lauf.phase() -> String`.

| Phase | Der Bildschirm zeigt | holt | ruft mit der Wahl |
|---|---|---|---|
| `"anfuehrer"` | drei Anführer | `anfuehrer_ansicht()` | `waehle_anfuehrer(index)` |
| `"weg"` | Wegkarte | `weg_ansicht()`, `moegliche_knoten()` | `betrete(knoten_id)` |
| `"kampf"` | Kampf | `lauf.kampf` | am Ende `kampf_abschliessen()` |
| `"beute"` | Essen und drei Karten | `beute_ansicht()` | `beute_waehle(index)` (−1 = auslassen) |
| `"haus"` | drei Häuser (nach hartem Kampf) | `haus_ansicht()` | `haus_waehle(index)` |
| `"mahlzeit"` | das Dorf isst | `mahlzeit_ansicht()` | `mahlzeit_essen()` |
| `"zuzug"` | drei Menschen gegen Essen | `zuzug_ansicht()` | `zuzug_waehle(index)` (−1 = niemand) |
| `"schmiede"` | Stapel, eine Karte aufwerten | `schmiede_ansicht()` | `schmiede_waehle(uid)` (0 = nichts) |
| `"rast"` | zwei bis drei Möglichkeiten | `rast_ansicht()` | `rast_waehle(id)` |
| `"ereignis"` | Bild, Text, Antworten | `ereignis_ansicht()` | `ereignis_waehle(index)` |
| `"haendler"` | Angebot | `haendler_ansicht()` | `haendler_kaufe(art, index)`, `haendler_entferne(uid)`, `haendler_verlasse()` |
| `"ende"` | Sieg oder Niederlage | `ende_ansicht()` | (neuen Lauf erzeugen) |

Jede Wahlfunktion gibt eine **Antwort** zurück:

```gdscript
{
  "ok": true,                 # false: Wahl ungültig, nichts ist passiert ("grund" gesetzt)
  "grund": "",                # "essen" (zu wenig), "wahl", "phase"
  "phase": "mahlzeit",        # neue Phase nach der Wahl
  "folgen": [ <Folge>, ... ]  # was geschehen ist, zum Zeigen (kann leer sein)
}
```

**Folge** `{"art", ...}`: `essen {wert, essen}`, `dorf {wert, dorf_leben}` (wert negativ = Schaden), `dorf_max {wert, dorf_leben_max}`, `karte_neu {karte}`, `karte_weg {karte}`, `aufgewertet {karte}` (Karte nach der Aufwertung), `verwundet {karte}`, `geheilt {karte}`, `tod {karte}`, `haus {haus}`, `text {text}`.

### Immer verfügbar

| Funktion | Rückgabe |
|---|---|
| `lauf.phase() -> String` | |
| `lauf.kopf() -> Dictionary` | `{"dorf_leben", "dorf_leben_max", "essen", "menschen": int, "befehle": int, "verwundete": int, "tote": int, "reihe": int, "reihen": int, "kaempfe": int, "startwert": int}` |
| `lauf.stapel_ansicht() -> Array` | alle Karten als Kartenansicht (mit uid), Menschen zuerst, dann nach Name |
| `lauf.haeuser_ansicht() -> Array` | `[{"id", "name", "text", "bild", "zeichen"}]` |
| `lauf.tote_ansicht() -> Array` | Kartenansichten der Toten (für das Ende) |

### Anführer

`anfuehrer_ansicht() -> {"karten": [Kartenansicht ×3]}` · `waehle_anfuehrer(index: int) -> Antwort` (danach Phase `"weg"`).

### Weg

`weg_ansicht()`:

```gdscript
{
  "reihen": 12,
  "ort": -1,                         # id des Knotens, auf dem man steht (-1 = vor dem Start)
  "knoten": [
    {"id": 0, "reihe": 0, "spalte": 1, "spalten": 4,   # spalte 0..spalten-1, für die Lage
     "art": "kampf",                 # kampf | hart | zuzug | schmiede | rast | ereignis | haendler | haupt
     "nach": [4, 5],                 # ids der Knoten in der nächsten Reihe
     "besucht": false,
     "moeglich": true}               # jetzt wählbar
  ]
}
```

`moegliche_knoten() -> Array[int]` · `betrete(knoten_id: int) -> Antwort` (neue Phase je nach Art; bei `kampf`/`hart`/`haupt` ist danach `lauf.kampf` gesetzt und `phase` = `"kampf"`).

`knoten_vorschau(knoten_id: int) -> Dictionary`: `{"art", "name", "bild"}` für den Hinweis über einem Knoten (bei Kämpfen der Name der Begegnung erst, wenn der Knoten wählbar ist, sonst nur die Art).

### Kampf abschließen

`kampf_abschliessen() -> Antwort`. Nur wenn `kampf.vorbei()`. Übernimmt Dorfleben, Essen, Wunden und Tote in den Lauf. Sieg: Phase `"beute"` (nach dem Hauptgegner `"ende"`). Niederlage: Phase `"ende"`. `folgen` enthält `verwundet`/`tod` je Karte.

### Beute

`beute_ansicht() -> {"essen": 7, "karten": [Kartenansicht ×3], "essen_gesamt": 16}` (das Essen ist schon gutgeschrieben) · `beute_waehle(index)`: 0..2 nimmt die Karte, −1 lässt aus. Danach `"haus"` (nach hartem Kampf) oder `"mahlzeit"`.

### Haus

`haus_ansicht() -> {"haeuser": [{"id","name","text","bild","zeichen"} ×3]}` (weniger, wenn kaum noch welche übrig sind) · `haus_waehle(index)`. Danach `"mahlzeit"`.

### Mahlzeit

`mahlzeit_ansicht() -> {"essen": 16, "portionen": 8, "menschen": 8, "fehlt": 0}` · `mahlzeit_essen() -> Antwort`: zieht die Portionen ab; je fehlender Portion wird ein unverwundeter Mensch verwundet (Folge `verwundet`), gibt es keinen mehr, verliert das Dorf Leben (Folge `dorf`). Danach `"weg"` (oder `"ende"`, wenn das Dorf dabei fällt).

### Zuzug

`zuzug_ansicht() -> {"essen": 12, "angebot": [{"karte": Kartenansicht, "preis": 5, "bezahlbar": true} ×3]}` · `zuzug_waehle(index)`: −1 = niemand. Danach `"weg"`.

### Schmiede

`schmiede_ansicht() -> {"karten": [{"karte": Kartenansicht, "danach": Kartenansicht}]}` (nur Karten, die noch nicht aufgewertet sind) · `schmiede_waehle(uid)`: 0 = nichts. Danach `"weg"`.

### Rast

`rast_ansicht() -> {"moeglich": [{"id": "dorf", "name": "Ausbessern", "wert": 8, "zeichen": "hammer", "moeglich": true}, {"id": "wunden", "name": "Pflegen", "wert": 2, "zeichen": "herz", "moeglich": true, "karten": [Kartenansicht]}, {"id": "vorrat", "name": "Sammeln", "wert": 6, "zeichen": "brot", "moeglich": true}]}` · `rast_waehle(id: String)`. Danach `"weg"`.

### Ereignis

`ereignis_ansicht() -> {"id": "fremder", "titel": "Der Fremde", "text": "...", "bild": "res://art/lagen/fremder.jpg", "antworten": [{"text": "Aufnehmen", "zeichen": "hand", "preis": "−4 Essen", "lohn": "+1 Mensch", "moeglich": true}]}` · `ereignis_waehle(index) -> Antwort` (`folgen` beginnt mit `text {text}`: ein Satz, was geschah). Danach `"weg"` (oder `"kampf"`, wenn die Antwort einen Kampf auslöst, oder `"ende"`).

### Händler

`haendler_ansicht() -> {"essen": 14, "karten": [{"karte": Kartenansicht, "preis": 6, "bezahlbar": true, "verkauft": false}], "haeuser": [{"haus": {...}, "preis": 14, "bezahlbar": false, "verkauft": false}], "entfernen": {"preis": 5, "bezahlbar": true, "verbraucht": false}}`

`haendler_kaufe(art: String, index: int)` mit `art` = `"karte"` oder `"haus"` · `haendler_entferne(uid: int)` (Karte aus dem Stapel nehmen, einmal je Händler; Menschen ziehen weiter, das spart Essen) · `haendler_verlasse()` → `"weg"`. Käufe lassen die Phase auf `"haendler"`.

### Ende

`ende_ansicht() -> {"sieg": false, "grund": "dorf", "reihe": 6, "reihen": 12, "knoten_art": "hart", "gegner": "Raubritter", "kaempfe": 5, "runden": 31, "tote": [Kartenansicht], "verwundete": int, "stapel": [Kartenansicht], "haeuser": [...], "startwert": 4711}`. `grund`: `"dorf"` (Dorf gefallen), `"sieg"`.

## 4 · Für Bots und Tests (der Bildschirm braucht das nicht)

`kampf.kopie() -> Kampf` (tiefe Kopie samt Zufallsstand), `lauf.zustand_text() -> String` (für Determinismusvergleiche), `core/bot.gd` mit `Bot.spiele_lauf(lauf, art, rng)` (`art`: `"zufall"`, `"faust"`, `"voraus"`) und `Bot.schritt_tun(lauf, art, rng)` für genau eine Phase. `lauf.verlauf` (je Kampf eine Zeile) und `lauf.gewaehlt` (ids dazugekommener Karten) dienen der Auswertung.

## Änderungen

Stand 13:49 (19.12.2026), nach dem Bau des Kerns. Nichts an den Signaturen oben hat sich geändert; es sind Ergänzungen und Klarstellungen.

1. **Neues Ereignis `kraft_naechste`** `{"wert", "kraft_naechste"}`: aufgesparte Kraft für die nächste Runde (Befehl "Atem holen"). Der Stand steht auch in `ansicht()["kraft_naechste"]`.
2. **Neues Feld `ansicht()["zermuerbung"]`** (int, meist 0): Ab Runde 12 verliert das Dorf am Rundenende Leben (Runde 12: 1, Runde 13: 2 ...), damit kein Kampf ewig hängt. Der Wert ist der Schaden, der am Ende dieser Runde kommt. Im Ablauf ein `dorfschaden` mit `von` = −1. Auch in `vorschau_runde()["dorfschaden"]` enthalten.
3. **`schaden.quelle`** kennt zusätzlich `"dornen"`.
4. **Stärkung ohne `zustand`-Ereignis:** `staerkung` erhöht den Zustand `wut` stillschweigend (steht danach in `ansicht()`), ein eigenes `zustand`-Ereignis kommt dafür nicht.
5. **`haus.id`** nennt das Haus, zu dem der Vorteil gehört (`palisade`, `wachturm`, `halle`, `wall`, `esse`, `kapelle`), auch wenn der Vorteil einmal von einem anderen Haus käme.
6. **`lauf.kampf` bleibt nach `kampf_abschliessen()` gesetzt**, bis der nächste Kampf beginnt (der Bildschirm darf das Schlachtfeld hinter der Beute stehen lassen). Maßgeblich ist `lauf.phase()`.
7. **"Zuschlagen"** (und jeder Befehl, der nur einen Schlag auslöst) hat nur Menschen als Ziel, die einen Gegner treffen können. Ohne solches Ziel ist die Karte nicht `spielbar`.
8. **Brandsatz der Angreifer** brennt schon am Ende derselben Runde zum ersten Mal (erst handeln die Angreifer, dann zehrt Brand).
9. **Trommeln** senkt fremde Zähler höchstens bis 1. Steht der Getrommelte in einer späteren Bahn, zählt er in derselben Runde noch selbst herunter und handelt dann. `vorschau_runde()` zeigt das richtig.
10. **Panzer** lässt von jedem Treffer mindestens 1 durch.
11. **Reihenfolge von "Runde beenden":** Fähigkeiten "Rundenende" → eigene Schläge (Bahn 0, 1, 2; frische nicht) → Angreifer Bahn 0, 1, 2: Zähler −1, bei 0 `handelt` → Brand → Zermürbung → `sieg`/`niederlage` oder: Nachrücken → `schild_weg` → `abwerfen` → `runde`, `kraft`, `ziehen` → Fähigkeiten "Rundenbeginn". Wartende zählen nicht herunter; ein Nachgerückter kommt mit vollem Zähler.
12. **Hauptgegner:** Bei 0 Leben kommt statt `besiegt` ein `phase`-Ereignis mit neuem Namen, vollem Leben und neuem Muster (`einheit` trägt den neuen Stand). Erst die letzte Phase endet mit `besiegt`.
13. **Mahlzeit:** Menschen mit Schlagwort `hungrig` zählen zwei Portionen. Ohne gesunde Menschen kostet jede fehlende Portion das Dorf 2 Leben.
14. **Beute:** Karte 0 ist immer ein Mensch, Karte 1 immer ein Befehl, Karte 2 beliebig. Ein Kampf aus einem Ereignis läuft danach normal über Beute und Mahlzeit.
15. **Händler:** vier Karten (zwei Menschen, zwei Befehle) und zwei Häuser.
16. **Zurück auf die Hand** kann die Hand über zehn Karten bringen (Ziehen stoppt bei zehn).

### Stand 14:06 (19.12.2026), Balance-Runde

Keine Signatur und kein Feldname hat sich geändert. Neu oder anders im Verhalten:

17. **Leere Bahn: Der Mensch schlägt trotzdem.** Steht ihm kein Angreifer gegenüber, schlägt er den Angreifer in der nächsten Bahn (bei zwei gleich nahen den mit weniger Leben), sonst den übrigen. `mensch.schlaegt` in `ansicht()` stimmt damit weiter, das `angriff`-Ereignis trägt wie bisher `von_bahn` und `auf_bahn` (jetzt oft verschieden: Der Schlag geht schräg). Fernschuss bleibt: immer der Schwächste, auch wenn gegenüber jemand steht. Angreifer treffen unverändert nur ihre eigene Bahn (oder den Wächter nebenan).
18. **Neuer Befehl "Fangnetz"** (`netz`): betäubt alle Angreifer. Der Zustand `betaeubt` kommt damit wirklich vor: `zustand`-Ereignis mit Wert 1 beim Spielen, mit Wert 0, wenn der Angreifer am Rundenende deshalb nicht herunterzählt.
19. **Neuer Angreifer "Feldscher"** (`wundarzt`, Bild `res://art/lagen/fremder.jpg`): Absicht `heilen`. Im Ablauf `handelt`, dann je geheiltem Angreifer ein `heilung`-Ereignis.
20. **Ansgar** heilt beim Sieg das Dorf: `dorfheilung` kann jetzt direkt vor `sieg` kommen.
21. **Hauptgegner hat drei Gestalten** (Die Vorhut → Das Winterheer → Der Wolfspelz), also zwei `phase`-Ereignisse im Kampf.
22. **Harte Gegner und Hauptgegner handeln jede Runde** (Zähler 1). Der Zähler steht bei ihnen also fast immer auf 1; die Warnung muss über Art und Wert der Absicht kommen, nicht nur über das Pulsieren bei 1.
23. **Bots:** `Bot.spiele_lauf(lauf, art, rng)` kennt zusätzlich die Bauweisen `"mauer"`, `"breit"`, `"stark"`, `"opfer"` (`core/bot_bau.gd`).
24. **Prüfung:** `spiel/tools/check.sh [godot] [läufe]` → `PRUEFUNG BESTANDEN`.

## Änderungen Runde 2

Angelegt 15:19 (19.12.2026), **bevor** gebaut ist, damit der Bildschirm darauf bauen kann. Was hier steht, wird so geliefert; am Ende dieses Abschnitts steht jeweils, ob es schon im Kern ist ("Stand"). Alte Felder bleiben, alles ist zusätzlich.

### R2-1 · Menschenkarten sind nie tot: Ziel auf besetzter Bahn

Eine Menschenkarte kann auch auf eine **besetzte eigene Bahn** gezogen werden. **Entschieden 15:34: Es gilt "Hilfe"** (gemessen gegen "Ablösen", Begründung in `docs/ENTWURF_NEU_RUNDE2.md`): Die Karte wirkt einmal auf den Stehenden und geht auf die Ablage. `ziel.art` ist immer `"hilfe"`, `"abloesen"` kommt nicht vor.

- `gueltige_ziele(uid)` liefert für Menschenkarten wie bisher `{"art": "bahn", "bahn": i}` für freie Bahnen und **zusätzlich** je stehendem eigenen Menschen einen Eintrag `{"art": "hilfe", "bahn": i, "uid": <uid des Stehenden>, "kosten": n}` . Eine Bahn ist entweder frei oder besetzt, `bahn` allein bestimmt also das Ziel.
- **Jeder Zieleintrag jeder Karte trägt jetzt `"kosten"`** (Kraft für genau dieses Ziel). Bei Menschen kann das Ziel auf besetzter Bahn weniger kosten als das Ausspielen. `spielbar` der Handkarte heißt: mindestens ein Ziel ist bezahlbar. Der Bildschirm soll beim Ziehen nur Ziele leuchten lassen, deren `kosten` ≤ Kraft sind, und nicht selbst `karte.kosten` gegen die Kraft prüfen.
- Kartenansicht eines Menschen bekommt `"hilfe": {"kosten": n, "text": "kurzer Text"}` (oder `null`). Der Text gehört als zweite Zeile unten auf die Karte (Vorschlag: kleines Hand-Zeichen davor). Schlagwort zum Erklären: `Inhalt.schlagwort("hilfe")`.
- Ablauf beim Spielen auf besetzte Bahn: `karte_gespielt` (mit `ziel.art` = `"hilfe"`), `kraft`, dann die Folgen (z. B. `schild`, `staerkung`, `angriff`, `heilung`), die Karte liegt danach auf der Ablage. Kein `mensch_gesetzt`.

### R2-2 · Standhaft und Aufhalten

- Neues Schlagwort `standhaft` an harten Gegnern und am Hauptgegner (steht in `schlagworte` der Einheit): wird nicht betäubt (Fangnetz geht an ihm vorbei, kein Ereignis), Verzögerung zählt bei ihm nur +1.
- Neuer Zustand `gehemmt` (in `zustaende`, Wert 1) an jedem Angreifer, der aufgehalten wurde (betäubt oder verzögert). Solange er `gehemmt` ist, wirkt weiteres Aufhalten nicht. Er verliert die Marke, sobald er gehandelt hat (`zustand`-Ereignis mit Wert 0). Karten, die nur aufhalten, haben gehemmte Angreifer nicht als gültiges Ziel.
- Karten können `verbraucht` sein (Schlagwort `verbraucht`, z. B. Fangnetz): Nach dem Spielen sind sie für diesen Kampf weg. Neues Ereignis `verbraucht {"karte": uid}` direkt nach den Folgen der Karte; die Karte kommt **nicht** auf die Ablage. `ansicht()` bekommt `"verbraucht": n` (Zahl) und `"verbraucht_karten": [Kartenansicht]`.

### R2-3 · Phasenwechsel

Die neue Gestalt bekommt beim Wechsel die Zustände `betaeubt` und `gehemmt` (im `phase`-Ereignis in `einheit.zustaende` enthalten): Sie zählt in der Runde des Wechsels nicht herunter und zeigt ihre Absicht eine volle Runde, bevor sie handelt. Brand bleibt über den Wechsel erhalten.

### R2-4 · Absicht mit allen Zielen, Wartende, Schlagziel

- `absicht.ziele: [uid]` (zusätzlich zu `absicht.ziel`): alle, die die Absicht nach jetzigem Stand trifft, 0 = Dorf. Angriff: das Ziel, dazu 0, wenn Wucht übers Ziel hinaus aufs Dorf durchschlägt. Fläche: alle eigenen Menschen (oder `[0]`). Dorf, Stehlen: `[0]`. Brand: der Mensch gegenüber oder `[0]`. Trommeln, Heilen: die betroffenen Angreifer. Rufen, Stärken: `[]`. Auch im `handelt`- und `absicht`-Ereignis.
- Angreifer in `ansicht()` bekommen `"wartet": bool`. Wartende zählen **nicht** herunter (`wartet` = true); der Zähler läuft erst, wenn sie in einer Bahn stehen. Bitte bei Wartenden weder pulsierenden Zähler noch Zielpfeil zeigen.
- Eigene Menschen in `ansicht()` bekommen `"schlagziel": uid` und `"schlagziel_bahn": bahn` des Angreifers, den sie am Rundenende schlagen (auch schräg und Fernschuss). Kein Ziel oder schlägt nicht (frisch, Angriff 0): `schlagziel` = 0, `schlagziel_bahn` = −1.

### R2-5 · Wünsche des Bildschirms

- **Häuser:** jedes Haus hat ein eigenes `zeichen`: palisade `schild`, kornspeicher `sack`, esse `hammer`, wachturm `auge`, lazarett `kreuz`, halle `blitz`, kapelle `schaedel`, uebungsplatz `schwert`, backhaus `brot`, glockenturm `karte`, wall `hoch`, markt `hand`, brunnen `tropfen`. Neue Häuser bekommen ebenfalls eigene.
- **Mahlzeit:** `mahlzeit_ansicht()` bekommt `"hungern": [uid]`: genau die Menschen, die `mahlzeit_essen()` verwunden wird (steht beim Eintritt in die Phase fest).
- **Bot:** `BotKampf.naechster_zug(k, art, rng = null) -> Dictionary` mit `{"uid", "ziel"}`, leer = Runde beenden. `art`: `"zufall"` (braucht `rng`), `"faust"`, `"voraus"`.
- **Prüfeinstieg:** `lauf.pruef_setze({"dorf_leben": n, "essen": n, "karten": [ids]})` (jeder Schlüssel freiwillig; `karten` werden hinzugefügt). Die Felder `lauf.dorf_leben`, `lauf.dorf_leben_max` und `lauf.neue_karte(id)` bleiben, wie sie sind.
- **Schlagwort** `zermuerbung` (und `hilfe`, `standhaft`, `gehemmt`, `verbraucht`) über `Inhalt.schlagwort(id)`.

### R2-6 · Lauf

- Der Weg hat 14 Reihen (`weg_ansicht()["reihen"]` trotzdem nicht fest annehmen). Fest sind: Kampf in Reihe 0, 1, 3, harter Gegner in Reihe 5, Kampf in Reihe 7, 9, 11, Rast in Reihe 12, Hauptgegner in Reihe 13. Jeder Pfad hat mindestens drei normale Kämpfe vor und drei nach dem ersten harten Gegner. Dieselbe Begegnung folgt auf keinem Pfad zweimal aufeinander.
- Karten in der Beute können schon aufgewertet angeboten werden (`aufgewertet` = true in der Kartenansicht, Name mit `+`; in Abschnitt 3 immer). Nach einem harten Gegner zeigt die Beute drei seltene Karten, darunter auch andere Anführer. Der Händler bietet weiter nur Grundfassungen.
- Opfer (Blutzoll, Rasender Zorn) hat nur Menschen als Ziel, die es überleben.
- Brand ist gedeckelt (höchstens 8 auf einer Einheit).
- Der Startstapel hat 10 Karten (einmal Zuschlagen statt zweimal).
- Dieselben Angreifer sind in späteren Abschnitten zäher und härter (Leben und Angriff stehen fertig gerechnet in `ansicht()`, der Bildschirm muss nichts tun).

### R2-7 · Weitere neue Felder

- Eigene Menschen und Angreifer in `ansicht()` tragen `"panzer": n` und `"dornen": n` (0 = keins), für Marken mit Wert an der Einheit. Die Hilfe "Dornen +2" meldet sich als `zustand`-Ereignis mit `zustand` = `"dornen"` und dem neuen Wert; `dornen` steht dann auch in `schlagworte` der Einheit.
- `lauf.beute_ansicht()["karten"]` kann aufgewertete Karten enthalten.

**Stand 15:34:** R2-1 bis R2-7 sind im Kern (Zahlen der Gegner werden noch gestellt, Feldnamen sind fest). Die Hilfe-Texte aller 20 Menschen stehen in `content/karten.json` unter `hilfe`.

### R2-8 · Zwei weitere Wünsche des Bildschirms (16:41)

- Angreifer in `ansicht()` (und in `einheit` der Ereignisse) tragen `"figur": bool`: true, wenn `bild` eine Figur zeigt (wolf, pluenderer, raubritter, hauptmann, winterheer, rammbock). Die Liste steht als `"figur": true` in `content/angreifer.json`; kommt ein neues Figurenbild, dort eintragen.
- `ansicht()["stimmung"]` der Begegnung: `nacht`, `feuer`, `schnee`, `abend`, `wald` oder `seuche` (Feld `stimmung` in `content/begegnungen.json`).

### R2-9 · Karten, die sich für den Bildschirm geändert haben

- **Fangnetz:** 2 Kraft, Schlagworte `betaeubt` und `verbraucht`. **Stolperdraht:** "Zähler +1. Ziehe 1.", Schlagwort `verbraucht`.
- **Raubritter:** kein Panzer mehr (Schlagworte `wucht`, `standhaft`).
- **Ereignis "Der verlassene Hof", Antwort "Balken holen":** kostet 3 Essen (`preis` und `moeglich` in `ereignis_ansicht()` stimmen).
- Viele Karten haben neue Zahlen und Texte; der Bildschirm liest sie wie bisher aus der Kartenansicht.

**Stand 16:41:** R2-1 bis R2-9 sind im Kern und getestet. Feldnamen sind fest.

## Änderungen Runde 3

Angelegt 19:43 (19.12.2026), vor dem Bau. Was hier steht, wird so geliefert. Je Punkt steht der Stand dabei ("im Kern" oder "noch nicht"); der Abschnitt wird fortgeschrieben. Begründungen in `docs/ENTWURF_NEU_RUNDE3.md`. Alte Felder bleiben erhalten, wo nichts anderes steht.

### R3-1 · Schichtwechsel: Ausdauer, Antreten, Abtreten · Stand: im Kern (20:36)

Menschen stehen nicht mehr für immer. Jeder Mensch hat **Ausdauer** (eine Zahl). Am Ende jeder Runde sinkt sie um 1; bei 0 **tritt er ab**: Er verlässt die Bahn, seine Karte geht auf die Ablage, seine Abtritts-Wirkung löst aus. Wer abtritt, ist nicht gefallen (keine Wunde) und kommt beim nächsten Ausspielen mit vollem Leben wieder.

- **Eigener Mensch in `ansicht()`** bekommt: `"ausdauer": n` (so viele Rundenenden steht er noch, dieses eingeschlossen), `"ausdauer_max": n`, `"tritt_ab": bool` (verlässt die Bahn am Ende dieser Runde), `"familie": id` (siehe R3-3). Die Ausdauer ist die eine Zahl an der Einheit (Vorschlag: Sanduhr oder Stiefel mit Zahl; bei `tritt_ab` hervorheben).
- **`frisch` entfällt als Regel:** Menschen schlagen schon am Ende der Runde zu, in der sie antreten. Das Feld `frisch` bleibt und ist immer `false`.
- **Kartenansicht eines Menschen** bekommt `"ausdauer": n` und `"familie": id`. Marke auf der Karte neben Angriff und Leben.
- **Drei Arten von Wirkung**, im Kartentext mit festem Anfang: `Antritt:` (wenn er aufs Feld kommt), `Abtritt:` (wenn er abtritt, nicht wenn er fällt), `Jede Runde:` (am Rundenende vor den Schlägen, solange er steht). Schlagwörter dazu: `antritt`, `abtritt`, `jede_runde`, `ausdauer` (alle über `Inhalt.schlagwort(id)`). Das Schlagwort `ausspielen` heißt jetzt `antritt`, `rundenende` heißt `jede_runde`; `eilig` entfällt.
- **Neue Ereignisse:**
  - `abtritt {"uid", "bahn", "grund": "ausdauer"|"abgeloest"|"befehl", "karte": <Kartenansicht>}`: Mensch verlässt die Bahn, Karte auf die Ablage (bei Befehlen, die auf die Hand zurückholen, folgt wie bisher `zurueck`). Danach kommen die Folgen seiner Abtritts-Wirkung (mit `faehigkeit {uid, schlagwort: "abtritt"}` davor).
  - `ausdauer {"uid", "ausdauer"}`: neuer Stand (am Rundenende je Mensch, und wenn eine Karte die Ausdauer ändert).
- **Reihenfolge von "Runde beenden" (ersetzt Punkt 11 der ersten Runde):** Fähigkeiten "Jede Runde" → eigene Schläge (Bahn 0, 1, 2) → Angreifer Bahn 0, 1, 2 (Zähler, `handelt`) → Brand → Zermürbung → `sieg`/`niederlage` oder: `ausdauer` je Mensch → `abtritt` samt Folgen für alle, die bei 0 sind → `sieg`, falls ein Abtritt den letzten Angreifer besiegt → Nachrücken → `schild_weg` → `abwerfen` → `runde`, `kraft`, `ziehen` → Fähigkeiten "Rundenbeginn".
- `vorschau_runde()` bekommt `"abtritte": [uid]` (wer am Ende dieser Runde abtritt).

### R3-2 · Ablösen statt Hilfe · Stand: im Kern (20:36)

Die Hilfe aus Runde 2 geht im Schichtwechsel auf. Eine Menschenkarte auf einer **besetzten** eigenen Bahn **löst ab**: Der Stehende tritt sofort ab (mit seiner Abtritts-Wirkung), der Neue tritt an (mit seiner Antritts-Wirkung).

- `gueltige_ziele(uid)` für Menschen: freie Bahnen `{"art": "bahn", "bahn", "kosten"}` und besetzte Bahnen `{"art": "abloesen", "bahn", "uid": <uid des Stehenden>, "kosten"}`. `kosten` sind in beiden Fällen die Kosten der Karte. `"art": "hilfe"` kommt nicht mehr vor.
- Kartenansicht: `"hilfe"` bleibt als Feld und ist immer `null`. Das Schlagwort `hilfe` entfällt, neu ist `abloesen`.
- Ablauf: `karte_gespielt` (mit `ziel.art` = `"abloesen"`), `kraft`, `abtritt` (Grund `"abgeloest"`) samt Folgen, `mensch_gesetzt`, Folgen des Antritts.

### R3-3 · Familien · Stand: im Kern (20:36)

Vier Familien: `jaeger`, `schmiede`, `bauern`, `raufbolde`. Grundkarten (Knecht, Tagelöhnerin) und Befehle haben `familie` = `""`.

- `Inhalt.familien() -> Dictionary`: id → `{"id", "name", "text", "zeichen"}` (Text = ein Satz, wofür die Familie steht; für Hinweis und Stapelschau). Zeichen: jaeger `pfeil`, schmiede `hammer`, bauern `brot`, raufbolde `schwert`.
- Kartenansicht und eigener Mensch in `ansicht()` tragen `familie`. Bitte als kleines Zeichen oder Farbband auf Karte und Einheit zeigen; Familien sind der Grund, eine Karte zu nehmen oder abzulehnen.
- `lauf.kopf()` bekommt `"familien": {id: Anzahl im Stapel}`.
- Die Anführerwahl zeigt weiter drei Karten, gezogen aus vier Anführern (je Familie einer).
- Neuer Zustand an Angreifern: `markiert` (Wert n: jeder Treffer macht n mehr Schaden). Wie andere Zustände in `zustaende` und als `zustand`-Ereignis; Erklärung über `Inhalt.schlagwort("markiert")`.

### R3-4 · Die Bahn zählt wieder · Stand: im Kern (20:36)

- **Eigene Menschen schlagen nur noch den Angreifer gegenüber** (Punkt 17 der ersten Balance-Runde, das schräge Schlagen, entfällt). Nur `fernschuss` trifft anderswo (den Schwächsten). `schlagziel` = 0, wenn gegenüber keiner steht.
- Neue Schlagwörter an Angreifern (in `schlagworte`, Erklärung über `Inhalt.schlagwort`): `brecher` (steht ihm niemand gegenüber, trifft sein Angriff das Dorf doppelt; `absicht.wert` zeigt dann schon den doppelten Wert), `schuetzt` (solange er steht, nehmen die Angreifer in den Nachbarbahnen 2 weniger Schaden je Treffer; sie tragen dann den Zustand `geschuetzt` mit Wert 2).
- Neue Absichtsart `jagd`: trifft den eigenen Menschen mit dem höchsten Angriff, egal in welcher Bahn (keiner da: das Dorf). `ziel`/`ziele` wie üblich gefüllt. Erklärung `Inhalt.schlagwort("absicht_jagd")`.
- Neue Angreifer für die Abschnitte 2 und 3 (eigene Arten statt aufgeblasener Wölfe). Sie haben `figur` = false, bis Bilder da sind; die ids stehen nach dem Bau hier.

### R3-5 · Stufen nach einem Sieg · Stand: im Kern (20:36)

- `Inhalt.stufen() -> Array`: `[{"stufe": 0, "name", "text", "zeichen"}, ...]`, Stufe 0 ist das Grundspiel, jede weitere bringt **eine** zusätzliche Regel (Text = ein kurzer Satz). Höhere Stufen enthalten alle Regeln der niedrigeren.
- `lauf.beginne(startwert, stufe := 0)`.
- `lauf.kopf()["stufe"]`, `ende_ansicht()["stufe"]` und `ende_ansicht()["naechste_stufe"]` (nach einem Sieg die nächste Stufe, sonst −1; −1 auch, wenn es keine höhere gibt).
- Welche Stufe freigeschaltet ist, merkt sich der Bildschirm (der Kern speichert nichts).

### R3-6 · Bot · Stand: im Kern (20:36)

- `BotKampf.naechster_zug(k, "stark")`: der starke Bot (Suche über die Züge einer Runde). Langsamer als `"voraus"` (bis etwa eine halbe Sekunde je Zug).
- `Bot.spiele_lauf(lauf, "stark", rng)` wählt Weg und Karten nach Bauweise.

### R3-7 · Was sich am Verhalten sonst ändert

- Rückzug holt weiter auf die Hand zurück, löst aber vorher die Abtritts-Wirkung aus (`abtritt` mit Grund `"befehl"`, dann `zurueck`).
- Kraft und Handgröße können sich ändern (stehen wie immer in `ansicht()`).
- Fast alle Menschen haben neue Texte und Werte. Der Bildschirm liest sie aus der Kartenansicht.

### R3-8 · Ergänzungen aus dem Bau (20:36, alles im Kern)

- **Erbe in der Bahn (neu):** Manche Abtritts-Wirkungen gelten dem **Nachfolger**, also dem Nächsten, der in dieser Bahn antritt (Rik: "+2 Angriff", Ansgar: "4 Schild"). Bis dahin liegt das Erbe in der Bahn.
  - `ansicht()["bahnen"][i]["erbe"]`: Liste kurzer Texte (`["+2 Angriff"]`), leer, wenn nichts wartet. Bitte als kleine Marke am leeren Platz zeigen.
  - Ereignis `erbe {"bahn", "text", "erbe": [Texte]}`: neuer Stand der Bahn (beim Hinterlassen mit `text`, beim Antreten des Nachfolgers mit leerer Liste; direkt danach kommen die Folgen wie `staerkung` oder `schild`).
  - Schlagwort `nachfolger`.
- **Kraft 4, Hand 6** (statt 3 und 5). Steht wie immer in `ansicht()`.
- **Vier Anführer:** Hedda (Schmiede), Ilse (Jäger), Berta (Bauern), Falk (Raufbolde). Kuno ist jetzt eine seltene Karte.
- **Weitere neue Schlagwörter:** `schildschlag` (schlägt mit Angriff plus Schild), `gesellig` (wirkt, wenn ein anderer antritt oder abtritt), dazu die vier Familien als Schlagwort (`jaeger`, `schmiede`, `bauern`, `raufbolde`).
- **Neue Angreifer** (alle `figur` = false, leihen sich vorhandene Bilder): `soeldner` (Brecher), `schildknecht` (deckt), `kopfjaeger` (Jagd), `eiswolf`, `frostriese` (Wucht), `fackeltraeger`, `henker` (Jagd), `eisenwand` (deckt), `sturmbock`, `kriegstrommler`; harte Gegner im dritten Abschnitt: `schwarzer_ritter`, `feldherr` (beide `figur` = true, Bilder von Raubritter und Hauptmann).
- **Neue Begegnungen:** drei Lehrkämpfe für die Reihen 0 und 1 (`streuner`, `wilddieb`, `landstreicher`), `kopfgeld`, `kriegstrommeln`. Jede Begegnung trägt weiter `stimmung`.
- **Neue Karten:** Befehle `zeichen` (markiert), `dornenhemd`, `durchhalten` (+Ausdauer), `feierabend` (alle treten ab). Entfallen ist keine Karte; fast alle haben neue Texte.
- **Neue Häuser** mit eigenem Zeichen: `jagdhuette` (`klauen`), `kate` (`mensch`), `schaenke` (`krone`). `haus`-Ereignisse im Kampf nennen diese ids, wenn ihr Vorteil auslöst (`kate` beim ersten Abtritt der Runde, `esse` beim Antritt eines Schmieds, `uebungsplatz` beim Schlag des ersten Menschen der Runde).
- **Stufen** (`Inhalt.stufen()`): 0 Grundspiel, 1 Verstärkung (ein Wartender mehr), 2 Magere Zeit (3 Essen weniger Beute), 3 Keine Ruhe (Rast bessert das Dorf nicht aus; `rast_ansicht()` meldet "Ausbessern" dann als nicht möglich), 4 Knappe Hand (eine Karte weniger je Runde). Stand Runde 3b.
- **`faehigkeit.schlagwort`** kann jetzt sein: `antritt`, `abtritt`, `jede_runde`, `rundenbeginn`, `toetet`, `getroffen`, `rache`, `gesellig`, `befehlston`, `sieg`.
- **Wacht** gibt es weiter (Kuno). **Panzer** trägt kein eigener Mensch mehr.
- Die Bots: `"zufall"`, `"faust"`, `"voraus"`, `"stark"`, und für Läufe `"stark:<familie>"`. Die Bauweisen `mauer`, `breit`, `opfer` und die alte Bauweise `stark` gibt es nicht mehr.

## Änderungen Runde 3b

Angelegt 21:44 (19.12.2026), nach der unabhängigen Prüfung (`docs/pruefung/BEFUNDE_1912_RUNDE3.md`), vor dem Bau. Alles hier wird so geliefert. Am Ende dieses Abschnitts steht die Zeile "Kern fertig" mit Uhrzeit, sobald alles im Kern und `check.sh` grün ist.

### 3b-1 · Phasenwechsel ohne geschenkte Runde

- Stirbt eine Gestalt, tritt die nächste **sofort mit ihrer eigenen ersten Absicht** an und handelt wie jeder andere Angreifer am Ende der Runde (kein `betaeubt`, kein `gehemmt` mehr beim Wechsel). Brand bleibt.
- Damit das absehbar ist, trägt jeder Angreifer mit weiteren Gestalten in `ansicht()` das Feld `"naechste_gestalt": {"name", "leben", "absicht": {"art", "wert"}}` (sonst `null`). Bitte am Angreifer klein zeigen (zum Beispiel als zweite, blassere Absicht hinter der aktuellen), damit der Spieler sieht, was ihn nach dem Wechsel erwartet.

### 3b-2 · Tod kostet das Dorf

- Stirbt ein Mensch (Verwundeter fällt), verliert das Dorf **dauerhaft Höchstleben** (3, Zahl in `content/zahlen.json`) und ebenso viel Leben. Neues Ereignis direkt nach `tod`: `dorf_max {"wert": -3, "dorf_leben_max", "dorf_leben"}`. `ansicht()["dorf_leben_max"]` sinkt entsprechend, der Lauf übernimmt es.

### 3b-3 · Schleifen sind zu

- **Jede Karte tritt höchstens einmal je Runde an.** Kommt ein Mensch in derselben Runde zurück auf die Hand, ist die Karte bis zur nächsten Runde **erschöpft**: Handkarte mit `"erschoepft": true`, `spielbar` = false, keine gültigen Ziele. Schlagwort `erschoepft`.
- **Jede Fähigkeit löst je Runde höchstens dreimal aus** (Zahl in `zahlen.json`). Darüber hinaus passiert nichts, auch kein `faehigkeit`-Ereignis.
- **Rückzug löst keine Abtritts-Wirkung mehr aus:** Ablauf `karte_gespielt`, `kraft`, `zurueck`. Kein `abtritt`-Ereignis. Der Grund `"befehl"` kommt bei `abtritt` nur noch von Feierabend.
- **Keine Karte vermehrt Kraft in derselben Runde.** Oswin kostet 0 und gibt keine Kraft mehr, Blutzoll zieht Karten, Rückzug+ zieht eine Karte.
- "Tritt jemand ab"-Wirkungen hängen nicht mehr an der Bahnreihenfolge: Treten mehrere zugleich ab (Feierabend, Rundenende), zählt jeder Abtritt für jeden, der vorher stand, auch für die Mitgehenden.

### 3b-4 · Kleinere Änderungen, die der Bildschirm sieht

- **Handkarten im Kampf zeigen die geltende Ausdauer** (Stufe "Kurzer Atem", Schänke eingerechnet). Außerhalb des Kampfes steht weiter der Grundwert.
- **Trommeln:** Wer in dieser Runde getrommelt wurde, zählt in derselben Runde nicht noch selbst herunter. Der Zähler nach dem `zaehler`-Ereignis des Trommelns ist also der Stand für die nächste Runde.
- **Abtritts-Ziehen am Rundenende:** Reihenfolge am Rundenende ist jetzt … Angreifer → Brand → Zermürbung → `abwerfen` → `ausdauer` und `abtritt` samt Folgen → Nachrücken → `schild_weg` → `runde`, `kraft`, `ziehen`. Karten, die ein Abtritt zieht, liegen damit in der nächsten Hand.
- **Markierung** ist gedeckelt (höchstens 6).
- **Wachturm** wirkt nur noch auf Nachrückende und Gerufene (Zähler +1), nicht auf die Angreifer zu Kampfbeginn.
- **Handgrenze** 12 statt 10. Karten, die nur ziehen, sind bei voller Hand nicht spielbar.
- Begegnungen wiederholen sich innerhalb eines Laufs nicht, kein harter Gegner kommt zweimal. Es gibt mehr Begegnungen und neue Namen; `stimmung` und `hintergrund` wie gehabt.
- Die Beute bevorzugt die Familie des Anführers und schon gesammelte Familien.
- Viele Karten haben neue Texte (Familienbindung). Keine neue Zielart, keine neue Absichtsart.

### 3b-5 · Nachträge aus dem Bau

- Jede Fähigkeit löst je Runde höchstens **dreimal** aus (nicht zweimal).
- Beim Phasenwechsel bleiben **Brand und Markierung** erhalten.
- Stufen neu: 2 Magere Zeit (1 Essen weniger Beute), 3 Keine Ruhe, 4 Morsche Palisade (Dorf 5 Höchstleben weniger; `kopf()["dorf_leben_max"]` zeigt es von Beginn an). "Kurzer Atem" und "Knappe Hand" gibt es nicht.
- Neue Begegnungen (mindestens acht je Abschnitt, vier Lehrkämpfe): `zuendler`, `viehdiebe`, `hinterhalt`, `soeldnerhaufen`, `schildreihe`, `nachtjagd`, `eisnacht`, `fackelzug`, `riesenschritt`. Alle tragen `stimmung`.
- Die Grundarten (Wolf, Plünderer, Wilderer, Brandstifter, Trommler) wachsen mit dem Abschnitt mit; ihre Zahlen stehen fertig gerechnet in `ansicht()`.
- Geänderte Karten: Oswin kostet 0; Rückzug "Zurück auf die Hand. Ziehe 1."; Blutzoll "Opfer 2: Ziehe 2."; Zeichen geben kostet 1; Ilse markiert den Schwächsten; Kuno, Yrsa, Bolko, Oswin zählen ihre Familie. Keine Aufwertung kostet mehr 0, außer die Karte kostet schon vorher 0.
- Häuser, die nur einer Familie nützen (Jagdhütte, Schänke, Esse, Gesindehaus), werden nur angeboten, wenn der Stapel diese Familie hat.

**Kern fertig: 23:21** (19.12.2026, letzter Stand nach der Hungerregel und den Stufen). `check.sh`: `TESTS OK 1370/1370`, `SIM OK laeufe=100 bots=4`, `PRUEFUNG BESTANDEN`. Regeln und Felder sind fest.
- **Mahlzeit (Nachtrag):** Jede fehlende Portion kostet jetzt immer 2 Dorfleben, zusätzlich zur Verwundung. `mahlzeit_essen()` liefert dann neben `verwundet` auch eine Folge `dorf`. `mahlzeit_ansicht()` bleibt gleich (`fehlt` mal 2 ist der Dorfschaden).

## Änderungen Runde 3c

Angelegt 23:57 (19.12.2026), nach der Nachprüfung von Hand, vor dem Bau. Die Namen sind fest. Am Ende steht "Kern fertig" mit Uhrzeit.

### 3c-1 · Vorschau zählt den Tod mit

- `vorschau_runde()` bekommt zwei Felder: `"niederlage": bool` (diese Runde zu beenden verliert den Lauf) und `"tote": [uid]` (wer endgültig stirbt; diese uids stehen auch in `faellt`).
- `"dorfschaden"` enthält jetzt auch die Dorfleben, die ein Tod kostet (3 je sterbendem Verwundeten). Bei `niederlage` = true ist `dorfschaden` mindestens das aktuelle Dorfleben, nie 0.
- `vorschau(karten_uid, ziel)` liefert dieselben beiden Felder `niederlage` und `tote` und rechnet den Tod ebenso in `dorfschaden` ein.

### 3c-2 · Mahlzeit vorab sehen

- `beute_ansicht()`, `zuzug_ansicht()` und `haendler_ansicht()` bekommen `"mahlzeit": {"essen": n, "portionen": n, "portionen_mit": n}`: Essen vor der nächsten Mahlzeit (bei der Beute ist die Beute schon eingerechnet), Portionen jetzt, Portionen mit einem Menschen mehr. Preise sind nicht eingerechnet. Ein Hungriger (Bolko) kostet eine Portion mehr als `portionen_mit`.

### 3c-3 · Regeln

- Die Obergrenze von drei Auslösern je Runde gilt **je Fähigkeit einer Kartenart**, nicht je Karte: Zwei gleiche Menschen teilen sich die drei.
- **Anführer kommen nicht mehr als Beute, im Zuzug oder beim Händler.** Es gibt im Lauf nur den gewählten.
- **Abtritts-Ziehen am Rundenende** kommt zusätzlich zur neuen Hand: Die nächste Hand hat dann eine Karte mehr (Ereignis `ziehen` wie bisher, erst das des Abtritts, dann das der neuen Runde).
- Zahlen: Raubritter und Hauptmann rund 34 Leben, Eiswolf stärker, Hauptgegner 22 / 26 / 28 Leben, Beute an Essen in den ersten Abschnitten 7 bis 9.


**Kern fertig (Runde 3c): 00:31** am 20.12. · `TESTS OK 1382/1382`, `SIM OK laeufe=100 bots=4`, `PRUEFUNG BESTANDEN` (`tools/check.sh`, 100 Läufe, erwartet jetzt 1382 Tests).

Abweichungen und Stand der Zahlen in 3c: `portionen_mit` ist immer `portionen + 1` (auch bei Menschen, die mehr kosten, zählt die Karte als eine Portion). Anführer kommen weder als Beute noch im Zuzug noch beim Händler (`hart_gewicht.anfuehrer` 0, `zuzug_gewicht.anfuehrer` 0). Leben: Raubritter 34, Hauptmann 34, Eiswolf 10 (Angriff 7), Hauptgegner 22/26/28; die übrigen Angreifer aus Abschnitt 2 und 3 wurden zum Ausgleich leichter (z. B. Winterkrieger 10, Frostriese 20, Feldherr 29). Starker Bot auf Grundstufe: 26 % (Ziel 30 bis 40 % knapp verfehlt).

## Änderungen Bildlieferung 21.12.2026

- Phasen des Hauptgegners können ein eigenes `bild` tragen. Beim Wechsel übernimmt der Angreifer es (`core/kampf_regeln.gd`, `besiegt`), `ansicht()` zeigt also immer das Bild der aktuellen Gestalt.
- `naechste_gestalt` trägt zusätzlich `"bild"` (Bild der nächsten Gestalt, sonst das jetzige). Der Bildschirm zeigt es auf der kleinen Tafel neben dem Hauptgegner.
- Angreifer mit eigenem Figurenbild liegen unter `res://art/gegner/<name>.jpg` und stehen in `FIGUR` in `ui/wappen.gd`.

