extends RefCounted
## Regeln der dritten Runde: Schichtwechsel im Zusammenspiel, Aufgaben der Angreifer, Stufen, Familien im Lauf, starker Bot.
const Inhalt := preload("res://core/inhalt.gd")
const Kampf := preload("res://core/kampf.gd")
const Lauf := preload("res://core/lauf.gd")
const Bot := preload("res://core/bot.gd")
const BotKampf := preload("res://core/bot_kampf.gd")
const BotBau := preload("res://core/bot_bau.gd")
const Stark := preload("res://core/bot_stark.gd")
const Stationen := preload("res://core/stationen.gd")
const H := preload("res://tests/hilfe.gd")


func laufe(t: Variant) -> void:
	_schicht(t)
	_aufgaben(t)
	_stufen(t)
	_familien(t)
	_bot(t)


func _schicht(t: Variant) -> void:
	var k: RefCounted = H.kampf(["knecht", "rueckzug", "durchhalten", "runa", "feierabend", "knecht", "knecht", "knecht"], ["rammbock", "rammbock", null])
	H.puppen(k)
	k.stapel = k.hand.slice(5)
	k.hand = k.hand.slice(0, 5)
	H.setze(k, 1, 0)
	H.mensch(k, 0)["leben"] = 1
	var ev: Array = H.auf(k, 3, 0)
	t.ok("Durchhalten: +Ausdauer, Ereignis ausdauer", H.mensch(k, 0)["ausdauer"] == H.grund("knecht", "ausdauer") + H.w("durchhalten") and H.finde(ev, "ausdauer")["ausdauer"] == H.mensch(k, 0)["ausdauer"])
	ev = H.auf(k, 2, 0)
	t.ok("Rückzug: zurück auf die Hand, ohne Abtritt", not H.hat(ev, "abtritt") and H.hat(ev, "zurueck") and H.mensch(k, 0) == null and k.hand.any(func(c: Dictionary) -> bool: return c["uid"] == 1))
	k.angetreten = []
	H.setze(k, 1, 0)
	t.ok("wer zurückkommt, tritt mit vollem Leben und voller Ausdauer wieder an", H.mensch(k, 0)["leben"] == 3 and H.mensch(k, 0)["ausdauer"] == H.grund("knecht", "ausdauer"))
	H.setze(k, 4, 1)
	var vor: int = H.feind(k, 1)["leben"]
	ev = H.erstes(k, 5)
	t.ok("Feierabend: alle treten ab, Abtritts-Wirkungen lösen aus, Karten gezogen", H.arten(ev).count("abtritt") == 2 and H.mensch(k, 0) == null and H.mensch(k, 1) == null and H.feind(k, 1)["leben"] < vor and H.hat(ev, "ziehen"))
	t.gleich("Abtritte werden gezählt (Rückzug zählt nicht)", k.abtritte, 2)
	k = H.kampf(["knecht", "knecht"], ["rammbock", null, null])
	H.setze(k, 1, 0)
	H.mensch(k, 0)["ausdauer"] = 1
	t.ok("letzte Runde: tritt_ab in der Ansicht", k.ansicht()["bahnen"][0]["mensch"]["tritt_ab"])
	ev = k.runde_beenden()
	t.ok("abgetretene Karte liegt wieder im Kreislauf", (k.hand + k.stapel + k.ablage).any(func(c: Dictionary) -> bool: return c["uid"] == 1) and k.ergebnis()["verwundet"].is_empty())
	k = H.kampf(["rik", "knecht"], ["wolf", null, null])
	H.feind(k, 0)["leben"] = 2
	H.setze(k, 1, 0)
	ev = k.runde_beenden()
	t.ok("Sieg in der Runde: kein Abtritt mehr nötig, Kampf vorbei", ev[-1]["art"] == "sieg")


func _aufgaben(t: Variant) -> void:
	var k: RefCounted = H.kampf(["tageloehner"], ["soeldner", null, null])
	var wert: int = H.a("soeldner")
	t.gleich("Brecher: leere Bahn, Absicht zeigt den doppelten Wert", k.ansicht()["bahnen"][0]["angreifer"]["absicht"]["wert"], 2 * wert)
	H.stelle(k, 1, 0)
	t.gleich("Brecher: mit Mensch davor der einfache Wert", k.ansicht()["bahnen"][0]["angreifer"]["absicht"]["wert"], wert)
	k = H.kampf([], ["soeldner", null, null])
	k.runde_beenden()
	t.gleich("Brecher trifft das Dorf doppelt", k.dorf_leben, 30 - 2 * wert)
	k = H.kampf(["knecht", "hieb", "hieb", "steinwurf", "steinwurf", "steinwurf"], ["wolf", "schildknecht", null])
	H.stelle(k, 1, 0)
	H.feind(k, 0)["leben"] = 50
	t.gleich("Deckt: der Nachbar ist gedeckt", k.ansicht()["bahnen"][0]["angreifer"]["zustaende"].get("geschuetzt", 0), Inhalt.zahl_int("schutz_wert"))
	H.auf(k, 2, 0)
	t.gleich("gedeckt: Treffer macht weniger Schaden (mindestens 1)", H.feind(k, 0)["leben"], 50 - maxi(1, 2 - Inhalt.zahl_int("schutz_wert")))
	H.feind(k, 1)["leben"] = 1
	var ev: Array = H.auf(k, 4, 1)
	t.ok("fällt der Deckende, ist der Schutz weg", H.feind(k, 1) == null and not H.feind(k, 0)["zustaende"].has("geschuetzt") and ev.any(func(x: Dictionary) -> bool: return x["art"] == "zustand" and x["zustand"] == "geschuetzt" and int(x["wert"]) == 0))
	k = H.kampf(["knecht", "bolko", "tageloehner"], [null, null, "kopfjaeger"])
	H.stelle(k, 1, 0)
	H.stelle(k, 2, 1)
	H.stelle(k, 3, 2)
	var ab: Dictionary = k.ansicht()["bahnen"][2]["angreifer"]["absicht"]
	t.ok("Jagd: zielt auf den Stärksten, egal wo", ab["art"] == "jagd" and ab["ziel"] == 2 and ab["ziele"] == [2])
	H.feind(k, 2)["zaehler"] = 1
	k.runde_beenden()
	t.gleich("Jagd trifft den Stärksten", H.mensch(k, 1)["leben"], H.grund("bolko", "leben") - H.a("kopfjaeger"))
	k = H.kampf([], [null, null, "kopfjaeger"])
	H.feind(k, 2)["zaehler"] = 1
	k.runde_beenden()
	t.gleich("Jagd ohne Menschen: Dorf", k.dorf_leben, 30 - H.a("kopfjaeger"))
	k = H.kampf(["knecht", "zeichen", "hieb"], ["rammbock", null, null])
	H.puppen(k)
	H.stelle(k, 1, 0)
	H.auf(k, 2, 0)
	H.auf(k, 3, 0)
	t.gleich("Markiert: der Schlag macht mehr Schaden", H.feind(k, 0)["leben"], 100 - 2 - H.w("zeichen"))
	var neu: Array = ["soeldner", "schildknecht", "kopfjaeger", "eiswolf", "frostriese", "fackeltraeger", "henker", "eisenwand", "sturmbock", "kriegstrommler", "schwarzer_ritter", "feldherr"]
	t.ok("eigene Angreifer für die Abschnitte 2 und 3", neu.all(func(id: String) -> bool: return Inhalt.tabelle("angreifer").has(id)))
	var spaet: bool = true
	for id: String in Inhalt.tabelle("begegnungen"):
		var b: Dictionary = Inhalt.begegnung(id)
		if int(b["abschnitt"]) == 3:
			for f: Variant in (b["bahnen"] as Array) + (b["wartende"] as Array):
				spaet = spaet and f != "wolf" and f != "pluenderer"
	t.ok("Abschnitt 3 kommt ohne Wölfe und Plünderer aus", spaet)
	var st: Dictionary = Inhalt.zahl("abschnitt_staerke")
	t.ok("Grundarten wachsen mit: Abschnitt 2 nie schwächer als Abschnitt 1", int(st["2"]["leben"]) >= int(st["1"]["leben"]) and int(st["2"]["angriff"]) >= int(st["1"]["angriff"]) and int(st["3"]["leben"]) >= int(st["2"]["leben"]))
	var k1: RefCounted = Kampf.new()
	k1.richte_ein([], "rudel", 30, 30, 5, {}, 1, 1)
	k1.beginne()
	var k2: RefCounted = Kampf.new()
	k2.richte_ein([], "eisenfaust", 30, 30, 5, {}, 1)
	k2.beginne()
	var w1: Dictionary = k1.ansicht()["bahnen"][0]["angreifer"]
	var w2: Dictionary = k2.ansicht()["wartende"][0]
	t.ok("derselbe Wolf ist in Abschnitt 2 mindestens so stark wie in Abschnitt 1", w2["id"] == "wolf" and int(w2["leben"]) >= int(w1["leben"]) and int(w2["angriff"]) >= int(w1["angriff"]))
	t.gleich("eigene Arten haben ihre eigenen Zahlen", k2.ansicht()["bahnen"][1]["angreifer"]["leben"], int(Inhalt.angreifer("soeldner")["leben"]))


func _stufen(t: Variant) -> void:
	var stufen: Array = Inhalt.stufen()
	var l: RefCounted = Lauf.new()
	l.beginne(5, 4)
	t.ok("Stufe steht im Kopf, Regeln im Bonus", l.kopf()["stufe"] == 4 and l.bonus_wert("wartende_plus") == 1 and l.bonus_wert("beute_essen") == -1 and l.bonus_wert("dorf_leben_minus") == 5 and l.bonus_wert("rast_dorf_aus") == 1)
	t.gleich("Stufe Morsche Palisade: weniger Höchstleben", l.kopf()["dorf_leben_max"], Inhalt.zahl_int("dorf_leben") - 5)
	l.waehle_anfuehrer(0)
	l.starte_kampf("streuner", 0)
	var ev: Array = l.kampf.beginne()
	t.gleich("Stufe Verstärkung: ein Wartender mehr", l.kampf.wartende.size(), (Inhalt.begegnung("streuner")["wartende"] as Array).size() + 1)
	for b: Dictionary in l.kampf.bahnen:
		b["angreifer"] = null
	l.kampf.wartende = []
	l.kampf.runde_beenden()
	l.kampf_abschliessen()
	var spanne: Array = Inhalt.zahl("beute_essen")["0"]
	t.ok("Stufe Magere Zeit: weniger Essen", int(l.beute_ansicht()["essen"]) <= int(spanne[1]) - 1)
	l.beute_waehle(-1)
	l.mahlzeit_essen()
	l.dorf_leben = 10
	Stationen.oeffne(l, "rast")
	t.ok("Stufe Keine Ruhe: Rast bessert nicht aus", not l.rast_ansicht()["moeglich"][0]["moeglich"] and not l.rast_waehle("dorf")["ok"] and l.rast_waehle("vorrat")["ok"])
	var n: RefCounted = Lauf.new()
	n.beginne(5)
	t.ok("Grundspiel: Stufe 0, kein Zusatz", n.kopf()["stufe"] == 0 and n.bonus().is_empty())
	n.beginne(5, 99)
	t.gleich("zu hohe Stufe wird gedeckelt", n.kopf()["stufe"], stufen.size() - 1)
	l = H.lauf(4)
	l.ort = l.knoten.size() - 2
	l.betrete(l.knoten.size() - 1)
	H.gewinne(l)
	t.ok("nach dem Sieg nennt das Ende die nächste Stufe", l.ende_ansicht()["stufe"] == 0 and l.ende_ansicht()["naechste_stufe"] == 1)
	l = H.lauf(4)
	l.betrete(l.moegliche_knoten()[0])
	l.kampf.beginne()
	l.kampf.dorf_leben = 1
	l.kampf.runde_beenden()
	l.kampf_abschliessen()
	t.gleich("nach der Niederlage keine nächste Stufe", l.ende_ansicht()["naechste_stufe"], -1)


func _familien(t: Variant) -> void:
	var alle: Dictionary = {}
	for startwert: int in 12:
		var l: RefCounted = Lauf.new()
		l.beginne(startwert)
		var karten: Array = l.anfuehrer_ansicht()["karten"]
		t.ok("Anführerwahl %d: drei verschiedene aus vier" % startwert, karten.size() == 3 and karten[0]["id"] != karten[1]["id"] and karten[1]["id"] != karten[2]["id"] and karten.all(func(c: Dictionary) -> bool: return c["seltenheit"] == "anfuehrer"))
		for c: Dictionary in karten:
			alle[c["id"]] = true
	t.gleich("über mehrere Läufe kommen alle vier Anführer vor", alle.size(), 4)
	var l2: RefCounted = H.lauf(3)
	var fam: Dictionary = l2.kopf()["familien"]
	t.ok("kopf zählt Familien im Stapel", fam.size() == 4 and fam.values().reduce(func(a: int, b: int) -> int: return a + b, 0) == 1)
	t.ok("Hauptfamilie des Stapels ist die des Anführers", BotBau.hauptfamilie(l2) == l2.anfuehrer_ansicht()["karten"][0]["familie"])
	var haupt: String = BotBau.hauptfamilie(l2)
	var passend: String = Inhalt.alle_karten().filter(func(id: String) -> bool: return Inhalt.karte(id).get("familie", "") == haupt and Inhalt.karte(id)["seltenheit"] == "gewoehnlich")[0]
	var fremd: String = Inhalt.alle_karten().filter(func(id: String) -> bool: return Inhalt.karte(id).get("familie", "") != haupt and Inhalt.karte(id).get("familie", "") != "" and Inhalt.karte(id)["seltenheit"] == "gewoehnlich")[0]
	l2.essen = 30
	t.ok("starker Bot will die passende Karte lieber als die fremde", BotBau.wunsch(l2, Inhalt.karten_ansicht(passend), 10) > BotBau.wunsch(l2, Inhalt.karten_ansicht(fremd), 10))
	t.gleich("starker Bot lehnt ab, was nicht passt", BotBau.beste(l2, [Inhalt.karten_ansicht(fremd)], 10), -1)
	l2.essen = 0
	t.gleich("starker Bot lehnt Menschen ab, die das Dorf nicht ernähren kann", BotBau.beste(l2, [Inhalt.karten_ansicht(passend)], 10), -1)


func _bot(t: Variant) -> void:
	var k: RefCounted = H.kampf(["knecht", "knecht", "deckung", "hieb"], ["wolf", "wolf", null], [], {}, 4)
	var zug: Dictionary = BotKampf.naechster_zug(k, "stark")
	t.ok("starker Bot: nächster Zug ist spielbar", zug.has("uid") and k.spiele(zug["uid"], zug["ziel"])[0]["art"] == "karte_gespielt")
	var zuege: int = 1
	for i: int in 8:
		zug = BotKampf.naechster_zug(k, "stark")
		if zug.is_empty():
			break
		zuege += 1
		t.ok("starker Bot: Folgezug %d gültig" % zuege, k.spiele(zug["uid"], zug["ziel"])[0]["art"] == "karte_gespielt") if not k.vorbei() else t.ok("vorbei", true)
		if k.vorbei():
			break
	t.ok("starker Bot spielt mehrere Karten in der Runde", zuege >= 2)
	k = H.kampf([], [null, null, null])
	t.ok("starker Bot: nichts zu tun heißt Runde beenden", BotKampf.naechster_zug(k, "stark").is_empty())
	t.ok("Messgrößen laufen mit", Stark.mess.has("runden") and Stark.mess.has("wahl") and BotKampf.mess.has("karten") and BotKampf.mess.has("leer"))
