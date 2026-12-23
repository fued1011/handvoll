extends "res://tools/durchlauf.gd"
## Schnelle Bilder ohne Klicks. Aufruf: -- --stand <ordner> [t,b,k,s,0,1,2] [--ganz] [--boss]
## t Titel, b Brief, k Umbaukarten, s Startwahl, f Frachtbuch, Zahl = Region mit gefülltem Wagen
func _lauf() -> void:
	var a := OS.get_cmdline_user_args()
	var i := a.find("--stand") + 2
	var was: PackedStringArray = a[i].split(",")
	haupt.merk.gelernt = true
	haupt.merk.still = true
	await warte(2.0)
	if was.has("m"):
		haupt.REISE = "user://klicktest_reise.txt"
		await _menue_test()
	if was.has("l"):
		await _lehre_test()
	if was.has("t"):
		await foto("titel")
	if was.has("f"):
		for x: String in ["stahl", "glut", "rauchfleisch", "axt", "kohle"]:
			haupt.merk.entdeckt[x] = true
		haupt._buch()
		await warte(0.6)
		await foto("buch")
	if was.has("s"):
		haupt._aufbruch()
		await warte(1.6)
		await foto("start")
	if was.has("b"):
		haupt.lauf = Lauf.neu(0, 0, 3)
		haupt._brief()
		await warte(4.0)
		await foto("brief")
	for n in 3:
		if not was.has(str(n)):
			continue
		var l := Lauf.neu(0, 0, 11 + n)
		for q in n:
			while l.ausbau < q * 2 + 2:
				l.baue_aus()
			l.umbauten[["eiskeller", "gussform"][q]] = true
			l.fahrt = 4
			l.naechste_region()
		l.gold = [80, 210, 500][n]
		if a.has("--boss"):
			l.fahrt = 3
			l._wuerfle_ziele()
		var r := RandomNumberGenerator.new()
		r.seed = 5
		var beste: Array = load("res://tools/reise.gd").suche_fuer(l, 500, r)
		for id: int in beste[0].dinge:
			if id >= l.ladung.naechste_id:
				l.gekauft[id] = 1
		l.ladung = beste[0]
		l.gold -= beste[1]
		haupt.lauf = l
		haupt._betritt()
		await warte(2.2)
		await foto("markt_%d" % n)
		var fa: Fahrt = haupt.fahrt
		fa._los()
		await bis(func() -> bool: return fa.plan.stunde >= 3 or fa.phase == "halt", 40)
		await warte(0.4)
		await foto("fahrt_%d" % n)
		if a.has("--ganz"):
			await bis(func() -> bool:
				if fa.phase == "halt":
					fa._los()
				return fa.phase == "packen", 120)
			await warte(1.4)
			await foto("ankunft_%d" % n)
			if fa.knopf_verkauf.visible:
				fa.verkaufe_alles()
			await warte(1.6)
			await foto("verkauft_%d" % n)
		if was.has("k"):
			l.gold += 2000
			haupt._zahltag()
			await warte(1.6)
			await foto("karten")
			break
	get_tree().quit()
