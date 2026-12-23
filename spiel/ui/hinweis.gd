class_name Hinweis
extends Node2D
## Steckbrief: Name, Preis hier und am Ziel, und was Hitze, Nässe, Kälte, Rauch oder Zeit daraus machen. Bilder statt Sätze.
static var entdeckt := {}
var art := ""
var hier := -1
var dort := -1
var titel := ""              # freier Text statt Ding (Umbauten)
var text := ""
var rezept := false
var _zeilen: Array = []

## Wie man eine Ware macht, vom Rohstoff an: [Zutat, Kraft oder zweite Zutat, Ergebnis].
static func herstellung(a: String, tiefe := 0) -> Array:
	var s := Ladung.stoff(a)
	if s.get("roh", false) or tiefe > 5:
		return []
	for z: Array in Ladung.rezepte():
		if z[0] == a:
			return _dazu(herstellung(z[1], tiefe + 1), herstellung(z[2], tiefe + 1)) + [[z[1], "+" + z[2], a]]
	var best: Array = []
	var alle := Ladung.stoffe()
	for q: String in alle:
		if alle[q].get("boss", false):
			continue
		for k: String in ["hitze", "naesse", "rauch", "kaelte", "kalt"]:
			if alle[q].has(k) and (alle[q][k][1] as Array).has(a) and q != a:
				if best.is_empty() or (alle[q].get("roh", false) and not alle[best[0]].get("roh", false)):
					best = [q, k]
	if best.is_empty():
		return []
	var aus := herstellung(best[0], tiefe + 1)
	if best[1] == "naesse":
		aus = _dazu(aus, [["eis", "hitze", "wasser"]])
	elif best[1] == "rauch":
		aus = _dazu(aus, [["holz", "hitze", "rauch"]])
	return aus + [[best[0], best[1], a]]

static func _dazu(a: Array, b: Array) -> Array:
	return a + b.filter(func(z: Array) -> bool: return not a.has(z))

static func rohstoffe(a: String) -> Array:
	var aus: Array = []
	for z: Array in herstellung(a):
		for q: String in [z[0], z[1].trim_prefix("+")]:
			if Ladung.stoffe().has(q) and Ladung.stoff(q).get("roh", false):
				aus.append(q)
	return aus

func zeige_rezept(a: String, bei: Vector2, d: int) -> void:
	titel = ""
	art = a
	hier = -1
	dort = d
	text = ""
	rezept = true
	_zeilen = herstellung(a)
	_stelle(bei)

func zeige_text(t: String, x: String, bei: Vector2) -> void:
	rezept = false
	titel = t
	text = x
	art = "-"
	_zeilen.clear()
	_stelle(bei)

func zeige(a: String, bei: Vector2, h := -1, d := -1) -> void:
	titel = ""
	rezept = false
	hier = h
	dort = d
	if a == "":
		visible = false
		art = ""
		return
	art = a
	var s := Ladung.stoff(a)
	text = s.get("text", "")
	_zeilen.clear()
	for k: String in ["hitze", "naesse", "kaelte", "rauch", "kalt", "zeit"]:
		if s.has(k):
			var wird: Array = (s[k][1] as Array).duplicate()
			if k == "naesse" and s.has("dazu_naesse"):
				wird = [a, s.dazu_naesse]
			if k == "hitze" and s.has("dazu"):
				wird.append(s.dazu)
			_zeilen.append([k, int(s[k][0]), wird])
	if s.has("frisch"):
		_zeilen.append(["kaelte", 0, [a]])
	for z: Array in Ladung.rezepte():          # was man an der Werkbank daraus machen kann
		if z[1] == a or z[2] == a:
			_zeilen.append(["bau", 0, [z[2] if z[1] == a else z[1], z[0]]])
	_stelle(bei)

func _stelle(bei: Vector2) -> void:
	visible = true
	var g := _groesse()
	position = Vector2(clampf(bei.x + 10, 4, Stil.b - g.x - (4 if bei.x < Stil.b - 90 else 120)), clampf(bei.y - g.y - 6, 4, Stil.h - g.y - 4)).floor()
	queue_redraw()

func _name() -> String:
	return titel if titel != "" else Ladung.stoff(art).name

func _groesse() -> Vector2:
	var w := maxf(84.0, Stil.breite(_name(), 21) + 18.0)
	for z: Array in _zeilen if not rezept else []:
		w = maxf(w, 48.0 + 18.0 * maxi(1, z[2].size()) + z[1] * 5.0)
	if text != "":
		w = maxf(w, 132.0)
	var h := 25.0 + 19 * _zeilen.size()
	if titel == "":
		h += (14 if hier >= 0 or dort >= 0 else 0) + (19 if Ladung.stoff(art).has("strahlt") and not rezept else 0)
	if text != "":
		h += Stil.absatz(self, text, Vector2.ZERO, w - 16, 19, Color.WHITE, false, true) * 14 + 4
	return Vector2(w, h)

func _linie(y: float, w: float) -> void:
	draw_rect(Rect2(9, y, w - 18, 0.5), Color("a4703c"))

func _draw() -> void:
	if art == "":
		return
	var g := _groesse()
	var braun := Color("34101a")
	draw_style_box(Stil.flaeche("u_papier", 10), Rect2(Vector2(-2, -2), g + Vector2(5, 5)))
	Stil.schreibe_links(self, _name(), Vector2(8, 13), 21, braun)
	var y := 22.0
	if text != "":
		y += Stil.absatz(self, text, Vector2(8, y + 7), g.x - 16, 19, Color("5c3228")) * 14 + 4
	if titel != "":
		return
	var s := Ladung.stoff(art)
	if hier >= 0 or dort >= 0:                 # Preis hier -> Preis am Ziel
		var x := 9.0
		Stil.zeichne(self, "z_muenze", Vector2(x + 6, y + 6))
		x += 17
		if hier >= 0:
			Stil.schreibe_links(self, str(hier), Vector2(x, y + 6), 19, braun)
			x += Stil.breite(str(hier), 19) + 4
		if dort >= 0:
			_pfeil(Vector2(x, y + 6), braun)
			Stil.schreibe_links(self, str(dort), Vector2(x + 14, y + 6), 19, Color("37502f") if dort > hier else Color("942a24"))
		y += 14
	if rezept:
		for z: Array in _zeilen:
			_linie(y, g.x)
			Stil.zeichne(self, "s_" + z[0], Vector2(17, y + 11))
			Stil.schreibe(self, "+", Vector2(30, y + 10), 19, braun)
			var k: String = z[1]
			Stil.zeichne(self, "s_" + k.trim_prefix("+") if k.begins_with("+") else "z_zeit" if k == "kalt" else "z_" + k, Vector2(43, y + 11))
			_pfeil(Vector2(53, y + 11), braun)
			Stil.zeichne(self, "s_" + z[2], Vector2(75, y + 11))
			y += 19
		return
	if s.has("strahlt"):
		_linie(y, g.x)
		for i in 3:
			draw_arc(Vector2(9, y + 11), 3.0 + i * 3.2, -0.8, 0.8, 12, braun, 1.2, true)
		Stil.zeichne(self, "z_" + s.strahlt, Vector2(32, y + 11))
		y += 19
	for z: Array in _zeilen:
		_linie(y, g.x)
		if z[0] == "bau":
			Stil.zeichne(self, "s_werkbank", Vector2(15, y + 11))
			Stil.schreibe(self, "+", Vector2(27, y + 10), 19, braun)
			Stil.zeichne(self, "s_" + z[2][0], Vector2(38, y + 11))
			_pfeil(Vector2(48, y + 11), braun)
			if entdeckt.has(z[2][1]):
				Stil.zeichne(self, "s_" + z[2][1], Vector2(69, y + 11))
			else:
				Stil.schreibe(self, "?", Vector2(69, y + 11), 19, Color("a4623f"))
			y += 19
			continue
		var zeichen: String = "z_" + (z[0] if z[0] != "hitze" or not s.get("leicht", false) else "glut")
		if z[0] == "kalt":
			zeichen = "z_zeit"
		Stil.zeichne(self, zeichen, Vector2(15, y + 11))
		var x := 27.0
		for i in z[1]:
			draw_circle(Vector2(x + 2, y + 11), 2.0, braun, true, -1.0, true)
			draw_circle(Vector2(x + 2, y + 11), 1.2, Stil.HITZE if z[0] == "hitze" else Stil.BLAU if z[0] in ["naesse", "kaelte"] else Stil.MATT, true, -1.0, true)
			x += 5
		_pfeil(Vector2(x + 3, y + 11), braun)
		x += 23
		if z[2].is_empty():
			for q: int in [-1, 1]:
				draw_line(Vector2(x - 3, y + 11 - 3 * q), Vector2(x + 3, y + 11 + 3 * q), Stil.ROT, 1.4, true)
		for a: String in z[2]:
			Stil.zeichne(self, "s_" + a if a != "knall" else "s_pulver", Vector2(x, y + 11), Color.WHITE if a != "knall" else Color(1, 0.4, 0.3))
			x += 18
		y += 19

func _pfeil(p: Vector2, c: Color) -> void:
	draw_line(p, p + Vector2(8, 0), c, 1.4, true)
	draw_colored_polygon(PackedVector2Array([p + Vector2(6.5, -3), p + Vector2(11, 0), p + Vector2(6.5, 3)]), c)
