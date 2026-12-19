extends Control
## Ein Haus (dauerhafter Vorteil): Zeichen groß, Name, kurzer Text.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

const MASS := Vector2(250, 310)

var h: Dictionary = {}
var glanz := 0.0

static func neu(haus: Dictionary) -> Control:
	var t: Control = load("res://ui/haustafel.gd").new()
	t.h = haus
	t.custom_minimum_size = MASS
	t.size = MASS
	var l := Stil.text(str(haus.get("text", "")), 18, Stil.BEIN, 600)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(20, 212)
	l.size = Vector2(MASS.x - 40, 90)
	t.add_child(l)
	return t

func setze_glanz(g: float) -> void:
	glanz = g
	queue_redraw()

func _draw() -> void:
	var voll := Rect2(Vector2.ZERO, MASS)
	var tusche := Stil.TINTE
	if glanz > 0.0:
		draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Color(Stil.GOLD, 0.6 * glanz), 6, 20), voll.grow(7))
	var schatten := Stil.kasten(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 16)
	schatten.shadow_color = Color(0, 0, 0, 0.5)
	schatten.shadow_size = 14
	schatten.shadow_offset = Vector2(0, 6)
	draw_style_box(schatten, voll.grow(-4))
	draw_style_box(Stil.kasten(Color("2a2016"), tusche, 5, 14), voll)
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Stil.GOLD.darkened(0.1), 3, 11), voll.grow(-3))
	# Motiv: Abendhimmel mit Strahlen, davor das Haus als Giebel mit Balken, darin groß das Zeichen des Hauses
	var feld := Rect2(10, 10, MASS.x - 20, 150)
	var ecken := PackedVector2Array([feld.position, Vector2(feld.end.x, feld.position.y), feld.end, Vector2(feld.position.x, feld.end.y)])
	draw_polygon(ecken, PackedColorArray([Color("3a2a4a"), Color("3a2a4a"), Color("c2622a"), Color("c2622a")]))
	var fuss := Vector2(MASS.x / 2.0, feld.end.y + 20)
	for i in 9:
		var wa := -PI + PI * (i + 0.2) / 9.0
		var wb := -PI + PI * (i + 0.6) / 9.0
		for teil: PackedVector2Array in Geometry2D.intersect_polygons(PackedVector2Array([fuss, fuss + Vector2(cos(wa), sin(wa)) * 400.0, fuss + Vector2(cos(wb), sin(wb)) * 400.0]), ecken):
			draw_colored_polygon(teil, Color(1.0, 0.8, 0.4, 0.12))
	var m := Vector2(MASS.x / 2.0, 96)
	var giebel := PackedVector2Array([m + Vector2(-92, 64), m + Vector2(-92, -8), m + Vector2(0, -78), m + Vector2(92, -8), m + Vector2(92, 64)])
	draw_colored_polygon(giebel, Color("7a4a1e"))
	draw_colored_polygon(PackedVector2Array([m + Vector2(0, -78), m + Vector2(92, -8), m + Vector2(92, 64), m + Vector2(0, 64)]), Color(tusche, 0.22))
	giebel.append(giebel[0])
	draw_polyline(giebel, tusche, 5.0, true)
	var dach := PackedVector2Array([m + Vector2(-110, 0), m + Vector2(0, -86), m + Vector2(110, 0)])
	draw_polyline(dach, tusche, 16.0, true)
	draw_polyline(dach, Color("b8661c"), 9.0, true)
	draw_circle(m + Vector2(0, 8), 45, tusche)
	draw_circle(m + Vector2(0, 8), 40, Color("e9dcc0"))
	var z: String = h.get("zeichen", "")
	Zeichen.male(self, z if z != "" else "haus", m + Vector2(0, 8), 50, Color("5a2a12"))
	draw_rect(feld, tusche, false, 3.0)
	# Namensband
	draw_rect(Rect2(8, 170, MASS.x - 16, 34), Stil.GOLD_TIEF.darkened(0.45))
	draw_rect(Rect2(8, 170, MASS.x - 16, 2), Stil.GOLD.darkened(0.2))
	var s := Stil.schrift(800)
	var gr := 24
	var nm: String = h.get("name", "")
	while gr > 14 and s.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > MASS.x - 30:
		gr -= 1
	Zeichen.schreibe(self, Vector2(MASS.x / 2.0, 186), nm, gr, Stil.GOLD, 0)
