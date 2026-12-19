extends RefCounted
const Inhalt := preload("res://core/inhalt.gd")
const Kampf := preload("res://core/kampf.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const H := preload("res://tests/hilfe.gd")
const ANSICHT: Array[String] = ["runde", "kraft", "kraft_max", "kraft_naechste", "dorf_leben", "dorf_leben_max", "essen",
	"name", "hintergrund", "stufe", "stimmung", "hand", "stapel", "ablage", "stapel_karten", "ablage_karten", "bahnen",
	"wartende", "vorbei", "ausgang", "zermuerbung", "verbraucht", "verbraucht_karten"]


func _echt(bonus: Dictionary = {}) -> RefCounted:
	var karten: Array = []
	var ids: Array = Inhalt.zahl("startstapel") + ["hedda"]
	for i: int in ids.size():
		karten.append(Inhalt.neue_karte(i + 1, ids[i]))
	var k: RefCounted = Kampf.new()
	k.richte_ein(karten, "streuner", 30, 30, 8, bonus, 3)
	return k


func laufe(t: Variant) -> void:
	_auftakt(t)
	_spielen(t)
	_runde(t)
	_schaden(t)
	_vorschau(t)
	_haeuser(t)


func _auftakt(t: Variant) -> void:
	var k: RefCounted = _echt()
	var ev: Array = k.beginne()
	var a: Dictionary = k.ansicht()
	var hand: int = Inhalt.zahl_int("hand")
	t.gleich("auftakt: Runde 1", a["runde"], 1)
	t.gleich("auftakt: Kraft", a["kraft"], Inhalt.zahl_int("kraft"))
	t.gleich("auftakt: Handkarten", (a["hand"] as Array).size(), hand)
	t.gleich("auftakt: Rest im Stapel", a["stapel"], (Inhalt.zahl("startstapel") as Array).size() + 1 - hand)
	var beg: Dictionary = Inhalt.begegnung("streuner")
	t.gleich("auftakt: Angreifer erscheinen in den Bahnen", H.arten(ev).count("angreifer_erscheint"), 3 - (beg["bahnen"] as Array).count(null))
	t.gleich("auftakt: der Rest wartet", H.arten(ev).count("wartet"), (beg["wartende"] as Array).size())
	t.ok("auftakt: Ereignisse runde, kraft, ziehen", H.hat(ev, "runde") and H.hat(ev, "kraft") and H.hat(ev, "ziehen"))
	t.gleich("auftakt nur einmal", k.beginne()[0]["art"], "ungueltig")
	for feld: String in ANSICHT:
		t.ok("ansicht hat " + feld, a.has(feld))
	t.gleich("ansicht: drei Bahnen", (a["bahnen"] as Array).size(), 3)
	t.ok("Bahn trägt Erbe-Liste", a["bahnen"][0].has("erbe"))
	var g: Dictionary = a["bahnen"][0]["angreifer"]
	for feld: String in ["uid", "id", "name", "bild", "angriff", "leben", "leben_max", "schild", "schlagworte", "zustaende", "zaehler", "zaehler_max", "absicht", "hart", "wartet", "figur", "panzer", "dornen"]:
		t.ok("angreifer hat " + feld, g.has(feld))
	t.ok("absicht hat art, wert, ziel, ziele", g["absicht"].has("art") and g["absicht"].has("wert") and g["absicht"].has("ziel") and g["absicht"].has("ziele"))
	var c: Dictionary = a["hand"][0]
	for feld: String in ["uid", "id", "art", "name", "rolle", "bild", "zeichen", "kosten", "angriff", "leben", "text", "schlagworte", "aufgewertet", "verwundet", "seltenheit", "ziel_art", "spielbar", "hilfe", "ausdauer", "familie"]:
		t.ok("handkarte hat " + feld, c.has(feld))
	var k2: RefCounted = _echt()
	k2.beginne()
	t.gleich("gleicher Startwert, gleiche Hand", JSON.stringify(k2.ansicht()), JSON.stringify(a))


func _spielen(t: Variant) -> void:
	var k: RefCounted = H.kampf(["knecht", "knecht", "hieb", "knecht"], ["pluenderer", null, null], [], {}, 4)
	var ev: Array = H.setze(k, 1, 0)
	t.gleich("spielen: erstes Ereignis", ev[0]["art"], "karte_gespielt")
	t.ok("spielen: mensch_gesetzt", H.hat(ev, "mensch_gesetzt"))
	t.gleich("spielen: Kraft sinkt", k.kraft, 3)
	t.gleich("spielen: Mensch hat uid der Karte", H.mensch(k, 0)["uid"], 1)
	var m: Dictionary = k.ansicht()["bahnen"][0]["mensch"]
	for feld: String in ["uid", "id", "name", "bild", "angriff", "leben", "leben_max", "schild", "schlagworte", "zustaende", "frisch", "schlaegt", "schlagziel", "schlagziel_bahn", "verwundet", "aufgewertet", "ausdauer", "ausdauer_max", "tritt_ab", "familie", "panzer", "dornen"]:
		t.ok("mensch hat " + feld, m.has(feld))
	t.ok("frisch gibt es nicht mehr: schlägt gleich", not m["frisch"] and m["schlaegt"])
	t.ok("Ausdauer aus der Karte", m["ausdauer"] == H.grund("knecht", "ausdauer") and m["ausdauer_max"] == m["ausdauer"] and not m["tritt_ab"])
	var ziele: Array = k.gueltige_ziele(2)
	t.ok("Mensch: besetzte Bahn heißt ablösen, freie Bahn antreten, jedes Ziel mit Kosten", ziele.size() == 3 and ziele[0]["art"] == "abloesen" and ziele[0]["uid"] == 1 and ziele[0]["kosten"] == 1 and ziele[1]["art"] == "bahn")
	t.gleich("ungültiges Ziel", k.spiele(4, {"art": "bahn", "bahn": 7})[0].get("grund", ""), "ziel")
	t.gleich("ungültig lässt die Hand", k.hand.size(), 3)
	t.gleich("fremde Karte", k.spiele(99)[0].get("grund", ""), "karte")
	k.kraft = 0
	t.gleich("zu wenig Kraft", H.setze(k, 4, 1)[0].get("grund", ""), "kraft")
	t.ok("kann_spielen falsch ohne Kraft", not k.kann_spielen(4))
	k.kraft = 1
	ev = H.auf(k, 3, 0)
	t.gleich("Befehl Zuschlagen: Schlag sofort", H.feind(k, 0)["leben"], 7 - 2)
	t.gleich("Befehl liegt auf der Ablage", k.ablage.size(), 1)
	ev = k.runde_beenden()
	t.gleich("Mensch schlägt schon in der Runde, in der er antritt", H.feind(k, 0)["leben"], 3)
	t.ok("Rest der Hand abgeworfen", H.hat(ev, "abwerfen"))
	t.ok("Ausdauer sinkt am Rundenende", H.finde(ev, "ausdauer")["ausdauer"] == 1 and k.ansicht()["bahnen"][0]["mensch"]["tritt_ab"])
	t.gleich("neue Runde", k.runde, 2)
	t.gleich("Kraft aufgefüllt", k.kraft, Inhalt.zahl_int("kraft"))
	ev = k.runde_beenden()
	t.ok("Ausdauer zu Ende: tritt ab, ohne Wunde, Karte auf die Ablage", H.finde(ev, "abtritt").get("grund", "") == "ausdauer" and H.mensch(k, 0) == null and not H.hat(ev, "verwundet") and k.ergebnis()["verwundet"].is_empty())
	t.ok("Reihenfolge: Schlag, Angreifer, Ausdauer, Abtritt, neue Runde", H.arten(ev).find("angriff") < H.arten(ev).find("ausdauer") and H.arten(ev).find("ausdauer") < H.arten(ev).find("abtritt") and H.arten(ev).find("abtritt") < H.arten(ev).find("runde"))
	k = H.kampf(["knecht", "hieb"], ["wolf", null, null])
	H.setze(k, 1, 0)
	H.auf(k, 2, 0)
	ev = k.runde_beenden()
	t.ok("Wolf besiegt", H.hat(ev, "besiegt"))
	t.gleich("Sieg ist das letzte Ereignis", ev[-1]["art"], "sieg")
	t.ok("ergebnis: Sieg in 1 Runde", k.ergebnis()["sieg"] and k.ergebnis()["runden"] == 1)
	t.gleich("nach dem Ende ungültig", k.runde_beenden()[0].get("grund", ""), "vorbei")


func _runde(t: Variant) -> void:
	var k: RefCounted = H.kampf(["tageloehner"], [null, "pluenderer", null])
	H.stelle(k, 1, 1)
	H.puppen(k)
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
	t.gleich("Dorf verliert Leben", k.dorf_leben, 30 - H.a("wolf"))
	t.gleich("dorfschaden-Ereignis", H.finde(ev, "dorfschaden")["wert"], H.a("wolf"))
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
	k = H.kampf(["knecht"], [null, "rammbock", null])
	H.stelle(k, 1, 0)
	t.ok("ohne Gegner gegenüber kein Schlag (kein schräges Schlagen)", not k.ansicht()["bahnen"][0]["mensch"]["schlaegt"] and k.ansicht()["bahnen"][0]["mensch"]["schlagziel"] == 0)
	var vor: int = H.feind(k, 1)["leben"]
	k.runde_beenden()
	t.gleich("Angreifer in der Nachbarbahn bleibt unberührt", H.feind(k, 1)["leben"], vor)


func _schaden(t: Variant) -> void:
	var k: RefCounted = H.kampf(["tageloehner", "deckung"], ["wolf", null, null])
	H.stelle(k, 1, 0)
	H.puppen(k)
	var ev: Array = H.auf(k, 2, 0)
	t.gleich("Schild gegeben", H.mensch(k, 0)["schild"], H.w("deckung"))
	ev = k.runde_beenden()
	t.gleich("Schild fängt ab", ev.filter(func(x: Dictionary) -> bool: return x["art"] == "angriff" and x["seite"] == "feind")[0]["geblockt"], H.a("wolf"))
	t.gleich("kein Leben verloren", H.mensch(k, 0)["leben"], 5)
	t.ok("Schild verfällt am Rundenende", H.hat(ev, "schild_weg") and H.mensch(k, 0)["schild"] == 0)
	k = H.kampf(["knecht"], ["geharnischter", null, null])
	H.stelle(k, 1, 0)
	H.feind(k, 0)["zaehler"] = 1
	ev = k.runde_beenden()
	t.ok("Mensch fällt und ist verwundet", H.hat(ev, "fall") and H.hat(ev, "verwundet") and not H.hat(ev, "tod") and not H.hat(ev, "abtritt"))
	t.gleich("ergebnis nennt den Verwundeten", k.ergebnis()["verwundet"], [1])
	t.ok("Bahn ist leer, Karte aus dem Kampf", H.mensch(k, 0) == null and k.hand.size() + k.stapel.size() + k.ablage.size() == 0)
	k = H.kampf(["knecht!"], ["geharnischter", null, null])
	H.stelle(k, 1, 0)
	t.gleich("Verwundeter hat weniger Leben", H.mensch(k, 0)["leben"], 1)
	H.feind(k, 0)["zaehler"] = 1
	ev = k.runde_beenden()
	t.ok("Verwundeter fällt: tot", H.hat(ev, "tod"))
	t.gleich("ergebnis nennt den Toten", k.ergebnis()["tot"], [1])
	t.gleich("Panzer lässt mindestens 1 durch", Regeln.nimm({"panzer": 5, "schild": 0, "leben": 5}, 1, false)["verlust"], 1)
	t.gleich("durchdringend ignoriert Schild", Regeln.nimm({"panzer": 2, "schild": 9, "leben": 5}, 3, true)["verlust"], 3)
	t.gleich("markiert: jeder Treffer macht mehr Schaden", Regeln.nimm({"panzer": 0, "schild": 0, "leben": 9, "zustaende": {"markiert": 2}}, 3, false)["verlust"], 5)
	t.gleich("gedeckt: weniger Schaden, mindestens 1", Regeln.nimm({"panzer": 0, "schild": 0, "leben": 9, "zustaende": {"geschuetzt": 2}}, 2, false)["verlust"], 1)
	k = H.kampf(["knecht", "hieb"], ["geharnischter", null, null])
	H.stelle(k, 1, 0)
	var vor: int = H.feind(k, 0)["leben"]
	H.auf(k, 2, 0)
	t.gleich("Panzer 2 gegen Angriff 2: 1 Schaden", H.feind(k, 0)["leben"], vor - 1)


func _vorschau(t: Variant) -> void:
	var k: RefCounted = H.kampf(["knecht", "steinwurf"], ["wolf", "wolf", null])
	H.setze(k, 1, 0)
	var vorher: String = JSON.stringify(k.ansicht())
	var v: Dictionary = k.vorschau(2, {"art": "angreifer", "bahn": 1})
	t.ok("vorschau: ok, Schaden und Besiegte", v["ok"] and int(v["schaden"].get(H.feind(k, 1)["uid"], 0)) == 4 and v["besiegt"] == [H.feind(k, 1)["uid"]])
	t.ok("vorschau ungültig", not k.vorschau(2, {"art": "angreifer", "bahn": 2})["ok"])
	var r: Dictionary = k.vorschau_runde()
	t.gleich("vorschau ändert nichts", JSON.stringify(k.ansicht()), vorher)
	t.gleich("vorschau_runde: Dorfschaden", r["dorfschaden"], H.a("wolf"))
	t.gleich("vorschau_runde: Schaden am Menschen", r["schaden"].get(1, 0), H.a("wolf"))
	t.ok("vorschau_runde endet vor der neuen Runde", not H.hat(r["ereignisse"], "runde"))
	t.ok("vorschau_runde nennt Abtritte (hier keiner)", r.has("abtritte") and (r["abtritte"] as Array).is_empty())
	k.runde_beenden()
	t.gleich("vorschau_runde stimmt mit der Runde überein", k.dorf_leben, 30 - H.a("wolf"))
	t.gleich("vorschau_runde: wer am Ende dieser Runde abtritt", k.vorschau_runde()["abtritte"], [1])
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
	t.gleich("Palisade", k.dorf_leben, 30 - H.a("wolf") + 1)
	k = _echt({"zaehler_start": 1, "kraft_runde1": 2, "hand_plus": 1})
	k.beginne()
	t.gleich("Wachturm", H.feind(k, 0)["zaehler"], 2)
	t.gleich("Halle", k.kraft, Inhalt.zahl_int("kraft") + 2)
	t.gleich("Glockenturm", k.hand.size(), Inhalt.zahl_int("hand") + 1)
	k = H.kampf(["knecht", "knecht"], ["rammbock", "rammbock", null], [], {"ausspiel_schild": 3, "erster_mensch_angriff": 2, "erster_eilig": 1})
	H.puppen(k)
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	t.gleich("Erdwall", H.mensch(k, 0)["schild"], 3)
	t.gleich("erster Mensch +2 Angriff", H.mensch(k, 0)["angriff"], 4)
	t.gleich("zweiter nicht", H.mensch(k, 1)["angriff"], 2)
	t.ok("Übungsplatz: nur der erste schlägt beim Antritt", H.feind(k, 0)["leben"] == 96 and H.feind(k, 1)["leben"] == 100)
	k = H.kampf(["knecht!", "knecht"], ["geharnischter", null, null], [], {"fall_staerke": 1})
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	H.feind(k, 0)["zaehler"] = 1
	k.runde_beenden()
	t.gleich("Kapelle", H.mensch(k, 1)["angriff"], 3)
	k = H.kampf(["tam", "falk", "knecht", "zeichen"], ["rammbock", "rammbock", null], [], {"schmiede_schild": 3, "raufbolde_ausdauer": 1, "markiert_plus": 1})
	H.puppen(k)
	H.setze(k, 1, 0)
	H.setze(k, 2, 1)
	t.gleich("Esse: Schmiede treten mit Schild an", H.mensch(k, 0)["schild"], 3 + H.f("tam"))
	t.gleich("Schänke: Raufbolde eine Ausdauer mehr", H.mensch(k, 1)["ausdauer"], H.grund("falk", "ausdauer") + 1)
	H.auf(k, 4, 0)
	t.gleich("Jagdhütte: Markierung zählt 1 mehr", H.feind(k, 0)["zustaende"]["markiert"], H.w("zeichen") + 1)
	k = H.kampf(["knecht", "knecht", "knecht", "knecht"], ["rammbock", null, null], [], {"abtritt_ziehen": 1, "ausdauer_minus": 1})
	k.stapel = [k.hand[2], k.hand[3]]
	k.hand = k.hand.slice(0, 2)
	H.setze(k, 1, 0)
	t.gleich("eine Ausdauer weniger (Zusatzregel ausdauer_minus)", H.mensch(k, 0)["ausdauer"], H.grund("knecht", "ausdauer") - 1)
	var ev: Array = H.setze(k, 2, 0)
	t.ok("Gesindehaus: der erste Abtritt der Runde zieht eine Karte", H.hat(ev, "ziehen") and k.hand.size() == 1)
