extends RefCounted
## Lädt die Inhalte aus content/*.json und baut Kartenansichten.
## Alles static, damit Kern, Tests und Bildschirm denselben Stand lesen.

const ORDNER := "res://content/"
const DATEIEN: Array[String] = ["karten", "angreifer", "begegnungen", "haeuser", "ereignisse", "schlagworte", "zahlen"]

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
		"hilfe": {"kosten": int(w["hilfe"]["kosten"]), "text": w["hilfe"]["text"]} if _hilfe_gilt(w) else null,
	}


static func _hilfe_gilt(w: Dictionary) -> bool:
	return w.has("hilfe") and str(zahl("mensch_auf_besetzt")) == "hilfe"


## Ansicht einer Karte des Stapels: {uid, id, plus, wund}.
static func ansicht_von(k: Dictionary) -> Dictionary:
	var a: Dictionary = karten_ansicht(k["id"], k["plus"], k["wund"])
	a["uid"] = k["uid"]
	return a


static func neue_karte(uid: int, id: String, aufgewertet: bool = false) -> Dictionary:
	return {"uid": uid, "id": id, "plus": aufgewertet, "wund": false}
