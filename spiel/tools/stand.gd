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
		if a.has("--knall"):      # absichtlich gefährlich gepackt
			k = Ladung.new(k.b, k.h)
			for q: Array in [["becken", 1, 2, 0], ["pulver", 3, 2, 0], ["kohle", 2, 2, 0], ["erz", 1, 1, 0], ["eis", 2, 1, 0], ["erz", 3, 1, 0], ["fleisch", 4, 1, 0], ["eis", 5, 1, 0], ["holz", 2, 3, 0], ["erz", 1, 3, 0], ["pilz", 0, 2, 0]]:
				k.lege(q[0], q[1], q[2], q[3])
		var rest := {}
		for x: String in fa.f.rampe:
			rest[x] = int(fa.f.rampe[x]) - k.zaehle(x)
		fa._uebernimm(k, rest)
		haupt.szene.zeit = 0.0
		await warte(1.0)
		await foto("packen_%d" % n)
		if a.has("--raub"):
			fa.ausgang = "b"
		fa._los()
		await bis(func() -> bool: return fa.plan.stunde >= 3 or fa.phase == "halt", 40)
		haupt.szene.zeit = haupt.szene.zeit_ziel
		await warte(0.3)
		await foto("fahrt_%d" % n)
		if a.has("--ganz"):
			await bis(func() -> bool:
				if fa.phase == "halt":
					fa._los()
				return fa.phase == "ende", 120)
			await warte(2.2)
	get_tree().quit()
