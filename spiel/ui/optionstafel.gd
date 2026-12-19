extends Control
## Große Wahltafel mit Zeichen, Wert und Name (Rast).

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

const MASS := Vector2(300, 360)

var o: Dictionary = {}
var farbe := Stil.GOLD
var glanz := 0.0

static func neu(option: Dictionary, f: Color, hinweis: String = "") -> Control:
	var t: Control = load("res://ui/optionstafel.gd").new()
	t.o = option
	t.farbe = f
	t.custom_minimum_size = MASS
	t.size = MASS
	t.tooltip_text = hinweis
	return t

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func setze_glanz(g: float) -> void:
	glanz = g
	queue_redraw()

func _draw() -> void:
	var voll := Rect2(Vector2.ZERO, MASS)
	if glanz > 0.0:
		draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Color(farbe, 0.6 * glanz), 6, 22), voll.grow(7))
	var schatten := Stil.kasten(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 18)
	schatten.shadow_color = Color(0, 0, 0, 0.5)
	schatten.shadow_size = 16
	schatten.shadow_offset = Vector2(0, 6)
	draw_style_box(schatten, voll.grow(-4))
	draw_style_box(Stil.kasten(Stil.TAFEL, farbe.darkened(0.3), 3, 18), voll)
	var m := Vector2(MASS.x / 2.0, 116)
	draw_circle(m, 76, Stil.TINTE)
	draw_circle(m, 72, farbe.darkened(0.62))
	draw_arc(m, 72, 0, TAU, 48, farbe, 3.0, true)
	Zeichen.male(self, str(o.get("zeichen", "")), m, 84, farbe)
	var wert := int(o.get("wert", 0))
	if wert != 0:
		Zeichen.schreibe(self, Vector2(MASS.x / 2.0, 234), "+%d" % wert, 56, Stil.BEIN)
	Zeichen.schreibe(self, Vector2(MASS.x / 2.0, 302 if wert != 0 else 268), str(o.get("name", "")), 28 if wert != 0 else 34, farbe.lightened(0.2), 0)
