extends RefCounted
## Lädt die Inhalte aus content/*.json und baut Kartenansichten.
## Alles static, damit Kern, Tests und Bildschirm denselben Stand lesen.

const ORDNER := "res://content/"
const DATEIEN: Array[String] = ["karten", "angreifer", "begegnungen", "haeuser", "ereignisse", "schlagworte", "zahlen", "familien", "stufen"]

static var _daten: Dictionary = {}


static func _lade() -> void:
	if not _daten.is_empty():
		return
	for name: String in DATEIEN:
		var text: String = FileAccess.get_file_as_string(ORDNER + name + ".json")
		var wert: Variant = JSON.parse_string(text)
		if typeof(wert) != TYPE_DICTIONARY:
			push_error("Inhalt: " + name + ".json ist nicht lesbar")
			wert = {}
		_daten[name] = wert


static func tabelle(name: String) -> Dictionary:
	_lade()
	return _daten[name]


static func zahl(schluessel: String) -> Variant:
	return tabelle("zahlen")[schluessel]


static func zahl_int(schluessel: String) -> int:
	return int(tabelle("zahlen")[schluessel])


static func karte(id: String) -> Dictionary:
	return tabelle("karten")[id]


static func alle_karten() -> Array:
	return tabelle("karten").keys()


static func angreifer(id: String) -> Dictionary:
	return tabelle("angreifer")[id]


static func begegnung(id: String) -> Dictionary:
	return tabelle("begegnungen")[id]


static func ereignis(id: String) -> Dictionary:
	return tabelle("ereignisse")[id]


static func schlagworte() -> Dictionary:
	var aus: Dictionary = {}
	for id: String in tabelle("schlagworte"):
		aus[id] = schlagwort(id)
	return aus


static func schlagwort(id: String) -> Dictionary:
	var roh: Dictionary = tabelle("schlagworte").get(id, {"name": id, "text": ""})
	return {"id": id, "name": roh["name"], "text": roh["text"]}


static func haus(id: String) -> Dictionary:
	var roh: Dictionary = tabelle("haeuser")[id]
	return {"id": id, "name": roh["name"], "text": roh["text"], "bild": roh.get("bild", ""), "zeichen": roh.get("zeichen", "")}


static func haus_bonus(id: String) -> Dictionary:
	return tabelle("haeuser")[id].get("bonus", {})


## Kartendaten mit eingerechneter Aufwertung (Felder aus "plus" überschreiben).
static func werte(id: String, aufgewertet: bool = false) -> Dictionary:
	var roh: Dictionary = karte(id)
	var aus: Dictionary = roh.duplicate(true)
	aus.erase("plus")
	if aufgewertet:
		var plus: Dictionary = roh.get("plus", {})
		for k: String in plus:
			aus[k] = plus[k]
		aus["name"] = str(roh["name"]) + "+"
	aus["id"] = id
	if not aus.has("bild"):
		aus["bild"] = ("res://art/menschen/" + id + ".jpg") if roh["art"] == "mensch" else ""
	return aus


static func leben_der_karte(id: String, aufgewertet: bool, verwundet: bool) -> int:
	var w: Dictionary = werte(id, aufgewertet)
	var leben: int = int(w.get("leben", 0))
	if verwundet:
		leben = maxi(1, leben - zahl_int("wunde_leben"))
	return leben


static func karten_ansicht(id: String, aufgewertet: bool = false, verwundet: bool = false) -> Dictionary:
	var w: Dictionary = werte(id, aufgewertet)
	var mensch: bool = w["art"] == "mensch"
	return {
		"uid": 0, "id": id, "art": w["art"], "name": w["name"], "rolle": w.get("rolle", ""),
		"bild": w["bild"], "zeichen": w.get("zeichen", ""),
		"kosten": int(w["kosten"]), "angriff": int(w.get("angriff", 0)),
		"leben": leben_der_karte(id, aufgewertet, verwundet) if mensch else 0,
		"text": w.get("text", ""), "schlagworte": w.get("schlagworte", []).duplicate(),
		"aufgewertet": aufgewertet, "verwundet": verwundet,
		"seltenheit": w.get("seltenheit", "gewoehnlich"),
		"ziel_art": "bahn" if mensch else str(w.get("ziel_art", "keins")),
		"spielbar": false,
		"hilfe": null,
		"ausdauer": int(w.get("ausdauer", zahl_int("ausdauer_standard"))) if mensch else 0,
		"familie": str(w.get("familie", "")),
	}


## Die vier Familien: id -> {id, name, text, zeichen}.
static func familien() -> Dictionary:
	var aus: Dictionary = {}
	for id: String in tabelle("familien"):
		var f: Dictionary = tabelle("familien")[id]
		aus[id] = {"id": id, "name": f["name"], "text": f["text"], "zeichen": f["zeichen"]}
	return aus


## Stufen nach einem Sieg: Liste ab Stufe 0, jede mit einer zusätzlichen Regel.
static func stufen() -> Array:
	var aus: Array = []
	var roh: Array = tabelle("stufen")["stufen"]
	for i: int in roh.size():
		aus.append({"stufe": i, "name": roh[i]["name"], "text": roh[i]["text"], "zeichen": roh[i].get("zeichen", "")})
	return aus


## Summe der Zusatzregeln bis einschließlich dieser Stufe (Schlüssel wie bei Häusern).
static func stufen_bonus(stufe: int) -> Dictionary:
	var aus: Dictionary = {}
	var roh: Array = tabelle("stufen")["stufen"]
	for i: int in mini(stufe + 1, roh.size()):
		var b: Dictionary = roh[i].get("bonus", {})
		for s: String in b:
			aus[s] = int(aus.get(s, 0)) + int(b[s])
	return aus


## Ansicht einer Karte des Stapels: {uid, id, plus, wund}.
static func ansicht_von(k: Dictionary) -> Dictionary:
	var a: Dictionary = karten_ansicht(k["id"], k["plus"], k["wund"])
	a["uid"] = k["uid"]
	return a


static func neue_karte(uid: int, id: String, aufgewertet: bool = false) -> Dictionary:
	return {"uid": uid, "id": id, "plus": aufgewertet, "wund": false}
