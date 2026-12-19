extends RefCounted
## Politiken für die Kartenwahl (aus der unabhängigen Prüfung, docs/pruefung/meinsim.gd).
## Der Kampf läuft wie der starke Bot, nur die Wahl der Karten folgt einer festen Regel:
## basis (wie der Bot), menschen (nimmt den Menschen, solange Essen für alle und 4 Reserve da ist), befehle (nie Menschen),
## nichts (keine Beutekarte, kein Zuzug), verz (sammelt Verzögerungskarten).

const Lauf := preload("res://core/lauf.gd")
const Bot := preload("res://core/bot.gd")
const BotKampf := preload("res://core/bot_kampf.gd")
const VERZ: Array[String] = ["netz", "stolperdraht"]
const KONTROLLE: Array[String] = ["verband", "schildwall"]   # Vergleich: zwei gewöhnliche Befehle ohne Verzögerung
const REGELN: Array[String] = ["basis", "menschen", "befehle", "nichts", "verz"]


static func lauf(startwert: int, regel: String) -> Dictionary:
	var l: RefCounted = Lauf.new()
	l.beginne(startwert)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = startwert * 31 + 7
	var hunger: int = 0
	var wahlen: int = 0
	for schritt: int in 800:
		var p: String = l.phase()
		if p == "ende":
			break
		if p == "mahlzeit" and int(l.mahlzeit_ansicht()["fehlt"]) > 0:
			hunger += 1
		if p == "beute":
			wahlen += 1
			var k: Array = l.beute_ansicht()["karten"]
			var wahl: int = -2
			if regel == "verz" or regel == "befehle":
				for i: int in k.size():
					if VERZ.has(k[i]["id"]):
						wahl = i
			if wahl == -2 and regel == "befehle":
				wahl = 1 if k[1]["art"] == "befehl" else -1
			if regel == "menschen":   # nimmt den Menschen, solange das Dorf ihn ernähren kann
				var m: Dictionary = l.mahlzeit_ansicht()
				wahl = 0 if k[0]["art"] == "mensch" and int(m["essen"]) >= int(m["portionen"]) + 4 else -2
			if regel == "nichts":
				wahl = -1
			if wahl != -2:
				l.beute_waehle(wahl)
				continue
		if p == "zuzug" and (regel == "befehle" or regel == "nichts"):
			l.zuzug_waehle(-1)
			continue
		if p == "haendler" and (regel == "verz" or regel == "befehle"):
			var h: Dictionary = l.haendler_ansicht()
			for i: int in (h["karten"] as Array).size():
				if VERZ.has(h["karten"][i]["karte"]["id"]) and h["karten"][i]["bezahlbar"]:
					l.haendler_kaufe("karte", i)
		Bot.schritt_tun(l, "stark", rng)
	var e: Dictionary = l.ende_ansicht()
	var verz: int = l.karten.filter(func(c: Dictionary) -> bool: return VERZ.has(c["id"])).size()
	var kontrolle: int = l.karten.filter(func(c: Dictionary) -> bool: return KONTROLLE.has(c["id"])).size()
	return {"sieg": e["sieg"], "kaempfe": e["kaempfe"], "runden": e["runden"], "hunger": hunger, "verz": verz, "kontrolle": kontrolle,
		"menschen": l.menschen().size(), "wahlen": wahlen, "fertig": l.phase() == "ende"}


## Gibt je Regel eine Zeile aus. Rückgabe: Zahl der Läufe, die nicht endeten.
static func miss(laeufe: int) -> int:
	var offen: int = 0
	var mit: Array = [0, 0]
	var ohne: Array = [0, 0]
	var k_mit: Array = [0, 0]
	var k_ohne: Array = [0, 0]
	for regel: String in REGELN:
		var s: Dictionary = {"sieg": 0, "kaempfe": 0, "runden": 0, "hunger": 0, "menschen": 0, "wahlen": 0}
		for i: int in laeufe:
			var r: Dictionary = lauf(1000 + i, regel)
			offen += 0 if r["fertig"] else 1
			for feld: String in s:
				s[feld] += int(r[feld])
			if regel == "basis" or regel == "verz":   # nur Läufe, die sonst gleich wählen
				var ziel: Array = mit if int(r["verz"]) >= 2 else ohne
				ziel[0] += 1
				ziel[1] += 1 if r["sieg"] else 0
			if regel == "basis" or regel == "menschen":
				var kz: Array = k_mit if int(r["kontrolle"]) >= 2 else k_ohne
				kz[0] += 1
				kz[1] += 1 if r["sieg"] else 0
		var n: float = maxf(1.0, laeufe)
		print("POLITIK %-8s Sieg %5.1f %% (%d/%d) · Kämpfe %.1f · Kartenwahlen %.1f · Runden %.1f · Hungermahlzeiten %.2f · Menschen am Ende %.1f" % [
			regel, 100.0 * s["sieg"] / n, s["sieg"], laeufe, s["kaempfe"] / n, s["wahlen"] / n, s["runden"] / n, s["hunger"] / n, s["menschen"] / n])
	print("VERZÖGERUNG (Politiken basis und verz) mit 2+ Karten: %.1f %% (%d/%d) · sonst: %.1f %% (%d/%d)" % [
		100.0 * mit[1] / maxf(1.0, mit[0]), mit[1], mit[0], 100.0 * ohne[1] / maxf(1.0, ohne[0]), ohne[1], ohne[0]])
	print("KONTROLLE (Politiken basis und menschen) mit 2+ Karten aus Verbinden/Schildwall: %.1f %% (%d/%d) · sonst: %.1f %% (%d/%d)" % [
		100.0 * k_mit[1] / maxf(1.0, k_mit[0]), k_mit[1], k_mit[0], 100.0 * k_ohne[1] / maxf(1.0, k_ohne[0]), k_ohne[1], k_ohne[0]])
	return offen
