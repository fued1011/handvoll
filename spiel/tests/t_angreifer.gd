extends RefCounted
const Inhalt := preload("res://core/inhalt.gd")
const Kampf := preload("res://core/kampf.gd")
const BotKampf := preload("res://core/bot_kampf.gd")
const H := preload("res://tests/hilfe.gd")


func _bald(k: RefCounted, bahn: int, muster_i: int = 0) -> void:
	H.feind(k, bahn)["muster_i"] = muster_i
	H.feind(k, bahn)["zaehler"] = 1


func laufe(t: Variant) -> void:
	var k: RefCounted = H.kampf([], ["pluenderer", null, null])
	k.essen = 1
	_bald(k, 0)
	var ev: Array = k.runde_beenden()
	t.ok("stehlen: nimmt, was da ist, Rest trifft das Dorf", k.essen == 0 and k.dorf_leben == 28)
	t.gleich("stehlen: Ereignis essen", H.finde(ev, "essen")["grund"], "gestohlen")
	k = H.kampf([], ["schuetze", null, null])
	_bald(k, 0)
	k.runde_beenden()
	t.gleich("dorf: Beschuss", k.dorf_leben, 26)
	k = H.kampf(["tageloehner"], ["schuetze", null, null])
	H.stelle(k, 1, 0)
	_bald(k, 0)
	k.runde_beenden()
	t.ok("dorf: trifft am Menschen vorbei", k.dorf_leben == 26 and H.mensch(k, 0)["leben"] == 5)
	k = H.kampf([], [null, "leitwolf", null])
	_bald(k, 1)
	ev = k.runde_beenden()
	t.ok("rufen: Verstärkung rückt in die freie Bahn", H.hat(ev, "wartet") and H.feind(k, 0) != null and H.feind(k, 0)["id"] == "wolf")
	k = H.kampf(["tageloehner"], ["winterkrieger", null, null])
	H.stelle(k, 1, 0)
	_bald(k, 0, 1)
	ev = k.runde_beenden()
	t.ok("staerken: Angriff steigt", H.hat(ev, "staerkung") and k.ansicht()["bahnen"][0]["angreifer"]["absicht"]["wert"] == H.a("winterkrieger") + H.a("winterkrieger", 1))
	t.gleich("staerken: Marke zeigt den Angriff", k.ansicht()["bahnen"][0]["angreifer"]["angriff"], H.a("winterkrieger") + H.a("winterkrieger", 1))
	k = H.kampf(["tageloehner", "knecht"], ["seuchentraeger", null, null])
	H.stelle(k, 1, 1)
	H.stelle(k, 2, 2)
	_bald(k, 0)
	k.runde_beenden()
	t.ok("flaeche: trifft alle", H.mensch(k, 1)["leben"] == 5 - H.a("seuchentraeger") and (H.mensch(k, 2) == null or H.mensch(k, 2)["leben"] == 3 - H.a("seuchentraeger")) and k.dorf_leben == 30)
	k = H.kampf([], ["seuchentraeger", null, null])
	_bald(k, 0)
	k.runde_beenden()
	t.gleich("flaeche ohne Menschen: Dorf", k.dorf_leben, 30 - H.a("seuchentraeger"))
	k = H.kampf(["tageloehner"], ["brandstifter", null, null])
	H.stelle(k, 1, 0)
	_bald(k, 0)
	ev = k.runde_beenden()
	t.ok("brand: brennt sofort und sinkt", H.mensch(k, 0)["leben"] == 2 and H.mensch(k, 0)["zustaende"]["brand"] == 2)
	k = H.kampf([], ["brandstifter", null, null])
	_bald(k, 0)
	k.runde_beenden()
	t.gleich("brand ohne Menschen: Dorf", k.dorf_leben, 27)
	k = H.kampf(["tageloehner", "tageloehner"], ["trommler", "rammbock", null])
	H.stelle(k, 1, 0)
	H.stelle(k, 2, 1)
	_bald(k, 0)
	k.runde_beenden()
	t.gleich("trommeln: der Getrommelte zählt in derselben Runde nicht noch selbst", H.feind(k, 1)["zaehler"], 2)
	k.runde_beenden()
	t.gleich("trommeln: in der nächsten Runde zählt er normal", H.feind(k, 1)["zaehler"], 1)
	k = H.kampf(["tageloehner"], ["wolf", "rammbock", null])
	H.setze(k, 1, 0)
	H.feind(k, 0)["muster"] = [{"art": "heilen", "wert": 3, "zaehler": 1}]
	H.feind(k, 1)["leben"] = 10
	k.runde_beenden()
	t.gleich("heilen: Angreifer bekommen Leben", H.feind(k, 1)["leben"], 13)
	_jeder_handelt(t)
	_phasen(t)
	_begegnungen(t)


func _jeder_handelt(t: Variant) -> void:
	for id: String in Inhalt.tabelle("angreifer"):
		var k: RefCounted = H.kampf(["tageloehner"], [null, id, null])
		H.stelle(k, 1, 1)
		H.mensch(k, 1)["leben"] = 500
		k.dorf_leben = 500
		H.mensch(k, 1)["angriff"] = 0
		var arten: Dictionary = {}
		var sauber: bool = true
		for r: int in 14:
			for x: Dictionary in k.runde_beenden():
				if x["art"] == "handelt" and int(x["uid"]) == 1001:
					arten[x["absicht"]["art"]] = true
				sauber = sauber and x["art"] != "ungueltig"
		var soll: Dictionary = {}
		for m: Dictionary in Inhalt.angreifer(id)["muster"]:
			soll[m["art"]] = true
		t.ok("angreifer %s handelt nach jedem Eintrag seines Musters" % id, sauber and arten.size() == soll.size())


func _phasen(t: Variant) -> void:
	var phasen: Array = Inhalt.angreifer("winterheer")["phasen"]
	t.ok("Hauptgegner hat mindestens zwei Phasen", phasen.size() >= 2)
	var karten: Array = ["knecht"]
	for i: int in phasen.size() + 1:
		karten.append("hieb")
	var k: RefCounted = H.kampf(karten, [null, "winterheer", null])
	H.setze(k, 1, 1)
	for i: int in phasen.size():
		var p: Dictionary = phasen[i]
		H.feind(k, 1)["leben"] = 1
		var ev: Array = H.auf(k, 2 + i, 1)
		t.ok("Phase %d: Ereignis statt besiegt" % (i + 1), H.hat(ev, "phase") and not H.hat(ev, "besiegt") and not k.vorbei())
		t.ok("Phase %d: neuer Name, volles Leben, Panzer" % (i + 1), H.feind(k, 1)["name"] == p["name"] and H.feind(k, 1)["leben"] == int(p["leben"]) and H.feind(k, 1)["panzer"] == int(p.get("panzer", 0)))
		t.gleich("Phase %d: neues Muster" % (i + 1), k.ansicht()["bahnen"][1]["angreifer"]["absicht"]["art"], p["muster"][0]["art"])
		t.gleich("Phase %d: Ereignis trägt den Stand" % (i + 1), H.finde(ev, "phase")["einheit"]["leben"], int(p["leben"]))
	H.feind(k, 1)["leben"] = 1
	var ende: Array = H.auf(k, 2 + phasen.size(), 1)
	t.ok("letzte Phase: besiegt und Sieg", H.hat(ende, "besiegt") and k.ausgang() == "sieg")


func _begegnungen(t: Variant) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var ids: Array = Inhalt.zahl("startstapel") + ["hedda", "ilse", "tam", "steinwurf"]
	for id: String in Inhalt.tabelle("begegnungen"):
		var karten: Array = []
		for i: int in ids.size():
			karten.append(Inhalt.neue_karte(i + 1, ids[i]))
		var k: RefCounted = Kampf.new()
		k.richte_ein(karten, id, 60, 60, 10, {}, 11)
		BotKampf.spiele(k, "faust", rng)
		t.ok("begegnung %s endet (Runde %d)" % [id, k.runde], k.vorbei() and k.runde < 40)
