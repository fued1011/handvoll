extends SceneTree
## Bots über ganze Läufe. Aufruf: godot --headless --path spiel -s tools/sim.gd -- [läufe] [bot]
## Erfolgsmarke: SIM OK

const Inhalt := preload("res://core/inhalt.gd")
const Lauf := preload("res://core/lauf.gd")
const Bot := preload("res://core/bot.gd")
const BotKampf := preload("res://core/bot_kampf.gd")
const Politik := preload("res://tools/sim_politik.gd")
const Stark := preload("res://core/bot_stark.gd")
const BOTS: Array[String] = ["zufall", "faust", "voraus", "stark"]
const FAMILIEN: Array[String] = ["stark:jaeger", "stark:schmiede", "stark:bauern", "stark:raufbolde"]

var stufe: int = 0


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var laeufe: int = int(args[0]) if args.size() > 0 else 300
	var bots: Array = [args[1]] if args.size() > 1 else BOTS
	stufe = int(args[2]) if args.size() > 2 else 0
	if args.size() > 1 and args[1] == "familien":
		bots = FAMILIEN
	var haenger: int = 0
	if args.size() > 1 and args[1] == "politik":
		bots = []
		haenger += Politik.miss(laeufe)
	for art: String in bots:
		haenger += _bot(art, laeufe)
	if args.size() <= 1:
		haenger += Politik.miss(mini(laeufe, 60))
	if haenger == 0:
		print("SIM OK laeufe=%d bots=%d" % [laeufe, bots.size()])
	else:
		print("SIM FEHLER haenger=%d" % haenger)
	quit()


func _bot(art: String, laeufe: int) -> int:
	var siege: int = 0
	var haenger: int = 0
	var enden: Dictionary = {}          # "reihe art" -> Anzahl
	var dorf_nach: Dictionary = {}      # reihe -> [summe, anzahl]
	var runden: Dictionary = {}         # stufe -> [summe, anzahl]
	var wunden: int = 0
	var tote: int = 0
	var karten: Dictionary = {}         # id -> [läufe mit, siege mit]
	var haeuser: Dictionary = {}
	var erster_hart: Array = [0, 0, 0, 0, 0]   # erreicht, verloren, dorfschaden, verwundet, tot
	var anfuehrer: Dictionary = {}
	var lang: int = 0
	var kaempfe: int = 0
	var frueh: Array = [0, 0, 0]              # Reihen 0 bis 3: Läufe, Dorfleben danach, Verwundungen
	BotKampf.mess = {"hand": 0, "tot": 0, "runden": 0, "karten": 0, "leer": 0}
	Stark.mess = {"runden": 0, "wahl": 0}
	var summe: Array = [0, 0, 0]              # Kämpfe, Runden, Kartenwahlen über alle Läufe
	for i: int in laeufe:
		var l: RefCounted = Lauf.new()
		l.beginne(1000 + i, stufe)
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 77 + i
		Bot.spiele_lauf(l, art, rng)
		if l.phase() != "ende":
			haenger += 1
			continue
		var e: Dictionary = l.ende_ansicht()
		var sieg: bool = e["sieg"]
		summe[0] += int(e["kaempfe"])
		summe[1] += int(e["runden"])
		summe[2] += l.gewaehlt.size()
		siege += 1 if sieg else 0
		if not sieg:
			var s: String = "%02d %s" % [int(e["reihe"]), e["knoten_art"]]
			enden[s] = int(enden.get(s, 0)) + 1
		var hart_gesehen: bool = false
		var frueh_dorf: int = -1
		for v: Dictionary in l.verlauf:
			if int(v["runden"]) > 55:
				haenger += 1
			kaempfe += 1
			lang += 1 if int(v["runden"]) >= Inhalt.zahl_int("zermuerbung_ab") else 0
			if int(v["reihe"]) <= 3 and v["sieg"]:
				frueh_dorf = int(v["dorf_leben"])
				frueh[2] += int(v["verwundet"]) + int(v["tot"])
			_plus(dorf_nach, int(v["reihe"]), int(v["dorf_leben"]))
			_plus(runden, v["art"], int(v["runden"]))
			wunden += int(v["verwundet"])
			tote += int(v["tot"])
			if v["art"] == "hart" and not hart_gesehen:
				hart_gesehen = true
				erster_hart[0] += 1
				erster_hart[1] += 0 if v["sieg"] else 1
				erster_hart[2] += int(v["dorfschaden"])
				erster_hart[3] += int(v["verwundet"])
				erster_hart[4] += int(v["tot"])
		if frueh_dorf >= 0 and int(e["reihe"]) > 3:
			frueh[0] += 1
			frueh[1] += frueh_dorf
		var gesehen: Dictionary = {}
		for id: String in l.gewaehlt:
			gesehen[id] = true
		for id: String in gesehen:
			_mit(karten, id, sieg)
		for h: String in l.haeuser:
			_mit(haeuser, h, sieg)
		for k: Dictionary in l.karten + l.tote:
			if Inhalt.karte(k["id"]).get("seltenheit", "") == "anfuehrer" and not gesehen.has(k["id"]):
				_mit(anfuehrer, k["id"], sieg)
	var n: float = maxf(1.0, laeufe)
	print("=== BOT %s · %d Läufe · Stufe %d ===" % [art, laeufe, stufe])
	print("Siegquote: %.1f %% (%d/%d)" % [100.0 * siege / n, siege, laeufe])
	print("Verwundungen je Lauf: %.2f · Tote je Lauf: %.2f" % [wunden / n, tote / n])
	var zeile: String = "Kampflänge (Runden): "
	for stufe: String in runden:
		zeile += "%s %.1f (n=%d)  " % [stufe, float(runden[stufe][0]) / runden[stufe][1], runden[stufe][1]]
	print(zeile)
	print("Je Lauf: Kämpfe %.1f · Runden %.1f · neue Karten %.1f · unspielbare Handkarten zu Rundenbeginn: %.1f %%" % [
		summe[0] / n, summe[1] / n, summe[2] / n, 100.0 * BotKampf.mess["tot"] / maxf(1.0, BotKampf.mess["hand"])])
	var rr: float = maxf(1.0, BotKampf.mess["runden"])
	var zeile2: String = "Runden: gespielte Karten je Runde %.2f · Runden ohne Karte %.1f %%" % [BotKampf.mess["karten"] / rr, 100.0 * BotKampf.mess["leer"] / rr]
	if Stark.mess["runden"] > 0:
		zeile2 += " · Runden mit zwei verschiedenen guten Zugfolgen %.1f %%" % (100.0 * Stark.mess["wahl"] / Stark.mess["runden"])
	print(zeile2)
	print("Erste vier Reihen: Dorfleben danach %.1f (n=%d), Gefallene je Lauf %.2f · Kämpfe mit Zermürbung: %.1f %%" % [
		frueh[1] / maxf(1.0, frueh[0]), frueh[0], frueh[2] / n, 100.0 * lang / maxf(1.0, kaempfe)])
	if erster_hart[0] > 0:
		var h: float = erster_hart[0]
		print("Erster harter Gegner: erreicht %d, dort verloren %.1f %%, Dorfschaden %.1f, Verwundete %.2f, Tote %.2f" % [
			erster_hart[0], 100.0 * erster_hart[1] / h, erster_hart[2] / h, erster_hart[3] / h, erster_hart[4] / h])
	zeile = "Dorfleben nach Kampf in Reihe: "
	var reihen: Array = dorf_nach.keys()
	reihen.sort()
	for r: int in reihen:
		zeile += "%d:%.0f " % [r, float(dorf_nach[r][0]) / dorf_nach[r][1]]
	print(zeile)
	zeile = "Niederlagen bei (Reihe Art: Anzahl): "
	var orte: Array = enden.keys()
	orte.sort()
	for o: String in orte:
		zeile += "%s: %d · " % [o, enden[o]]
	print(zeile)
	_tabelle("Anführer", anfuehrer)
	_tabelle("Karten (gewählt in Läufen, Siegquote damit)", karten)
	_tabelle("Häuser", haeuser)
	return haenger


func _plus(d: Dictionary, s: Variant, wert: int) -> void:
	if not d.has(s):
		d[s] = [0, 0]
	d[s][0] += wert
	d[s][1] += 1


func _mit(d: Dictionary, id: String, sieg: bool) -> void:
	if not d.has(id):
		d[id] = [0, 0]
	d[id][0] += 1
	d[id][1] += 1 if sieg else 0


func _tabelle(titel: String, d: Dictionary) -> void:
	var ids: Array = d.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		return float(d[a][1]) / d[a][0] > float(d[b][1]) / d[b][0])
	var zeile: String = titel + ": "
	for id: String in ids:
		zeile += "%s %d/%.0f%%  " % [id, d[id][0], 100.0 * d[id][1] / d[id][0]]
	print(zeile)
