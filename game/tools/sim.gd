extends SceneTree
# Hängertest: der schlichte Bot spielt viele Frühlinge über den Regelkern.
# Aufruf: godot --headless --path game -s tools/sim.gd -- <läufe>      Erfolgsmarke: SIM OK laeufe=<n>

const Inhalt = preload("res://core/inhalt.gd")
const Lauf = preload("res://core/lauf.gd")
const Abend = preload("res://core/abend.gd")
const Bot = preload("res://core/bot.gd")

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 200
	var inh := Inhalt.alles("fruehling")
	var hoefe := ["speicher", "brunnen", "scheune"]
	var p1 := ["H", "O", "F"]
	var p2 := ["I", "U", "S"]
	var geschafft := 0
	var zuege := 0
	var tote := 0
	var haenger := 0
	for i in n:
		var l = Lauf.neu(inh, hoefe[i % 3], p1[(i / 3) % 3], p2[(i / 9) % 3], i + 1)
		while not l.verloren and not l.kapitel_vorbei():
			var d = l.morgen()
			var schritte := 0
			while schritte < 40:
				var zg: Dictionary = Bot.naechster(d)
				if zg.is_empty():
					break
				d.tu(zg)
				schritte += 1
				zuege += 1
			if schritte >= 40:
				haenger += 1
				print("FEHLER Tag endet nicht: Lauf %d Tag %d" % [i, l.tag])
			var f: int = Bot.feuer(d)
			Abend.abend(l, d, f, Bot.feuer(d, f), {"saat": i % 2 == 0})
			if l.halt_faellig():
				var k: Array = l.zuzug_kandidaten()
				if i % 4 != 0 and not k.is_empty():
					l.zuzug(k[i % k.size()])
				l.weg = (i / 2) % 2
		geschafft += 0 if l.verloren else 1
		for w in l.wund:
			tote += 1 if w == 2 else 0
	print("BOT schlicht: %d von %d Frühlingen geschafft, %.1f Züge je Lauf, %.2f Tote je Lauf" % [geschafft, n, float(zuege) / n, float(tote) / n])
	if haenger == 0:
		print("SIM OK laeufe=%d" % n)
	quit()
