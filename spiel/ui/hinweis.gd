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
	position = Vector2(clampf(bei.x + 10, 4, Stil.b - g.x - 4), clampf(bei.y - g.y - 6, 4, Stil.h - g.y - 4)).floor()
	queue_redraw()

func _groesse() -> Vector2:
	var w := maxf(76.0, Stil.breite(Ladung.stoff(art).name, 21) + (52.0 if not Ladung.stoff(art).get("geraet", false) else 16.0))
	for z: Array in _zeilen:
		w = maxf(w, 48.0 + 18.0 * maxi(1, z[2].size()) + z[1] * 5.0)
	if art == "greifer":
		return Vector2(108, 66)
	return Vector2(w, 26 + 19 * _zeilen.size() + (19 if Ladung.stoff(art).has("strahlt") else 0))

func _linie(y: float, w: float) -> void:
	for x in range(8, int(w) - 8, 3):
		draw_rect(Rect2(x, y, 2, 1), Color("c98a54"))

func _draw() -> void:
	if art == "":
		return
	var s := Ladung.stoff(art)
	var g := _groesse()
	var braun := Color("34101a")
	draw_style_box(Stil.flaeche("u_papier", 10), Rect2(Vector2(-2, -2), g + Vector2(5, 5)))
	Stil.schreibe_links(self, s.name, Vector2(8, 13), 21, braun)
	if not s.get("geraet", false):
		Stil.zeichne(self, "z_muenze", Vector2(g.x - 13, 13))
		Stil.schreibe(self, str(Ladung.wert(art)), Vector2(g.x - 29, 13), 19, braun)
	var y := 22.0
	if art == "greifer":
		Stil.zeichne(self, "m_erz", Vector2(22, 48))
		Stil.zeichne(self, "greifer", Vector2(54, 48))
		Stil.zeichne(self, "m_glut", Vector2(88, 48))
		for i in 13:
			var p := Vector2(54, 50) + Vector2.from_angle(PI + PI * i / 12.0) * Vector2(32, 22)
			draw_rect(Rect2(p.floor(), Vector2(2, 2)), braun)
		for x: float in [22.0, 85.0]:
			draw_rect(Rect2(x - 1, 46 - 14, 5, 1), braun)
		return
	if s.has("strahlt"):
		_linie(y, g.x)
		for i in 3:
			draw_rect(Rect2(10 + i * 4, y + 9 - i * 2, 2, 3 + i * 4), braun)
		Stil.zeichne(self, "z_" + s.strahlt, Vector2(32, y + 11))
		y += 19
	for z: Array in _zeilen:
		_linie(y, g.x)
		var zeichen: String = "z_" + (z[0] if z[0] != "hitze" or not s.get("leicht", false) else "glut")
		if z[0] == "kalt":
			zeichen = "z_zeit"
		Stil.zeichne(self, zeichen, Vector2(15, y + 11))
		var x := 27.0
		for i in z[1]:
			draw_rect(Rect2(x, y + 9, 4, 4), braun)
			draw_rect(Rect2(x + 1, y + 10, 2, 2), Stil.HITZE if z[0] == "hitze" else Stil.BLAU if z[0] == "naesse" else Stil.MATT)
			x += 5
		x += 3
		draw_rect(Rect2(x, y + 10, 7, 2), braun)
		for i in 3:
			draw_rect(Rect2(x + 6 + i, y + 8 + i, 1, 6 - 2 * i), braun)
		x += 20
		if z[2].is_empty():
			for i in range(-3, 4):
				for q: int in [i, -i]:
					draw_rect(Rect2(x + i, y + 11 + q, 2, 2), Stil.ROT)
		for a: String in z[2]:
			Stil.zeichne(self, "s_" + a, Vector2(x, y + 11))
			x += 18
		y += 19
