extends "res://tools/durchlauf.gd"
## Schnelle Bilder. Aufruf: -- --stand <ordner> t,a,0,1,2  (t Titel, a erster Halt, Zahl = Gegend mit vollem Wagen)
func _lauf() -> void:
	var a := OS.get_cmdline_user_args()
	var was: PackedStringArray = a[a.find("--stand") + 2].split(",")
	haupt.REISE = "user://klicktest_reise.txt"
	await warte(1.5)
	if was.has("t"):
		await foto("titel")
	if was.has("a"):
		await _anfang()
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
		await warte(3.4)
		await foto("ort_%d" % n)
	get_tree().quit()
