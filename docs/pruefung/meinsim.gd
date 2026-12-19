extends SceneTree
const Lauf := preload("res://core/lauf.gd")
const Bot := preload("res://core/bot.gd")
const Inhalt := preload("res://core/inhalt.gd")
const VERZ := ["netz", "stolperdraht"]

func lauf(seed_: int, regel: String) -> Dictionary:
	var l: RefCounted = Lauf.new()
	l.beginne(seed_)
	var rng := RandomNumberGenerator.new(); rng.seed = seed_ * 31 + 7
	var hunger: int = 0; var schritte: int = 0; var essen_max: int = 0; var essen_summe: int = 0; var mahl: int = 0
	while l.phase() != "ende" and schritte < 500:
		schritte += 1
		var p: String = l.phase()
		if p == "mahlzeit":
			var a: Dictionary = l.mahlzeit_ansicht()
			mahl += 1; essen_summe += int(a["essen"]) - int(a["portionen"])
			if int(a["fehlt"]) > 0: hunger += 1
		if p == "beute" and regel != "basis":
			var k: Array = l.beute_ansicht()["karten"]
			var wahl: int = -2
			if regel == "verz" or regel == "befehle":
				for i: int in k.size():
					if VERZ.has(k[i]["id"]): wahl = i
			if wahl == -2 and regel == "befehle":
				wahl = 1 if k[1]["art"] == "befehl" else -1
			if regel == "nichts": wahl = -1
			if wahl != -2:
				l.beute_waehle(wahl); continue
		if p == "zuzug" and (regel == "befehle" or regel == "nichts"):
			l.zuzug_waehle(-1); continue
		if p == "haendler" and regel != "basis" and regel != "nichts":
			var h: Dictionary = l.haendler_ansicht()
			for i: int in h["karten"].size():
				if VERZ.has(h["karten"][i]["karte"]["id"]) and h["karten"][i]["bezahlbar"]:
					l.haendler_kaufe("karte", i)
		Bot.schritt_tun(l, "voraus", rng)
	var e: Dictionary = l.ende_ansicht()
	var nverz: int = 0
	for c: Dictionary in l.karten:
		if VERZ.has(c["id"]): nverz += 1
	return {"sieg": e["sieg"], "kaempfe": e["kaempfe"], "runden": e["runden"], "hunger": hunger, "verz": nverz, "menschen": l.menschen().size(), "tote": e["tote"].size(), "rest": float(essen_summe) / maxf(1, mahl), "reihe": e["reihe"], "art": e["knoten_art"]}

func _init() -> void:
	var n: int = int(OS.get_cmdline_user_args()[0])
	for regel: String in ["basis", "verz", "befehle", "nichts"]:
		var siege: int = 0; var kaempfe: int = 0; var runden: int = 0; var hunger: int = 0; var hl: int = 0; var rest: float = 0.0; var menschen: int = 0
		var nach: Dictionary = {}
		var kaempfe_sieg: int = 0; var runden_sieg: int = 0
		for i: int in n:
			var r: Dictionary = lauf(1000 + i, regel)
			if r["sieg"]:
				siege += 1; kaempfe_sieg += r["kaempfe"]; runden_sieg += r["runden"]
			kaempfe += r["kaempfe"]; runden += r["runden"]; hunger += r["hunger"]; rest += r["rest"]; menschen += r["menschen"]
			if r["hunger"] > 0: hl += 1
			var key: int = mini(3, r["verz"])
			var d: Array = nach.get(key, [0, 0]); d[0] += 1; d[1] += 1 if r["sieg"] else 0; nach[key] = d
		print("REGEL %s: siege %d/%d (%.0f%%) | Kämpfe/Lauf %.1f Runden/Lauf %.1f | bei Sieg: Kämpfe %.1f Runden %.1f | Läufe mit Hunger %d, Hungermahlzeiten/Lauf %.2f | Essen nach Mahlzeit im Mittel %.1f | Menschen am Ende %.1f | nach Zahl Verzögerungskarten [n, siege]: %s" % [regel, siege, n, 100.0 * siege / n, float(kaempfe) / n, float(runden) / n, float(kaempfe_sieg) / maxf(1, siege), float(runden_sieg) / maxf(1, siege), hl, float(hunger) / n, rest / n, float(menschen) / n, nach])
	quit()
