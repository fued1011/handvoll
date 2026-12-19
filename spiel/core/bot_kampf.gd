extends RefCounted
## Bots für den Kampf: "zufall", "faust" (Faustregeln), "voraus" (eine Runde Vorausschau).
## Nicht die Messlatte für Spaß, nur für Schwierigkeit und Hänger.

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Absicht := preload("res://core/kampf_absicht.gd")
const Runde := preload("res://core/kampf_runde.gd")
const Stark := preload("res://core/bot_stark.gd")
const MAX_RUNDEN := 60

## Messwerte über alle Bot-Kämpfe: Handkarten zu Rundenbeginn und wie viele davon unspielbar waren.
static var mess: Dictionary = {"hand": 0, "tot": 0, "runden": 0, "karten": 0, "leer": 0}


static func miss(k: RefCounted) -> void:
	mess["runden"] += 1
	for karte: Dictionary in k.hand:
		mess["hand"] += 1
		mess["tot"] += 0 if k.kann_spielen(int(karte["uid"])) else 1


static func spiele(k: RefCounted, art: String, rng: RandomNumberGenerator) -> void:
	k.beginne()
	while not k.vorbei() and k.runde <= MAX_RUNDEN:
		miss(k)
		var gespielt: int = 0
		for schritt: int in 30:
			var zug: Dictionary = naechster_zug(k, art, rng)
			if zug.is_empty():
				break
			k.spiele(int(zug["uid"]), zug["ziel"])
			gespielt += 1
			if k.vorbei():
				break
		mess["karten"] += gespielt
		mess["leer"] += 1 if gespielt == 0 else 0
		if k.vorbei():
			return
		k.runde_beenden()
	if not k.vorbei():
		k.ausgang_ = "niederlage"   # Hänger zählt als verloren und fällt in der Auswertung auf


## Der nächste Zug des Bots als {uid, ziel}. Leer heißt: Runde beenden.
static func naechster_zug(k: RefCounted, art: String, rng: RandomNumberGenerator = null) -> Dictionary:
	var zug: Dictionary = {}
	match art:
		"zufall":
			zug = _zufall(k, rng)
		"faust":
			zug = _faust(k)
		"stark":
			return Stark.naechster_zug(k)
		_:
			zug = _voraus(k)
	return {} if zug.is_empty() else {"uid": zug["uid"], "ziel": zug["ziel"]}


static func moeglich(k: RefCounted) -> Array:
	var aus: Array = []
	for karte: Dictionary in k.hand:
		if k.kann_spielen(int(karte["uid"])):
			for z: Dictionary in k.gueltige_ziele(int(karte["uid"])):
				aus.append({"uid": int(karte["uid"]), "ziel": z, "karte": karte})
	return aus


static func _zufall(k: RefCounted, rng: RandomNumberGenerator) -> Dictionary:
	var m: Array = moeglich(k)
	if m.is_empty() or rng.randi_range(0, m.size()) == 0:
		return {}
	return m[rng.randi_range(0, m.size() - 1)]


# ---------- Vorausschau ----------

static func wertung(k: RefCounted) -> float:
	if k.ausgang_ == "niederlage":
		return -100000.0
	var s: float = k.dorf_leben * 8.0 + k.essen * 2.0 + k.kraft_naechste * 2.0
	s -= k.gefallen.size() * 45.0 + k.tot.size() * 80.0
	if k.ausgang_ == "sieg":
		return s + 5000.0
	for m: Dictionary in Regeln.menschen(k):
		s += int(m["angriff"]) * 3.0 + int(m["leben"]) * 1.5 + 4.0
	for a: Dictionary in Regeln.angreifer_im_feld(k) + k.wartende:
		s -= int(a["leben"]) * 2.5 + 6.0 + int(a["staerke"]) * 3.0
		s -= int(a["zustaende"].get("brand", 0)) * -1.5
	return s


static func _nach_runde(k: RefCounted) -> float:
	var c: RefCounted = k.kopie()
	c.e = []
	if c.ausgang_ == "":
		Runde.beenden(c, true)
	return wertung(c)


static func _voraus(k: RefCounted) -> Dictionary:
	var bester: Dictionary = {}
	var best: float = _nach_runde(k) + 0.01
	for zug: Dictionary in moeglich(k):
		var c: RefCounted = k.kopie()
		var ev: Array = c.spiele(int(zug["uid"]), zug["ziel"])
		var w: float = _nach_runde(c)
		for x: Dictionary in ev:
			if x["art"] == "ziehen" and c.kraft > 0:
				w += 3.0 * (x["karten"] as Array).size()
		if w > best:
			best = w
			bester = zug
	return bester


# ---------- Faustregeln ----------

static func _faust(k: RefCounted) -> Dictionary:
	var zuege: Array = moeglich(k)
	var bester: Dictionary = {}
	var best: float = 0.0
	# Erste Faustregel: Zeigt die Warnung, dass jemand fällt, dann zuerst den Zug, der das verhindert.
	if not (k.vorschau_runde()["faellt"] as Array).is_empty():
		for zug: Dictionary in zuege:
			var r: float = _rettet(k, zug)
			if r > maxf(best, 12.0):
				best = r
				bester = zug
		if not bester.is_empty():
			return bester
	best = 0.0
	for zug: Dictionary in zuege:
		var w: float = _faust_wert(k, zug)
		if w > best:
			best = w
			bester = zug
	return bester


static func _bedroht(k: RefCounted, m: Dictionary) -> int:
	var summe: int = 0
	for a: Dictionary in Regeln.angreifer_im_feld(k):
		var ab: Dictionary = Absicht.absicht(a)
		if int(a["zaehler"]) > 1:
			continue
		if ab["art"] == "angriff" and Absicht.ziel_uid(k, a) == int(m["uid"]):
			summe += int(ab["wert"])
		elif ab["art"] == "flaeche":
			summe += int(ab["wert"])
	return summe


static func _faust_wert(k: RefCounted, zug: Dictionary) -> float:
	var karte: Dictionary = zug["karte"]
	var w: Dictionary = Inhalt.werte(karte["id"], karte["plus"])
	var ziel: Dictionary = zug["ziel"]
	if w["art"] == "mensch" and ziel["art"] == "abloesen":
		var ab: float = _rettet(k, zug)
		return 20.0 + ab if ab > 0.0 else 0.0
	if w["art"] == "mensch" and ziel["art"] == "bahn":
		var bahn: int = int(ziel["bahn"])
		var wert: float = 50.0 + int(w["kosten"]) * 5.0
		var a: Variant = k.bahnen[bahn]["angreifer"]
		if a != null:
			wert += 10.0 + (4 - mini(4, int(a["zaehler"])))
			if int(a["zaehler"]) <= 1 and Absicht.absicht(a)["art"] == "angriff" and int(Absicht.absicht(a)["wert"]) >= int(w["leben"]):
				wert -= 8.0
		if (w.get("schlagworte", []) as Array).has("wacht") and bahn == 1:
			wert += 5.0
		return wert
	var t: Variant = Regeln.finde(k, int(ziel.get("uid", -1)))
	var wirk: Array = w["hilfe"]["wirkungen"] if w["art"] == "mensch" else w["wirkungen"]
	var kosten: int = int(ziel["kosten"])
	var erste: Dictionary = wirk[0]
	var n: int = int(erste.get("wert", 0)) if typeof(erste.get("wert", 0)) != TYPE_STRING else 0
	var leute: Array = Regeln.menschen(k)
	var feinde: Array = Regeln.angreifer_im_feld(k)
	match str(erste["tu"]):
		"schild":
			if erste["ziel"] == "ziel":
				var droht: int = _bedroht(k, t) - int(t["schild"])
				return 0.0 if droht <= 0 else 30.0 + mini(droht, n) + (10.0 if droht >= int(t["leben"]) else 0.0)
			var viele: int = 0
			for m: Dictionary in leute:
				if _bedroht(k, m) > int(m["schild"]):
					viele += 1
			return 32.0 if viele >= 2 else 0.0
		"schlag":
			if erste["ziel"] == "ziel":
				var g: Variant = Regeln.schlagziel(k, t)
				return 20.0 + int(t["angriff"]) + (8.0 if int(g["leben"]) <= int(t["angriff"]) else 0.0)
			return 25.0 if leute.size() >= 2 else 0.0
		"schaden":
			if erste["ziel"] == "schwaechster":
				return 21.0 if not feinde.is_empty() else 0.0
			if erste["ziel"] == "gegenueber":
				return 21.0 if k.bahnen[int(t["bahn"])]["angreifer"] != null else 0.0
			if erste["ziel"] == "ziel":
				return 22.0 + (8.0 if int(t["leben"]) + int(t["panzer"]) <= n else 0.0) - int(t["zaehler"]) - int(t["panzer"]) * 3.0
			return 24.0 if feinde.size() >= 2 else 0.0
		"betaeuben":
			var bald: int = 0
			for f: Dictionary in feinde:
				if int(f["zaehler"]) <= 1 and int(f["zustaende"].get("gehemmt", 0)) == 0:
					bald += 1 + (1 if int(Absicht.absicht(f)["wert"]) >= 5 else 0)
			return 31.0 + bald if bald >= 2 else 0.0
		"dornen":
			return 17.0 if _bedroht(k, t) > 0 else 0.0
		"zustand":
			return 15.0 + int(t["leben"]) + int(t["panzer"]) * 3.0 if int(t["leben"]) >= 4 else 0.0
		"verzoegern":
			return 28.0 + int(Absicht.absicht(t)["wert"]) if int(t["zaehler"]) <= 1 and int(Absicht.absicht(t)["wert"]) >= 4 else 0.0
		"heilen":
			var fehlt: int = int(t["leben_max"]) - int(t["leben"])
			return 18.0 + fehlt if fehlt >= 3 else 0.0
		"staerken":
			return 16.0 + int(t["leben"]) if Regeln.schlagziel(k, t) != null else 0.0
		"opfer":
			if int(t["leben"]) < n + 3:
				return 0.0
			if wirk[1]["tu"] == "kraft":
				return 12.0 + int(t["leben"]) + _zornig(t) if _teure_karte(k) or _zornig(t) > 0.0 else 0.0
			return 14.0 + int(t["leben"]) + _zornig(t)
		"ziehen":
			return 10.0 if k.kraft >= kosten + 1 or kosten == 0 else 0.0
		"kraft_naechste":
			return 5.0
		"zurueck":
			var r: float = _rettet(k, zug) - 6.0
			return 20.0 + r if r > 8.0 else 0.0
		"tauschen":
			var p: float = _rettet(k, zug)
			return 20.0 + p if p > 0.0 else 0.0
	return 0.0


## Wer Schläge einsteckt und dadurch stärker wird, ist das beste Opfer.
static func _zornig(m: Dictionary) -> float:
	for f: Dictionary in m["faehigkeiten"]:
		if f["wenn"] == "getroffen":
			return 8.0
	return 0.0


## Was ein Zug am Ausgang dieser Runde bessert: gerettete Leute, Dorfleben, besiegte Angreifer.
static func _rettet(k: RefCounted, zug: Dictionary) -> float:
	var vor: Dictionary = k.vorschau_runde()
	var c: RefCounted = k.kopie()
	c.spiele(int(zug["uid"]), zug["ziel"])
	var nach: Dictionary = c.vorschau_runde()
	var w: float = _verlust(k, vor["faellt"]) - _verlust(k, nach["faellt"])
	w += (int(vor["dorfschaden"]) - int(nach["dorfschaden"])) * 2.0
	w += ((nach["besiegt"] as Array).size() - (vor["besiegt"] as Array).size()) * 6.0
	return w + _treffer(nach) - _treffer(vor)


## Wer fällt, kostet; wer dabei stirbt, kostet mehr.
static func _verlust(k: RefCounted, uids: Array) -> float:
	var summe: float = 0.0
	for uid: int in uids:
		var m: Variant = Regeln.finde(k, uid)
		summe += 35.0 if m != null and m["karte"]["wund"] else 20.0
	return summe


static func _treffer(v: Dictionary) -> float:
	var summe: float = 0.0
	for x: Dictionary in v["ereignisse"]:
		if x["art"] == "angriff" and x["seite"] == "eigen":
			summe += int(x["verlust"])
	return summe


static func _teure_karte(k: RefCounted) -> bool:
	for karte: Dictionary in k.hand:
		var kosten: int = int(Inhalt.werte(karte["id"], karte["plus"])["kosten"])
		if kosten > k.kraft and kosten <= k.kraft + 2:
			return true
	return false
