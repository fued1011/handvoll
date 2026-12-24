extends "res://tools/durchlauf.gd"
## Schnelle Bilder. Aufruf: -- --stand <ordner> t,a,0,1,2  (t Titel, a erster Halt, Zahl = Gegend mit vollem Wagen)
func _lauf() -> void:
	var a := OS.get_cmdline_user_args()
	var was: PackedStringArray = a[a.find("--stand") + 2].split(",")
	haupt.REISE = "user://klicktest_reise.txt"
	await warte(1.5)
	if was.has("t"):
		await foto("titel")
	if was.has("b"):
		haupt.merk.tiere = {"eule": 2, "fuchs": 1, "baer": 3, "ferkel": 1, "schnecke": 1, "rabe": 2, "hahn": 1}
		haupt._tierbuch()
		await maus(Vector2(330, 60))
		await warte(0.5)
		await foto("buch")
		haupt.laden = Laden.neu(3)
		for tier: String in haupt.merk.tiere:
			haupt.laden.behalte(tier)
		haupt.laden.bilanz.merge({"verdient": 4210, "bedient": 38, "verpasst": 4, "bestes": "runenschwert", "wert": 612}, true)
		haupt._ende(true)
		await warte(2.0)
		await foto("ende")
	if was.has("a"):
		await _anfang()
	if was.has("e"):
		haupt.laden = Laden.neu(5)
		haupt.laden.region = 2
		haupt.laden.behalte("eule")
		haupt._betritt()
		haupt._ende(true)
		await warte(1.5)
		await _schluss()
		print("SCHLUSS fehler=%d" % fehler)
	if was.has("c"):
		await _vorfuehren()
	for n in 3:
		if not was.has(str(n)):
			continue
		var l := Laden.neu(21 + n)
		l.gold = 900
		l.halt = 1
		for q in n:
			l.naechste_region()
		for q in [0, 2, 3][n]:
			l.baue_aus()
		l._geraete_im_angebot()
		for x: Array in [[["werkbank", 9, 0]], [["werkbank", 0, 0], ["kessel", 7, 5], ["blasebalg", 6, 0]], [["werkbank", 0, 0], ["kessel", 13, 9], ["blasebalg", 7, 8], ["greifer", 5, 1], ["bienen", 15, 0], ["pilzkiste", 13, 4]]][n]:
			l.raster.lege(x[0], x[1], x[2], 0)
		l._wuerfle_ziele()
		haupt.laden = l
		haupt._betritt()
		var b := Bot.new(l, 1.0)
		l.leute = []
		sp()._naechste_person()
		if n == 2:                       # die vollste Planung: drei Ziele, sechs Leute
			l.halt = 2
			l._wuerfle_ziele()
			l.waehle(0)
		b.plane()
		for i in 40:
			b.tu()
		await warte(1.2)
		await foto("plan_%d" % n)
		sp().fahr_los()
		await warte(4.0)
		await foto("fahrt_%d" % n)
		l._event_bei = l.uhr - 0.1
		await warte(2.0)
		await foto("begegnung_%d" % n)
		for i in 3000:
			l.schritt(0.02)
			if i % 30 == 0:
				b.tu()
			if l.phase == "ort":
				break
		sp()._ereignis({"t": "angekommen"})
		await warte(3.0)
		await foto("tiere_%d" % n)
		for tier: String in [["hahn", "eule"], ["salamander", "ferkel", "gans", "rabe"], ["baer", "fuchs", "bock", "katze", "igel", "schnecke"]][n]:
			l.behalte(tier)
		haupt._weg_tafel()
		for t: Dictionary in l.raster.dinge.values():
			if not t.has("arbeit"):
				t["g"] = t.id % 4
		l.kette = 3
		l.kette_t = 5.0
		sp()._schild = 3.0
		await warte(0.7)
		await foto("ort_%d" % n)
		l.leute[0] = l._bestellung(l.leute[0].wer, "axt", 1, 60)
		var ap := l.raster.platz_fuer("axt")
		if not ap.is_empty():
			var ai := l.raster.lege("axt", ap[0], ap[1], ap[2])
			l.raster.dinge[ai]["g"] = 2
			sp().wer = 0
			sp()._gib(ai, 0)
			await warte(0.75)
			await foto("verkauf_%d" % n)
			await warte(0.55)
			await foto("muenzen_%d" % n)
	get_tree().quit()

## Für den Clip: Ankunft, ein Tier darf bleiben, dann alles in einem Rutsch verkaufen. Mit echten Mausereignissen.
func _vorfuehren() -> void:
	var l := Laden.neu(22)
	l.region = 1
	l.halt = 1
	l.gold = 214
	l.baue_aus()
	l.baue_aus()
	for x: Array in [["werkbank", 0, 0], ["kessel", 7, 3], ["blasebalg", 5, 0]]:
		l.raster.lege(x[0], x[1], x[2], 0)
	for tier: String in ["bock", "salamander", "rabe", "eule", "bock"]:
		l.behalte(tier)
	l.gold = 214
	l._wuerfle_ziele()
	l.waehle(0)
	l.ziele[0].lage = "krieg"
	l.ziele[0].leute = [l._bestellung("yrsa", "axt", 1, 41), l._bestellung("kuno", "schwert", 1, 78), l._bestellung("bolko", "hufeisen", 2, 27), l._wunsch("hedda", "eisen")]
	for x: Array in [["axt", 1], ["schwert", 2], ["hufeisen", 1], ["hufeisen", 0], ["schild", 2]]:
		var p := l.raster.platz_fuer(x[0])
		if not p.is_empty():
			l.raster.dinge[l.raster.lege(x[0], p[0], p[1], p[2])]["g"] = x[1]
	l.phase = "fahrt"
	l.dauer = 45.0
	l.uhr = 3.0
	l._event_bei = -1.0
	haupt.laden = l
	haupt._betritt()
	await bis(func() -> bool: return haupt._tafel != null, 12.0)
	l.passagiere = ["gans", "fuchs", "katze"]
	haupt._zeige_passagiere()
	await warte(0.9)
	await maus(haupt._tafel.get_child(1)._platz(1).get_center())
	await warte(0.7)
	await maus(haupt._tafel.get_child(1)._platz(0).get_center())
	await warte(0.9)
	await klick(haupt._tafel.get_child(1)._platz(0).get_center())
	await warte(2.6)
	for a: String in ["hufeisen", "hufeisen", "axt", "schild", "schwert"]:
		if finde(a) != 0:
			await ziehe(im_wagen(finde(a)), fenster())
			await warte(0.75)
	await warte(2.5)
