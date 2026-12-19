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
	# Antritt
	var k: RefCounted = H.kampf(["runa", "lene", "oswin", "knecht", "knecht"], ["rammbock", "rammbock", null], [], {}, 3)
	H.puppen(k)
	k.stapel = [k.hand[3], k.hand[4]]
	k.hand = k.hand.slice(0, 3)
	var ev: Array = H.setze(k, 1, 0)
	t.ok("Antritt: Runa markiert gegenüber", H.feind(k, 0)["zustaende"].get("markiert", 0) == H.f("runa") and H.finde(ev, "faehigkeit")["schlagwort"] == "antritt")
	H.setze(k, 2, 1)
	t.ok("Antritt: Lene markiert alle", H.feind(k, 0)["zustaende"]["markiert"] == H.f("runa") + H.f("lene") and H.feind(k, 1)["zustaende"]["markiert"] == H.f("lene"))
	H.setze(k, 3, 2)
	t.gleich("Antritt: Oswin gibt 1 Kraft zurück", k.kraft, 1)
	# Abtritt am Ende der Ausdauer
	H.mensch(k, 0)["ausdauer"] = 1
	H.steh(k, 2)
	var vor: int = H.feind(k, 0)["leben"]
	var mark: int = H.feind(k, 0)["zustaende"]["markiert"]
	ev = k.runde_beenden()
	t.gleich("Abtritt: Runas Falle trifft gegenüber (Markierung zählt mit)", H.feind(k, 0)["leben"], vor - (H.grund("runa", "angriff") + mark) - (H.f("runa", 1) + mark))
	t.ok("Abtritt: Lene zieht eine Karte, Ereignis nennt abtritt", ev.any(func(x: Dictionary) -> bool: return x["art"] == "faehigkeit" and x["schlagwort"] == "abtritt") and H.arten(ev).count("abtritt") == 2)
	# Nachfolger
	k = H.kampf(["rik", "knecht", "ansgar", "knecht"], ["rammbock", "rammbock", null])
	H.puppen(k)
	H.setze(k, 1, 0)
	ev = k.runde_beenden()
	t.ok("Abtritt mit Nachfolger: Erbe liegt in der Bahn", k.ansicht()["bahnen"][0]["erbe"] == ["+%d Angriff" % H.f("rik")] and H.hat(ev, "erbe"))
	k.hand = k.hand + k.ablage + k.stapel
	k.ablage = []
	k.stapel = []
	k.kraft = 20
	H.setze(k, 2, 0)
	t.ok("Nachfolger bekommt das Erbe, die Bahn ist wieder leer davon", H.mensch(k, 0)["angriff"] == 2 + H.f("rik") and (k.ansicht()["bahnen"][0]["erbe"] as Array).is_empty())
	H.setze(k, 3, 1)
	t.ok("Antritt: Ansgar gibt allen Schild", H.mensch(k, 0)["schild"] == H.f("ansgar") and H.mensch(k, 1)["schild"] == H.f("ansgar"))
	ev = H.setze(k, 4, 1)
	t.ok("Ablösen: Ansgar tritt ab, sein Nachfolger erbt Schild", H.finde(ev, "abtritt")["grund"] == "abgeloest" and H.mensch(k, 1)["uid"] == 4 and H.mensch(k, 1)["schild"] == H.f("ansgar", 1))
	# Jede Runde
	k = H.kampf(["hedda", "knecht", "wenzel", "zeichen"], ["wolf", "rammbock", "rammbock"])
	H.puppen(k)
	H.stelle(k, 2, 0)
	H.stelle(k, 1, 1)
	H.stelle(k, 3, 2)
	H.auf(k, 4, 1)
	var wolf: int = H.feind(k, 0)["leben"]
	var ramm: int = H.feind(k, 1)["leben"]
	ev = k.runde_beenden()
	t.ok("Jede Runde: Hedda gibt Nachbarn Schild und Dornen", H.mensch(k, 0)["dornen"] == H.f("hedda", 1) and H.mensch(k, 0)["leben"] == 3 and H.feind(k, 0)["leben"] == wolf - 2 - H.f("hedda", 1))
	t.ok("Jede Runde: Wenzel trifft jeden Markierten, Fernschuss den Schwächsten", H.feind(k, 1)["leben"] < ramm - H.grund("hedda", "angriff") - H.w("zeichen") and H.finde(ev, "faehigkeit")["schlagwort"] == "jede_runde")
	# Kommen und Gehen
	k = H.kampf(["berta", "mila", "rik", "ottilie", "knecht", "knecht"], ["rammbock", "rammbock", "rammbock"])
	H.puppen(k)
	k.stapel = [k.hand[4], k.hand[5]]
	k.hand = k.hand.slice(0, 4)
	H.stelle(k, 1, 0)
	H.stelle(k, 2, 1)
	H.setze(k, 3, 2)
	t.gleich("Tritt jemand an: Mila +1 Angriff", H.mensch(k, 1)["angriff"], H.grund("mila", "angriff") + H.f("mila"))
	ev = H.setze(k, 4, 2)
	t.ok("Tritt jemand ab: Berta trifft den Schwächsten", H.hat(ev, "abtritt") and ev.any(func(x: Dictionary) -> bool: return x["art"] == "schaden" and int(x["wert"]) == H.f("berta")))
	H.steh(k, 2)
	H.mensch(k, 0)["leben"] = 1
	H.mensch(k, 1)["ausdauer"] = 1
	var hand: int = k.hand.size()
	ev = k.runde_beenden()
	t.ok("Ottilie: heilt jede Runde alle, zieht bei jedem Abtritt", H.mensch(k, 0)["leben"] == 1 + H.f("ottilie") and ev.filter(func(x: Dictionary) -> bool: return x["art"] == "faehigkeit" and int(x["uid"]) == 4).size() >= 2)
	# Raufbolde
	k = H.kampf(["falk", "yrsa", "gret", "jorn"], ["wolf", "rammbock", "rammbock"])
	H.feind(k, 0)["leben"] = H.grund("falk", "angriff")
	ev = H.setze(k, 1, 0)
	t.ok("Falk: schlägt beim Antritt, Tötet: +1 Angriff", H.feind(k, 0) == null and H.mensch(k, 0)["angriff"] == H.grund("falk", "angriff") + 1)
	H.setze(k, 2, 1)
	t.gleich("Yrsa: Antritt kostet sie Leben", H.mensch(k, 1)["leben"], H.grund("yrsa", "leben") - H.f("yrsa"))
	var ramm2: int = H.feind(k, 1)["leben"]
	H.stelle(k, 4, 2)
	k.spiele(3, {"bahn": 1})
	t.ok("Gret löst Yrsa ab: Nachbarn bluten und werden stärker, Jorn doppelt", H.mensch(k, 2)["leben"] == H.grund("jorn", "leben") - 1 and H.mensch(k, 2)["angriff"] == H.grund("jorn", "angriff") + H.f("gret", 1) + H.f("jorn") and H.mensch(k, 0)["angriff"] == H.grund("falk", "angriff") + 1 + H.f("gret", 1))
	k = H.kampf(["yrsa"], ["rammbock", null, null])
	H.stelle(k, 1, 0)
	k.runde_beenden()
	t.gleich("Doppelschlag", H.feind(k, 0)["leben"], int(Inhalt.angreifer("rammbock")["leben"]) - 2 * H.grund("yrsa", "angriff"))
	# Schmiede und Jäger
	k = H.kampf(["tam", "kuno", "ilse"], ["rammbock", "wolf", "wolf"])
	H.puppen(k)
	H.stelle(k, 1, 0)
	H.stelle(k, 2, 1)
	H.feind(k, 2)["leben"] = 90
	H.stelle(k, 3, 2)
	t.gleich("Ilse markiert, worauf sie schießt (den Schwächsten)", H.feind(k, 2)["zustaende"].get("markiert", 0), H.f("ilse"))
	t.gleich("Wacht: Absicht des Nachbarn zeigt auf den Wächter", k.ansicht()["bahnen"][2]["angreifer"]["absicht"]["ziel"], 2)
	t.gleich("Kuno: Dornen wachsen mit jedem anderen Schmied", H.mensch(k, 1)["dornen"], H.grund("kuno", "dornen") + 2)
	k.runde_beenden()
	t.gleich("Schildschlag: Tam schlägt mit Angriff plus Schild", H.feind(k, 0)["leben"], 100 - H.grund("tam", "angriff") - H.f("tam"))
	t.gleich("Wacht: Kuno nimmt beide Schläge", H.mensch(k, 1)["leben"], H.grund("kuno", "leben") - 2 * H.a("wolf"))
	t.ok("Dornen treffen beide Schläger, Fernschuss den Schwächsten", H.feind(k, 1)["leben"] == 100 - H.grund("kuno", "angriff") - int(H.mensch(k, 1)["dornen"]) and H.feind(k, 2)["leben"] <= 90 - int(H.mensch(k, 1)["dornen"]) - H.grund("ilse", "angriff"))
	k = H.kampf(["berta", "knecht", "hieb", "hieb"], ["wolf", null, null])
	H.setze(k, 1, 1)
	H.setze(k, 2, 0)
	H.auf(k, 3, 0)
	ev = H.auf(k, 4, 0)
	t.ok("Sieg: Berta bringt Essen", k.essen == 10 + H.f("berta", 1) and ev[-1]["art"] == "sieg")
	t.gleich("ergebnis trägt das Essen", k.ergebnis()["essen"], 10 + H.f("berta", 1))
	k = H.kampf(["runa!"], ["geharnischter", null, null])
	H.setze(k, 1, 0)
	H.feind(k, 0)["zaehler"] = 1
	var leben: int = H.feind(k, 0)["leben"]
	ev = k.runde_beenden()
	t.ok("Wer fällt, tritt nicht ab: keine Abtritts-Wirkung", H.hat(ev, "fall") and not H.hat(ev, "abtritt") and H.feind(k, 0)["leben"] == leben - maxi(1, H.grund("runa", "angriff") + H.f("runa") - 2))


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
	t.ok("opfer geht am Schild vorbei, Blutzoll gibt keine Kraft mehr", H.mensch(k, 0)["leben"] == 5 - H.w("blutzoll") and H.mensch(k, 0)["schild"] == H.w("deckung") and k.kraft == 7)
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
	t.gleich("kraft_naechste: nächste Runde mehr Kraft", k.kraft, Inhalt.zahl_int("kraft") + H.w("atem"))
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
	t.ok("zurueck: Karte ist erschöpft, tritt diese Runde nicht noch einmal an", k.gueltige_ziele(1).is_empty() and k.ansicht()["hand"].any(func(c: Dictionary) -> bool: return c["uid"] == 1 and c["erschoepft"] and not c["spielbar"]))
	t.ok("zurueck löst keinen Abtritt aus", not H.hat(ev, "abtritt"))
	k.angetreten = []
	H.setze(k, 1, 0)
	t.gleich("zurueck: kommt in der nächsten Runde mit vollem Leben wieder", H.mensch(k, 0)["leben"], 3)
	k = H.kampf(["knecht", "hieb"], [null, null, null])
	H.setze(k, 1, 0)
	t.ok("Zuschlagen ohne Angreifer ist nicht spielbar", k.gueltige_ziele(2).is_empty() and not k.kann_spielen(2))
	k = H.kampf(["hieb+", "deckung+"], [null, null, null])
	t.ok("Aufwertung ändert den Text, nicht die Kosten auf 0", k.ansicht()["hand"][0]["kosten"] == 1 and k.ansicht()["hand"][0]["text"] != Inhalt.werte("hieb")["text"] and k.ansicht()["hand"][1]["text"] == Inhalt.werte("deckung", true)["text"] and k.ansicht()["hand"][1]["text"] != Inhalt.werte("deckung")["text"])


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
		H.puppen(k)
		k.stapel = [k.hand[4], k.hand[5]]
		k.hand = k.hand.slice(0, 4)
		H.setze(k, 1, 0)
		H.setze(k, 2, 1)
		H.setze(k, 3, 2)
		var a: Dictionary = k.ansicht()["hand"][0]
		var ziele: Array = k.gueltige_ziele(4)
		t.ok("mensch %s: bei vollen Bahnen spielbar (ablösen), mit Ausdauer" % id, ziele.size() == 3 and ziele[0]["art"] == "abloesen" and a["spielbar"] and a["hilfe"] == null and int(a["ausdauer"]) >= 1)
		var ev: Array = k.spiele(4, ziele[1])
		t.ok("mensch %s: löst ab, der Alte liegt auf der Ablage" % id, H.hat(ev, "abtritt") and H.hat(ev, "mensch_gesetzt") and H.mensch(k, 1)["uid"] == 4 and k.ablage.any(func(c: Dictionary) -> bool: return c["uid"] == 2))
		var runde: Array = k.runde_beenden()
		t.ok("mensch %s: Runde läuft durch" % id, not H.hat(runde, "ungueltig") and k.runde == 2)
