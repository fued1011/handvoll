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
	return {
		"uid": int(karte["uid"]), "id": karte["id"], "seite": "eigen", "name": w["name"], "bild": w["bild"],
		"angriff": int(w.get("angriff", 0)), "leben": leben, "leben_max": leben, "schild": 0,
		"schlagworte": worte, "zustaende": {}, "frisch": not worte.has("eilig"),
		"panzer": int(w.get("panzer", 0)), "dornen": int(w.get("dornen", 0)),
		"faehigkeiten": w.get("faehigkeiten", []), "karte": karte, "bahn": bahn, "weg": false,
	}


static func neuer_angreifer(k: Variant, id: String) -> Dictionary:
	var d: Dictionary = Inhalt.angreifer(id)
	var muster: Array = d["muster"]
	var z: int = int(muster[0]["zaehler"])
	var uid: int = k.naechste_uid
	k.naechste_uid += 1
	# Spätere Abschnitte des Wegs machen dieselben Angreifer zäher und härter (content/zahlen.json).
	var plus: Dictionary = Inhalt.zahl("abschnitt_staerke")[str(k.abschnitt)]
	var leben: int = int(round(int(d["leben"]) * int(plus["leben"]) / 100.0))
	return {
		"uid": uid, "id": id, "seite": "feind", "name": d["name"], "bild": d["bild"],
		"staerke": int(plus["angriff"]), "leben": leben, "leben_max": leben, "schild": 0,
		"schlagworte": d.get("schlagworte", []).duplicate(), "zustaende": {},
		"muster": muster, "muster_i": 0, "zaehler": z, "zaehler_max": z,
		"hart": bool(d.get("hart", false)), "panzer": int(d.get("panzer", 0)), "dornen": int(d.get("dornen", 0)),
		"phasen": d.get("phasen", []), "phase": 0, "bahn": -1, "weg": false, "figur": bool(d.get("figur", false)),
	}


## Die Absicht, wie sie jetzt gilt (Stärke eingerechnet). `ziel` ergänzt die Ansicht.
static func absicht(a: Dictionary) -> Dictionary:
	var m: Dictionary = a["muster"][int(a["muster_i"])]
	var wert: int = int(m["wert"])
	if m["art"] == "angriff":
		wert += int(a["staerke"])
	var aus: Dictionary = {"art": m["art"], "wert": wert, "ziel": -1}
	if m.has("wen"):
		aus["wen"] = m["wen"]
	return aus


## Wen ein Angriff aus dieser Bahn trifft: Wächter zuerst. null = Dorf.
static func angriffsziel(k: Variant, bahn: int) -> Variant:
	var eigen: Variant = k.bahnen[bahn]["mensch"]
	if eigen != null and hat(eigen, "wacht"):
		return eigen
	var bester: Variant = null
	for nb: int in [bahn - 1, bahn + 1]:
		if nb < 0 or nb > 2:
			continue
		var m: Variant = k.bahnen[nb]["mensch"]
		if m != null and hat(m, "wacht") and (bester == null or int(m["leben"]) > int(bester["leben"])):
			bester = m
	return bester if bester != null else eigen


static func ziel_uid(k: Variant, a: Dictionary) -> int:
	var bahn: int = int(a["bahn"])
	if bahn < 0:
		return -1
	var art: String = a["muster"][int(a["muster_i"])]["art"]
	match art:
		"angriff":
			var t: Variant = angriffsziel(k, bahn)
			return 0 if t == null else int(t["uid"])
		"dorf":
			return 0
		"brand":
			var m: Variant = k.bahnen[bahn]["mensch"]
			return 0 if m == null else int(m["uid"])
		"flaeche":
			return 0 if menschen(k).is_empty() else -1
	return -1


## Alle, die die Absicht nach jetzigem Stand trifft (0 = Dorf), für Pfeile am Bildschirm.
static func ziele_uids(k: Variant, a: Dictionary) -> Array:
	var bahn: int = int(a["bahn"])
	if bahn < 0:
		return []
	var ab: Dictionary = absicht(a)
	var aus: Array = []
	match str(ab["art"]):
		"angriff":
			var t: Variant = angriffsziel(k, bahn)
			if t == null:
				return [0]
			aus.append(int(t["uid"]))
			var haelt: int = int(t["leben"]) + int(t["schild"]) + mini(int(t["panzer"]), maxi(0, int(ab["wert"]) - 1))
			if hat(a, "wucht") and int(ab["wert"]) > haelt:
				aus.append(0)
		"dorf", "stehlen":
			aus.append(0)
		"brand":
			var m: Variant = k.bahnen[bahn]["mensch"]
			aus.append(0 if m == null else int(m["uid"]))
		"flaeche":
			for o: Dictionary in menschen(k):
				aus.append(int(o["uid"]))
			if aus.is_empty():
				aus.append(0)
		"trommeln":
			for o: Dictionary in angreifer_im_feld(k):
				if o != a:
					aus.append(int(o["uid"]))
		"heilen":
			for o: Dictionary in angreifer_im_feld(k):
				if int(o["leben"]) < int(o["leben_max"]):
					aus.append(int(o["uid"]))
	return aus


static func absicht_mit_zielen(k: Variant, a: Dictionary) -> Dictionary:
	var ab: Dictionary = absicht(a)
	ab["ziel"] = ziel_uid(k, a)
	ab["ziele"] = ziele_uids(k, a)
	return ab


## Zieht Schaden ab, ohne Ereignis und ohne Folgen. durch = an Panzer und Schild vorbei.
static func nimm(ziel: Dictionary, wert: int, durch: bool) -> Dictionary:
	var w: int = maxi(0, wert)
	var geblockt: int = 0
	if not durch:
		var p: int = mini(int(ziel["panzer"]), maxi(0, w - 1))   # Panzer lässt immer 1 durch
		w -= p
		var s: int = mini(int(ziel["schild"]), w)
		ziel["schild"] = int(ziel["schild"]) - s
		w -= s
		geblockt = p + s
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


## Wen ein eigener Mensch schlägt: den Angreifer gegenüber. Steht dort keiner, den nächsten
## in einer Nachbarbahn (bei zweien den schwächeren), sonst den übrigen. Fernschuss: den Schwächsten.
static func schlagziel(k: Variant, m: Dictionary) -> Variant:
	var bahn: int = int(m["bahn"])
	var vorn: Variant = k.bahnen[bahn]["angreifer"]
	if vorn != null and not hat(m, "fernschuss"):
		return vorn
	var bester: Variant = null
	var weit: int = 99
	for a: Dictionary in angreifer_im_feld(k):
		var d: int = 0 if hat(m, "fernschuss") else absi(int(a["bahn"]) - bahn)
		if bester == null or d < weit or (d == weit and int(a["leben"]) < int(bester["leben"])):
			bester = a
			weit = d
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
		var r: Dictionary = nimm(t, int(m["angriff"]), false)
		k.e.append({"art": "angriff", "von": m["uid"], "auf": t["uid"], "von_bahn": m["bahn"], "auf_bahn": t["bahn"],
			"seite": "eigen", "schaden": m["angriff"], "geblockt": r["geblockt"], "verlust": r["verlust"],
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
	else:
		karte["wund"] = true
		k.verwundet.append(int(m["uid"]))
		k.e.append({"art": "verwundet", "uid": m["uid"]})
	k.gefallen.append(karte)
	k.ausloesen(m, "fall")
	var staerke: int = k.bonus_wert("fall_staerke")
	for o: Dictionary in menschen(k):
		k.ausloesen(o, "freund_faellt")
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
		a["leben"] = int(p["leben"])
		a["leben_max"] = int(p["leben"])
		a["panzer"] = int(p.get("panzer", a["panzer"]))
		a["schlagworte"] = p.get("schlagworte", a["schlagworte"]).duplicate()
		a["muster"] = p["muster"]
		a["muster_i"] = 0
		a["zaehler"] = int(p["muster"][0]["zaehler"])
		a["zaehler_max"] = a["zaehler"]
		# Die neue Gestalt lässt sich nicht aufhalten, bis sie gehandelt hat, und zählt in der
		# Runde des Wechsels nicht: Ihre Absicht steht eine volle Runde sichtbar da. Brand bleibt.
		var brand: int = int(a["zustaende"].get("brand", 0))
		a["zustaende"] = {"gehemmt": 1}
		if brand > 0:
			a["zustaende"]["brand"] = brand
		if not k.im_feindzug:
			a["zustaende"]["betaeubt"] = 1
		k.e.append({"art": "phase", "uid": a["uid"], "phase": a["phase"], "name": a["name"], "einheit": k.einheit_ansicht(a)})
		return false
	a["weg"] = true
	var bahn: int = int(a["bahn"])
	if bahn >= 0:
		k.bahnen[bahn]["angreifer"] = null
	else:
		k.wartende.erase(a)
	k.e.append({"art": "besiegt", "uid": a["uid"], "bahn": bahn})
	return true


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


## Zustand erhöhen. Brand ist gedeckelt.
static func zustand_plus(k: Variant, u: Dictionary, name: String, wert: int) -> void:
	var z: Dictionary = u["zustaende"]
	var neu: int = int(z.get(name, 0)) + wert
	if name == "brand":
		neu = mini(neu, Inhalt.zahl_int("brand_max"))
	z[name] = neu
	k.e.append({"art": "zustand", "auf": u["uid"], "zustand": name, "wert": neu})


## Aufhalten: wert 0 = betäuben (Zähler läuft diese Runde nicht), sonst Zähler +wert.
## Wer schon gehemmt ist, lässt sich nicht noch einmal aufhalten, bis er gehandelt hat.
## Standhafte werden nicht betäubt und nur um 1 verzögert.
static func halte_auf(k: Variant, a: Dictionary, wert: int) -> void:
	var z: Dictionary = a["zustaende"]
	if a["weg"] or a["seite"] != "feind" or int(z.get("gehemmt", 0)) > 0:
		return
	if wert <= 0:
		if hat(a, "standhaft"):
			return
		z["betaeubt"] = 1
		k.e.append({"art": "zustand", "auf": a["uid"], "zustand": "betaeubt", "wert": 1})
	else:
		a["zaehler"] = int(a["zaehler"]) + (1 if hat(a, "standhaft") else wert)
		k.e.append({"art": "zaehler", "uid": a["uid"], "zaehler": a["zaehler"]})
	z["gehemmt"] = 1
	k.e.append({"art": "zustand", "auf": a["uid"], "zustand": "gehemmt", "wert": 1})


static func mische(k: Variant, liste: Array) -> void:
	for i: int in range(liste.size() - 1, 0, -1):
		var j: int = k.rng.randi_range(0, i)
		var t: Variant = liste[i]
		liste[i] = liste[j]
		liste[j] = t


static func ziehen(k: Variant, anzahl: int) -> void:
	var gezogen: Array = []
	for i: int in anzahl:
		if k.hand.size() >= k.hand_max:
			break
		if k.stapel.is_empty():
			if k.ablage.is_empty():
				break
			_melde_ziehen(k, gezogen)
			gezogen = []
			k.stapel = k.ablage
			k.ablage = []
			mische(k, k.stapel)
			k.e.append({"art": "mischen", "stapel": k.stapel.size()})
		var karte: Dictionary = k.stapel.pop_back()
		k.hand.append(karte)
		gezogen.append(karte)
	_melde_ziehen(k, gezogen)


static func _melde_ziehen(k: Variant, gezogen: Array) -> void:
	if gezogen.is_empty():
		return
	var karten: Array = []
	for karte: Dictionary in gezogen:
		karten.append(Inhalt.ansicht_von(karte))
	k.e.append({"art": "ziehen", "karten": karten, "stapel": k.stapel.size(), "ablage": k.ablage.size()})
