extends Control
## Kleine gezeichnete Zeichen statt erklärender Sätze: Wunde, Feuer, Essen, Stapel.

var art := ""
var farbe := Color.WHITE
var rand := Color("1a1410")

static func make(art_: String, px: float, farbe_: Color) -> Control:
	var c: Control = load("res://ui/icon.gd").new()
	c.art = art_
	c.farbe = farbe_
	c.size = Vector2(px, px)
	c.custom_minimum_size = c.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _form(punkte: Array) -> void:
	var p := PackedVector2Array()
	for q in punkte:
		p.append(Vector2(q[0], q[1]) * size.x)
	draw_colored_polygon(p, farbe)
	p.append(p[0])
	draw_polyline(p, rand, maxf(2.0, size.x * 0.09), true)

func _draw() -> void:
	match art:
		"tropfen":
			_form([[0.5, 0.04], [0.74, 0.42], [0.82, 0.64], [0.72, 0.86], [0.5, 0.96], [0.28, 0.86], [0.18, 0.64], [0.26, 0.42]])
		"flamme":
			_form([[0.52, 0.02], [0.66, 0.3], [0.8, 0.26], [0.88, 0.6], [0.74, 0.88], [0.5, 0.98], [0.26, 0.88], [0.12, 0.6], [0.26, 0.36], [0.4, 0.5]])
		"brot":
			_form([[0.08, 0.6], [0.14, 0.38], [0.34, 0.24], [0.66, 0.24], [0.86, 0.38], [0.92, 0.6], [0.84, 0.78], [0.16, 0.78]])
			for x in [0.36, 0.5, 0.64]:
				draw_line(Vector2(x - 0.05, 0.34) * size.x, Vector2(x + 0.05, 0.56) * size.x, rand, maxf(2.0, size.x * 0.07))
		"schwert":
			_form([[0.5, 0.02], [0.64, 0.2], [0.64, 0.6], [0.86, 0.6], [0.86, 0.74], [0.6, 0.74], [0.6, 0.98], [0.4, 0.98], [0.4, 0.74], [0.14, 0.74], [0.14, 0.6], [0.36, 0.6], [0.36, 0.2]])
		"schild":
			_form([[0.5, 0.04], [0.86, 0.16], [0.84, 0.56], [0.7, 0.8], [0.5, 0.96], [0.3, 0.8], [0.16, 0.56], [0.14, 0.16]])
		"holz":
			_form([[0.1, 0.34], [0.2, 0.24], [0.78, 0.24], [0.9, 0.34], [0.9, 0.66], [0.78, 0.76], [0.2, 0.76], [0.1, 0.66]])
			draw_arc(Vector2(0.24, 0.5) * size.x, size.x * 0.13, 0.0, TAU, 16, rand, maxf(2.0, size.x * 0.06))
			draw_line(Vector2(0.48, 0.4) * size.x, Vector2(0.78, 0.4) * size.x, rand, maxf(2.0, size.x * 0.05))
			draw_line(Vector2(0.52, 0.6) * size.x, Vector2(0.74, 0.6) * size.x, rand, maxf(2.0, size.x * 0.05))
		"stapel":
			for i in 3:
				var o := Vector2(0.1 + 0.1 * i, 0.3 - 0.1 * i) * size.x
				var r := Rect2(o, Vector2(0.56, 0.66) * size.x)
				draw_rect(r, farbe.darkened(0.25 * (2 - i)))
				draw_rect(r, rand, false, maxf(2.0, size.x * 0.07))
