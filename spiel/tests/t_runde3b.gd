extends RefCounted
## Runde 3b: Fehler und Schlupflöcher aus der unabhängigen Prüfung, je Punkt ein Test.
const Inhalt := preload("res://core/inhalt.gd")
const Kampf := preload("res://core/kampf.gd")
const Lauf := preload("res://core/lauf.gd")
const Weg := preload("res://core/weg.gd")
const Stationen := preload("res://core/stationen.gd")
const H := preload("res://tests/hilfe.gd")


func laufe(t: Variant) -> void:
	_runde3c(t)
	_schleifen(t)
	_rundenende(t)
	_tod(t)
	_kleines(t)
	_weg(t)
	_beute(t)


func _schleifen(t: Variant) -> void:
	# Die gefundene Schleife: Oswin, zwei Rückzüge, Berta, dünner Stapel. Jetzt endet sie von selbst.
	var k: RefCounted = H.kampf(["berta", "oswin", "rueckzug+", "rueckzug+"], ["rammbock", null, null], [], {}, 4)
	H.puppen(k)
	H.stelle(k, 1, 0)
	var kraft: int = k.kraft
	var zuege: int = 0
	var hoechste: int = k.kraft
	for runde: int in 200:
		var gespielt: bool = false
		for karte: Dictionary in k.hand.duplicate():
			var ziele: Array = k.gueltige_ziele(int(karte["uid"]))
			var z: Array = ziele.filter(func(x: Dictionary) -> bool: return int(x["kosten"]) <= k.kraft and int(x.get("bahn", 1)) == 1)
			if z.is_empty() and karte["id"] == "rueckzug":
				z = ziele.filter(func(x: Dictionary) -> bool: return int(x.get("bahn", -1)) == 1)
			if not z.is_empty():
				k.spiele(int(karte["uid"]), z[0])
				zuege += 1
				gespielt = true
				hoechste = maxi(hoechste, k.kraft)
				break
		if not gespielt:
			break
	t.ok("Schleife Oswin, Rückzug, Berta endet nach wenigen Zügen", zuege <= 4)
	t.ok("in der Schleife wächst die Kraft nie", hoechste <= kraft)
	t.gleich("Rückzug löst Bertas Abtritts-Wirkung nicht aus", H.feind(k, 0)["leben"], 100)
	# Keine Karte vermehrt Kraft in derselben Runde.
	var sauber: bool = true
	for id: String in Inhalt.alle_karten():
		for plus: String in ["", "+"]:
			var c: RefCounted = H.kampf(["knecht", "tageloehner", id + plus, "knecht", "knecht", "knecht"], ["rammbock", "wolf", "pluenderer"], [], {}, 5)
			H.puppen(c)
			c.stapel = c.hand.slice(3)
			c.hand = c.hand.slice(0, 3)
			H.stelle(c, 1, 0)
			H.stelle(c, 2, 1)
			var vor: int = c.kraft
			H.erstes(c, 3)
			sauber = sauber and c.kraft <= vor
			var roh: Dictionary = Inhalt.karte(id)
			if plus == "+":
				sauber = sauber and (int(Inhalt.werte(id, true)["kosten"]) > 0 or int(roh["kosten"]) == 0)
	t.ok("keine Karte vermehrt Kraft, keine Aufwertung senkt die Kosten auf 0", sauber)
	t.gleich("Oswin kostet 0 und ist ohne Kraft spielbar", int(Inhalt.karte("oswin")["kosten"]), 0)
	# Obergrenze je Fähigkeit und Runde.
	k = H.kampf(["berta", "knecht", "knecht", "knecht", "knecht", "knecht", "knecht"], ["rammbock", null, null])
	H.puppen(k)
	H.stelle(k, 1, 0)
	H.setze(k, 2, 1)
	for uid: int in [3, 4, 5, 6, 7]:
		H.setze(k, uid, 1)
	t.gleich("Berta trifft höchstens so oft je Runde, wie die Obergrenze erlaubt", H.feind(k, 0)["leben"], 100 - Inhalt.zahl_int("ausloesen_max") * H.f("berta"))
	k.runde_beenden()
	H.feind(k, 0)["leben"] = 100
	k.hand = k.hand + k.stapel + k.ablage
	k.stapel = []
	k.ablage = []
	k.kraft = 20
	var karte2: Dictionary = k.hand.filter(func(c2: Dictionary) -> bool: return c2["id"] == "knecht")[0]
	H.setze(k, int(karte2["uid"]), 1) if H.mensch(k, 1) != null else H.setze(k, int(karte2["uid"]), 1)
	var zweite: Dictionary = k.hand.filter(func(c2: Dictionary) -> bool: return c2["id"] == "knecht")[0]
	H.setze(k, int(zweite["uid"]), 1)
	t.ok("in der nächsten Runde zählt die Obergrenze neu", H.feind(k, 0)["leben"] < 100)
	# Feierabend hängt nicht an der Bahn.
	var treffer: Array = []
	for bahn: int in [0, 2]:
		var f: RefCounted = H.kampf(["berta", "knecht", "knecht", "feierabend"], ["rammbock", "rammbock", "rammbock"])
		H.puppen(f)
		H.stelle(f, 1, bahn)
		H.stelle(f, 2, 1)
		H.stelle(f, 3, 2 - bahn)
		H.erstes(f, 4)
		treffer.append(300 - int(H.feind(f, 0)["leben"]) - int(H.feind(f, 1)["leben"]) - int(H.feind(f, 2)["leben"]))
	t.ok("Feierabend: Berta zählt die Abtritte der anderen, egal in welcher Bahn sie steht", treffer[0] == treffer[1] and treffer[0] == 2 * H.f("berta"))


func _rundenende(t: Variant) -> void:
	var k: RefCounted = H.kampf(["lene", "knecht", "knecht", "knecht", "knecht", "knecht", "knecht", "knecht", "knecht"], ["rammbock", null, null], [], {}, 4)
	H.puppen(k)
	k.stapel = k.hand.slice(1)
	k.hand = k.hand.slice(0, 1)
	H.setze(k, 1, 0)
	var ev: Array = k.runde_beenden()
	var arten: Array = H.arten(ev)
	t.ok("Rundenende: erst abwerfen, dann Abtritt (hier ohne Handkarten: Abtritt vor der neuen Runde)", arten.find("abtritt") < arten.find("runde"))
	t.gleich("was der Abtritt zieht, kommt zur neuen Hand dazu (eine Karte mehr)", k.hand.size(), Inhalt.zahl_int("hand") + 1)
	t.ok("die abgetretene Lene liegt auf der Ablage, nicht in der Hand", k.ablage.any(func(c: Dictionary) -> bool: return c["uid"] == 1))
	k = H.kampf(["knecht", "knecht", "knecht"], ["rammbock", null, null], [], {}, 4)
	H.setze(k, 1, 0)
	ev = k.runde_beenden()
	t.ok("Reihenfolge: abwerfen vor ausdauer", H.arten(ev).find("abwerfen") < H.arten(ev).find("ausdauer"))


func _tod(t: Variant) -> void:
	var preis: int = Inhalt.zahl_int("tod_dorf_max")
	var k: RefCounted = H.kampf(["knecht!"], ["geharnischter", null, null])
	H.stelle(k, 1, 0)
	H.feind(k, 0)["zaehler"] = 1
	var ev: Array = k.runde_beenden()
	var x: Dictionary = H.finde(ev, "dorf_max")
	t.ok("Tod kostet das Dorf dauerhaft Höchstleben", H.hat(ev, "tod") and x["wert"] == -preis and x["dorf_leben_max"] == 30 - preis and k.ansicht()["dorf_leben_max"] == 30 - preis and k.dorf_leben == 30 - preis)
	t.gleich("ergebnis trägt das neue Höchstleben", k.ergebnis()["dorf_leben_max"], 30 - preis)
	var l: RefCounted = H.lauf(3)
	l.betrete(l.moegliche_knoten()[0])
	l.kampf.beginne()
	l.kampf.dorf_leben_max = 27
	l.kampf.dorf_leben = 20
	for b: Dictionary in l.kampf.bahnen:
		b["angreifer"] = null
	l.kampf.wartende = []
	l.kampf.runde_beenden()
	l.kampf_abschliessen()
	t.ok("der Lauf übernimmt das gesunkene Höchstleben", l.dorf_leben_max == 27 and l.kopf()["dorf_leben_max"] == 27)
	k = H.kampf(["knecht"], ["geharnischter", null, null])
	H.stelle(k, 1, 0)
	H.feind(k, 0)["zaehler"] = 1
	ev = k.runde_beenden()
	t.ok("eine Wunde allein kostet das Dorf nichts", H.hat(ev, "verwundet") and not H.hat(ev, "dorf_max") and k.dorf_leben_max == 30)


func _kleines(t: Variant) -> void:
	var k: RefCounted = H.kampf(["tam"], ["rammbock", null, null], [], {"ausspiel_schild": 3, "schmiede_schild": 3})
	H.setze(k, 1, 0)
	t.gleich("Erdwall und Esse addieren sich", H.mensch(k, 0)["schild"], 6 + H.f("tam"))
	k = H.kampf(["knecht", "falk"], ["rammbock", null, null], [], {"ausdauer_minus": 1, "raufbolde_ausdauer": 1})
	var hand: Array = k.ansicht()["hand"]
	t.ok("Handkarte zeigt die geltende Ausdauer (Stufe 3, Schänke)", hand[0]["ausdauer"] == H.grund("knecht", "ausdauer") - 1 and hand[1]["ausdauer"] == H.grund("falk", "ausdauer"))
	H.setze(k, 1, 0)
	t.gleich("und so tritt er auch an", H.mensch(k, 0)["ausdauer"], hand[0]["ausdauer"])
	k = H.kampf(["oswin"], ["rammbock", null, null], [], {}, 0)
	t.ok("Oswin ist ohne Kraft spielbar", k.kann_spielen(1) and k.ansicht()["hand"][0]["spielbar"])
	k = H.kampf(["tageloehner"], ["trommler", "frostriese", null])
	H.stelle(k, 1, 1)
	H.feind(k, 0)["zaehler"] = 1
	var ev: Array = k.runde_beenden()
	t.ok("Getrommelter schlägt nicht in derselben Runde zu, der Zähler stimmt sofort", H.feind(k, 1)["zaehler"] == 1 and not ev.any(func(x: Dictionary) -> bool: return x["art"] == "handelt" and int(x["uid"]) == int(H.feind(k, 1)["uid"])))
	k = H.kampf([], ["wolf", null, null], ["wolf"], {"nachruecken_zaehler": 1})
	t.gleich("Wachturm wirkt nicht auf die Angreifer zu Beginn", H.feind(k, 0)["zaehler"], 1)
	H.feind(k, 0)["leben"] = 0
	k.bahnen[0]["angreifer"] = null
	k.runde_beenden()
	t.gleich("Wachturm: Nachrückende brauchen eine Runde länger", H.feind(k, 0)["zaehler"], 2)
	t.ok("Wachturm in den Daten", Inhalt.haus_bonus("wachturm").has("nachruecken_zaehler") and not Inhalt.haus_bonus("wachturm").has("zaehler_start"))
	k = H.kampf(["zeichen", "zeichen", "zeichen"], ["rammbock", null, null])
	for uid: int in [1, 2, 3]:
		H.auf(k, uid, 0)
	t.gleich("Markierung ist gedeckelt", H.feind(k, 0)["zustaende"]["markiert"], Inhalt.zahl_int("markiert_max"))
	k = H.kampf(["knecht", "knecht"], ["rammbock", "rammbock", null], [], {"erster_eilig": 1})
	H.puppen(k)
	H.setze(k, 1, 0)
	k.runde_beenden()
	k.hand = k.hand + k.stapel + k.ablage
	k.kraft = 9
	var zweiter: int = k.hand.filter(func(c: Dictionary) -> bool: return c["id"] == "knecht")[0]["uid"]
	H.setze(k, zweiter, 1)
	t.gleich("Übungsplatz: nur der erste Mensch des Kampfes schlägt beim Antritt", H.feind(k, 1)["leben"], 100)
	var karten: Array = ["kriegsrat"]
	for i: int in Inhalt.zahl_int("hand_max"):
		karten.append("knecht")
	k = H.kampf(karten, ["rammbock", null, null])
	t.ok("Kriegsrat ist bei voller Hand nicht spielbar", not k.kann_spielen(1) and k.gueltige_ziele(1).is_empty())
	k.hand = k.hand.slice(0, 5)
	t.ok("Kriegsrat ist sonst spielbar", k.kann_spielen(1))
	var frost: Array = Inhalt.ereignis("frost")["antworten"]
	t.ok("Die kalte Nacht: jede Antwort bringt auch etwas", frost.all(func(a: Dictionary) -> bool: return a.get("lohn", "") != "" and not (a["folgen"] as Array).is_empty()))
	t.ok("Hauptmann auf dem Niveau des Raubritters", absi(int(Inhalt.angreifer("hauptmann")["leben"]) - int(Inhalt.angreifer("raubritter")["leben"])) <= 4 and H.a("hauptmann") >= H.a("raubritter") - 2)


## Alle Pfade: keine Begegnung zweimal, kein harter Gegner doppelt.
func _eindeutig(l: RefCounted) -> bool:
	var offen: Array = []
	for k: Dictionary in l.knoten:
		if int(k["reihe"]) == 0:
			offen.append([int(k["id"]), []])
	while not offen.is_empty():
		var p: Array = offen.pop_back()
		var k: Dictionary = l.knoten[p[0]]
		var gesehen: Array = (p[1] as Array).duplicate()
		if k["begegnung"] != "":
			if gesehen.has(k["begegnung"]):
				return false
			gesehen.append(k["begegnung"])
		for n: int in k["nach"]:
			offen.append([n, gesehen])
	return true


func _weg(t: Variant) -> void:
	for startwert: int in [1, 2, 3, 4, 5, 6, 7, 8]:
		t.ok("weg %d: auf keinem Pfad eine Begegnung oder ein harter Gegner doppelt" % startwert, _eindeutig(H.lauf(startwert)))
	var zahl: Dictionary = {}
	for id: String in Inhalt.tabelle("begegnungen"):
		var b: Dictionary = Inhalt.begegnung(id)
		if b["stufe"] == "kampf" and not b.get("nur_ereignis", false):
			zahl[int(b["abschnitt"])] = int(zahl.get(int(b["abschnitt"]), 0)) + 1
	t.ok("mindestens acht Begegnungen in jedem Abschnitt nach den Lehrkämpfen", int(zahl[1]) >= 8 and int(zahl[2]) >= 8 and int(zahl[3]) >= 8 and int(zahl[0]) >= 4)


func _beute(t: Variant) -> void:
	var eigen: int = 0
	var alle: int = 0
	for startwert: int in 40:
		var l: RefCounted = H.lauf(100 + startwert)
		var haupt: String = l.hauptfamilie()
		l.starte_kampf("streuner", 0)
		H.gewinne(l)
		for c: Dictionary in l.beute_ansicht()["karten"]:
			if c["art"] == "mensch":
				alle += 1
				eigen += 1 if c["familie"] == haupt else 0
	t.ok("Beute bevorzugt die Familie des Anführers (%d von %d Menschen)" % [eigen, alle], eigen * 100 >= alle * 45)
	var l2: RefCounted = H.lauf(3)
	var haupt2: String = l2.hauptfamilie()
	var fremde: Array = Inhalt.tabelle("haeuser").keys().filter(func(id: String) -> bool:
		var h: Dictionary = Inhalt.tabelle("haeuser")[id]
		return h.get("nur_familie", false) and not (h.get("passt", []) as Array).has(haupt2))
	var angebote: Dictionary = {}
	for i: int in 30:
		l2.offen = {"karten": [], "hart": true, "essen": 0}
		l2.phase_ = "beute"
		l2.beute_waehle(-1)
		for h: Dictionary in l2.haus_ansicht()["haeuser"]:
			angebote[h["id"]] = true
	t.ok("Häuser fremder Familien werden nicht angeboten", not fremde.is_empty() and fremde.all(func(id: String) -> bool: return not angebote.has(id)))
	for id: String in ["oswin", "yrsa", "bolko", "kuno"]:
		var fam: String = Inhalt.karte(id)["familie"]
		t.ok("%s zählt seine Familie" % id, (Inhalt.karte(id)["faehigkeiten"] as Array).any(func(f: Dictionary) -> bool: return str(f.get("wert", "")) == "andere:" + fam))


## Runde 3c: Vorschau mit Tod, Mahlzeit vorab, Deckel je Kartenart, keine Anführer als Beute, später Teil steigt.
func _runde3c(t: Variant) -> void:
	var preis: int = Inhalt.zahl_int("tod_dorf_max")
	var k: RefCounted = H.kampf(["knecht!", "knecht"], ["geharnischter", null, null])
	H.stelle(k, 1, 0)
	H.feind(k, 0)["zaehler"] = 1
	var v: Dictionary = k.vorschau_runde()
	t.ok("vorschau_runde: wer stirbt, steht in tote und in faellt", v["tote"] == [1] and v["faellt"] == [1] and not v["niederlage"])
	t.gleich("vorschau_runde: der Tod zählt im Dorfschaden mit", v["dorfschaden"], preis)
	k.dorf_leben = preis
	v = k.vorschau_runde()
	t.ok("vorschau_runde: Tod, der das Dorf fällt, meldet Niederlage und nie Schaden 0", v["niederlage"] and int(v["dorfschaden"]) >= preis)
	k = H.kampf([], ["wolf", null, null])
	k.dorf_leben = 1
	v = k.vorschau_runde()
	t.ok("vorschau_runde: Niederlage durch den Angriff", v["niederlage"] and int(v["dorfschaden"]) >= 1 and (v["tote"] as Array).is_empty())
	k = H.kampf(["knecht", "blutzoll"], ["rammbock", null, null])
	H.stelle(k, 1, 0)
	var vk: Dictionary = k.vorschau(2, {"bahn": 0})
	t.ok("vorschau einer Karte trägt niederlage und tote", vk.has("niederlage") and vk.has("tote") and not vk["niederlage"])
	# Mahlzeit vorab
	var l: RefCounted = H.lauf(3)
	l.starte_kampf("streuner", 0)
	H.gewinne(l)
	var m: Dictionary = l.beute_ansicht()["mahlzeit"]
	t.ok("Beute zeigt die nächste Mahlzeit", m["essen"] == l.essen and m["portionen"] == l.mahlzeit_ansicht()["portionen"] and m["portionen_mit"] == int(m["portionen"]) + 1)
	l.beute_waehle(-1)
	l.mahlzeit_essen()
	Stationen.oeffne(l, "zuzug")
	t.ok("Zuzug zeigt die nächste Mahlzeit", l.zuzug_ansicht()["mahlzeit"]["portionen_mit"] == Stationen.portionen(l) + 1)
	Stationen.oeffne(l, "haendler")
	t.ok("Händler zeigt die nächste Mahlzeit", l.haendler_ansicht()["mahlzeit"]["essen"] == l.essen)
	# Deckel je Kartenart
	k = H.kampf(["berta", "berta", "knecht", "knecht", "knecht", "knecht", "knecht"], ["rammbock", null, null])
	H.puppen(k)
	H.stelle(k, 1, 0)
	H.stelle(k, 2, 2)
	H.setze(k, 3, 1)
	for uid: int in [4, 5, 6, 7]:
		H.setze(k, uid, 1)
	t.gleich("zwei Bertas teilen sich die Obergrenze", H.feind(k, 0)["leben"], 100 - Inhalt.zahl_int("ausloesen_max") * H.f("berta"))
	# Anführer nur einmal im Lauf
	var fuehrer: bool = false
	for startwert: int in 15:
		var l2: RefCounted = H.lauf(50 + startwert)
		l2.starte_kampf("raubritter", 2)
		H.gewinne(l2)
		for c: Dictionary in l2.beute_ansicht()["karten"]:
			fuehrer = fuehrer or c["seltenheit"] == "anfuehrer"
		l2.beute_waehle(-1)
		l2.haus_waehle(0)
		l2.mahlzeit_essen()
		Stationen.oeffne(l2, "zuzug")
		for x: Dictionary in l2.zuzug_ansicht()["angebot"]:
			fuehrer = fuehrer or x["karte"]["seltenheit"] == "anfuehrer"
	t.ok("Anführer kommen weder als Beute noch im Zuzug", not fuehrer)
	# Später Teil steigt
	var st: Dictionary = Inhalt.zahl("abschnitt_staerke")["2"]
	var wolf: Dictionary = Inhalt.angreifer("wolf")
	var eis: Dictionary = Inhalt.angreifer("eiswolf")
	t.ok("Eiswolf ist mindestens so stark wie der Wolf aus Abschnitt 2", int(eis["leben"]) >= int(round(int(wolf["leben"]) * float(st["leben"]) / 100.0)) and H.a("eiswolf") >= H.a("wolf") + int(st["angriff"]))
	var boss: Dictionary = Inhalt.angreifer("winterheer")
	t.ok("Hauptgegner: drei Gestalten mit steigendem Leben, zusammen mindestens 70", int(boss["leben"]) < int(boss["phasen"][0]["leben"]) and int(boss["phasen"][0]["leben"]) < int(boss["phasen"][1]["leben"]) and int(boss["leben"]) + int(boss["phasen"][0]["leben"]) + int(boss["phasen"][1]["leben"]) >= 70)
