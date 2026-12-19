extends RefCounted
## Der starke Bot: sucht über die Zugfolgen einer Runde (Strahlsuche) und bewertet jede Folge
## mit der Vorschau des Rundenendes. Misst nebenbei, ob es mehr als einen guten Zug gab.

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Runde := preload("res://core/kampf_runde.gd")
const BREITE := 6          # Folgen, die je Tiefe weiterverfolgt werden
const TIEFE := 7           # Karten je Runde, über die gesucht wird (lang genug für Ablösen-Ketten)
const NAH := 6.0           # Abstand in Wertung, bis zu dem zwei Folgen als gleich gut gelten (unter 1 Dorfleben)

static var plaene: Dictionary = {}     # Kampf -> {"zuege": [...], "sig": erwarteter Stand}
static var mess: Dictionary = {"runden": 0, "wahl": 0}


static func naechster_zug(k: RefCounted) -> Dictionary:
	var id: int = k.get_instance_id()
	var p: Dictionary = plaene.get(id, {})
	if p.is_empty() or p["sig"] != _sig(k):
		if p.is_empty() or int(p.get("runde", -1)) != k.runde:
			mess["runden"] += 1
			p = _plane(k, true)
		else:
			p = _plane(k, false)
		p["runde"] = k.runde
		if plaene.size() > 8:
			plaene.clear()
		plaene[id] = p
	if (p["zuege"] as Array).is_empty():
		p["sig"] = ""
		return {}
	var zug: Dictionary = p["zuege"].pop_front()
	p["sig"] = (p["sigs"] as Array).pop_front()
	return {"uid": zug["uid"], "ziel": zug["ziel"]}


static func _sig(k: RefCounted) -> String:
	var teile: Array = [k.runde, k.kraft, k.dorf_leben]
	for karte: Dictionary in k.hand:
		teile.append(karte["uid"])
	for b: Dictionary in k.bahnen:
		for seite: String in ["mensch", "angreifer"]:
			var u: Variant = b[seite]
			teile.append("-" if u == null else "%d:%d:%d:%d" % [u["uid"], u["leben"], u["schild"], u.get("angriff", u.get("zaehler", 0))])
	return str(teile)


## Wertung eines Stands nach dem Rundenende. Wunden und Tote wiegen so viel, wie sie im Lauf kosten,
## nicht mehr: Ein Verwundeter als Blocker ist oft der richtige Zug.
static func wertung(k: RefCounted) -> float:
	if k.ausgang_ == "niederlage":
		return -100000.0
	var s: float = k.dorf_leben * 8.0 + k.essen * 2.0 + k.kraft_naechste * 2.0
	s -= k.gefallen.size() * 16.0 + k.tot.size() * (20.0 + 8.0 * float(k.bonus_wert("tod_dorf_max")))
	if k.ausgang_ == "sieg":
		return s + 5000.0
	for m: Dictionary in Regeln.menschen(k):
		s += int(m["angriff"]) * 2.0 + int(m["leben"]) * 1.0 + 3.0 + int(m.get("ausdauer", 0)) * 1.5
	for a: Dictionary in Regeln.angreifer_im_feld(k) + k.wartende:
		s -= int(a["leben"]) * 2.5 + 6.0 + int(a["staerke"]) * 3.0
		s += int(a["zustaende"].get("brand", 0)) * 1.5 + int(a["zustaende"].get("markiert", 0)) * 1.5
	# Was nächste Runde auf leere Bahnen oder das Dorf zukommt, zählt schon jetzt ein wenig.
	for i: int in 3:
		var g: Variant = k.bahnen[i]["angreifer"]
		if g != null and int(g["zaehler"]) <= 1 and k.bahnen[i]["mensch"] == null:
			var m2: Dictionary = g["muster"][int(g["muster_i"])]
			if ["angriff", "dorf", "jagd"].has(m2["art"]):
				s -= (int(m2["wert"]) + int(g["staerke"])) * 1.5
	return s


static func _nach_runde(k: RefCounted) -> float:
	var c: RefCounted = k.kopie()
	c.e = []
	if c.ausgang_ == "":
		Runde.beenden(c, true)
	return wertung(c) + k.hand.size() * 0.0


static func _moeglich(k: RefCounted) -> Array:
	var aus: Array = []
	var gesehen: Dictionary = {}
	for karte: Dictionary in k.hand:
		for z: Dictionary in k.gueltige_ziele(int(karte["uid"])):
			if int(z["kosten"]) > k.kraft:
				continue
			var s: String = "%s%s@%s%d>%d" % [karte["id"], "+" if karte["plus"] else "", z["art"], int(z.get("bahn", -1)), int(z.get("nach", -1))]
			if not gesehen.has(s):
				gesehen[s] = true
				aus.append({"uid": int(karte["uid"]), "ziel": z, "name": s})
	return aus


static func _plane(k: RefCounted, zaehlen: bool) -> Dictionary:
	var wurzel: Dictionary = {"k": k, "zuege": [], "sigs": [], "namen": [], "wert": _nach_runde(k)}
	var strahl: Array = [wurzel]
	var alle: Array = [wurzel]
	for tiefe: int in TIEFE:
		var weiter: Array = []
		var staende: Dictionary = {}
		for knoten: Dictionary in strahl:
			for zug: Dictionary in _moeglich(knoten["k"]):
				var c: RefCounted = knoten["k"].kopie()
				var ev: Array = c.spiele(int(zug["uid"]), zug["ziel"])
				var sig: String = _sig(c)
				if staende.has(sig):
					continue
				staende[sig] = true
				var w: float = _nach_runde(c)
				for x: Dictionary in ev:
					if x["art"] == "ziehen" and c.kraft > 0:
						w += 2.0 * (x["karten"] as Array).size()
				weiter.append({"k": c, "zuege": knoten["zuege"] + [zug], "sigs": knoten["sigs"] + [sig],
					"namen": knoten["namen"] + [zug["name"]], "wert": w})
		if weiter.is_empty():
			break
		weiter.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["wert"] > b["wert"])
		strahl = weiter.slice(0, BREITE)
		alle += strahl
	var bester: Dictionary = wurzel
	for knoten: Dictionary in alle:
		if knoten["wert"] > bester["wert"] + 0.01:
			bester = knoten
	if zaehlen and _zweite_wahl(alle, bester):
		mess["wahl"] += 1
	return {"zuege": (bester["zuege"] as Array).duplicate(), "sigs": (bester["sigs"] as Array).duplicate(), "sig": _sig(k)}


## Gibt es eine zweite Folge, die fast so gut ist und wesentlich anders spielt?
## "Wesentlich anders": mindestens zwei Karten-Ziel-Paare unterscheiden sich (nicht nur die Reihenfolge).
static func _zweite_wahl(alle: Array, bester: Dictionary) -> bool:
	var a: Array = (bester["namen"] as Array).duplicate()
	a.sort()
	for knoten: Dictionary in alle:
		if knoten == bester or float(bester["wert"]) - float(knoten["wert"]) > NAH:
			continue
		var b: Array = (knoten["namen"] as Array).duplicate()
		b.sort()
		var anders: int = 0
		for n: String in a:
			anders += 0 if b.has(n) else 1
		for n: String in b:
			anders += 0 if a.has(n) else 1
		if anders >= 2:
			return true
	return false
