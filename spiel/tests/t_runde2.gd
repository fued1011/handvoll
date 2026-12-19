extends RefCounted
## Regeln der zweiten Runde: faire Phasen, Ziele für Pfeile, Mahlzeit, Prüfeinstieg, stärkere Beute.
const Inhalt := preload("res://core/inhalt.gd")
const Kampf := preload("res://core/kampf.gd")
const BotKampf := preload("res://core/bot_kampf.gd")
const Stationen := preload("res://core/stationen.gd")
const H := preload("res://tests/hilfe.gd")


func laufe(t: Variant) -> void:
	_phasen(t)
	_pfeile(t)
	_lauf(t)
	_beute(t)


func _handelt(ev: Array, uid: int) -> bool:
	return ev.any(func(x: Dictionary) -> bool: return x["art"] == "handelt" and int(x["uid"]) == uid)


func _phasen(t: Variant) -> void:
	# Wechsel im eigenen Zug schenkt keine Runde: Die neue Gestalt handelt am Ende derselben Runde
	# mit ihrer ersten Absicht, und die war vorher zu sehen.
	var k: RefCounted = H.kampf(["tageloehner", "hieb", "brandpfeil"], [null, "winterheer", null])
	H.stelle(k, 1, 1)
	H.auf(k, 3, 1)
	var brand: int = H.feind(k, 1)["zustaende"]["brand"]
	var angesagt: Dictionary = k.ansicht()["bahnen"][1]["angreifer"]["naechste_gestalt"]
	var roh: Dictionary = Inhalt.angreifer("winterheer")["phasen"][0]
	t.ok("Ansicht zeigt die erste Absicht der nächsten Gestalt", angesagt["name"] == roh["name"] and angesagt["leben"] == int(roh["leben"]) and angesagt["absicht"]["art"] == roh["muster"][0]["art"] and angesagt["absicht"]["wert"] == int(roh["muster"][0]["wert"]))
	H.feind(k, 1)["leben"] = 1
	var ev: Array = H.auf(k, 2, 1)
	var uid: int = H.feind(k, 1)["uid"]
	var z: Dictionary = H.feind(k, 1)["zustaende"]
	t.ok("Phasenwechsel: weder betäubt noch gehemmt", not z.has("betaeubt") and not z.has("gehemmt"))
	t.gleich("Phasenwechsel: Brand bleibt", z.get("brand", 0), brand)
	t.gleich("neue Gestalt zeigt die angesagte Absicht", k.ansicht()["bahnen"][1]["angreifer"]["absicht"]["art"], angesagt["absicht"]["art"])
	ev = k.runde_beenden()
	t.ok("Wechsel im eigenen Zug: die neue Gestalt handelt noch in dieser Runde", ev.any(func(x: Dictionary) -> bool: return x["art"] == "handelt" and int(x["uid"]) == uid and x["absicht"]["art"] == angesagt["absicht"]["art"]))
	t.ok("letzte Gestalt hat keine nächste", Inhalt.angreifer("wolf").get("phasen", []).is_empty() and H.kampf([], ["wolf", null, null]).ansicht()["bahnen"][0]["angreifer"]["naechste_gestalt"] == null)
	# Wechsel durch den Schlag am Rundenende: handelt ebenfalls in derselben Runde.
	k = H.kampf(["tageloehner"], [null, "winterheer", null])
	H.stelle(k, 1, 1)
	H.feind(k, 1)["leben"] = 1
	ev = k.runde_beenden()
	t.ok("Wechsel durch den Schlag am Rundenende: handelt in derselben Runde", H.hat(ev, "phase") and _handelt(ev, H.feind(k, 1)["uid"]))
	# Wechsel durch Brand nach der Handlung: das Muster der neuen Gestalt beginnt vorn.
	k = H.kampf(["tageloehner"], [null, "winterheer", null])
	H.stelle(k, 1, 1)
	H.mensch(k, 1)["angriff"] = 0
	H.feind(k, 1)["leben"] = 1
	H.feind(k, 1)["zustaende"]["brand"] = 2
	ev = k.runde_beenden()
	t.ok("Wechsel durch Brand: neue Gestalt beginnt ihr Muster vorn", H.hat(ev, "phase") and H.feind(k, 1)["muster_i"] == 0)
	var rr: Dictionary = Inhalt.angreifer("raubritter")
	t.ok("Raubritter: kein Panzer mehr, bleibt standhaft mit Wucht", int(rr.get("panzer", 0)) == 0 and (rr["schlagworte"] as Array).has("wucht"))


func _pfeile(t: Variant) -> void:
	var k: RefCounted = H.kampf(["knecht", "tageloehner", "ilse"], ["seuchentraeger", "raubritter", "pluenderer"], ["wolf"])
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	var a: Dictionary = k.ansicht()
	var b: Array = a["bahnen"]
	t.gleich("Fläche: Ziele sind alle eigenen Menschen", b[0]["angreifer"]["absicht"]["ziele"], [1, 2])
	t.gleich("Wucht: Ziel und das Dorf dahinter", b[1]["angreifer"]["absicht"]["ziele"], [2, 0])
	t.gleich("Stehlen: Ziel ist das Dorf", b[2]["angreifer"]["absicht"]["ziele"], [0])
	t.ok("Wartende: Feld wartet, kein Ziel", a["wartende"][0]["wartet"] and (a["wartende"][0]["absicht"]["ziele"] as Array).is_empty() and not b[0]["angreifer"]["wartet"])
	var wz: int = a["wartende"][0]["zaehler"]
	k.runde_beenden()
	t.gleich("Wartende zählen nicht herunter", k.ansicht()["wartende"][0]["zaehler"], wz)
	a = k.ansicht()
	t.ok("Schlagziel: gegenüber", a["bahnen"][0]["mensch"]["schlagziel"] == a["bahnen"][0]["angreifer"]["uid"] and a["bahnen"][0]["mensch"]["schlagziel_bahn"] == 0)
	k = H.kampf(["knecht", "ilse"], [null, null, "rammbock"])
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	a = k.ansicht()
	t.ok("Schlagziel: niemand gegenüber heißt kein Ziel (0, Bahn -1)", a["bahnen"][0]["mensch"]["schlagziel"] == 0 and a["bahnen"][0]["mensch"]["schlagziel_bahn"] == -1)
	t.ok("Schlagziel: Fernschuss zielt in die andere Bahn", a["bahnen"][1]["mensch"]["schlagziel_bahn"] == 2)
	k = H.kampf(["tageloehner", "tageloehner"], ["trommler", "wundarzt", "wolf"])
	H.feind(k, 2)["leben"] = 1
	var tr: Array = k.ansicht()["bahnen"][0]["angreifer"]["absicht"]["ziele"]
	t.ok("Trommeln und Heilen nennen die betroffenen Angreifer", tr.size() == 2 and k.ansicht()["bahnen"][1]["angreifer"]["absicht"]["ziele"] == [H.feind(k, 2)["uid"]])
	t.ok("Einheiten tragen Panzer und Dornen als Zahl", k.ansicht()["bahnen"][0]["angreifer"].has("panzer") and k.ansicht()["bahnen"][0]["angreifer"].has("dornen"))
	var fa: Dictionary = H.kampf([], ["wolf", "schuetze", null]).ansicht()
	t.ok("Angreifer tragen figur (Bild zeigt eine Figur)", fa["bahnen"][0]["angreifer"]["figur"] and not fa["bahnen"][1]["angreifer"]["figur"])
	var stimmungen: Array = ["nacht", "feuer", "schnee", "abend", "wald", "seuche"]
	var alle: bool = fa["stimmung"] == "nacht"
	for id: String in Inhalt.tabelle("begegnungen"):
		alle = alle and stimmungen.has(Inhalt.begegnung(id).get("stimmung", ""))
	t.ok("jede Begegnung nennt ihre Stimmung", alle)
	var zug: Dictionary = BotKampf.naechster_zug(k, "voraus")
	t.ok("naechster_zug: uid und Ziel, spielbar", zug.has("uid") and zug.has("ziel") and k.spiele(zug["uid"], zug["ziel"])[0]["art"] == "karte_gespielt")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	t.ok("naechster_zug: Faustregel und Zufall antworten", typeof(BotKampf.naechster_zug(k, "faust")) == TYPE_DICTIONARY and typeof(BotKampf.naechster_zug(k, "zufall", rng)) == TYPE_DICTIONARY)
	k = H.kampf([], [null, null, null])
	t.ok("naechster_zug: leer heißt Runde beenden", BotKampf.naechster_zug(k, "voraus").is_empty())


func _lauf(t: Variant) -> void:
	var l: RefCounted = H.lauf(3)
	l.betrete(l.moegliche_knoten()[0])
	H.gewinne(l)
	l.beute_waehle(-1)
	l.essen = 4
	var m: Dictionary = l.mahlzeit_ansicht()
	var hungern: Array = m["hungern"]
	t.ok("Mahlzeit nennt die Hungernden", hungern.size() == int(m["fehlt"]) and hungern.size() == 3)
	t.gleich("zweimal gefragt, dieselben", l.mahlzeit_ansicht()["hungern"], hungern)
	var a: Dictionary = l.mahlzeit_essen()
	var verwundet: Array = []
	for f: Dictionary in a["folgen"]:
		if f["art"] == "verwundet":
			verwundet.append(int(f["karte"]["uid"]))
	t.gleich("verwundet werden genau die Genannten", verwundet, hungern)
	l = H.lauf(3)
	var n: int = l.karten.size()
	l.dorf_leben = 5
	l.pruef_setze({"dorf_leben": 99, "essen": 40, "karten": ["platzwechsel", "steinwurf"]})
	t.ok("pruef_setze: Dorfleben (gedeckelt), Essen, Karten", l.dorf_leben == l.dorf_leben_max and l.essen == 40 and l.karten.size() == n + 2)
	l.pruef_setze({})
	t.ok("pruef_setze: leer ändert nichts", l.essen == 40 and l.karten.size() == n + 2)
	var e: Dictionary = l.ereignis_ansicht() if false else {}
	t.ok("Balken holen kostet", Inhalt.ereignis("hof")["antworten"][1].has("kostet") and e.is_empty())


func _beute(t: Variant) -> void:
	var l: RefCounted = H.lauf(6)
	l.starte_kampf("raubritter", 2)
	H.gewinne(l)
	var karten: Array = l.beute_ansicht()["karten"]
	t.ok("nach hartem Gegner: drei seltene Karten", karten.size() == 3 and karten.all(func(c: Dictionary) -> bool: return ["selten", "anfuehrer"].has(c["seltenheit"])))
	var plus: int = 0
	var alle: int = 0
	for startwert: int in 12:
		l = H.lauf(20 + startwert)
		l.starte_kampf("belagerung", 3)
		H.gewinne(l)
		for c: Dictionary in l.beute_ansicht()["karten"]:
			alle += 1
			plus += 1 if c["aufgewertet"] else 0
	t.ok("späte Beute kommt aufgewertet", plus * 100 >= alle * (int(Inhalt.zahl("beute_plus_chance")["3"]) - 25))
	l = H.lauf(21)
	l.starte_kampf("belagerung", 3)
	H.gewinne(l)
	var erste: Dictionary = l.beute_ansicht()["karten"][0]
	var a: Dictionary = l.beute_waehle(0)
	t.ok("aufgewertete Beutekarte kommt aufgewertet in den Stapel", a["folgen"][0]["karte"]["aufgewertet"] == erste["aufgewertet"] and a["folgen"][0]["karte"]["id"] == erste["id"])
	var st: Dictionary = Inhalt.zahl("abschnitt_staerke")
	var frueh: RefCounted = Kampf.new()
	frueh.richte_ein([], "rudel", 30, 30, 5, {}, 1, 0)
	frueh.beginne()
	var spaet: RefCounted = Kampf.new()
	spaet.richte_ein([], "rudel", 30, 30, 5, {}, 1, 1)
	spaet.beginne()
	var w1: Dictionary = frueh.ansicht()["bahnen"][0]["angreifer"]
	var w3: Dictionary = spaet.ansicht()["bahnen"][0]["angreifer"]
	t.ok("Stellrad je Abschnitt: Leben und Angriff aus zahlen.json", int(w3["leben"]) == int(round(int(w1["leben"]) * float(st["1"]["leben"]) / float(st["0"]["leben"]))) and int(w3["absicht"]["wert"]) == int(w1["absicht"]["wert"]) + int(st["1"]["angriff"]) - int(st["0"]["angriff"]))
	t.gleich("Stärke eines Abschnitts steht in der Marke", w3["angriff"], w3["absicht"]["wert"])
