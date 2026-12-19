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

