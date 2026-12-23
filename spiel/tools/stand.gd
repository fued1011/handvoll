extends "res://tools/durchlauf.gd"
## Schnelle Standbilder zum Ansehen: Titel, dann je Gegend packen und fahren. Aufruf: -- --stand <ordner> [nummern]
func _lauf() -> void:
	var a := OS.get_cmdline_user_args()
	var i := a.find("--stand") + 2
	var welche: PackedStringArray = a[i].split(",") if a.size() > i else PackedStringArray(["t", "0", "1", "2", "3", "4"])
	await warte(1.2)
	if welche.has("t"):
		await warte(1.0)
		await foto("titel")
	for n in haupt.fahrten.size():
		if not welche.has(str(n)):
			continue
		haupt.nr = n
		haupt.starte()
		var fa: Fahrt = haupt.fahrt
		var r := RandomNumberGenerator.new()
		r.seed = 40 + n
		var b: Array = Loeser.suche(fa.f, r, 500)
		var k: Ladung = b[1]
		var rest := {}
		for x: String in fa.f.rampe:
			rest[x] = int(fa.f.rampe[x]) - k.zaehle(x)
		fa._uebernimm(k, rest)
		haupt.szene.zeit = 0.0
		await warte(1.0)
		await foto("packen_%d" % n)
		fa._los()
		await bis(func() -> bool: return fa.plan.stunde >= 3 or fa.phase == "halt", 40)
		haupt.szene.zeit = haupt.szene.zeit_ziel
		await warte(0.3)
		await foto("fahrt_%d" % n)
	get_tree().quit()
