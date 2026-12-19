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
	if glanz > 0.0:
		draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Color(Stil.GOLD, 0.55 * glanz), 6, 20), voll.grow(7))
	var schatten := Stil.kasten(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 16)
	schatten.shadow_color = Color(0, 0, 0, 0.5)
	schatten.shadow_size = 14
	schatten.shadow_offset = Vector2(0, 6)
	draw_style_box(schatten, voll.grow(-4))
	draw_style_box(Stil.kasten(Color("231d14"), Stil.GOLD_TIEF, 3, 16), voll)
	var m := Vector2(MASS.x / 2.0, 92)
	draw_circle(m, 62, Stil.TINTE)
	draw_circle(m, 58, Stil.GOLD_TIEF.darkened(0.25))
	draw_arc(m, 58, 0, TAU, 48, Stil.GOLD, 3.0, true)
	var z: String = h.get("zeichen", "")
	Zeichen.male(self, z if z != "" else "haus", m, 68, Stil.GOLD)
	var s := Stil.schrift(800)
	var gr := 24
	var nm: String = h.get("name", "")
	while gr > 14 and s.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > MASS.x - 30:
		gr -= 1
	Zeichen.schreibe(self, Vector2(MASS.x / 2.0, 186), nm, gr, Stil.GOLD, 0)
