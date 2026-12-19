extends RefCounted
const Inhalt := preload("res://core/inhalt.gd")
const Kampf := preload("res://core/kampf.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const H := preload("res://tests/hilfe.gd")
const ANSICHT: Array[String] = ["runde", "kraft", "kraft_max", "kraft_naechste", "dorf_leben", "dorf_leben_max", "essen",
	"name", "hintergrund", "stufe", "hand", "stapel", "ablage", "stapel_karten", "ablage_karten", "bahnen", "wartende",
	"vorbei", "ausgang", "zermuerbung"]


func _echt(bonus: Dictionary = {}) -> RefCounted:
	var karten: Array = []
	var ids: Array = Inhalt.zahl("startstapel") + ["hedda"]
	for i: int in ids.size():
		karten.append(Inhalt.neue_karte(i + 1, ids[i]))
	var k: RefCounted = Kampf.new()
	k.richte_ein(karten, "rudel", 30, 30, 8, bonus, 3)
	return k


func laufe(t: Variant) -> void:
	_auftakt(t)
	_spielen(t)
	_runde(t)
	_schaden(t)
	_schlagworte(t)
	_vorschau(t)
	_haeuser(t)


func _auftakt(t: Variant) -> void:
	var k: RefCounted = _echt()
	var ev: Array = k.beginne()
	var a: Dictionary = k.ansicht()
	t.gleich("auftakt: Runde 1", a["runde"], 1)
	t.gleich("auftakt: Kraft 3", a["kraft"], 3)
	t.gleich("auftakt: fünf Karten", (a["hand"] as Array).size(), 5)
	t.gleich("auftakt: Rest im Stapel", a["stapel"], (Inhalt.zahl("startstapel") as Array).size() + 1 - 5)
	var beg: Dictionary = Inhalt.begegnung("rudel")
	t.gleich("auftakt: Angreifer erscheinen in den Bahnen", H.arten(ev).count("angreifer_erscheint"), 3 - (beg["bahnen"] as Array).count(null))
	t.gleich("auftakt: der Rest wartet", H.arten(ev).count("wartet"), (beg["wartende"] as Array).size())
	t.ok("auftakt: Ereignisse runde, kraft, ziehen", H.hat(ev, "runde") and H.hat(ev, "kraft") and H.hat(ev, "ziehen"))
	t.gleich("auftakt nur einmal", k.beginne()[0]["art"], "ungueltig")
	for feld: String in ANSICHT:
		t.ok("ansicht hat " + feld, a.has(feld))
	t.gleich("ansicht: drei Bahnen", (a["bahnen"] as Array).size(), 3)
	var g: Dictionary = a["bahnen"][0]["angreifer"]
	for feld: String in ["uid", "id", "name", "bild", "angriff", "leben", "leben_max", "schild", "schlagworte", "zustaende", "zaehler", "zaehler_max", "absicht", "hart"]:
		t.ok("angreifer hat " + feld, g.has(feld))
	t.ok("absicht hat art, wert, ziel", g["absicht"].has("art") and g["absicht"].has("wert") and g["absicht"].has("ziel"))
	var c: Dictionary = a["hand"][0]
	for feld: String in ["uid", "id", "art", "name", "rolle", "bild", "zeichen", "kosten", "angriff", "leben", "text", "schlagworte", "aufgewertet", "verwundet", "seltenheit", "ziel_art", "spielbar"]:
		t.ok("handkarte hat " + feld, c.has(feld))
	var k2: RefCounted = _echt()
	k2.beginne()
	t.gleich("gleicher Startwert, gleiche Hand", JSON.stringify(k2.ansicht()), JSON.stringify(a))


func _spielen(t: Variant) -> void:
	var k: RefCounted = H.kampf(["knecht", "knecht", "hieb", "knecht"], ["wolf", null, null], [], {}, 4)
	var ev: Array = H.setze(k, 1, 0)
	t.gleich("spielen: erstes Ereignis", ev[0]["art"], "karte_gespielt")
	t.ok("spielen: mensch_gesetzt", H.hat(ev, "mensch_gesetzt"))
	t.gleich("spielen: Kraft sinkt", k.kraft, 3)
	t.ok("spielen: Mensch ist frisch", H.mensch(k, 0)["frisch"])
	t.gleich("spielen: Mensch hat uid der Karte", H.mensch(k, 0)["uid"], 1)
	var ziele: Array = k.gueltige_ziele(2)
	t.ok("Mensch hat freie Bahnen und Hilfe als Ziel, jedes mit Kosten", ziele.size() == 3 and ziele[0]["art"] == "hilfe" and ziele[0]["uid"] == 1 and ziele[0].has("kosten") and ziele[1]["art"] == "bahn")
	ev = H.setze(k, 2, 0)
	t.ok("Hilfe: Karte auf besetzte Bahn wirkt und geht auf die Ablage", ev[0]["ziel"]["art"] == "hilfe" and not H.hat(ev, "mensch_gesetzt") and H.hat(ev, "staerkung") and k.ablage.size() == 1)
	t.ok("Hilfe: Knecht gibt +1 Angriff, kostet 1", H.mensch(k, 0)["angriff"] == 3 and k.kraft == 2)
	t.gleich("ungültiges Ziel", k.spiele(4, {"art": "bahn", "bahn": 7})[0].get("grund", ""), "ziel")
	t.gleich("ungültig lässt die Hand", k.hand.size(), 2)
	t.gleich("fremde Karte", k.spiele(99)[0].get("grund", ""), "karte")
	k.kraft = 0
	t.gleich("zu wenig Kraft", H.setze(k, 4, 1)[0].get("grund", ""), "kraft")
	t.ok("kann_spielen falsch ohne Kraft", not k.kann_spielen(4))
	k.kraft = 1
	ev = H.auf(k, 3, 0)
	t.gleich("Befehl Zuschlagen trifft auch frisch", H.feind(k, 0)["leben"], 1)
	t.gleich("Befehl liegt auf der Ablage", k.ablage.size(), 2)
	ev = k.runde_beenden()
	t.ok("frischer Mensch schlägt nicht", H.arten(ev).filter(func(x: String) -> bool: return x == "angriff").size() == 1)
	t.gleich("Wolf trifft den Menschen gegenüber", H.mensch(k, 0)["leben"], 1)
	t.ok("Rest der Hand abgeworfen", H.hat(ev, "abwerfen"))
	t.ok("leerer Stapel wird gemischt", H.hat(ev, "mischen"))
	t.gleich("neue Runde", k.runde, 2)
	t.gleich("Kraft aufgefüllt", k.kraft, 3)
	t.gleich("nachgezogen", k.hand.size(), 3)
	ev = k.runde_beenden()
	t.ok("zweite Runde: Mensch schlägt, Wolf besiegt", H.hat(ev, "besiegt"))
	t.gleich("Sieg ist das letzte Ereignis", ev[-1]["art"], "sieg")
	t.ok("ergebnis: Sieg in 2 Runden", k.ergebnis()["sieg"] and k.ergebnis()["runden"] == 2)
	t.gleich("nach dem Ende ungültig", k.runde_beenden()[0].get("grund", ""), "vorbei")


func _runde(t: Variant) -> void:
	var k: RefCounted = H.kampf(["tageloehner"], [null, "pluenderer", null])
	H.setze(k, 1, 1)
	var ev: Array = k.runde_beenden()
	t.gleich("Zähler läuft herunter", H.feind(k, 1)["zaehler"], 1)
	t.ok("bei Zähler 1 handelt niemand", not H.hat(ev, "handelt"))
	ev = k.runde_beenden()
	t.ok("bei Zähler 0 handelt er", H.hat(ev, "handelt"))
	t.gleich("Zähler zurückgesetzt", H.feind(k, 1)["zaehler"], int(Inhalt.angreifer("pluenderer")["muster"][1]["zaehler"]))
	t.gleich("Absicht wechselt im Muster", k.ansicht()["bahnen"][1]["angreifer"]["absicht"]["art"], "angriff")
	k = H.kampf([], ["wolf", null, null])
	ev = k.runde_beenden()
	t.gleich("leere Bahn: Angriff aufs Dorf", H.finde(ev, "angriff")["auf"], 0)
	t.gleich("Dorf verliert Leben", k.dorf_leben, 28)
	t.gleich("dorfschaden-Ereignis", H.finde(ev, "dorfschaden")["wert"], 2)
	k.dorf_leben = 2
	ev = k.runde_beenden()
	t.gleich("Dorf bei 0: Niederlage zuletzt", ev[-1]["art"], "niederlage")
	t.gleich("Ausgang Niederlage", k.ausgang(), "niederlage")
	t.ok("ergebnis: kein Sieg", not k.ergebnis()["sieg"])
	k = H.kampf(["knecht", "hieb", "hieb"], ["wolf", null, null], ["wolf"])
	H.setze(k, 1, 0)
	H.auf(k, 2, 0)
	ev = H.auf(k, 3, 0)
	t.ok("Angreifer besiegt, aber kein Sieg solange einer wartet", H.hat(ev, "besiegt") and not k.vorbei())
	ev = k.runde_beenden()
	t.gleich("Wartender rückt nach", H.finde(ev, "nachruecken").get("bahn", -1), 0)
	t.gleich("Nachgerückter hat vollen Zähler", H.feind(k, 0)["zaehler"], 1)
	t.gleich("Reihe ist leer", k.wartende.size(), 0)
	k = H.kampf([], ["schuetze", null, null])
	k.runde = 12
	t.gleich("Zermürbung in der Ansicht", k.ansicht()["zermuerbung"], 1)
	ev = k.runde_beenden()
	t.gleich("Zermürbung trifft das Dorf", k.dorf_leben, 29)


func _schaden(t: Variant) -> void:
	var k: RefCounted = H.kampf(["tageloehner", "deckung"], ["wolf", null, null])
	H.setze(k, 1, 0)
	var ev: Array = H.auf(k, 2, 0)
	t.gleich("Schild gegeben", H.mensch(k, 0)["schild"], 5)
	ev = k.runde_beenden()
	t.gleich("Schild fängt ab", H.finde(ev, "angriff")["geblockt"], 2)
	t.gleich("kein Leben verloren", H.mensch(k, 0)["leben"], 5)
	t.ok("Schild verfällt am Rundenende", H.hat(ev, "schild_weg") and H.mensch(k, 0)["schild"] == 0)
	k = H.kampf(["knecht"], ["geharnischter", null, null])
	H.setze(k, 1, 0)
	k.runde_beenden()
	ev = k.runde_beenden()
	t.ok("Mensch fällt und ist verwundet", H.hat(ev, "fall") and H.hat(ev, "verwundet") and not H.hat(ev, "tod"))
	t.gleich("ergebnis nennt den Verwundeten", k.ergebnis()["verwundet"], [1])
	t.ok("Bahn ist leer, Karte aus dem Kampf", H.mensch(k, 0) == null and k.hand.size() + k.stapel.size() + k.ablage.size() == 0)
	k = H.kampf(["knecht!"], ["geharnischter", null, null])
	H.setze(k, 1, 0)
	t.gleich("Verwundeter hat weniger Leben", H.mensch(k, 0)["leben"], 1)
	k.runde_beenden()
	ev = k.runde_beenden()
	t.ok("Verwundeter fällt: tot", H.hat(ev, "tod"))
	t.gleich("ergebnis nennt den Toten", k.ergebnis()["tot"], [1])
	t.gleich("Panzer lässt mindestens 1 durch", Regeln.nimm({"panzer": 5, "schild": 0, "leben": 5}, 1, false)["verlust"], 1)
	t.gleich("durchdringend ignoriert Schild", Regeln.nimm({"panzer": 2, "schild": 9, "leben": 5}, 3, true)["verlust"], 3)


func _schlagworte(t: Variant) -> void:
	var k: RefCounted = H.kampf(["tam", "knecht"], [null, "wolf", "wolf"])
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	t.gleich("Wacht: Absicht zeigt auf den Wächter", k.ansicht()["bahnen"][1]["angreifer"]["absicht"]["ziel"], 1)
	t.gleich("ohne Wächter nebenan: Ziel Dorf", k.ansicht()["bahnen"][2]["angreifer"]["absicht"]["ziel"], 0)
	k.runde_beenden()
	t.gleich("Wacht: Wächter nimmt den Schlag", H.mensch(k, 0)["leben"], int(H.mensch(k, 0)["leben_max"]) - 2)
	t.gleich("Wacht: Nachbar unverletzt", H.mensch(k, 1)["leben"], 3)
	k = H.kampf(["kuno"], ["wolf", null, null])
	H.setze(k, 1, 0)
	k.runde_beenden()
	t.gleich("Panzer 1", H.mensch(k, 0)["leben"], int(H.mensch(k, 0)["leben_max"]) - 1)
	k = H.kampf(["falk"], ["rammbock", null, "schuetze"])
	H.setze(k, 1, 0)
	var falk: int = H.mensch(k, 0)["angriff"]
	t.ok("Eilig: nicht frisch", not H.mensch(k, 0)["frisch"])
	k.runde_beenden()
	t.gleich("Eilig: schlägt sofort", H.feind(k, 0)["leben"], 16 - falk)
	H.feind(k, 0)["leben"] = 1
	k.runde_beenden()
	t.gleich("Tötet: Falk +1 Angriff", H.mensch(k, 0)["angriff"], falk + 1)
	k = H.kampf(["knecht", "knecht", "tageloehner"], [null, "wolf", "rammbock"])
	H.setze(k, 1, 0)
	H.mensch(k, 0)["frisch"] = false
	t.ok("leere Bahn: schlägt den Angreifer nebenan", k.ansicht()["bahnen"][0]["mensch"]["schlaegt"])
	var ev: Array = k.runde_beenden()
	t.ok("leere Bahn: Schlag geht in die Nachbarbahn", H.feind(k, 1)["leben"] == 2 and H.finde(ev, "angriff")["auf_bahn"] == 1)
	k = H.kampf(["knecht"], ["rammbock", null, "wolf"])
	H.setze(k, 1, 1)
	H.mensch(k, 1)["frisch"] = false
	k.runde_beenden()
	t.gleich("leere Bahn in der Mitte: der Schwächere nebenan", H.feind(k, 2)["leben"], 2)
	k = H.kampf(["knecht"], [null, null, "rammbock"])
	H.setze(k, 1, 0)
	H.mensch(k, 0)["frisch"] = false
	k.runde_beenden()
	t.gleich("sonst der übrige Angreifer", H.feind(k, 2)["leben"], 14)
	k = H.kampf(["ilse"], [null, "pluenderer", "rammbock"])
	H.setze(k, 1, 0)
	H.mensch(k, 0)["frisch"] = false
	t.ok("Fernschuss: schlägt, obwohl die Bahn leer ist", k.ansicht()["bahnen"][0]["mensch"]["schlaegt"])
	k.runde_beenden()
	t.gleich("Fernschuss trifft den Schwächsten", H.feind(k, 1)["leben"], 7 - H.grund("ilse", "angriff"))
	k = H.kampf(["yrsa"], ["rammbock", null, null])
	H.setze(k, 1, 0)
	H.mensch(k, 0)["frisch"] = false
	k.runde_beenden()
	t.gleich("Doppelschlag", H.feind(k, 0)["leben"], 16 - 2 * H.grund("yrsa", "angriff"))
	k = H.kampf(["runa"], ["wolf", null, null])
	H.setze(k, 1, 0)
	H.feind(k, 0)["leben"] = 50
	k.runde_beenden()
	t.gleich("Dornen treffen den Schläger", H.feind(k, 0)["leben"], 50 - H.grund("runa", "dornen"))
	k = H.kampf(["knecht"], ["raubritter", null, null])
	H.setze(k, 1, 0)
	H.feind(k, 0)["zaehler"] = 1
	k.runde_beenden()
	t.gleich("Wucht: Überschuss trifft das Dorf", k.dorf_leben, 30 - (int(Inhalt.angreifer("raubritter")["muster"][0]["wert"]) - 3))


func _vorschau(t: Variant) -> void:
	var k: RefCounted = H.kampf(["knecht", "steinwurf"], ["wolf", "wolf", null])
	H.setze(k, 1, 0)
	var vorher: String = JSON.stringify(k.ansicht())
	var v: Dictionary = k.vorschau(2, {"art": "angreifer", "bahn": 0})
	t.ok("vorschau: ok und Schaden", v["ok"] and int(v["schaden"].get(H.feind(k, 0)["uid"], 0)) == 4 and v["besiegt"] == [H.feind(k, 0)["uid"]])
	t.ok("vorschau ungültig", not k.vorschau(2, {"art": "angreifer", "bahn": 2})["ok"])
	var r: Dictionary = k.vorschau_runde()
	t.gleich("vorschau ändert nichts", JSON.stringify(k.ansicht()), vorher)
	t.gleich("vorschau_runde: Dorfschaden", r["dorfschaden"], 2)
	t.gleich("vorschau_runde: Schaden am Menschen", r["schaden"].get(1, 0), 2)
	t.ok("vorschau_runde endet vor der neuen Runde", not H.hat(r["ereignisse"], "runde"))
	k.runde_beenden()
	t.gleich("vorschau_runde stimmt mit der Runde überein", k.dorf_leben, 28)
	var c: RefCounted = k.kopie()
	c.runde_beenden()
	t.ok("kopie ist unabhängig", c.runde == k.runde + 1 and c.dorf_leben < k.dorf_leben)
	k = H.kampf(["knecht!"], ["geharnischter", null, null])
	H.setze(k, 1, 0)
	H.feind(k, 0)["zaehler"] = 1
	t.gleich("vorschau_runde: wer fällt", k.vorschau_runde()["faellt"], [1])


func _haeuser(t: Variant) -> void:
	var k: RefCounted = H.kampf([], ["wolf", null, null], [], {"dorfschaden_minus": 1})
	k.runde_beenden()
	t.gleich("Palisade", k.dorf_leben, 29)
	k = _echt({"zaehler_start": 1, "kraft_runde1": 2, "hand_plus": 1})
	k.beginne()
	t.gleich("Wachturm", H.feind(k, 0)["zaehler"], 2)
	t.gleich("Halle", k.kraft, 5)
	t.gleich("Glockenturm", k.hand.size(), 6)
	k = H.kampf(["knecht", "knecht"], ["wolf", null, null], [], {"ausspiel_schild": 3, "erster_mensch_angriff": 2, "erster_eilig": 1})
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	t.gleich("Erdwall", H.mensch(k, 0)["schild"], 3)
	t.gleich("Esse: erster Mensch", H.mensch(k, 0)["angriff"], 4)
	t.gleich("Esse: zweiter nicht", H.mensch(k, 1)["angriff"], 2)
	t.ok("Übungsplatz: nur der erste ist eilig", not H.mensch(k, 0)["frisch"] and H.mensch(k, 1)["frisch"])
	k = H.kampf(["knecht!", "knecht"], ["geharnischter", null, null], [], {"fall_staerke": 1})
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	H.feind(k, 0)["zaehler"] = 1
	k.runde_beenden()
	t.gleich("Kapelle", H.mensch(k, 1)["angriff"], 3)
