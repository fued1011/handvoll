extends RefCounted
## Erfundene Kampfstände in der Form von ansicht(): volle Hand, drei Bahnen, viele Wartende, Zustände, Verwundete.
## Nur für die Sichtprüfung im Durchlauf, nicht im Spiel erreichbar.

const Inhalt := preload("res://core/inhalt.gd")

static func _mensch(uid: int, id: String, felder: Dictionary = {}) -> Dictionary:
	var k: Dictionary = Inhalt.karten_ansicht(id)
	var m := {"uid": uid, "id": id, "name": k.name, "bild": k.bild, "angriff": k.angriff, "leben": k.leben, "leben_max": k.leben, "schild": 0,
		"schlagworte": k.schlagworte, "zustaende": {}, "frisch": false, "schlaegt": true, "verwundet": false, "aufgewertet": false,
		"ausdauer": 2, "ausdauer_max": 3, "tritt_ab": false, "familie": k.get("familie", "")}
	m.merge(felder, true)
	return m

static func _feind(uid: int, name: String, bild: String, a: int, l: int, z: int, absicht: Dictionary, felder: Dictionary = {}) -> Dictionary:
	var f := {"uid": uid, "id": "x", "name": name, "bild": "res://art/%s.jpg" % bild, "angriff": a, "leben": l, "leben_max": l + 3, "schild": 0, "schlagworte": [],
		"zustaende": {}, "zaehler": z, "zaehler_max": 3, "absicht": absicht, "hart": false}
	f.merge(felder, true)
	return f

## Hand aus acht Karten: alle Karten des Spiels der Reihe nach, ab "ab".
static func hand(ab: int) -> Array:
	var ids: Array = Inhalt.alle_karten()
	var aus: Array = []
	for i in 8:
		var k: Dictionary = Inhalt.karten_ansicht(ids[(ab + i) % ids.size()], i % 3 == 2, i % 4 == 3)
		k["uid"] = 500 + ab + i
		k["spielbar"] = i != 5
		aus.append(k)
	aus[1]["name"] = "Schwester Ottilie von Hohenau"
	return aus

static func ansicht() -> Dictionary:
	return {"runde": 7, "kraft": 2, "kraft_max": 4, "kraft_naechste": 1, "dorf_leben": 9, "dorf_leben_max": 30, "essen": 5,
		"name": "Das Winterheer", "hintergrund": "res://art/lagen/winterheer.jpg", "stufe": "haupt", "hand": hand(0), "stapel": 14, "ablage": 9,
		"stapel_karten": [], "ablage_karten": [],
		"bahnen": [
			{"bahn": 0, "erbe": ["+2 Angriff", "3 Schild"], "mensch": _mensch(1, "kuno", {"schild": 5, "leben": 3, "verwundet": true, "schlagziel": 1001}),
				"angreifer": _feind(1001, "Heerführer", "lagen/winterheer", 7, 38, 1, {"art": "angriff", "wert": 7, "ziel": 1}, {"id": "winterheer", "hart": true, "naechste_gestalt": {"name": "Der Wolfspelz", "leben": 30, "absicht": {"art": "dorf", "wert": 8}}, "schild": 4, "zustaende": {"wut": 3}, "schlagworte": ["panzer", "wucht", "standhaft"]})},
			{"bahn": 1, "mensch": _mensch(2, "ilse", {"zustaende": {"brand": 2}, "ausdauer": 1, "tritt_ab": true}),
				"angreifer": _feind(1002, "Brandstifter", "gegner/brandstifter", 0, 6, 2, {"art": "brand", "wert": 3, "ziel": 2}, {"id": "brandstifter", "zustaende": {"gift": 2, "betaeubt": 1, "gehemmt": 1}})},
			{"bahn": 2, "erbe": ["+1 Ausdauer"], "mensch": _mensch(3, "runa", {"angriff": 5, "aufgewertet": true, "schlagziel": 1003}),
				"angreifer": _feind(1003, "Wilderer", "gegner/wilderer", 3, 4, 1, {"art": "dorf", "wert": 3, "ziel": 0}, {"id": "schuetze"})}],
		"wartende": [
			_feind(1004, "Wolf", "gegner/wolf", 3, 4, 1, {"art": "angriff", "wert": 3, "ziel": -1}, {"id": "wolf"}),
			_feind(1005, "Plünderer", "gegner/pluenderer", 4, 7, 2, {"art": "stehlen", "wert": 3, "ziel": -1}, {"id": "pluenderer"}),
			_feind(1006, "Trommler", "gegner/trommler", 1, 5, 2, {"art": "trommeln", "wert": 1, "ziel": -1}, {"id": "trommler"}),
			_feind(1007, "Rammbock", "lagen/belagerung", 9, 14, 4, {"art": "dorf", "wert": 9, "ziel": 0}, {"id": "rammbock"}),
			_feind(1008, "Raubritter", "lagen/raubritter", 6, 12, 3, {"art": "flaeche", "wert": 2, "ziel": -1}, {"id": "geharnischter", "schlagworte": ["panzer"]}),
			_feind(1009, "Seuche", "gegner/seuchentraeger", 0, 5, 2, {"art": "heilen", "wert": 3, "ziel": -1}, {"id": "seuchentraeger"}),
			_feind(1010, "Wolf", "gegner/wolf", 3, 4, 1, {"art": "rufen", "wert": 2, "ziel": -1}, {"id": "leitwolf"}),
			_feind(1011, "Wolf", "gegner/wolf", 3, 4, 1, {"art": "staerken", "wert": 2, "ziel": -1}, {"id": "winterkrieger"})],
		"vorbei": false, "ausgang": ""}
