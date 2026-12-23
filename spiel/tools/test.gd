extends SceneTree
## Regeltests. Erwartet "TESTS OK n/n".
var n := 0
var gut := 0
func ok(x: bool, was: String) -> void:
	n += 1
	if x:
		gut += 1
	else:
		print("FEHLER ", was)

func laufe(r: Raster, s: float) -> Array:
	var aus: Array = []
	for i in int(s * 10):
		aus.append_array(r.schritt(0.1))
	return aus

func _init() -> void:
	# Formen
	ok(Raster.form("axt").size() == 6 and Raster.mass("axt", 1) == Vector2i(4, 2), "Axt dreht")
	var r := Raster.new(15, 9)
	var o := r.lege("ofen", 0, 0)
	ok(o != 0 and r.bei(Vector2i(0, 0)) == o and r.bei(Vector2i(1, 1)) == 0 and r.kammer_bei(Vector2i(1, 1)) == o, "Kammer ist frei, Wand nicht")
	ok(not r.passt("erz", 0, 0, 0) and r.passt("erz", 1, 1, 0) and not r.passt("holz", 3, 1, 0), "Nichts liegt auf der Wand")
	ok(not r.passt("werkbank", 1, 1, 0), "Kein Gerät im Gerät")
	# Ofen
	var e := r.lege("erz", 1, 1)
	var e2 := r.lege("erz", 3, 1)
	laufe(r, 5)
	ok(r.dinge[o].arbeit.size() == 2, "Ofen arbeitet gleichzeitig")
	laufe(r, 6)
	ok(r.zaehle("eisen") == 2 and r.zaehle("erz") == 0, "Erz wird Eisen")
	ok(not r.dinge.has(e) and not r.dinge.has(e2), "Erz ist weg")
	r.lege("kohle", 4, 3)
	laufe(r, 12)
	ok(r.zaehle("stahl") == 1 and r.zaehle("eisen") == 1, "Eisen und Kohle: Stahl")
	# Herausnehmen unterbricht
	var m := r.lege("mehl", 1, 2) if r.passt("mehl", 1, 2, 0) else 0
	if m == 0:
		for i: int in r.inhalt(o):
			r.nimm(i)
		m = r.lege("mehl", 1, 1)
	laufe(r, 4)
	ok(r.bewege(m, 8, 4, 0) and r.dinge[o].arbeit.is_empty(), "Herausnehmen bricht ab")
	# Gerät mit Inhalt verschieben
	r.bewege(m, 1, 1, 0)
	ok(r.bewege(o, 5, 2, 0) and r.geraet_von(m) == o and r.dinge[m].x == 6, "Inhalt wandert mit")
	# Werkbank: das größere Rezept gewinnt, auch wenn Holz später kommt
	r = Raster.new(15, 9)
	var w := r.lege("werkbank", 0, 0)
	r.lege("eisen", 0, 0)
	laufe(r, 2)
	ok(r.dinge[w].arbeit.is_empty(), "Eisen allein wartet auf mehr")
	ok(Raster.rezepte_fuer("werkbank").all(func(q: Array) -> bool: return q[1].size() > 1), "Werkbank fängt nie mit einer Zutat an")
	r.lege("holz", 0, 1)
	laufe(r, 2)
	ok(r.dinge[w].arbeit.size() == 1 and r.dinge[w].arbeit[0].rez[2] == "axt", "Holz dazu: Axt")
	laufe(r, 8)
	ok(r.zaehle("axt") == 1 and r.dinge.size() == 2, "Axt fertig")
	r = Raster.new(15, 9)
	w = r.lege("werkbank", 0, 0)
	r.lege("eisen", 0, 0)
	r.lege("holz", 0, 1)
	laufe(r, 3)
	r.lege("holz", 0, 2)
	laufe(r, 10)
	ok(r.zaehle("schild") == 1 and r.zaehle("axt") == 0, "Zweites Holz macht aus der Axt noch einen Schild")
	# Jedes Rezept lässt sich in seinem Gerät wirklich ausführen
	for q: Array in Raster.spiel().rezepte:
		var k := Raster.new(15, 9)
		var g := k.lege(q[0], 0, 0)
		var alle := true
		for a: String in q[1]:
			var p := k._platz_in(g, a, Vector2i(-1, -1), 0)
			alle = alle and not p.is_empty() and k.lege(a, p[0], p[1], p[2]) != 0
		laufe(k, float(q[3]) + 3.0)
		ok(alle and k.zaehle(Raster.ergebnis(q)[0]) == Raster.ergebnis(q).size(), "Rezept %s" % str(q))
	# Blasebalg, Erzeuger, Greifer
	r = Raster.new(18, 12)
	o = r.lege("ofen", 0, 0)
	ok(is_equal_approx(r.tempo(o), 1.0) and r.lege("blasebalg", 6, 3) != 0 and r.tempo(o) > 1.5, "Blasebalg macht schneller")
	r.lege("pilzkiste", 0, 8)
	laufe(r, 40)
	ok(r.zaehle("pilz") >= 3, "Pilze wachsen")
	r = Raster.new(18, 12)
	o = r.lege("ofen", 0, 0)
	var gr := r.lege("greifer", 6, 1)
	w = r.lege("werkbank", 8, 0)
	r.lege("erz", 1, 1)
	var log := laufe(r, 25)
	ok(gr != 0 and w != 0 and log.any(func(z: Dictionary) -> bool: return z.t == "griff") and r.geraet_von(r.dinge.values().filter(func(t: Dictionary) -> bool: return t.art == "eisen")[0].id) == w, "Greifer bringt Eisen vom Ofen zur Werkbank")
	# Laden
	var l := Laden.neu(5)
	ok(l.leute.size() == 3 and l.raster.zaehle("erz") == 2, "Anfang")
	var id := l.kaufe("mehl", 8, 0, 0)
	ok(id != 0 and l.gold == 16 and l.gib_zurueck(id) == 4 and l.gold == 20, "Kaufen und zurückgeben")
	id = l.raster.lege("eisen", 8, 0)
	ok(l.gib(id, 1) == -1 and l.gib(id, 0) == 16 and l.gold == 36 and l.leute[0].weg, "Bestellung erfüllt")
	l.waehle(0)
	l.fahr_los()
	var s := l.sichere()
	var l2 := Laden.lade(s)
	ok(l2 != null and l2.sichere() == s, "Speichern und laden")
	for i in 700:
		l.schritt(0.1)
	ok(l.phase == "ort" and l.halt == 1 and l.ort.geraete.has("werkbank"), "Ankunft mit Werkbank im Angebot")
	# Jeder Satz passt auf den Zettel
	for a: String in Raster.spiel().saetze:
		for x: String in Raster.spiel().saetze[a]:
			ok(x.length() <= 40, "Satz zu lang: " + x)
	for q: Dictionary in Laden.neu(1).leute:
		ok(q.satz.length() <= 40, "Satz am ersten Halt zu lang: " + q.satz)
	# Zufallsproben: Raster bleibt stimmig
	for wurf in 30:
		var z := RandomNumberGenerator.new()
		z.seed = wurf
		var k := Raster.new(15, 12)
		var arten: Array = Raster.alle().keys()
		for i in 300:
			if z.randf() < 0.5:
				k.lege(arten[z.randi() % arten.size()], z.randi() % 15, z.randi() % 12, z.randi() % 4)
			elif not k.dinge.is_empty():
				var x: int = k.dinge.keys()[z.randi() % k.dinge.size()]
				if z.randf() < 0.3 and (not k.dinge[x].has("arbeit") or k.inhalt(x).is_empty()):
					k.nimm(x)
				else:
					k.bewege(x, z.randi() % 15, z.randi() % 12, z.randi() % 4)
			k.schritt(0.4)
		var soll := PackedInt32Array()
		soll.resize(15 * 12)
		var doppelt := false
		for t: Dictionary in k.dinge.values():
			for q: Vector2i in Raster.form(t.art, t.d):
				if not Raster._in_kammer(t.art, q):
					var f: int = (q.y + t.y) * 15 + q.x + t.x
					doppelt = doppelt or soll[f] != 0
					soll[f] = t.id
		ok(not doppelt and soll == k.feld, "Raster stimmig %d" % wurf)
	print("TESTS %s %d/%d" % ["OK" if gut == n else "FEHLER", gut, n])
	quit()
