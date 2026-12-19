extends RefCounted
## Erzeugt den Weg: Reihen von Knoten mit Abzweigungen, am Ende der Hauptgegner.

const Inhalt := preload("res://core/inhalt.gd")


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
	var fest: Dictionary = cfg["fest"]
	for k: Dictionary in knoten:
		var r: int = int(k["reihe"])
		if k["art"] == "haupt":
			continue
		if fest.has(str(r)):
			k["art"] = fest[str(r)]
			continue
		var eltern: Array = []
		for o: Dictionary in knoten:
			if (o["nach"] as Array).has(k["id"]):
				eltern.append(o["art"])
		var art: String = "ereignis"
		for versuch: int in 8:
			art = _wuerfle(rng, gewicht)
			if art == "hart" and r < int(cfg["hart_ab_reihe"]):
				continue
			if art == "rast" and fest.get(str(r + 1), "") == "rast":
				continue
			if art != "kampf" and eltern.has(art):
				continue
			break
		k["art"] = "ereignis" if art == "hart" and r < int(cfg["hart_ab_reihe"]) else art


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
	var bis: Array = Inhalt.zahl("weg")["abschnitt_bis"]
	for i: int in bis.size():
		if reihe <= int(bis[i]):
			return i
	return bis.size()


## Verteilt die Begegnungen. Auf keinem Pfad kommt dieselbe Begegnung zweimal vor
## (also auch kein harter Gegner doppelt).
static func _begegnungen(rng: RandomNumberGenerator, knoten: Array, _cfg: Dictionary) -> void:
	var alle: Dictionary = Inhalt.tabelle("begegnungen")
	var davor: Dictionary = {}     # Knoten-id -> alle Begegnungen auf den Wegen hierher
	for k: Dictionary in knoten:
		var vor: Dictionary = {}
		for o: Dictionary in knoten:
			if (o["nach"] as Array).has(k["id"]):
				for id: String in davor[o["id"]]:
					vor[id] = true
		davor[k["id"]] = vor
		if not ["kampf", "hart", "haupt"].has(k["art"]):
			continue
		var ab: int = abschnitt(int(k["reihe"]))
		var wahl: Array = _frei(alle, k["art"], ab, vor)
		if wahl.is_empty() and k["art"] == "hart":
			k["art"] = "kampf"      # alle harten Gegner dieses Abschnitts sind auf dem Weg hierher verbraucht
			wahl = _frei(alle, "kampf", ab, vor)
		if wahl.is_empty():
			wahl = _frei(alle, k["art"], ab, {})
		k["begegnung"] = wahl[rng.randi_range(0, wahl.size() - 1)]
		vor = vor.duplicate()
		vor[k["begegnung"]] = true
		davor[k["id"]] = vor


static func _frei(alle: Dictionary, art: String, ab: int, vor: Dictionary) -> Array:
	var aus: Array = []
	for id: String in alle:
		var b: Dictionary = alle[id]
		var passt: bool = int(b["abschnitt"]) == (maxi(2, ab) if art == "hart" else ab) or art == "haupt"
		if b["stufe"] == art and not b.get("nur_ereignis", false) and passt and not vor.has(id):
			aus.append(id)
	return aus
