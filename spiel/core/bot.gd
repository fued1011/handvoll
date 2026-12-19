extends RefCounted
## Bots über den ganzen Lauf. art: "zufall", "faust", "voraus" oder eine Bauweise aus bot_bau.gd
## ("mauer", "breit", "stark", "opfer"). "faust" und "voraus" entscheiden auf dem Weg gleich,
## nur der Kampf unterscheidet sich. Die Bauweisen kämpfen wie "faust", wählen aber gezielt.

const Inhalt := preload("res://core/inhalt.gd")
const BotKampf := preload("res://core/bot_kampf.gd")
const BotBau := preload("res://core/bot_bau.gd")
const Stationen := preload("res://core/stationen.gd")
const MAX_SCHRITTE := 400


static func spiele_lauf(l: RefCounted, art: String, rng: RandomNumberGenerator) -> void:
	for schritt: int in MAX_SCHRITTE:
		if l.phase() == "ende":
			return
		schritt_tun(l, art, rng)
	push_error("Bot: Lauf endet nicht, Phase " + l.phase())


static func schritt_tun(l: RefCounted, art: String, rng: RandomNumberGenerator) -> void:
	var zufall: bool = art == "zufall"
	var bau: Dictionary = BotBau.von(art)
	match l.phase():
		"anfuehrer":
			var wahl: int = rng.randi_range(0, 2)
			if not bau.is_empty():
				wahl = (Inhalt.zahl("anfuehrer") as Array).find(bau["anfuehrer"])
			l.waehle_anfuehrer(wahl)
		"weg":
			l.betrete(_knoten(l, zufall, rng, bau))
		"kampf":
			BotKampf.spiele(l.kampf, art if bau.is_empty() else "faust", rng)
			l.kampf_abschliessen()
		"beute":
			l.beute_waehle(_beute(l, zufall, rng, bau))
		"haus":
			var haeuser: Array = l.haus_ansicht()["haeuser"]
			var h: int = -1 if bau.is_empty() else BotBau.bestes_haus(bau, haeuser)
			l.haus_waehle(h if h >= 0 else rng.randi_range(0, haeuser.size() - 1))
		"mahlzeit":
			l.mahlzeit_essen()
		"zuzug":
			l.zuzug_waehle(_zuzug(l, zufall, rng, bau))
		"schmiede":
			l.schmiede_waehle(_schmiede(l, zufall, rng, bau))
		"rast":
			l.rast_waehle(_rast(l, zufall, rng))
		"ereignis":
			_ereignis(l, zufall, rng)
		"haendler":
			_haendler(l, zufall, rng, bau)


static func _reserve(l: RefCounted) -> int:
	return Stationen.portionen(l) + 3


static func _knoten(l: RefCounted, zufall: bool, rng: RandomNumberGenerator, bau: Dictionary) -> int:
	var m: Array = l.moegliche_knoten()
	if zufall:
		return m[rng.randi_range(0, m.size() - 1)]
	var kopf: Dictionary = l.kopf()
	var fehlt: int = int(kopf["dorf_leben_max"]) - int(kopf["dorf_leben"])
	var bester: int = m[0]
	var best: float = -999.0
	for id: int in m:
		var w: float = rng.randf()
		match str(l.knoten[id]["art"]):
			"kampf":
				w += 3.0
			"hart":
				w += 4.0 if int(kopf["dorf_leben"]) >= 20 and int(kopf["verwundete"]) <= 1 else -3.0
			"rast":
				w += 2.0 + fehlt * 0.3 + int(kopf["verwundete"]) * 1.5
			"schmiede":
				w += 4.5
			"zuzug":
				var platz: int = 10 if bau.is_empty() else int(bau["menschen"])
				w += 5.0 if int(kopf["essen"]) >= _reserve(l) + 5 and int(kopf["menschen"]) < platz else 1.0
			"haendler":
				w += (4.0 if bau.is_empty() else 5.5) if int(kopf["essen"]) >= _reserve(l) + 8 else 1.0
			"ereignis":
				w += 3.5
		if w > best:
			best = w
			bester = id
	return bester


static func _beute(l: RefCounted, zufall: bool, rng: RandomNumberGenerator, bau: Dictionary) -> int:
	var karten: Array = l.beute_ansicht()["karten"]
	if zufall:
		return rng.randi_range(-1, karten.size() - 1)
	var kopf: Dictionary = l.kopf()
	if not bau.is_empty():
		var satt: bool = int(kopf["essen"]) >= _reserve(l)
		var b: int = BotBau.beste(bau, karten, kopf, func(i: int) -> bool: return karten[i]["art"] == "befehl" or satt)
		if b >= 0 or int(kopf["kaempfe"]) >= 3:
			return b
	var gut: Array = []
	for i: int in karten.size():
		var k: Dictionary = karten[i]
		if k["art"] == "mensch":
			if int(kopf["menschen"]) < 10 and int(kopf["essen"]) >= _reserve(l):
				gut.append(i)
		elif int(kopf["befehle"]) < int(kopf["menschen"]) + 2:
			gut.append(i)
	return -1 if gut.is_empty() else gut[rng.randi_range(0, gut.size() - 1)]


static func _zuzug(l: RefCounted, zufall: bool, rng: RandomNumberGenerator, bau: Dictionary) -> int:
	var angebot: Array = l.zuzug_ansicht()["angebot"]
	if not bau.is_empty():
		var karten: Array = angebot.map(func(x: Dictionary) -> Dictionary: return x["karte"])
		return BotBau.beste(bau, karten, l.kopf(), func(i: int) -> bool:
			return angebot[i]["bezahlbar"] and l.essen - int(angebot[i]["preis"]) >= _reserve(l))
	var geht: Array = []
	for i: int in angebot.size():
		if angebot[i]["bezahlbar"] and (zufall or l.essen - int(angebot[i]["preis"]) >= _reserve(l)):
			geht.append(i)
	if geht.is_empty() or (zufall and rng.randi_range(0, 3) == 0):
		return -1
	return geht[rng.randi_range(0, geht.size() - 1)]


static func _schmiede(l: RefCounted, zufall: bool, rng: RandomNumberGenerator, bau: Dictionary) -> int:
	var karten: Array = l.schmiede_ansicht()["karten"]
	if karten.is_empty():
		return 0
	if zufall:
		return int(karten[rng.randi_range(0, karten.size() - 1)]["karte"]["uid"])
	var bester: Dictionary = karten[0]["karte"]
	for x: Dictionary in karten:
		var k: Dictionary = x["karte"]
		if _schmiedewert(k, bau) > _schmiedewert(bester, bau):
			bester = k
	return int(bester["uid"])


static func _schmiedewert(k: Dictionary, bau: Dictionary) -> int:
	var w: int = int(k["kosten"]) * 2 + (10 if k["seltenheit"] == "anfuehrer" else 0) + (3 if k["art"] == "mensch" else 0)
	return w if bau.is_empty() else w + BotBau.gewicht(bau, k["id"]) * 2


static func _rast(l: RefCounted, zufall: bool, rng: RandomNumberGenerator) -> String:
	var m: Array = (l.rast_ansicht()["moeglich"] as Array).filter(func(x: Dictionary) -> bool: return x["moeglich"])
	if zufall:
		return m[rng.randi_range(0, m.size() - 1)]["id"]
	var kopf: Dictionary = l.kopf()
	var fehlt: int = int(kopf["dorf_leben_max"]) - int(kopf["dorf_leben"])
	if int(kopf["essen"]) < Stationen.portionen(l):
		return "vorrat"
	if int(kopf["dorf_leben"]) <= 14:
		return "dorf"
	if int(kopf["verwundete"]) >= 1:
		return "wunden"
	return "dorf" if fehlt >= 5 else "vorrat"


static func _ereignis(l: RefCounted, zufall: bool, rng: RandomNumberGenerator) -> void:
	var a: Array = l.ereignis_ansicht()["antworten"]
	var roh: Array = Inhalt.ereignis(l.offen["id"])["antworten"]
	var geht: Array = []
	for i: int in a.size():
		if a[i]["moeglich"]:
			geht.append(i)
	var wahl: int = geht[rng.randi_range(0, geht.size() - 1)]
	if not zufall:
		var best: float = -999.0
		for i: int in geht:
			var w: float = _antwortwert(l, roh[i]) + rng.randf()
			if w > best:
				best = w
				wahl = i
	l.ereignis_waehle(wahl)


static func _antwortwert(l: RefCounted, a: Dictionary) -> float:
	var kopf: Dictionary = l.kopf()
	var w: float = -1.2 * int(a.get("kostet", 0))
	if l.essen - int(a.get("kostet", 0)) < _reserve(l) and a.has("kostet"):
		w -= 8.0
	for f: Dictionary in a["folgen"]:
		match str(f["art"]):
			"essen": w += int(f["wert"]) * (1.5 if l.essen < _reserve(l) else 1.0)
			"dorf": w += int(f["wert"]) * (1.6 if int(f["wert"]) < 0 else minf(1.0, (int(kopf["dorf_leben_max"]) - int(kopf["dorf_leben"])) / 6.0))
			"dorf_max": w += int(f["wert"]) * 1.2
			"mensch_zufall": w += 6.0
			"befehl_zufall": w += 3.0
			"verwunden": w -= 6.0
			"pflegen": w += 4.0 * mini(int(f.get("anzahl", 1)), int(kopf["verwundete"]))
			"aufwerten": w += 4.0 * int(f.get("anzahl", 1))
			"haus_zufall": w += 10.0
			"kampf": w += 2.0 if int(kopf["dorf_leben"]) >= 18 else -5.0
	return w


static func _haendler(l: RefCounted, zufall: bool, rng: RandomNumberGenerator, bau: Dictionary) -> void:
	var h: Dictionary = l.haendler_ansicht()
	var reserve: int = 0 if zufall else _reserve(l)
	for i: int in (h["haeuser"] as Array).size():
		var passt: bool = bau.is_empty() or (bau["haeuser"] as Array).has(h["haeuser"][i]["haus"]["id"])
		if passt and l.essen - int(h["haeuser"][i]["preis"]) >= reserve and (not zufall or rng.randi_range(0, 1) == 0):
			l.haendler_kaufe("haus", i)
	for i: int in (h["karten"] as Array).size():
		var x: Dictionary = h["karten"][i]
		var kopf: Dictionary = l.kopf()
		if not bau.is_empty():
			if l.essen - int(x["preis"]) >= reserve + 2 and BotBau.beste(bau, [x["karte"]], kopf, func(_i: int) -> bool: return true) == 0:
				l.haendler_kaufe("karte", i)
		elif l.essen - int(x["preis"]) >= reserve + (0 if zufall else 4) and rng.randi_range(0, 1) == 0:
			if zufall or x["karte"]["art"] == "befehl" or int(kopf["menschen"]) < 10:
				l.haendler_kaufe("karte", i)
	if not bau.is_empty() and l.essen - int(h["entfernen"]["preis"]) >= reserve:
		for id: String in bau["entfernt"]:
			var weg: Array = l.karten.filter(func(k: Dictionary) -> bool: return k["id"] == id and not k["plus"])
			if not weg.is_empty() and int(l.kopf()["menschen"]) > 5:
				l.haendler_entferne(int(weg[0]["uid"]))
				break
	l.haendler_verlasse()
