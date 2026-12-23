class_name Hinweis
extends Node2D
## Steckbrief eines Dings: Name, Wert, und was Hitze, Nässe, Rauch oder Zeit daraus machen. Bilder statt Sätze.
var art := ""
var _zeilen: Array = []

func zeige(a: String, bei: Vector2) -> void:
	if a == "":
		visible = false
		art = ""
		return
	art = a
	var s := Ladung.stoff(a)
	_zeilen.clear()
	for k: String in ["hitze", "naesse", "rauch", "kalt", "zeit"]:
		if s.has(k):
			var wird: Array = (s[k][1] as Array).duplicate()
			if k == "naesse" and s.has("dazu_naesse"):
				wird = [a, s.dazu_naesse]
			if k == "hitze" and s.has("dazu"):
				wird.append(s.dazu)
			_zeilen.append([k, int(s[k][0]), wird])
	if s.has("frisch"):
		_zeilen.append(["kaelte", 0, [a]])
	visible = true
	var g := _groesse()
	position = Vector2(clampf(bei.x + 50, 30, 1886 - g.x), clampf(bei.y - g.y - 40, 30, 1040 - g.y))
	queue_redraw()

func _groesse() -> Vector2:
	var w := maxf(250.0, Stil.breite(Ladung.stoff(art).name, 40, 1) + 150.0)
	for z: Array in _zeilen:
		w = maxf(w, 190.0 + 62.0 * maxi(1, z[2].size()) + (z[1] * 24.0))
	if art == "greifer":
		return Vector2(300, 224)
	return Vector2(w, 74 + 66 * _zeilen.size() + (52 if Ladung.stoff(art).has("strahlt") else 0))

func _draw() -> void:
	if art == "":
		return
	var s := Ladung.stoff(art)
	var g := _groesse()
	draw_style_box(Stil.flaeche("f_pergament", 70), Rect2(Vector2(-26, -24), g + Vector2(56, 54)))
	draw_string(Stil.schrift(1), Vector2(20, 48), s.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color("4a1c14"))
	var w := Ladung.wert(art)
	if not s.get("geraet", false):
		Stil.zeichne(self, "z_muenze", Vector2(g.x - 34, 36), 34)
		draw_string(Stil.schrift(900), Vector2(g.x - 104, 48), str(w), HORIZONTAL_ALIGNMENT_RIGHT, 48, 36, Stil.TINTE)
	var y := 74.0
	if art == "greifer":
		Stil.zeichne(self, "erz", Vector2(60, 166), 70)
		Stil.zeichne(self, "greifer", Vector2(150, 166), 70)
		Stil.zeichne(self, "glut", Vector2(240, 166), 70)
		draw_arc(Vector2(150, 170), 84, PI * 1.18, PI * 1.82, 20, Stil.TINTE, 7, true)
		_spitze(Vector2(77, 128), Vector2(-0.7, 0.75))
		_spitze(Vector2(223, 128), Vector2(0.7, 0.75))
		return
	if s.has("strahlt"):
		draw_line(Vector2(18, y - 6), Vector2(g.x - 18, y - 6), Color(Stil.TINTE, 0.25), 3)
		for i in 3:
			draw_arc(Vector2(34, y + 22), 9 + i * 9, -0.8, 0.8, 10, Stil.TINTE, 4, true)
		Stil.zeichne(self, "z_" + s.strahlt, Vector2(96, y + 22), 42)
		y += 52
	for z: Array in _zeilen:
		draw_line(Vector2(18, y - 6), Vector2(g.x - 18, y - 6), Color(Stil.TINTE, 0.25), 3)
		var x := 42.0
		var zeichen: String = "z_" + (z[0] if z[0] != "hitze" or not s.get("leicht", false) else "glut")
		if z[0] == "kalt":
			zeichen = "z_zeit"
		Stil.zeichne(self, zeichen, Vector2(x, y + 26), 46)
		x += 38
		for i in z[1]:
			draw_circle(Vector2(x, y + 26), 9, Stil.TINTE)
			draw_circle(Vector2(x, y + 26), 5.5, Stil.HITZE if z[0] == "hitze" else Stil.BLAU if z[0] == "naesse" else Stil.MATT)
			x += 22
		x += 14
		draw_line(Vector2(x, y + 26), Vector2(x + 24, y + 26), Stil.TINTE, 6)
		_spitze(Vector2(x + 30, y + 26), Vector2(1, 0))
		x += 74
		if z[2].is_empty():
			draw_line(Vector2(x - 14, y + 12), Vector2(x + 14, y + 40), Stil.ROT, 7)
			draw_line(Vector2(x - 14, y + 40), Vector2(x + 14, y + 12), Stil.ROT, 7)
		for a: String in z[2]:
			Stil.zeichne(self, a, Vector2(x, y + 26), 54)
			x += 62
		y += 66

func _spitze(p: Vector2, r: Vector2) -> void:
	r = r.normalized()
	draw_colored_polygon(PackedVector2Array([p + r * 12, p - r * 5 + r.orthogonal() * 11, p - r * 5 - r.orthogonal() * 11]), Stil.TINTE)
