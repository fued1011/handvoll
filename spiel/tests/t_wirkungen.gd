extends RefCounted
const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Wirkungen := preload("res://core/wirkungen.gd")
const H := preload("res://tests/hilfe.gd")


func laufe(t: Variant) -> void:
	_ausloeser(t)
	_befehle(t)
	_vokabular(t)
	_jede_karte(t)


func _ausloeser(t: Variant) -> void:
	var k: RefCounted = H.kampf(["lene", "knecht", "knecht", "oswin"], ["rammbock", null, null], [], {}, 3)
	k.stapel = [k.hand[1], k.hand[2]]
	k.hand = [k.hand[0], k.hand[3]]
	var ev: Array = H.setze(k, 1, 0)
	t.ok("Ausspielen: Lene zieht 2", k.hand.size() == 3 and H.hat(ev, "ziehen") and H.hat(ev, "faehigkeit"))
	H.setze(k, 4, 1)
	t.gleich("Ausspielen: Oswin gibt 1 Kraft zurück", k.kraft, 2)
	k = H.kampf(["ansgar", "knecht", "ottilie"], [null, null, "rammbock"])
	H.setze(k, 2, 0)
	H.setze(k, 1, 1)
	H.setze(k, 3, 2)
	H.mensch(k, 0)["leben"] = 1
	k.runde_beenden()
	t.gleich("Rundenbeginn: Ansgar gibt Nachbarn Schild", H.mensch(k, 0)["schild"], H.f("ansgar"))
	t.gleich("Rundenbeginn: Ottilie heilt den Schwächsten", H.mensch(k, 0)["leben"], mini(3, 1 + H.f("ottilie")))
	k = H.kampf(["hedda", "knecht"], ["rammbock", null, null])
	H.setze(k, 2, 0)
	H.setze(k, 1, 1)
	k.runde_beenden()
	t.gleich("Rundenende: Hedda stärkt Nachbarn", H.mensch(k, 0)["angriff"], H.grund("knecht", "angriff") + H.f("hedda"))
	t.gleich("Wut wird angezeigt", k.ansicht()["bahnen"][0]["mensch"]["zustaende"].get("wut", 0), H.f("hedda"))
	k = H.kampf(["jorn"], ["wolf", null, null])
	H.setze(k, 1, 0)
	k.runde_beenden()
	t.gleich("Getroffen: Jorn wird stärker", H.mensch(k, 0)["angriff"], H.grund("jorn", "angriff") + H.f("jorn"))
	k = H.kampf(["gret", "knecht!"], [null, "geharnischter", null])
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	H.feind(k, 1)["zaehler"] = 1
	k.runde_beenden()
	var mehr_leben: int = int(Inhalt.karte("gret")["faehigkeiten"][0]["leben"])
	t.ok("Rache: Gret wird stärker und zäher", H.mensch(k, 0)["angriff"] == H.grund("gret", "angriff") + H.f("gret") and H.mensch(k, 0)["leben"] == H.grund("gret", "leben") + mehr_leben)
	k = H.kampf(["mila", "knecht"], ["rammbock", null, null])
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	t.gleich("Gesellig: Mila +1 Angriff", H.mensch(k, 0)["angriff"], H.grund("mila", "angriff") + H.f("mila"))
	k = H.kampf(["wenzel", "deckung"], ["rammbock", null, null])
	H.setze(k, 1, 0)
	H.auf(k, 2, 0)
	t.gleich("Befehlston: Wenzel trifft gegenüber", H.feind(k, 0)["leben"], 16 - H.f("wenzel"))
	k = H.kampf(["berta", "knecht", "hieb", "hieb"], ["wolf", null, null])
	H.setze(k, 1, 1)
	H.setze(k, 2, 0)
	H.auf(k, 3, 0)
	ev = H.auf(k, 4, 0)
	t.ok("Sieg: Berta bringt Essen", k.essen == 10 + H.f("berta") and ev[-1]["art"] == "sieg")
	t.gleich("ergebnis trägt das Essen", k.ergebnis()["essen"], 10 + H.f("berta"))
	k = H.kampf(["ansgar", "knecht", "hieb", "hieb"], ["wolf", null, null])
	k.dorf_leben = 20
	H.setze(k, 1, 1)
	H.setze(k, 2, 0)
	H.auf(k, 3, 0)
	ev = H.auf(k, 4, 0)
	t.ok("Sieg: Ansgar bessert das Dorf aus (dorf_heilen)", k.dorf_leben == 20 + H.f("ansgar", 1) and H.hat(ev, "dorfheilung"))


func _befehle(t: Variant) -> void:
	var k: RefCounted = H.kampf(["steinwurf", "pfeilhagel", "stolperdraht", "brandpfeil", "stolperdraht"], ["rammbock", "rammbock", null])
	H.puppen(k)
	H.auf(k, 1, 0)
	t.gleich("schaden: Steinwurf", H.feind(k, 0)["leben"], 100 - H.w("steinwurf"))
	H.erstes(k, 2)
	t.ok("schaden an allen: Pfeilhagel", H.feind(k, 0)["leben"] == 100 - H.w("steinwurf") - H.w("pfeilhagel") and H.feind(k, 1)["leben"] == 100 - H.w("pfeilhagel"))
	var z0: int = H.feind(k, 1)["zaehler"]
	var ev: Array = H.auf(k, 3, 1)
	t.gleich("verzoegern: Stolperdraht", H.feind(k, 1)["zaehler"], z0 + H.w("stolperdraht"))
	t.ok("aufgehalten: gehemmt, Karte verbraucht", H.feind(k, 1)["zustaende"].get("gehemmt", 0) == 1 and H.hat(ev, "verbraucht") and k.ablage.all(func(c: Dictionary) -> bool: return c["uid"] != 3))
	t.ok("ansicht zählt Verbrauchte", k.ansicht()["verbraucht"] == 1 and k.ansicht()["verbraucht_karten"][0]["id"] == "stolperdraht")
	t.ok("Gehemmte sind kein Ziel für weiteres Aufhalten", k.gueltige_ziele(5).size() == 1 and k.gueltige_ziele(5)[0]["bahn"] == 0)
	H.auf(k, 4, 1)
	t.gleich("zustand: Brandpfeil", H.feind(k, 1)["zustaende"]["brand"], H.w("brandpfeil"))
	var vor: int = H.feind(k, 1)["leben"]
	k.runde_beenden()
	t.ok("Brand zehrt und sinkt", H.feind(k, 1)["leben"] == vor - H.w("brandpfeil") and H.feind(k, 1)["zustaende"]["brand"] == H.w("brandpfeil") - 1)
	Wirkungen.wirke(k, {"tu": "zustand", "ziel": "alle_angreifer", "zustand": "brand", "wert": 99}, {}, {})
	t.gleich("Brand ist gedeckelt", H.feind(k, 0)["zustaende"]["brand"], Inhalt.zahl_int("brand_max"))
	k = H.kampf(["netz", "tageloehner"], ["wolf", "wolf", null])
	H.setze(k, 2, 0)
	var netz: Array = H.erstes(k, 1)
	t.ok("Fangnetz betäubt und hemmt alle Angreifer", k.ansicht()["bahnen"][1]["angreifer"]["zustaende"].get("betaeubt", 0) == 1 and k.ansicht()["bahnen"][0]["angreifer"]["zustaende"].get("gehemmt", 0) == 1)
	t.ok("Fangnetz ist verbraucht", H.hat(netz, "verbraucht") and k.ablage.is_empty())
	netz = k.runde_beenden()
	t.ok("betäubt: niemand handelt, Dorf und Mensch heil", not H.hat(netz, "handelt") and k.dorf_leben == 30 and H.mensch(k, 0)["leben"] == 5)
	t.ok("gehemmt bleibt, bis er gehandelt hat", H.feind(k, 0)["zustaende"].get("gehemmt", 0) == 1)
	netz = k.runde_beenden()
	t.ok("betäubt hält eine Runde, danach ist die Hemmung weg", H.hat(netz, "handelt") and not H.feind(k, 0)["zustaende"].has("gehemmt"))
	k = H.kampf(["netz", "stolperdraht", "stolperdraht"], ["raubritter", "wolf", null])
	H.erstes(k, 1)
	t.ok("Standhaft: wird nicht betäubt", not H.feind(k, 0)["zustaende"].has("betaeubt") and not H.feind(k, 0)["zustaende"].has("gehemmt") and H.feind(k, 1)["zustaende"].has("betaeubt"))
	var zr: int = H.feind(k, 0)["zaehler"]
	H.auf(k, 2, 0)
	t.gleich("Standhaft: Verzögerung zählt nur 1", H.feind(k, 0)["zaehler"], zr + 1)
	t.ok("niemand wird zweimal nacheinander aufgehalten", k.gueltige_ziele(3).is_empty() and not k.kann_spielen(3))
	k = H.kampf(["tageloehner", "knecht", "blutzoll", "zorn", "ansporn", "sturmglocke", "schildwall", "deckung", "blutzoll"], ["rammbock", "rammbock", null], [], {}, 10)
	H.puppen(k)
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	H.auf(k, 8, 0)
	H.auf(k, 3, 0)
	t.ok("opfer geht am Schild vorbei, gibt Kraft", H.mensch(k, 0)["leben"] == 5 - H.w("blutzoll") and H.mensch(k, 0)["schild"] == H.w("deckung") and k.kraft == 7 + H.w("blutzoll", 1))
	H.auf(k, 4, 1)
	t.ok("Rasender Zorn: Opfer und Angriff", H.mensch(k, 1)["leben"] == 3 - H.w("zorn") and H.mensch(k, 1)["angriff"] == 2 + H.w("zorn", 1))
	t.ok("Opfer nur, wer es überlebt", k.gueltige_ziele(9).all(func(z: Dictionary) -> bool: return int(H.mensch(k, z["bahn"])["leben"]) > H.w("blutzoll")) and k.gueltige_ziele(9).size() == 1)
	H.auf(k, 5, 0)
	t.gleich("staerken: Ansporn", H.mensch(k, 0)["angriff"], 1 + H.w("ansporn"))
	H.erstes(k, 6)
	t.ok("schlag aller: Sturmglocke", H.feind(k, 0)["leben"] == 100 - int(H.mensch(k, 0)["angriff"]) and H.feind(k, 1)["leben"] == 100 - int(H.mensch(k, 1)["angriff"]))
	H.erstes(k, 7)
	t.ok("schild für alle: Schildwall", H.mensch(k, 0)["schild"] == H.w("deckung") + H.w("schildwall") and H.mensch(k, 1)["schild"] == H.w("schildwall"))
	k = H.kampf(["knecht", "verband", "kriegsrat", "atem", "knecht", "knecht", "knecht", "knecht", "knecht", "knecht"], ["rammbock", null, null], [], {}, 5)
	k.stapel = k.hand.slice(4)
	k.hand = k.hand.slice(0, 4)
	H.setze(k, 1, 0)
	H.mensch(k, 0)["leben"] = 1
	H.auf(k, 2, 0)
	t.ok("heilen und ziehen: Verbinden", H.mensch(k, 0)["leben"] == mini(3, 1 + H.w("verband")) and k.hand.size() == 3)
	H.erstes(k, 3)
	t.gleich("ziehen: Kriegsrat", k.hand.size(), 2 + H.w("kriegsrat"))
	ev = H.erstes(k, 4)
	t.ok("kraft_naechste: Ereignis", H.hat(ev, "kraft_naechste") and k.ansicht()["kraft_naechste"] == H.w("atem"))
	k.runde_beenden()
	t.gleich("kraft_naechste: nächste Runde mehr Kraft", k.kraft, 3 + H.w("atem"))
	k = H.kampf(["knecht", "tageloehner", "platzwechsel", "platzwechsel", "rueckzug"], ["rammbock", null, null])
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	t.gleich("Platzwechsel: vier Ziele bei zwei Menschen", k.gueltige_ziele(3).size(), 4)
	ev = k.spiele(3, {"art": "eigener_bahn", "bahn": 0, "nach": 2})
	t.ok("tauschen: auf freie Bahn", H.mensch(k, 0) == null and H.mensch(k, 2)["uid"] == 1 and H.hat(ev, "tausch"))
	k.spiele(4, {"art": "eigener_bahn", "bahn": 2, "nach": 1})
	t.ok("tauschen: zwei Menschen wechseln", H.mensch(k, 1)["uid"] == 1 and H.mensch(k, 2)["uid"] == 2)
	H.mensch(k, 1)["leben"] = 1
	ev = H.auf(k, 5, 1)
	t.ok("zurueck: Karte wieder auf der Hand", H.mensch(k, 1) == null and H.hat(ev, "zurueck") and k.hand.any(func(c: Dictionary) -> bool: return c["uid"] == 1))
	H.setze(k, 1, 0)
	t.gleich("zurueck: kommt mit vollem Leben wieder", H.mensch(k, 0)["leben"], 3)
	k = H.kampf(["knecht", "hieb"], [null, null, null])
	H.setze(k, 1, 0)
	t.ok("Zuschlagen ohne Angreifer ist nicht spielbar", k.gueltige_ziele(2).is_empty() and not k.kann_spielen(2))
	k = H.kampf(["hieb+", "deckung+"], [null, null, null])
	t.ok("Aufwertung ändert Kosten und Text", k.ansicht()["hand"][0]["kosten"] == 0 and k.ansicht()["hand"][1]["text"] == Inhalt.werte("deckung", true)["text"] and k.ansicht()["hand"][1]["text"] != Inhalt.werte("deckung")["text"])


func _vokabular(t: Variant) -> void:
	var k: RefCounted = H.kampf(["knecht", "tageloehner", "bolko"], ["wolf", "rammbock", null])
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	H.setze(k, 3, 2)
	H.feind(k, 1)["leben"] = 100
	var q: Dictionary = H.mensch(k, 2)
	k.dorf_leben = 20
	Wirkungen.wirke(k, {"tu": "dorf_heilen", "wert": 5}, {}, {})
	t.gleich("dorf_heilen", k.dorf_leben, 25)
	Wirkungen.wirke(k, {"tu": "essen", "wert": 4}, {}, {})
	t.gleich("essen", k.essen, 14)
	var kraft: int = k.kraft
	Wirkungen.wirke(k, {"tu": "kraft", "wert": 2}, {}, {})
	t.gleich("kraft", k.kraft, kraft + 2)
	Wirkungen.wirke(k, {"tu": "schaden", "ziel": "schwaechster", "wert": "angriff"}, q, {})
	t.ok("Ziel schwaechster, Wert angriff", H.feind(k, 0) == null)
	Wirkungen.wirke(k, {"tu": "schaden", "ziel": "gegenueber", "wert": "eigene"}, H.mensch(k, 1), {})
	t.gleich("Ziel gegenueber, Wert eigene", H.feind(k, 1)["leben"], 97)
	Wirkungen.wirke(k, {"tu": "schild", "ziel": "andere_eigene", "wert": 2}, q, {})
	t.ok("Ziel andere_eigene", H.mensch(k, 0)["schild"] == 2 and q["schild"] == 0)
	Wirkungen.wirke(k, {"tu": "schild", "ziel": "selbst", "wert": 1}, q, {})
	t.gleich("Ziel selbst", q["schild"], 1)
	H.mensch(k, 1)["leben"] = 2
	Wirkungen.wirke(k, {"tu": "heilen", "ziel": "verletzter", "wert": 9}, q, {})
	t.gleich("Ziel verletzter, heilt bis zum Höchstwert", H.mensch(k, 1)["leben"], 5)
	var qa: int = q["leben"]
	Wirkungen.wirke(k, {"tu": "staerken", "ziel": "nachbarn", "wert": 1, "leben": 2}, H.mensch(k, 1), {})
	t.ok("Ziel nachbarn, staerken mit Leben", H.mensch(k, 0)["angriff"] == 3 and q["leben"] == qa + 2 and q["leben_max"] == qa + 2)
	Wirkungen.wirke(k, {"tu": "dornen", "ziel": "selbst", "wert": 2}, q, {})
	t.ok("dornen", q["dornen"] == 2 and (q["schlagworte"] as Array).has("dornen") and k.ansicht()["bahnen"][2]["mensch"]["dornen"] == 2)
	var z: int = H.feind(k, 1)["zaehler"]
	Wirkungen.wirke(k, {"tu": "betaeuben", "ziel": "alle_angreifer"}, {}, {})
	k.runde_beenden()
	t.gleich("betaeuben: Zähler steht", H.feind(k, 1)["zaehler"], z)
	k.runde_beenden()
	t.gleich("betaeuben endet", H.feind(k, 1)["zaehler"], z - 1)
	k.gefallen = [{}, {}]
	var leben: int = H.feind(k, 1)["leben"]
	Wirkungen.wirke(k, {"tu": "schaden", "ziel": "alle_angreifer", "wert": "gefallene"}, q, {})
	t.gleich("Wert gefallene", H.feind(k, 1)["leben"], leben - 2)


func _jede_karte(t: Variant) -> void:
	for id: String in Inhalt.alle_karten():
		for plus: String in ["", "+"]:
			var k: RefCounted = H.kampf(["knecht", "tageloehner", id + plus, "knecht", "knecht"], ["rammbock", "wolf", "pluenderer"])
			k.stapel = [k.hand[3], k.hand[4]]
			k.hand = k.hand.slice(0, 3)
			H.setze(k, 1, 0)
			H.setze(k, 2, 1)
			H.mensch(k, 0)["leben"] = 2
			var ev: Array = H.erstes(k, 3)
			t.ok("karte %s%s lässt sich spielen" % [id, plus], ev[0]["art"] == "karte_gespielt" and ev.size() >= 2)
			var runde: Array = k.runde_beenden()
			t.ok("karte %s%s: Runde läuft durch" % [id, plus], not H.hat(runde, "ungueltig") and k.runde == 2)
	for id: String in Inhalt.alle_karten():
		if Inhalt.karte(id)["art"] != "mensch":
			continue
		var k: RefCounted = H.kampf(["knecht", "tageloehner", "knecht", id, "knecht", "knecht"], ["rammbock", "wolf", "pluenderer"])
		k.stapel = [k.hand[4], k.hand[5]]
		k.hand = k.hand.slice(0, 4)
		H.setze(k, 1, 0)
		H.setze(k, 2, 1)
		H.setze(k, 3, 2)
		H.mensch(k, 0)["leben"] = 2
		var a: Dictionary = k.ansicht()["hand"][0]
		var hilfen: Array = k.gueltige_ziele(4).filter(func(z: Dictionary) -> bool: return z["art"] == "hilfe")
		t.ok("mensch %s: bei vollen Bahnen als Hilfe spielbar" % id, not hilfen.is_empty() and a["spielbar"] and a["hilfe"] != null and a["hilfe"]["text"] != "" and int(hilfen[0]["kosten"]) == int(a["hilfe"]["kosten"]))
		var ev: Array = k.spiele(4, hilfen[0]) if not hilfen.is_empty() else []
		t.ok("mensch %s: Hilfe wirkt, Karte auf der Ablage" % id, ev.size() >= 3 and ev[0]["ziel"]["art"] == "hilfe" and k.ablage.any(func(c: Dictionary) -> bool: return c["uid"] == 4) and H.mensch(k, 0)["uid"] == 1)
