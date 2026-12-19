extends RefCounted
## Erzeugt den Weg: Reihen von Knoten mit Abzweigungen, am Ende der Hauptgegner.

const Inhalt := preload("res://core/inhalt.gd")
const RUHIG: Array[String] = ["rast", "schmiede", "haendler"]


static func erzeuge(rng: RandomNumberGenerator) -> Array:
	var cfg: Dictionary = Inhalt.zahl("weg")
	var reihen: int = int(cfg["reihen"])
	var spalten: int = int(cfg["spalten"])
	var gitter: Dictionary = {}   # "reihe:spalte" -> {reihe, spalte, nach: {schluessel: true}}
	var starts: Array = []
	for p: int in int(cfg["pfade"]):
		var c: int = rng.randi_range(0, spalten - 1)
		if p == 1 and starts.has(c):
			c = (c + 2) % spalten
		starts.append(c)
		for r: int in reihen - 1:
			var s: String = "%d:%d" % [r, c]
			if not gitter.has(s):
				gitter[s] = {"reihe": r, "spalte": c, "nach": {}}
			if r < reihen - 2:
				c = clampi(c + rng.randi_range(-1, 1), 0, spalten - 1)
				gitter[s]["nach"]["%d:%d" % [r + 1, c]] = true
	var schluessel: Array = gitter.keys()
	schluessel.sort_custom(func(a: String, b: String) -> bool:
		var ga: Dictionary = gitter[a]
		var gb: Dictionary = gitter[b]
		return int(ga["reihe"]) * 100 + int(ga["spalte"]) < int(gb["reihe"]) * 100 + int(gb["spalte"]))
	var ids: Dictionary = {}
	for i: int in schluessel.size():
		ids[schluessel[i]] = i
	var haupt: int = schluessel.size()
	var knoten: Array = []
	for s: String in schluessel:
		var g: Dictionary = gitter[s]
		var nach: Array = []
		for n: String in g["nach"]:
			nach.append(ids[n])
		nach.sort()
		if int(g["reihe"]) == reihen - 2:
			nach = [haupt]
		knoten.append({"id": ids[s], "reihe": g["reihe"], "spalte": g["spalte"], "spalten": spalten,
			"art": "", "nach": nach, "besucht": false, "begegnung": ""})
	knoten.append({"id": haupt, "reihe": reihen - 1, "spalte": 0, "spalten": 1, "art": "haupt", "nach": [],
		"besucht": false, "begegnung": ""})
	_arten(rng, knoten, cfg)
	_begegnungen(rng, knoten, cfg)
	return knoten


static func _arten(rng: RandomNumberGenerator, knoten: Array, cfg: Dictionary) -> void:
	var gewicht: Dictionary = cfg["gewicht"]
	for k: Dictionary in knoten:
		var r: int = int(k["reihe"])
		if k["art"] == "haupt":
			continue
		if r == 0:
			k["art"] = "kampf"
		elif r == int(cfg["hart_reihe"]):
			k["art"] = "hart"
		elif r == int(cfg["rast_reihe"]):
			k["art"] = "rast"
		else:
			var eltern: Array = []
			for o: Dictionary in knoten:
				if (o["nach"] as Array).has(k["id"]):
					eltern.append(o["art"])
			var art: String = "kampf"
			for versuch: int in 6:
				art = _wuerfle(rng, gewicht)
				if art == "hart" and r < int(cfg["hart_ab_reihe"]):
					continue
				if RUHIG.has(art) and r < int(cfg["ruhe_ab_reihe"]):
					continue
				if art == "rast" and r == int(cfg["rast_reihe"]) - 1:
					continue
				if art != "kampf" and eltern.has(art):
					continue
				break
			k["art"] = art


static func _wuerfle(rng: RandomNumberGenerator, gewicht: Dictionary) -> String:
	var summe: int = 0
	for a: String in gewicht:
		summe += int(gewicht[a])
	var wurf: int = rng.randi_range(1, summe)
	for a: String in gewicht:
		wurf -= int(gewicht[a])
		if wurf <= 0:
			return a
	return "kampf"


static func abschnitt(reihe: int) -> int:
	return 1 if reihe <= 3 else (2 if reihe <= 7 else 3)


static func _begegnungen(rng: RandomNumberGenerator, knoten: Array, cfg: Dictionary) -> void:
	var alle: Dictionary = Inhalt.tabelle("begegnungen")
	var zuletzt: String = ""
	for k: Dictionary in knoten:
		if not ["kampf", "hart", "haupt"].has(k["art"]):
			continue
		var ab: int = abschnitt(int(k["reihe"]))
		if k["art"] == "hart":
			ab = 2 if int(k["reihe"]) <= int(cfg["hart_reihe"]) else 3
		var wahl: Array = []
		for id: String in alle:
			var b: Dictionary = alle[id]
			if b["stufe"] == k["art"] and (k["art"] == "haupt" or int(b["abschnitt"]) == ab) and id != zuletzt:
				wahl.append(id)
		k["begegnung"] = wahl[rng.randi_range(0, wahl.size() - 1)]
		zuletzt = k["begegnung"]
