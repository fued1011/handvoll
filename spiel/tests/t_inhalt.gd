extends RefCounted
const Inhalt := preload("res://core/inhalt.gd")
const ZEICHEN: Array[String] = ["schwert", "schild", "herz", "pfeil", "horn", "brot", "feuer", "tausch", "hand", "blitz", "schaedel", "hammer", "auge", "karte"]
const HAUSZEICHEN: Array[String] = ["haus", "krone", "trommel", "hoch", "kreuz", "klauen", "sack", "mensch", "rast", "uhr", "tropfen"]
const ABSICHTEN: Array[String] = ["angriff", "dorf", "stehlen", "rufen", "staerken", "flaeche", "brand", "trommeln", "heilen"]


func laufe(t: Variant) -> void:
	var worte: Dictionary = Inhalt.schlagworte()
	var menschen: int = 0
	var befehle: int = 0
	var kunst: String = ProjectSettings.globalize_path("res://").path_join("../game/art/")
	for id: String in Inhalt.alle_karten():
		var k: Dictionary = Inhalt.karte(id)
		var a: Dictionary = Inhalt.karten_ansicht(id)
		var p: Dictionary = Inhalt.karten_ansicht(id, true)
		t.ok("karte %s hat Aufwertung" % id, k.has("plus") and p != a and str(p["name"]).ends_with("+"))
		t.ok("karte %s Kosten 0 bis 3" % id, int(a["kosten"]) >= 0 and int(a["kosten"]) <= 3)
		for w: String in a["schlagworte"]:
			t.ok("schlagwort %s (%s) erklärt" % [w, id], worte.has(w) and worte[w]["text"] != "")
		if k["art"] == "mensch":
			menschen += 1
			t.ok("mensch %s Leben und Bildpfad" % id, int(a["leben"]) > 0 and str(a["bild"]).begins_with("res://art/menschen/"))
			t.ok("bild %s vorhanden" % id, FileAccess.file_exists(kunst + "menschen/" + id + ".jpg"))
			t.gleich("wunde %s" % id, Inhalt.karten_ansicht(id, false, true)["leben"], maxi(1, int(a["leben"]) - 2))
		else:
			befehle += 1
			t.ok("befehl %s Zeichen und Wirkung" % id, ZEICHEN.has(a["zeichen"]) and not (k["wirkungen"] as Array).is_empty())
	t.ok("mindestens 18 Menschen", menschen >= 18)
	t.ok("mindestens 14 Befehle", befehle >= 14)
	var feinde: Dictionary = Inhalt.tabelle("angreifer")
	t.ok("mindestens 11 Angreifer", feinde.size() >= 11)
	var harte: int = 0
	for id: String in feinde:
		var f: Dictionary = feinde[id]
		harte += 1 if f.get("hart", false) else 0
		t.ok("angreifer %s Bild" % id, FileAccess.file_exists(kunst + str(f["bild"]).trim_prefix("res://art/")))
		for w: String in f.get("schlagworte", []):
			t.ok("schlagwort %s (%s) erklärt" % [w, id], worte.has(w))
		for m: Dictionary in f["muster"]:
			t.ok("absicht %s (%s) bekannt" % [m["art"], id], ABSICHTEN.has(m["art"]) and int(m["zaehler"]) >= 1)
			if m["art"] == "rufen":
				t.ok("ruft bekannten Angreifer (%s)" % id, feinde.has(m["wen"]))
	t.gleich("drei harte Gegner samt Hauptgegner", harte, 3)
	t.ok("Hauptgegner hat Phasen", not (feinde["winterheer"].get("phasen", []) as Array).is_empty())
	for a: String in ABSICHTEN:
		t.ok("absicht %s erklärt" % a, worte.has("absicht_" + a))
	var stufen: Dictionary = {}
	for id: String in Inhalt.tabelle("begegnungen"):
		var b: Dictionary = Inhalt.begegnung(id)
		stufen["%s%d" % [b["stufe"], int(b["abschnitt"])]] = true
		var da: bool = (b["bahnen"] as Array).size() == 3
		for f: Variant in (b["bahnen"] as Array) + (b["wartende"] as Array):
			da = da and (f == null or feinde.has(f))
		t.ok("begegnung %s gültig" % id, da)
	for s: String in ["kampf1", "kampf2", "kampf3", "hart2", "hart3", "haupt4"]:
		t.ok("begegnungen für %s" % s, stufen.has(s))
	t.ok("mindestens 12 Häuser", Inhalt.tabelle("haeuser").size() >= 12)
	var hauszeichen: Dictionary = {}
	for id: String in Inhalt.tabelle("haeuser"):
		var h: Dictionary = Inhalt.haus(id)
		t.ok("haus %s vollständig" % id, h["name"] != "" and h["text"] != "" and (ZEICHEN.has(h["zeichen"]) or HAUSZEICHEN.has(h["zeichen"])) and not Inhalt.haus_bonus(id).is_empty())
		t.ok("haus %s hat ein eigenes Zeichen" % id, not hauszeichen.has(h["zeichen"]))
		hauszeichen[h["zeichen"]] = true
	t.ok("mindestens 8 Ereignisse", Inhalt.tabelle("ereignisse").size() >= 8)
	for id: String in Inhalt.tabelle("ereignisse"):
		var e: Dictionary = Inhalt.ereignis(id)
		var n: int = (e["antworten"] as Array).size()
		t.ok("ereignis %s: 2 bis 3 Antworten, Bild" % id, n >= 2 and n <= 3 and FileAccess.file_exists(kunst + str(e["bild"]).trim_prefix("res://art/")))
	var start: Array = Inhalt.zahl("startstapel")
	for w: String in ["hilfe", "standhaft", "gehemmt", "verbraucht", "zermuerbung", "betaeubt"]:
		t.ok("schlagwort %s erklärt" % w, worte.has(w) and worte[w]["text"] != "")
	var a1: int = 0
	for id: String in Inhalt.tabelle("begegnungen"):
		a1 += 1 if int(Inhalt.begegnung(id)["abschnitt"]) == 1 else 0
	t.ok("mindestens sechs Begegnungen im ersten Abschnitt", a1 >= 6)
	for id: String in feinde:
		if feinde[id].get("hart", false):
			t.ok("harter Gegner %s ist standhaft" % id, (feinde[id]["schlagworte"] as Array).has("standhaft"))
	for id: String in Inhalt.alle_karten():
		if Inhalt.karte(id)["art"] == "mensch":
			var hi: Dictionary = Inhalt.karte(id).get("hilfe", {})
			t.ok("mensch %s hat eine Hilfe mit Text und Kosten 0 bis 1" % id, hi.get("text", "") != "" and int(hi.get("kosten", 9)) <= 1 and not (hi.get("wirkungen", []) as Array).is_empty())
	t.gleich("Startstapel: vier Knechte", start.count("knecht"), 4)
	t.gleich("Startstapel: zwei Tagelöhnerinnen", start.count("tageloehner"), 2)
	t.gleich("drei Anführer", (Inhalt.zahl("anfuehrer") as Array).size(), 3)
