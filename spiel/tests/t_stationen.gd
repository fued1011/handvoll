extends RefCounted
const Inhalt := preload("res://core/inhalt.gd")
const Stationen := preload("res://core/stationen.gd")
const H := preload("res://tests/hilfe.gd")

var N: int = (Inhalt.zahl("startstapel") as Array).size()   # Karten vor der Wahl des Anführers


func _an(startwert: int, art: String, essen: int = 20) -> RefCounted:
	var l: RefCounted = H.lauf(startwert)
	l.essen = essen
	Stationen.oeffne(l, art)
	return l


func laufe(t: Variant) -> void:
	_zuzug(t)
	_schmiede(t)
	_rast(t)
	_ereignisse(t)
	_haendler(t)
	_haus(t)
	_knoten(t)


func _zuzug(t: Variant) -> void:
	var l: RefCounted = _an(1, "zuzug")
	var z: Dictionary = l.zuzug_ansicht()
	var angebot: Array = z["angebot"]
	t.ok("Zuzug: drei verschiedene Menschen mit Preis", angebot.size() == 3 and angebot[0]["karte"]["art"] == "mensch" and int(angebot[0]["preis"]) >= 1 and angebot[0]["karte"]["id"] != angebot[1]["karte"]["id"])
	var a: Dictionary = l.zuzug_waehle(0)
	t.ok("Zuzug: kostet Essen, bringt die Karte", a["ok"] and l.essen == 20 - int(angebot[0]["preis"]) and l.karten.size() == N + 2 and a["phase"] == "weg")
	l = _an(1, "zuzug", 0)
	t.ok("Zuzug: nicht bezahlbar", not l.zuzug_ansicht()["angebot"][0]["bezahlbar"] and l.zuzug_waehle(0)["grund"] == "essen" and l.phase() == "zuzug")
	t.ok("Zuzug: niemand", l.zuzug_waehle(-1)["phase"] == "weg" and l.karten.size() == N + 1)
	l = H.lauf(1)
	l.haeuser = ["markt"]
	l.essen = 20
	Stationen.oeffne(l, "zuzug")
	var mit: Dictionary = l.zuzug_ansicht()["angebot"][0]
	t.gleich("Markt: 2 Essen billiger", mit["preis"], maxi(1, int(Inhalt.zahl("preis")[mit["karte"]["seltenheit"]]) - 2))


func _schmiede(t: Variant) -> void:
	var l: RefCounted = _an(1, "schmiede")
	var s: Array = l.schmiede_ansicht()["karten"]
	t.ok("Schmiede: alle Karten mit Vorschau", s.size() == N + 1 and s[0]["danach"]["aufgewertet"] and s[0]["danach"]["uid"] == s[0]["karte"]["uid"])
	var uid: int = s[0]["karte"]["uid"]
	var a: Dictionary = l.schmiede_waehle(uid)
	t.ok("Schmiede: Karte ist aufgewertet", a["folgen"][0]["art"] == "aufgewertet" and l.finde_karte(uid)["plus"] and a["phase"] == "weg")
	Stationen.oeffne(l, "schmiede")
	t.gleich("Schmiede: Aufgewertete fehlen in der Liste", (l.schmiede_ansicht()["karten"] as Array).size(), N)
	t.ok("Schmiede: zweimal geht nicht", not l.schmiede_waehle(uid)["ok"])
	t.ok("Schmiede: nichts tun", l.schmiede_waehle(0)["phase"] == "weg")


func _rast(t: Variant) -> void:
	var l: RefCounted = _an(1, "rast")
	l.dorf_leben = 15
	l.karten[0]["wund"] = true
	l.karten[1]["wund"] = true
	l.karten[2]["wund"] = true
	var r: Array = l.rast_ansicht()["moeglich"]
	t.ok("Rast: drei Möglichkeiten", r.size() == 3 and r[0]["id"] == "dorf" and r[1]["id"] == "wunden" and (r[1]["karten"] as Array).size() == 3)
	t.ok("Rast: falsche Wahl", not l.rast_waehle("tanzen")["ok"])
	l.rast_waehle("dorf")
	t.gleich("Rast: Dorf heilt 8", l.dorf_leben, 23)
	Stationen.oeffne(l, "rast")
	var a: Dictionary = l.rast_waehle("wunden")
	t.ok("Rast: pflegt zwei Verwundete", l.kopf()["verwundete"] == 1 and a["folgen"].size() == 2 and a["folgen"][0]["art"] == "geheilt")
	Stationen.oeffne(l, "rast")
	l.rast_waehle("vorrat")
	t.gleich("Rast: Vorrat +6", l.essen, 26)


func _ereignisse(t: Variant) -> void:
	for id: String in Inhalt.tabelle("ereignisse"):
		var n: int = (Inhalt.ereignis(id)["antworten"] as Array).size()
		for i: int in n:
			var l: RefCounted = _an(2, "ereignis")
			l.offen = {"id": id}
			l.dorf_leben = 20
			l.karten[0]["wund"] = true
			var e: Dictionary = l.ereignis_ansicht()
			var vorher: String = l.zustand_text()
			var a: Dictionary = l.ereignis_waehle(i)
			var roh: Dictionary = Inhalt.ereignis(id)["antworten"][i]
			var erwartet: String = "kampf" if (roh["folgen"] as Array).any(func(f: Dictionary) -> bool: return f["art"] == "kampf") else "weg"
			t.ok("ereignis %s, Antwort %d" % [id, i], e["titel"] != "" and e["antworten"][i]["moeglich"] and a["ok"] and a["phase"] == erwartet and a["folgen"][0]["art"] == "text")
			t.ok("ereignis %s, Antwort %d ändert etwas oder ist Verzicht" % [id, i], (roh["folgen"] as Array).is_empty() and not roh.has("kostet") or l.zustand_text() != vorher)
	var l2: RefCounted = _an(2, "ereignis", 0)
	l2.offen = {"id": "fremder"}
	t.ok("Ereignis: Antwort ohne Essen gesperrt", not l2.ereignis_ansicht()["antworten"][0]["moeglich"] and l2.ereignis_waehle(0)["grund"] == "essen")
	l2.essen = 10
	var a2: Dictionary = l2.ereignis_waehle(0)
	t.ok("Fremder: kostet 3, bringt einen Menschen", l2.essen == 7 and l2.kopf()["menschen"] == 8)
	l2 = _an(2, "ereignis")
	l2.offen = {"id": "faehrte"}
	l2.ereignis_waehle(0)
	t.ok("Ereignis löst Kampf aus", l2.phase() == "kampf" and l2.kampf.ansicht()["name"] == "Wölfe auf der Fährte")
	t.gleich("Kampf aus Ereignis führt zur Beute", H.gewinne(l2)["phase"], "beute")
	var gesehen: Dictionary = {}
	var l3: RefCounted = H.lauf(5)
	for i: int in Inhalt.tabelle("ereignisse").size():
		Stationen.oeffne(l3, "ereignis")
		gesehen[l3.offen["id"]] = true
	t.gleich("Ereignisse wiederholen sich nicht", gesehen.size(), Inhalt.tabelle("ereignisse").size())


func _haendler(t: Variant) -> void:
	var l: RefCounted = _an(3, "haendler", 60)
	var h: Dictionary = l.haendler_ansicht()
	t.ok("Händler: vier Karten, zwei Häuser, Entfernen", (h["karten"] as Array).size() == 4 and (h["haeuser"] as Array).size() == 2 and h["entfernen"]["bezahlbar"])
	var a: Dictionary = l.haendler_kaufe("karte", 0)
	t.ok("Händler: Karte gekauft, bleibt offen", a["ok"] and a["phase"] == "haendler" and l.karten.size() == N + 2 and l.essen == 60 - int(h["karten"][0]["preis"]))
	t.ok("Händler: verkauft ist verkauft", l.haendler_ansicht()["karten"][0]["verkauft"] and not l.haendler_kaufe("karte", 0)["ok"])
	a = l.haendler_kaufe("haus", 1)
	t.ok("Händler: Haus gekauft", a["ok"] and l.haeuser_ansicht().size() == 1 and l.haeuser_ansicht()[0]["id"] == h["haeuser"][1]["haus"]["id"])
	var vorher: int = l.essen
	a = l.haendler_entferne(1)
	t.ok("Händler: Karte entfernt", a["ok"] and l.finde_karte(1) == null and l.essen == vorher - int(h["entfernen"]["preis"]) and a["folgen"][-1]["art"] == "karte_weg")
	t.ok("Händler: nur einmal entfernen", not l.haendler_entferne(2)["ok"] and l.haendler_ansicht()["entfernen"]["verbraucht"])
	t.ok("Händler: falsche Art", not l.haendler_kaufe("pferd", 0)["ok"])
	t.gleich("Händler: verlassen", l.haendler_verlasse()["phase"], "weg")
	l = _an(3, "haendler", 0)
	t.gleich("Händler: zu teuer", l.haendler_kaufe("haus", 0)["grund"], "essen")


func _haus(t: Variant) -> void:
	var l: RefCounted = H.lauf(6)
	l.starte_kampf("raubritter", 2)
	t.gleich("harter Kampf: Stufe", l.kampf.ansicht()["stufe"], "hart")
	t.ok("harter Gegner ist markiert", l.kampf.beginne().any(func(x: Dictionary) -> bool: return x["art"] == "angreifer_erscheint" and x["einheit"]["hart"]))
	for b: Dictionary in l.kampf.bahnen:
		b["angreifer"] = null
	l.kampf.wartende = []
	l.kampf.runde_beenden()
	l.kampf_abschliessen()
	t.ok("harter Kampf: mehr Essen", int(l.beute_ansicht()["essen"]) >= int(Inhalt.zahl("beute_essen")["2"][0]) + Inhalt.zahl_int("hart_essen"))
	var a: Dictionary = l.beute_waehle(-1)
	t.gleich("nach hartem Kampf: Haus", a["phase"], "haus")
	var h: Array = l.haus_ansicht()["haeuser"]
	t.ok("drei verschiedene Häuser", h.size() == 3 and h[0]["id"] != h[1]["id"] and h[1]["id"] != h[2]["id"] and h[0]["text"] != "")
	t.ok("Haus: falsche Wahl", not l.haus_waehle(3)["ok"])
	a = l.haus_waehle(2)
	t.ok("Haus gewählt, dann Mahlzeit", a["phase"] == "mahlzeit" and l.haeuser == [h[2]["id"]] and a["folgen"][0]["art"] == "haus")
	t.ok("bonus rechnet das Haus ein", not l.bonus().is_empty())


## Jede Knotenart öffnet über betrete() ihre Phase.
func _knoten(t: Variant) -> void:
	for art: String in ["zuzug", "schmiede", "rast", "ereignis", "haendler", "hart", "kampf"]:
		var l: RefCounted = H.lauf(8)
		var id: int = l.moegliche_knoten()[0]
		l.knoten[id]["art"] = art
		if art == "hart":
			l.knoten[id]["begegnung"] = "hauptmann"
		var a: Dictionary = l.betrete(id)
		t.ok("Knoten %s öffnet seine Phase" % art, a["ok"] and a["phase"] == ("kampf" if art == "hart" else art) and l.knoten[id]["besucht"])
