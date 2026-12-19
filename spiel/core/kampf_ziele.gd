extends RefCounted
## Welche Ziele eine Handkarte hat und was jedes kostet. `k` ist der Kampf.

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const AUFHALTEN: Array[String] = ["verzoegern", "betaeuben"]


static func gueltige(k: Variant, karte: Dictionary) -> Array:
	var w: Dictionary = Inhalt.werte(karte["id"], karte["plus"])
	var kosten: int = int(w["kosten"])
	var aus: Array = []
	if w["art"] == "mensch":
		var modus: String = str(Inhalt.zahl("mensch_auf_besetzt"))
		if k.angetreten.has(int(karte["uid"])):
			return []   # erschöpft: jede Karte tritt höchstens einmal je Runde an
		for i: int in 3:
			var m: Variant = k.bahnen[i]["mensch"]
			if m == null:
				aus.append({"art": "bahn", "bahn": i, "kosten": kosten})
			elif modus == "abloesen":
				aus.append({"art": "abloesen", "bahn": i, "uid": m["uid"], "kosten": kosten})
			elif modus == "hilfe" and w.has("hilfe") and _passt_mensch(k, w["hilfe"]["wirkungen"], m):
				aus.append({"art": "hilfe", "bahn": i, "uid": m["uid"], "kosten": int(w["hilfe"]["kosten"])})
		return aus
	var wirk: Array = w["wirkungen"]
	var art: String = str(w.get("ziel_art", "keins"))
	if art == "keins":
		if _nur_aufhalten(wirk, "alle_angreifer") and not Regeln.angreifer_im_feld(k).any(_frei):
			return []
		if wirk.all(func(x: Dictionary) -> bool: return x["tu"] == "ziehen") and k.hand.size() - 1 >= k.hand_max:
			return []   # nur ziehen bei voller Hand wäre verschenkt
		return [{"art": "keins", "kosten": kosten}]
	for i: int in 3:
		var m: Variant = k.bahnen[i]["mensch"]
		var a: Variant = k.bahnen[i]["angreifer"]
		match art:
			"eigener":
				if m != null and _passt_mensch(k, wirk, m):
					aus.append({"art": "eigener", "bahn": i, "uid": m["uid"], "kosten": kosten})
			"angreifer":
				if a != null and (_frei.call(a) or not _nur_aufhalten(wirk, "ziel")):
					aus.append({"art": "angreifer", "bahn": i, "uid": a["uid"], "kosten": kosten})
			"eigener_bahn":
				if m != null:
					for j: int in 3:
						if j != i:
							aus.append({"art": "eigener_bahn", "bahn": i, "uid": m["uid"], "nach": j, "kosten": kosten})
	return aus


static func _frei(a: Dictionary) -> bool:
	return int(a["zustaende"].get("gehemmt", 0)) == 0


## Karte tut nichts außer aufhalten (dann sind gehemmte Angreifer kein Ziel).
static func _nur_aufhalten(wirk: Array, ziel: String) -> bool:
	for w: Dictionary in wirk:
		if w.get("ziel", "keins") == ziel and not AUFHALTEN.has(w["tu"]):
			return false
		if w.get("ziel", "keins") != ziel and w["tu"] != "ziehen":
			return false
	return true


## Ein Schlag braucht einen Gegner, ein Opfer muss überlebt werden.
static func _passt_mensch(k: Variant, wirk: Array, m: Dictionary) -> bool:
	var nur_schlag: bool = true
	for w: Dictionary in wirk:
		var auf_ihn: bool = ["ziel", "selbst"].has(w.get("ziel", "keins"))
		if w["tu"] == "opfer" and auf_ihn and int(m["leben"]) <= int(w["wert"]):
			return false
		if not (w["tu"] == "schlag" and auf_ihn):
			nur_schlag = false
	if nur_schlag:
		return int(m["angriff"]) > 0 and Regeln.schlagziel(k, m) != null
	return true


static func passend(k: Variant, karte: Dictionary, ziel: Dictionary) -> Dictionary:
	for z: Dictionary in gueltige(k, karte):
		if z["art"] == "keins":
			return z
		if int(z["bahn"]) == int(ziel.get("bahn", -1)) and int(z.get("nach", -1)) == int(ziel.get("nach", -1)):
			return z
	return {}
