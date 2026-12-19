extends Control
## Überschrift als Band: dunkelrotes Tuch mit goldenem Saum und umgeschlagenen Enden.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

var text := ""
var farbe := Stil.ROT_TIEF
var groesse := 46

## Mittig um die Stelle "mitte" gesetzt.
static func neu(t: String, mitte: Vector2, f: Color = Stil.ROT_TIEF, gr: int = 46) -> Control:
	var b: Control = load("res://ui/banner.gd").new()
	b.text = t
	b.farbe = f
	b.groesse = gr
	var br := Stil.schrift(900).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x + 150.0
	b.size = Vector2(br, gr * 1.9)
	b.position = mitte - b.size / 2.0
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

func _draw() -> void:
	var h := size.y
	var tusche := Stil.TINTE
	for seite: float in [-1.0, 1.0]:                          # umgeschlagene Enden
		var x := 0.0 if seite < 0 else size.x
		var ende := PackedVector2Array([Vector2(x + seite * 6, h * 0.22), Vector2(x - seite * 54, h * 0.22), Vector2(x - seite * 54, h * 1.1), Vector2(x + seite * 6, h * 1.1), Vector2(x - seite * 16, h * 0.66)])
		draw_colored_polygon(ende, farbe.darkened(0.35))
		ende.append(ende[0])
		draw_polyline(ende, tusche, 4.0, true)
	var r := Rect2(34, 0, size.x - 68, h * 0.9)
	draw_rect(Rect2(r.position + Vector2(0, 8), r.size), Color(0, 0, 0, 0.4))
	draw_rect(r, farbe)
	draw_rect(Rect2(r.position + Vector2(0, 7), Vector2(r.size.x, 3)), Stil.GOLD)
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 10), Vector2(r.size.x, 3)), Stil.GOLD)
	draw_rect(r, tusche, false, 4.0)
	Zeichen.schreibe(self, r.get_center() + Vector2(0, -2), text, groesse, Stil.BEIN)
