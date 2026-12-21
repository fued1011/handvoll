extends RefCounted
## Baut aus dem Kampf das Dictionary für den Bildschirm (siehe API.md, 2a).

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Schicht := preload("res://core/kampf_schicht.gd")
const Absicht := preload("res://core/kampf_absicht.gd")


static func einheit(k: Variant, u: Dictionary) -> Dictionary:
	var zust: Dictionary = {}
	for z: String in u["zustaende"]:
		if int(u["zustaende"][z]) > 0:
			zust[z] = int(u["zustaende"][z])
	var aus: Dictionary = {
		"uid": u["uid"], "id": u["id"], "name": u["name"], "bild": u["bild"],
		"leben": u["leben"], "leben_max": u["leben_max"], "schild": u["schild"],
		"schlagworte": (u["schlagworte"] as Array).duplicate(), "zustaende": zust,
	}
	if u["seite"] == "eigen":
		aus["angriff"] = u["angriff"]
		aus["frisch"] = u["frisch"]
		var sz: Variant = Regeln.schlagziel(k, u) if int(u["angriff"]) > 0 else null
		aus["ausdauer"] = u["ausdauer"]
		aus["ausdauer_max"] = u["ausdauer_max"]
		aus["tritt_ab"] = int(u["ausdauer"]) <= 1
		aus["familie"] = u["familie"]
		aus["schlaegt"] = sz != null
		aus["schlagziel"] = 0 if sz == null else int(sz["uid"])
		aus["schlagziel_bahn"] = -1 if sz == null else int(sz["bahn"])
		aus["dornen"] = u["dornen"]
		aus["panzer"] = u["panzer"]
		aus["verwundet"] = u["karte"]["wund"]
		aus["aufgewertet"] = u["karte"]["plus"]
	else:
		var ab: Dictionary = Absicht.absicht_mit_zielen(k, u)
		aus["wartet"] = int(u["bahn"]) < 0
		aus["naechste_gestalt"] = null
		if int(u["phase"]) < (u["phasen"] as Array).size():
			var p: Dictionary = u["phasen"][int(u["phase"])]
			aus["naechste_gestalt"] = {"name": p.get("name", u["name"]), "leben": int(p["leben"]), "bild": p.get("bild", u["bild"]),
				"absicht": {"art": p["muster"][0]["art"], "wert": int(p["muster"][0]["wert"])}}
		aus["figur"] = u["figur"]
		aus["dornen"] = u["dornen"]
		aus["panzer"] = u["panzer"]
		aus["angriff"] = _angriff_anzeige(u)
		aus["zaehler"] = u["zaehler"]
		aus["zaehler_max"] = u["zaehler_max"]
		aus["absicht"] = ab
		aus["hart"] = u["hart"]
	return aus


## Angriffswert für die Marke: der nächste Angriff im Muster, sonst 0.
static func _angriff_anzeige(u: Dictionary) -> int:
	var muster: Array = u["muster"]
	for i: int in muster.size():
		var m: Dictionary = muster[(int(u["muster_i"]) + i) % muster.size()]
		if m["art"] == "angriff":
			return int(m["wert"]) + int(u["staerke"])
	return 0


static func karten(k: Variant, liste: Array, sortiert: bool) -> Array:
	var aus: Array = []
	for karte: Dictionary in liste:
		var a: Dictionary = Inhalt.ansicht_von(karte)
		a["spielbar"] = false
		a["erschoepft"] = k.angetreten.has(int(karte["uid"]))
		if a["art"] == "mensch":
			a["ausdauer"] = Schicht.geltende_ausdauer(k, Inhalt.werte(karte["id"], karte["plus"]))
		aus.append(a)
	if sortiert:
		aus.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
			return str(x["name"]) < str(y["name"]) if x["name"] != y["name"] else int(x["uid"]) < int(y["uid"]))
	return aus


static func ansicht(k: Variant) -> Dictionary:
	var b: Dictionary = Inhalt.begegnung(k.begegnung_id)
	var hand: Array = karten(k, k.hand, false)
	for a: Dictionary in hand:
		a["spielbar"] = k.kann_spielen(int(a["uid"]))
	var bahnen: Array = []
	for i: int in 3:
		var m: Variant = k.bahnen[i]["mensch"]
		var g: Variant = k.bahnen[i]["angreifer"]
		bahnen.append({"bahn": i, "erbe": Schicht.erbe_texte(k, i),
			"mensch": null if m == null else einheit(k, m),
			"angreifer": null if g == null else einheit(k, g)})
	var wartende: Array = []
	for w: Dictionary in k.wartende:
		wartende.append(einheit(k, w))
	return {
		"runde": k.runde, "kraft": k.kraft, "kraft_max": k.kraft_max, "kraft_naechste": k.kraft_naechste,
		"dorf_leben": k.dorf_leben, "dorf_leben_max": k.dorf_leben_max, "essen": k.essen,
		"name": b["name"], "hintergrund": b["hintergrund"], "stufe": b["stufe"], "stimmung": b.get("stimmung", "abend"),
		"hand": hand, "stapel": k.stapel.size(), "ablage": k.ablage.size(),
		"stapel_karten": karten(k, k.stapel, true), "ablage_karten": karten(k, k.ablage, true),
		"bahnen": bahnen, "wartende": wartende,
		"zermuerbung": k.zermuerbung(),
		"verbraucht": k.verbraucht.size(), "verbraucht_karten": karten(k, k.verbraucht, true),
		"vorbei": k.ausgang_ != "", "ausgang": k.ausgang_,
	}
