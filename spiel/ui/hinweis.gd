class_name Hinweis
extends Node2D
## Steckbrief: Name, Preis hier und am Ziel, und was Hitze, Nässe, Kälte, Rauch oder Zeit daraus machen. Bilder statt Sätze.
static var entdeckt := {}
var art := ""
var hier := -1
var dort := -1
var titel := ""              # freier Text statt Ding (Umbauten)
var text := ""
var _zeilen: Array = []

func zeige_text(t: String, x: String, bei: Vector2) -> void:
	titel = t
	text = x
	art = "-"
	_zeilen.clear()
	_stelle(bei)

func zeige(a: String, bei: Vector2, h := -1, d := -1) -> void:
	titel = ""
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
	position = Vector2(clampf(bei.x + 10, 4, Stil.b - g.x - 4), clampf(bei.y - g.y - 6, 4, Stil.h - g.y - 4)).floor()
	queue_redraw()

func _name() -> String:
	return titel if titel != "" else Ladung.stoff(art).name

func _groesse() -> Vector2:
	var w := maxf(84.0, Stil.breite(_name(), 21) + 18.0)
	for z: Array in _zeilen:
		w = maxf(w, 48.0 + 18.0 * maxi(1, z[2].size()) + z[1] * 5.0)
	if text != "":
		w = maxf(w, 132.0)
	var h := 25.0 + 19 * _zeilen.size()
	if titel == "":
		h += (14 if hier >= 0 or dort >= 0 else 0) + (19 if Ladung.stoff(art).has("strahlt") else 0)
	if text != "":
		h += Stil.absatz(self, text, Vector2.ZERO, w - 16, 19, Color.WHITE, false, true) * 14 + 4
	return Vector2(w, h)

func _linie(y: float, w: float) -> void:
	for x in range(8, int(w) - 8, 3):
		draw_rect(Rect2(x, y, 2, 1), Color("c98a54"))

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
	if s.has("strahlt"):
		_linie(y, g.x)
		for i in 3:
			draw_rect(Rect2(10 + i * 4, y + 9 - i * 2, 2, 3 + i * 4), braun)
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
			draw_rect(Rect2(x, y + 9, 4, 4), braun)
			draw_rect(Rect2(x + 1, y + 10, 2, 2), Stil.HITZE if z[0] == "hitze" else Stil.BLAU if z[0] in ["naesse", "kaelte"] else Stil.MATT)
			x += 5
		_pfeil(Vector2(x + 3, y + 11), braun)
		x += 23
		if z[2].is_empty():
			for i in range(-3, 4):
				for q: int in [i, -i]:
					draw_rect(Rect2(x + i, y + 11 + q, 2, 2), Stil.ROT)
		for a: String in z[2]:
			Stil.zeichne(self, "s_" + a if a != "knall" else "s_pulver", Vector2(x, y + 11), Color.WHITE if a != "knall" else Color(1, 0.4, 0.3))
			x += 18
		y += 19

func _pfeil(p: Vector2, c: Color) -> void:
	draw_rect(Rect2(p.x, p.y - 1, 7, 2), c)
	for i in 3:
		draw_rect(Rect2(p.x + 6 + i, p.y - 3 + i, 1, 6 - 2 * i), c)
