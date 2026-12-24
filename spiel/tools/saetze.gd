extends SceneTree
## Misst mit der echten Schrift, ob jeder Satz auf den Zettel passt (drei Zeilen über der Ware).
## godot --headless --path spiel -s tools/saetze.gd   erwartet: SAETZE OK
func _init() -> void:
	var alle := {}
	for a: String in Raster.spiel().saetze:
		for x: String in Raster.spiel().saetze[a]:
			alle[x] = true
	for q: Dictionary in Laden.neu(1, true).leute:
		alle[q.satz] = true
	for wurf in 400:
		var l := Laden.neu(wurf)
		l.region = wurf % 3
		l.halt = 2
		l._wuerfle_ziele()
		l.waehle(0)
		l.fahr_los()
		var b := l._begegnung()
		if b.has("satz"):
			alle[b.satz] = true
	var schlecht := 0
	for x: String in alle:
		var n := Stil.absatz(null, x, Vector2.ZERO, Spielbild.ZETTEL.size.x - 18, 19, Color.WHITE, false, true)
		if n > 3:
			schlecht += 1
			print("ZU LANG (%d Zeilen): %s" % [n, x])
	for k: Dictionary in Raster.spiel().klassen.values():
		for x: String in k.saetze:
			alle[x] = true
			if Stil.absatz(null, x, Vector2.ZERO, Spielbild.ZETTEL.size.x - 18, 19, Color.WHITE, false, true) > 3:
				schlecht += 1
				print("ZU LANG: ", x)
	for a: String in Raster.alle():
		if Raster.ist_tier(a):
			for st in [1, 2, 3]:
				var x := Raster.tiersatz(a, st)
				alle[x] = true
				if Stil.absatz(null, x, Vector2.ZERO, 114, 19, Color.WHITE, true, true) > 4:
					schlecht += 1
					print("KARTE ZU VOLL: ", x)
	print("SAETZE %s %d" % ["OK" if schlecht == 0 else "FEHLER", alle.size()])
	quit()
