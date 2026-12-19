extends RefCounted
const Inhalt := preload("res://core/inhalt.gd")
const Lauf := preload("res://core/lauf.gd")
const Bot := preload("res://core/bot.gd")
const BotKampf := preload("res://core/bot_kampf.gd")
const Stationen := preload("res://core/stationen.gd")
const H := preload("res://tests/hilfe.gd")
const ARTEN: Array[String] = ["kampf", "hart", "zuzug", "schmiede", "rast", "ereignis", "haendler", "haupt"]


func laufe(t: Variant) -> void:
	_anfang(t)
	_weg(t)
	_kampf_und_danach(t)
	_ende(t)
	_bots(t)


func _anfang(t: Variant) -> void:
	var l: RefCounted = Lauf.new()
	l.beginne(7)
	t.gleich("Lauf beginnt mit der Wahl des Anführers", l.phase(), "anfuehrer")
	t.gleich("drei Anführer zur Wahl", (l.anfuehrer_ansicht()["karten"] as Array).size(), 3)
	t.ok("ungültiger Anführer", not l.waehle_anfuehrer(5)["ok"])
	t.ok("betrete vor der Wahl geht nicht", not l.betrete(0)["ok"])
	var zweiter: String = l.anfuehrer_ansicht()["karten"][1]["id"]
	var a: Dictionary = l.waehle_anfuehrer(1)
	t.ok("Wahl: Antwort mit neuer Karte, Phase weg", a["ok"] and a["phase"] == "weg" and a["folgen"][0]["karte"]["id"] == zweiter)
	var kopf: Dictionary = l.kopf()
	var start: Array = Inhalt.zahl("startstapel")
	t.ok("kopf: Leben, Essen, sieben Menschen, Befehle", kopf["dorf_leben"] == 30 and kopf["essen"] == Inhalt.zahl_int("essen") and kopf["menschen"] == 7 and kopf["befehle"] == start.size() - 6)
	var stapel: Array = l.stapel_ansicht()
	t.ok("stapel_ansicht: Menschen zuerst, mit uid", stapel.size() == start.size() + 1 and stapel[0]["art"] == "mensch" and stapel[-1]["art"] == "befehl" and int(stapel[0]["uid"]) > 0)


func _weg(t: Variant) -> void:
	for startwert: int in [1, 2, 3, 4, 5, 6]:
		var l: RefCounted = H.lauf(startwert)
		var w: Dictionary = l.weg_ansicht()
		var knoten: Array = w["knoten"]
		var cfg: Dictionary = Inhalt.zahl("weg")
		var letzte: int = int(cfg["reihen"]) - 1
		var gut: bool = w["reihen"] == letzte + 1 and letzte >= 13 and w["ort"] == -1
		var ziel: Dictionary = {}
		var breite: Dictionary = {}
		for k: Dictionary in knoten:
			var r: int = k["reihe"]
			breite[r] = int(breite.get(r, 0)) + 1
			gut = gut and ARTEN.has(k["art"])
			gut = gut and (not cfg["fest"].has(str(r)) or k["art"] == cfg["fest"][str(r)])
			gut = gut and (k["art"] == "haupt") == (r == letzte)
			gut = gut and ((k["nach"] as Array).is_empty() == (r == letzte))
			gut = gut and k["moeglich"] == (r == 0)
			for n: int in k["nach"]:
				gut = gut and int(knoten[n]["reihe"]) == r + 1
				ziel[n] = true
			if ["kampf", "hart", "haupt"].has(k["art"]):
				gut = gut and Inhalt.begegnung(l.knoten[k["id"]]["begegnung"])["stufe"] == k["art"]
		for k: Dictionary in knoten:
			gut = gut and (int(k["reihe"]) == 0 or ziel.has(k["id"]))
		t.ok("weg %d: Aufbau, Arten, Kanten, alles erreichbar" % startwert, gut)
		t.ok("weg %d: jede Reihe 1 bis 4 Knoten, am Ende einer" % startwert, breite.size() == letzte + 1 and breite[letzte] == 1 and breite.values().max() <= 4)
		t.ok("weg %d: jeder Pfad hat 3 Kämpfe vor dem harten Gegner und 2 danach, nie dieselbe Begegnung hintereinander" % startwert, _pfade_gut(l))
		t.ok("weg %d: mindestens zwei Abzweigungen" % startwert, knoten.filter(func(k: Dictionary) -> bool: return (k["nach"] as Array).size() >= 2).size() >= 2)
	var l2: RefCounted = H.lauf(1)
	t.gleich("moegliche_knoten am Start: Reihe 0", l2.moegliche_knoten().size(), l2.knoten.filter(func(k: Dictionary) -> bool: return k["reihe"] == 0).size())
	t.ok("betrete: falscher Knoten", not l2.betrete(l2.knoten.size() - 1)["ok"])
	var v: Dictionary = l2.knoten_vorschau(l2.moegliche_knoten()[0])
	t.ok("knoten_vorschau nennt die Begegnung", v["art"] == "kampf" and v["name"] != "" and str(v["bild"]).begins_with("res://art/"))
	var a: Dictionary = l2.betrete(l2.moegliche_knoten()[0])
	t.ok("betrete: Kampf beginnt", a["ok"] and a["phase"] == "kampf" and l2.kampf != null and l2.weg_ansicht()["ort"] >= 0)
	t.ok("kampf_abschliessen vor dem Ende geht nicht", not l2.kampf_abschliessen()["ok"])


## Geht jeden Pfad ab: mindestens 3 normale Kämpfe vor dem ersten harten, mindestens 2 danach,
## und nie zweimal dieselbe Begegnung in Folge.
func _pfade_gut(l: RefCounted) -> bool:
	var offen: Array = []
	for k: Dictionary in l.knoten:
		if int(k["reihe"]) == 0:
			offen.append([int(k["id"]), 0, 0, false, ""])
	while not offen.is_empty():
		var p: Array = offen.pop_back()
		var k: Dictionary = l.knoten[p[0]]
		var vor: int = p[1]
		var nach: int = p[2]
		var hart: bool = p[3]
		var zuletzt: String = p[4]
		if ["kampf", "hart", "haupt"].has(k["art"]):
			if k["begegnung"] == zuletzt:
				return false
			zuletzt = k["begegnung"]
		if k["art"] == "kampf":
			if hart:
				nach += 1
			else:
				vor += 1
		elif k["art"] == "hart":
			if not hart and vor < 3:
				return false
			hart = true
		elif k["art"] == "haupt":
			if not hart or nach < 2:
				return false
		for n: int in k["nach"]:
			offen.append([n, vor, nach, hart, zuletzt])
	return true


func _kampf_und_danach(t: Variant) -> void:
	var l: RefCounted = H.lauf(3)
	l.betrete(l.moegliche_knoten()[0])
	var a: Dictionary = H.gewinne(l)
	t.gleich("nach dem Sieg: Beute", a["phase"], "beute")
	var b: Dictionary = l.beute_ansicht()
	t.ok("Beute: Essen gutgeschrieben, drei Karten", b["essen"] >= int(Inhalt.zahl("beute_essen")["0"][0]) and b["essen_gesamt"] == Inhalt.zahl_int("essen") + int(b["essen"]) and (b["karten"] as Array).size() == 3)
	t.ok("Beute: ein Mensch und ein Befehl dabei", b["karten"][0]["art"] == "mensch" and b["karten"][1]["art"] == "befehl")
	t.ok("Beute: falsche Wahl", not l.beute_waehle(7)["ok"])
	a = l.beute_waehle(0)
	t.ok("Beute: Karte kommt in den Stapel", a["phase"] == "mahlzeit" and l.karten.size() == (Inhalt.zahl("startstapel") as Array).size() + 2 and a["folgen"][0]["art"] == "karte_neu")
	var m: Dictionary = l.mahlzeit_ansicht()
	var esser: int = Stationen.portionen(l)
	t.ok("Mahlzeit: eine Portion je Mensch (Hungrige zwei)", m["portionen"] == esser and m["menschen"] == 8 and esser >= 8 and m["fehlt"] == 0)
	var vorher: int = l.essen
	a = l.mahlzeit_essen()
	t.ok("Mahlzeit: Essen sinkt, weiter auf den Weg", l.essen == vorher - esser and a["phase"] == "weg")
	t.ok("Weg: jetzt die Nachfolger", l.moegliche_knoten() == l.knoten[l.ort]["nach"])
	l.neue_karte("bolko")
	l.haeuser.append("backhaus")
	t.gleich("Hungrig zählt doppelt, Backhaus spart 2", l.mahlzeit_ansicht()["portionen"], esser)
	# Hunger
	l = H.lauf(3)
	l.betrete(l.moegliche_knoten()[0])
	H.gewinne(l)
	l.beute_waehle(-1)
	l.essen = 5
	t.gleich("Mahlzeit: fehlt", l.mahlzeit_ansicht()["fehlt"], 2)
	a = l.mahlzeit_essen()
	t.ok("Hunger: zwei Verwundete, Essen 0", l.essen == 0 and l.kopf()["verwundete"] == 2 and a["folgen"].filter(func(f: Dictionary) -> bool: return f["art"] == "verwundet").size() == 2)
	t.gleich("Hunger kostet immer auch Dorfleben (2 je fehlender Portion)", l.dorf_leben, 30 - 2 * Inhalt.zahl_int("hunger_dorf"))
	for k: Dictionary in l.menschen():
		k["wund"] = true
	l.phase_ = "mahlzeit"
	l.essen = 6
	a = l.mahlzeit_essen()
	t.gleich("Hunger ohne Gesunde: Dorf leidet weiter", l.dorf_leben, 30 - 3 * Inhalt.zahl_int("hunger_dorf"))
	# Wunden und Tote aus dem Kampf
	l = H.lauf(3)
	l.betrete(l.moegliche_knoten()[0])
	l.kampf.beginne()
	l.kampf.verwundet = [1]
	l.kampf.tot = [2]
	l.kampf.dorf_leben = 21
	for bahn: Dictionary in l.kampf.bahnen:
		bahn["angreifer"] = null
	l.kampf.wartende = []
	l.kampf.runde_beenden()
	a = l.kampf_abschliessen()
	t.ok("Kampf: Wunde bleibt im Lauf", l.finde_karte(1)["wund"] and l.kopf()["verwundete"] == 1)
	t.ok("Kampf: Toter ist aus dem Stapel", l.finde_karte(2) == null and l.kopf()["tote"] == 1 and l.tote_ansicht()[0]["uid"] == 2)
	t.gleich("Kampf: Dorfleben übernommen", l.dorf_leben, 21)
	t.ok("Kampf: Folgen nennen beides", a["folgen"].size() == 2 and a["folgen"][1]["art"] == "tod")
	t.gleich("Wunde in der Stapelansicht", l.stapel_ansicht().filter(func(c: Dictionary) -> bool: return c["verwundet"]).size(), 1)
	# Häuser nach dem Kampf
	l.beute_waehle(-1)
	l.mahlzeit_essen()
	l.haeuser = ["brunnen", "lazarett", "kornspeicher"]
	l.betrete(l.moegliche_knoten()[0]) if ["kampf"].has(l.knoten[l.moegliche_knoten()[0]]["art"]) else l.starte_kampf("rudel", 1)
	a = H.gewinne(l)
	t.ok("Brunnen heilt, Siechenhaus pflegt", l.dorf_leben == 23 and l.kopf()["verwundete"] == 0)
	t.ok("Kornspeicher: mehr Beute", int(l.beute_ansicht()["essen"]) >= int(Inhalt.zahl("beute_essen")["0"][0]) + 3)


func _ende(t: Variant) -> void:
	var l: RefCounted = H.lauf(4)
	l.betrete(l.moegliche_knoten()[0])
	l.kampf.beginne()
	l.kampf.dorf_leben = 1
	l.kampf.runde_beenden()
	var a: Dictionary = l.kampf_abschliessen()
	var e: Dictionary = l.ende_ansicht()
	t.ok("Niederlage: Phase ende", a["phase"] == "ende" and not e["sieg"] and e["grund"] == "dorf" and e["reihe"] == 0 and e["gegner"] != "")
	t.ok("nach dem Ende geht nichts mehr", not l.betrete(0)["ok"] and l.moegliche_knoten().is_empty())
	l = H.lauf(4)
	l.ort = l.knoten.size() - 2
	l.betrete(l.knoten.size() - 1)
	t.gleich("Hauptgegner: Stufe", l.kampf.ansicht()["stufe"], "haupt")
	a = H.gewinne(l)
	e = l.ende_ansicht()
	t.ok("Sieg über den Hauptgegner beendet den Lauf", a["phase"] == "ende" and e["sieg"] and e["grund"] == "sieg" and e["knoten_art"] == "haupt")
	for feld: String in ["sieg", "grund", "reihe", "reihen", "knoten_art", "gegner", "kaempfe", "runden", "tote", "verwundete", "stapel", "haeuser", "startwert"]:
		t.ok("ende_ansicht hat " + feld, e.has(feld))


func _spiele(art: String, startwert: int) -> RefCounted:
	var l: RefCounted = Lauf.new()
	l.beginne(startwert)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 99
	Bot.spiele_lauf(l, art, rng)
	return l


func _bots(t: Variant) -> void:
	for art: String in ["zufall", "faust", "voraus", "stark", "stark:schmiede"]:
		var a: RefCounted = _spiele(art, 21)
		var b: RefCounted = _spiele(art, 21)
		t.ok("Bot %s spielt bis zum Ende" % art, a.phase() == "ende" and a.kaempfe >= 1)
		t.ok("Bot %s: gleicher Startwert, gleicher Lauf" % art, a.zustand_text() == b.zustand_text() and JSON.stringify(a.verlauf) == JSON.stringify(b.verlauf))
	var fl: RefCounted = Lauf.new()
	fl.beginne(21)
	var da: bool = fl.anfuehrer_ansicht()["karten"].any(func(c: Dictionary) -> bool: return c["familie"] == "jaeger")
	Bot.schritt_tun(fl, "stark:jaeger", RandomNumberGenerator.new())
	t.ok("Familien-Bot nimmt den Anführer seiner Familie, wenn er zur Wahl steht", not da or fl.karten.any(func(k: Dictionary) -> bool: return k["id"] == "ilse"))
	var r: RefCounted = H.kampf(["knecht!", "rueckzug"], ["geharnischter", null, null])
	H.setze(r, 1, 0)
	H.feind(r, 0)["zaehler"] = 1
	t.gleich("Faustregel: Rückzug rettet, wer sonst fällt", BotKampf._faust(r).get("uid", 0), 2)
	r = H.kampf(["knecht!", "platzwechsel"], ["wolf", null, null])
	H.setze(r, 1, 0)
	t.gleich("Faustregel: Platzwechsel aus der Gefahr", BotKampf._faust(r).get("uid", 0), 2)
	r = H.kampf(["knecht", "platzwechsel", "rueckzug"], ["rammbock", null, null])
	H.setze(r, 1, 0)
	t.ok("Faustregel: ohne Gefahr weder Platzwechsel noch Rückzug", BotKampf._faust(r).is_empty())
	var c: RefCounted = _spiele("faust", 21)
	var d: RefCounted = _spiele("faust", 22)
	t.ok("anderer Startwert, anderer Lauf", c.zustand_text() != d.zustand_text())
