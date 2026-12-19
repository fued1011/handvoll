extends RefCounted
## Ablauf eines Kampfes: Auftakt, "Runde beenden", Handlungen der Angreifer, neue Runde.

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Schicht := preload("res://core/kampf_schicht.gd")
const Absicht := preload("res://core/kampf_absicht.gd")
const Stapel := preload("res://core/kampf_stapel.gd")


static func auftakt(k: Variant) -> void:
	var b: Dictionary = Inhalt.begegnung(k.begegnung_id)
	var plus: int = k.bonus_wert("zaehler_start")
	var reihe: Array = b["bahnen"]
	for i: int in 3:
		if reihe[i] == null:
			continue
		var a: Dictionary = Regeln.neuer_angreifer(k, str(reihe[i]))
		a["zaehler"] = int(a["zaehler"]) + plus
		a["bahn"] = i
		k.bahnen[i]["angreifer"] = a
		k.e.append({"art": "angreifer_erscheint", "uid": a["uid"], "bahn": i, "einheit": k.einheit_ansicht(a)})
	for id: Variant in b["wartende"]:
		var w: Dictionary = Regeln.neuer_angreifer(k, str(id))
		k.wartende.append(w)
		k.e.append({"art": "wartet", "uid": w["uid"], "einheit": k.einheit_ansicht(w), "platz": k.wartende.size() - 1})
	# Stufe "Verstärkung": ein weiterer Angreifer der Begegnung wartet (kein harter).
	for n: int in k.bonus_wert("wartende_plus"):
		var mehr: String = "wolf"
		for id: Variant in (reihe as Array) + (b["wartende"] as Array):
			if id != null and not Inhalt.angreifer(str(id)).get("hart", false):
				mehr = str(id)
		var x: Dictionary = Regeln.neuer_angreifer(k, mehr)
		k.wartende.append(x)
		k.e.append({"art": "wartet", "uid": x["uid"], "einheit": k.einheit_ansicht(x), "platz": k.wartende.size() - 1})
	if plus > 0:
		k.e.append({"art": "haus", "id": "wachturm"})
	Regeln.schutz_neu(k)
	Stapel.mische(k, k.stapel)
	neue_runde(k)


static func neue_runde(k: Variant) -> void:
	k.runde += 1
	k.im_feindzug = false
	k.abtritte_runde = 0
	k.angetreten = []
	for m: Dictionary in Regeln.menschen(k):
		m["ausgeloest"] = {}
	k.menschen_runde = 0
	k.kraft = k.kraft_max + k.kraft_naechste
	if k.runde == 1 and k.bonus_wert("kraft_runde1") > 0:
		k.kraft += k.bonus_wert("kraft_runde1")
		k.e.append({"art": "haus", "id": "halle"})
	k.kraft_naechste = 0
	k.e.append({"art": "runde", "runde": k.runde})
	k.e.append({"art": "kraft", "kraft": k.kraft, "kraft_max": k.kraft_max})
	Stapel.ziehen(k, maxi(0, k.hand_groesse - k.hand.size()))
	for m: Dictionary in Regeln.menschen(k):
		k.ausloesen(m, "rundenbeginn")


## Meldet Sieg oder Niederlage genau einmal. true = Kampf ist vorbei.
static func abschluss(k: Variant) -> bool:
	if k.ende_gemeldet:
		return true
	if k.ausgang_ == "niederlage":
		k.ende_gemeldet = true
		k.e.append({"art": "niederlage", "grund": "dorf"})
		return true
	if Regeln.angreifer_im_feld(k).is_empty() and k.wartende.is_empty():
		for m: Dictionary in Regeln.menschen(k):
			k.ausloesen(m, "sieg")
		k.ausgang_ = "sieg"
		k.ende_gemeldet = true
		k.e.append({"art": "sieg", "runden": k.runde})
		return true
	return false


static func beenden(k: Variant, nur_vorschau: bool) -> void:
	for m: Dictionary in Regeln.menschen(k):
		k.ausloesen(m, "jede_runde")
	for m: Dictionary in Regeln.menschen(k):
		if not m["weg"]:
			Regeln.schlag_mensch(k, m)
	if abschluss(k):
		return
	k.im_feindzug = true
	for a: Dictionary in Regeln.angreifer_im_feld(k):
		if a["weg"] or k.ausgang_ != "":
			continue
		var z: Dictionary = a["zustaende"]
		if int(a.get("getrommelt", -1)) == k.runde:
			continue   # wer getrommelt wurde, zählt in dieser Runde nicht noch selbst
		if int(z.get("betaeubt", 0)) > 0:
			z.erase("betaeubt")
			k.e.append({"art": "zustand", "auf": a["uid"], "zustand": "betaeubt", "wert": 0})
			continue
		a["zaehler"] = int(a["zaehler"]) - 1
		k.e.append({"art": "zaehler", "uid": a["uid"], "zaehler": a["zaehler"]})
		if int(a["zaehler"]) <= 0:
			_handelt(k, a)
	if k.ausgang_ == "":
		_brand(k)
	if k.ausgang_ == "" and zermuerbung(k) > 0:
		Regeln.dorf_schaden(k, zermuerbung(k), -1)
	if abschluss(k):
		return
	# Erst abwerfen, dann die Abtritte: Was ein Abtritt zieht, liegt in der nächsten Hand.
	var weg: Array = []
	for karte: Dictionary in k.hand:
		weg.append(karte["uid"])
		k.ablage.append(karte)
	k.hand = []
	if not weg.is_empty():
		k.e.append({"art": "abwerfen", "karten": weg, "ablage": k.ablage.size()})
	Schicht.rundenende(k)
	if abschluss(k) or nur_vorschau:
		return
	_nachruecken(k)
	for u: Dictionary in Regeln.menschen(k) + Regeln.angreifer_im_feld(k):
		if int(u["schild"]) > 0:
			u["schild"] = 0
			k.e.append({"art": "schild_weg", "auf": u["uid"]})
	neue_runde(k)


## Zieht sich ein Kampf zu lang, leidet das Dorf jede Runde mehr (kein Kampf hängt ewig).
static func zermuerbung(k: Variant) -> int:
	return maxi(0, k.runde - Inhalt.zahl_int("zermuerbung_ab") + 1)


static func _brand(k: Variant) -> void:
	for u: Dictionary in Regeln.menschen(k) + Regeln.angreifer_im_feld(k):
		var z: Dictionary = u["zustaende"]
		var brand: int = int(z.get("brand", 0))
		if brand <= 0 or u["weg"]:
			continue
		z["brand"] = brand - 1
		if brand - 1 <= 0:
			z.erase("brand")
		Regeln.schaden(k, u, brand, "brand")
		if not u["weg"]:
			k.e.append({"art": "zustand", "auf": u["uid"], "zustand": "brand", "wert": brand - 1})


static func _nachruecken(k: Variant) -> void:
	for i: int in 3:
		if k.bahnen[i]["angreifer"] == null and not k.wartende.is_empty():
			var a: Dictionary = k.wartende.pop_front()
			a["bahn"] = i
			a["zaehler"] = int(a["zaehler"]) + k.bonus_wert("nachruecken_zaehler")
			k.bahnen[i]["angreifer"] = a
			k.e.append({"art": "nachruecken", "uid": a["uid"], "bahn": i, "einheit": k.einheit_ansicht(a)})
	Regeln.schutz_neu(k)


static func _handelt(k: Variant, a: Dictionary) -> void:
	var ab: Dictionary = Absicht.absicht_mit_zielen(k, a)
	var wert: int = int(ab["wert"])
	var bahn: int = int(a["bahn"])
	var gestalt: int = int(a["phase"])
	k.e.append({"art": "handelt", "uid": a["uid"], "absicht": ab})
	match str(ab["art"]):
		"angriff":
			_angriff(k, a, wert, Absicht.angriffsziel(k, bahn))
		"jagd":
			_angriff(k, a, wert, Absicht.jagdziel(k))
		"dorf":
			k.e.append(_schlag_aufs_dorf(a, wert))
			Regeln.dorf_schaden(k, wert, int(a["uid"]))
		"stehlen":
			var beute: int = mini(wert, k.essen)
			if beute > 0:
				k.essen -= beute
				k.e.append({"art": "essen", "wert": -beute, "essen": k.essen, "grund": "gestohlen"})
			if wert - beute > 0:
				Regeln.dorf_schaden(k, wert - beute, int(a["uid"]))
		"rufen":
			for i: int in wert:
				if k.wartende.size() >= k.wartende_max:
					break
				var neu: Dictionary = Regeln.neuer_angreifer(k, str(ab["wen"]))
				k.wartende.append(neu)
				k.e.append({"art": "wartet", "uid": neu["uid"], "einheit": k.einheit_ansicht(neu), "platz": k.wartende.size() - 1})
		"staerken":
			Regeln.staerken(k, a, wert, 0)
		"flaeche":
			var leute: Array = Regeln.menschen(k)
			if leute.is_empty():
				k.e.append(_schlag_aufs_dorf(a, wert))
				Regeln.dorf_schaden(k, wert, int(a["uid"]))
			for m: Dictionary in leute:
				Regeln.schaden(k, m, wert, "flaeche")
		"brand":
			var m2: Variant = k.bahnen[bahn]["mensch"]
			if m2 == null:
				k.e.append(_schlag_aufs_dorf(a, wert))
				Regeln.dorf_schaden(k, wert, int(a["uid"]))
			else:
				Stapel.zustand_plus(k, m2, "brand", wert)
		"trommeln":
			for o: Dictionary in Regeln.angreifer_im_feld(k):
				if o != a and int(o["zaehler"]) > 1:
					o["zaehler"] = maxi(1, int(o["zaehler"]) - wert)
					o["getrommelt"] = k.runde
					k.e.append({"art": "zaehler", "uid": o["uid"], "zaehler": o["zaehler"]})
		"heilen":
			for o: Dictionary in Regeln.angreifer_im_feld(k):
				var h: int = mini(wert, int(o["leben_max"]) - int(o["leben"]))
				if h > 0:
					o["leben"] = int(o["leben"]) + h
					k.e.append({"art": "heilung", "auf": o["uid"], "wert": h, "leben": o["leben"]})
		_:
			push_error("Unbekannte Absicht: " + str(ab["art"]))
	if a["weg"] or int(a["phase"]) != gestalt:
		return
	if int(a["zustaende"].get("gehemmt", 0)) > 0:
		a["zustaende"].erase("gehemmt")
		k.e.append({"art": "zustand", "auf": a["uid"], "zustand": "gehemmt", "wert": 0})
	var muster: Array = a["muster"]
	a["muster_i"] = (int(a["muster_i"]) + 1) % muster.size()
	a["zaehler"] = int(muster[int(a["muster_i"])]["zaehler"])
	a["zaehler_max"] = a["zaehler"]
	k.e.append({"art": "zaehler", "uid": a["uid"], "zaehler": a["zaehler"]})
	k.e.append({"art": "absicht", "uid": a["uid"], "absicht": Absicht.absicht_mit_zielen(k, a)})


static func _schlag_aufs_dorf(a: Dictionary, wert: int) -> Dictionary:
	return {"art": "angriff", "von": a["uid"], "auf": 0, "von_bahn": a["bahn"], "auf_bahn": -1, "seite": "feind",
		"schaden": wert, "geblockt": 0, "verlust": 0, "leben": 0, "schild": 0}


static func _angriff(k: Variant, a: Dictionary, wert: int, t: Variant) -> void:
	if t == null:
		k.e.append(_schlag_aufs_dorf(a, wert))
		Regeln.dorf_schaden(k, wert, int(a["uid"]))
		return
	var r: Dictionary = Regeln.nimm(t, wert, false)
	k.e.append({"art": "angriff", "von": a["uid"], "auf": t["uid"], "von_bahn": a["bahn"], "auf_bahn": t["bahn"],
		"seite": "feind", "schaden": wert, "geblockt": r["geblockt"], "verlust": r["verlust"],
		"leben": t["leben"], "schild": t["schild"]})
	var dornen: int = int(t["dornen"])
	Regeln.nach_schaden(k, t, int(r["verlust"]))
	if Regeln.hat(a, "wucht") and int(r["ueber"]) > 0:
		Regeln.dorf_schaden(k, int(r["ueber"]), int(a["uid"]))
	if dornen > 0:
		Regeln.schaden(k, a, dornen, "dornen")
