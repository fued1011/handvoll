extends RefCounted
## Grundregeln eines Kampfes: Einheiten, Schaden, Schläge, Fallen, Ziehen.
## Alles static; `k` ist der Kampf (core/kampf.gd). Querverweise laufen über `k`,
## damit sich die Skripte nicht gegenseitig laden.

const Inhalt := preload("res://core/inhalt.gd")
const DURCH: Array[String] = ["brand", "opfer", "hunger"]


static func menschen(k: Variant) -> Array:
	var aus: Array = []
	for b: Dictionary in k.bahnen:
		if b["mensch"] != null:
			aus.append(b["mensch"])
	return aus


static func angreifer_im_feld(k: Variant) -> Array:
	var aus: Array = []
	for b: Dictionary in k.bahnen:
		if b["angreifer"] != null:
			aus.append(b["angreifer"])
	return aus


static func finde(k: Variant, uid: int) -> Variant:
	for b: Dictionary in k.bahnen:
		for seite: String in ["mensch", "angreifer"]:
			var u: Variant = b[seite]
			if u != null and int(u["uid"]) == uid:
				return u
	for a: Dictionary in k.wartende:
		if int(a["uid"]) == uid:
			return a
	return null


static func hat(u: Dictionary, schlagwort: String) -> bool:
	return (u["schlagworte"] as Array).has(schlagwort)


static func neuer_mensch(karte: Dictionary, bahn: int) -> Dictionary:
	var w: Dictionary = Inhalt.werte(karte["id"], karte["plus"])
	var leben: int = Inhalt.leben_der_karte(karte["id"], karte["plus"], karte["wund"])
	var worte: Array = w.get("schlagworte", []).duplicate()
	var ausdauer: int = int(w.get("ausdauer", Inhalt.zahl_int("ausdauer_standard")))
	return {
		"ausdauer": ausdauer, "ausdauer_max": ausdauer, "familie": str(w.get("familie", "")), "ausgeloest": {},
		"uid": int(karte["uid"]), "id": karte["id"], "seite": "eigen", "name": w["name"], "bild": w["bild"],
		"angriff": int(w.get("angriff", 0)), "leben": leben, "leben_max": leben, "schild": 0,
		"schlagworte": worte, "zustaende": {}, "frisch": false,
		"panzer": int(w.get("panzer", 0)), "dornen": int(w.get("dornen", 0)),
		"faehigkeiten": w.get("faehigkeiten", []), "karte": karte, "bahn": bahn, "weg": false,
	}


static func neuer_angreifer(k: Variant, id: String) -> Dictionary:
	var d: Dictionary = Inhalt.angreifer(id)
	var muster: Array = d["muster"]
	var z: int = int(muster[0]["zaehler"])
	var uid: int = k.naechste_uid
	k.naechste_uid += 1
	# Die Grundarten (Wolf, Plünderer ...) wachsen mit dem Abschnitt mit; alle anderen haben eigene Zahlen.
	var plus: Dictionary = Inhalt.zahl("abschnitt_staerke")[str(k.abschnitt)] if d.get("grund", false) else {"leben": 100, "angriff": 0}
	var leben: int = int(round(int(d["leben"]) * int(plus["leben"]) / 100.0))
	return {
		"uid": uid, "id": id, "seite": "feind", "name": d["name"], "bild": d["bild"],
		"staerke": int(plus["angriff"]), "leben": leben, "leben_max": leben, "schild": 0,
		"schlagworte": d.get("schlagworte", []).duplicate(), "zustaende": {},
		"muster": muster, "muster_i": 0, "zaehler": z, "zaehler_max": z,
		"hart": bool(d.get("hart", false)), "panzer": int(d.get("panzer", 0)), "dornen": int(d.get("dornen", 0)),
		"phasen": d.get("phasen", []), "phase": 0, "bahn": -1, "weg": false, "figur": bool(d.get("figur", false)),
	}


## Zieht Schaden ab, ohne Ereignis und ohne Folgen. durch = an Panzer und Schild vorbei.
static func nimm(ziel: Dictionary, wert: int, durch: bool) -> Dictionary:
	var w: int = maxi(0, wert)
	var geblockt: int = 0
	var zust: Dictionary = ziel.get("zustaende", {})
	if not durch and w > 0:
		w += int(zust.get("markiert", 0))
		var schutz: int = mini(int(zust.get("geschuetzt", 0)), maxi(0, w - 1))
		w -= schutz
		geblockt += schutz
	if not durch:
		var p: int = mini(int(ziel["panzer"]), maxi(0, w - 1))   # Panzer lässt immer 1 durch
		w -= p
		var s: int = mini(int(ziel["schild"]), w)
		ziel["schild"] = int(ziel["schild"]) - s
		w -= s
		geblockt += p + s
	var verlust: int = mini(w, int(ziel["leben"]))
	ziel["leben"] = int(ziel["leben"]) - verlust
	return {"geblockt": geblockt, "verlust": verlust, "ueber": w - verlust}


## Schaden ohne Schlag, mit Ereignis und Folgen.
static func schaden(k: Variant, ziel: Dictionary, wert: int, quelle: String) -> void:
	if ziel["weg"] or wert <= 0:
		return
	var r: Dictionary = nimm(ziel, wert, DURCH.has(quelle))
	k.e.append({"art": "schaden", "auf": ziel["uid"], "wert": wert, "geblockt": r["geblockt"],
		"verlust": r["verlust"], "leben": ziel["leben"], "schild": ziel["schild"], "quelle": quelle})
	nach_schaden(k, ziel, int(r["verlust"]))


## Folgen eines Treffers. Gibt true zurück, wenn das Ziel dadurch endgültig weg ist.
static func nach_schaden(k: Variant, ziel: Dictionary, verlust: int) -> bool:
	if ziel["weg"]:
		return false
	if int(ziel["leben"]) <= 0:
		if ziel["seite"] == "eigen":
			faellt(k, ziel)
			return true
		return besiegt(k, ziel)
	if verlust > 0 and ziel["seite"] == "eigen":
		k.ausloesen(ziel, "getroffen")
	return false


static func dorf_schaden(k: Variant, wert: int, von: int) -> void:
	if wert <= 0 or k.ausgang_ == "niederlage":
		return
	var w: int = maxi(1, wert - k.bonus_wert("dorfschaden_minus"))
	if w < wert:
		k.e.append({"art": "haus", "id": "palisade"})
	k.dorf_leben = maxi(0, k.dorf_leben - w)
	k.dorfschaden += w
	k.e.append({"art": "dorfschaden", "wert": w, "dorf_leben": k.dorf_leben, "von": von})
	if k.dorf_leben <= 0:
		k.ausgang_ = "niederlage"


## Wen ein eigener Mensch schlägt: nur den Angreifer gegenüber. Fernschuss: den Schwächsten, egal wo.
static func schlagziel(k: Variant, m: Dictionary) -> Variant:
	if not hat(m, "fernschuss"):
		return k.bahnen[int(m["bahn"])]["angreifer"]
	var bester: Variant = null
	for a: Dictionary in angreifer_im_feld(k):
		if bester == null or int(a["leben"]) < int(bester["leben"]):
			bester = a
	return bester


## Ein eigener Mensch schlägt zu (Doppelschlag, Fernschuss, Dornen, Auslöser).
static func schlag_mensch(k: Variant, m: Dictionary) -> void:
	var anzahl: int = 2 if hat(m, "doppelschlag") else 1
	for i: int in anzahl:
		if m["weg"] or k.ausgang_ != "" or int(m["angriff"]) <= 0:
			return
		var t: Variant = schlagziel(k, m)
		if t == null:
			return
		var kraft: int = int(m["angriff"]) + (int(m["schild"]) if hat(m, "schildschlag") else 0)
		var r: Dictionary = nimm(t, kraft, false)
		k.e.append({"art": "angriff", "von": m["uid"], "auf": t["uid"], "von_bahn": m["bahn"], "auf_bahn": t["bahn"],
			"seite": "eigen", "schaden": kraft, "geblockt": r["geblockt"], "verlust": r["verlust"],
			"leben": t["leben"], "schild": t["schild"]})
		var dornen: int = int(t["dornen"])
		var getoetet: bool = nach_schaden(k, t, int(r["verlust"]))
		if dornen > 0:
			schaden(k, m, dornen, "dornen")
		if not m["weg"]:
			k.ausloesen(m, "schlag")
			if getoetet:
				k.ausloesen(m, "toetet")


static func faellt(k: Variant, m: Dictionary) -> void:
	m["weg"] = true
	var bahn: int = int(m["bahn"])
	k.bahnen[bahn]["mensch"] = null
	k.e.append({"art": "fall", "uid": m["uid"], "bahn": bahn})
	var karte: Dictionary = m["karte"]
	if karte["wund"]:
		k.tot.append(int(m["uid"]))
		k.e.append({"art": "tod", "uid": m["uid"], "name": m["name"]})
		# Jeder Tote kostet das Dorf dauerhaft Höchstleben: Verwundete sind keine Wegwerfblocker.
		var preis: int = Inhalt.zahl_int("tod_dorf_max")
		k.dorf_leben_max = maxi(1, k.dorf_leben_max - preis)
		k.dorf_leben = maxi(0, k.dorf_leben - preis)
		k.e.append({"art": "dorf_max", "wert": -preis, "dorf_leben_max": k.dorf_leben_max, "dorf_leben": k.dorf_leben})
		if k.dorf_leben <= 0:
			k.ausgang_ = "niederlage"
	else:
		karte["wund"] = true
		k.verwundet.append(int(m["uid"]))
		k.e.append({"art": "verwundet", "uid": m["uid"]})
	k.gefallen.append(karte)
	k.ausloesen(m, "fall")
	var staerke: int = k.bonus_wert("fall_staerke")
	for o: Dictionary in menschen(k):
		k.ausloesen(o, "freund_faellt", m)
		if staerke > 0 and not o["weg"]:
			staerken(k, o, staerke, 0)
	if staerke > 0:
		k.e.append({"art": "haus", "id": "kapelle"})


## Angreifer bei 0 Leben: nächste Phase oder endgültig besiegt (dann true).
static func besiegt(k: Variant, a: Dictionary) -> bool:
	var phasen: Array = a["phasen"]
	if int(a["phase"]) < phasen.size():
		var p: Dictionary = phasen[int(a["phase"])]
		a["phase"] = int(a["phase"]) + 1
		a["name"] = p.get("name", a["name"])
		a["bild"] = p.get("bild", a["bild"])
		a["leben"] = int(p["leben"])
		a["leben_max"] = int(p["leben"])
		a["panzer"] = int(p.get("panzer", a["panzer"]))
		a["schlagworte"] = p.get("schlagworte", a["schlagworte"]).duplicate()
		a["muster"] = p["muster"]
		a["muster_i"] = 0
		a["zaehler"] = int(p["muster"][0]["zaehler"])
		a["zaehler_max"] = a["zaehler"]
		# Die neue Gestalt handelt ohne Pause mit ihrer ersten Absicht; die Ansicht zeigt sie vorher
		# (naechste_gestalt). Ein Wechsel im eigenen Zug schenkt keine Runde. Brand und Markierung bleiben.
		var bleibt: Dictionary = {}
		for z: String in ["brand", "markiert"]:
			if int(a["zustaende"].get(z, 0)) > 0:
				bleibt[z] = a["zustaende"][z]
		a["zustaende"] = bleibt
		k.e.append({"art": "phase", "uid": a["uid"], "phase": a["phase"], "name": a["name"], "einheit": k.einheit_ansicht(a)})
		return false
	a["weg"] = true
	var bahn: int = int(a["bahn"])
	if bahn >= 0:
		k.bahnen[bahn]["angreifer"] = null
	else:
		k.wartende.erase(a)
	k.e.append({"art": "besiegt", "uid": a["uid"], "bahn": bahn})
	schutz_neu(k)
	return true


## Angreifer mit "schuetzt" decken ihre Nachbarn: Zustand geschuetzt, solange er steht.
static func schutz_neu(k: Variant) -> void:
	for i: int in 3:
		var a: Variant = k.bahnen[i]["angreifer"]
		if a == null:
			continue
		var wert: int = 0
		for nb: int in [i - 1, i + 1]:
			if nb >= 0 and nb <= 2 and k.bahnen[nb]["angreifer"] != null and hat(k.bahnen[nb]["angreifer"], "schuetzt"):
				wert = Inhalt.zahl_int("schutz_wert")
		var z: Dictionary = a["zustaende"]
		if int(z.get("geschuetzt", 0)) != wert:
			if wert > 0:
				z["geschuetzt"] = wert
			else:
				z.erase("geschuetzt")
			k.e.append({"art": "zustand", "auf": a["uid"], "zustand": "geschuetzt", "wert": wert})


static func staerken(k: Variant, u: Dictionary, angriff: int, leben: int) -> void:
	if u["seite"] == "eigen":
		u["angriff"] = maxi(0, int(u["angriff"]) + angriff)
	else:
		u["staerke"] = int(u["staerke"]) + angriff
	u["leben_max"] = int(u["leben_max"]) + leben
	u["leben"] = int(u["leben"]) + leben
	var z: Dictionary = u["zustaende"]
	z["wut"] = int(z.get("wut", 0)) + angriff
	k.e.append({"art": "staerkung", "auf": u["uid"], "angriff": angriff, "leben": leben,
		"angriff_neu": k.einheit_ansicht(u)["angriff"], "leben_neu": u["leben"], "leben_max_neu": u["leben_max"]})
