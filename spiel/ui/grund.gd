extends Control
## Ruhiger dunkler Hintergrund mit Tiefe: ein weich gezeichnetes Bild unter einem Schleier, zu den Rändern dunkler.

const Stil := preload("res://ui/stil.gd")

var bild := ""
var schleier := Color(0.035, 0.05, 0.075, 0.56)
var helle := 0.8

static func neu(pfad: String, s: Color = Color(0.035, 0.05, 0.075, 0.56)) -> Control:
	var g: Control = load("res://ui/grund.gd").new()
	g.bild = pfad
	g.schleier = s
	g.size = Vector2(1920, 1080)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return g

func _draw() -> void:
	var voll := Rect2(Vector2.ZERO, size)
	draw_rect(voll, Stil.NACHT)
	var t := Stil.weich(bild)
	if t != null:
		Stil.male_ausschnitt(self, t, voll, 0.5, Color(helle, helle, helle * 1.08))
	draw_rect(voll, schleier)
	for i in 12:
		var a := 0.5 * (1.0 - i / 12.0)
		draw_rect(Rect2(0, i * 16.0, size.x, 16.0), Color(0.02, 0.03, 0.045, a))
		draw_rect(Rect2(0, size.y - (i + 1) * 20.0, size.x, 20.0), Color(0.02, 0.03, 0.045, a))
		draw_rect(Rect2(i * 26.0, 0, 26.0, size.y), Color(0.02, 0.03, 0.045, a * 0.7))
		draw_rect(Rect2(size.x - (i + 1) * 26.0, 0, 26.0, size.y), Color(0.02, 0.03, 0.045, a * 0.7))
