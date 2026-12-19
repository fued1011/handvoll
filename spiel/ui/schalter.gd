extends Control
## Kleiner Schalter oben rechts: Klangfläche oder Geräusche an und aus.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Ton := preload("res://ui/ton.gd")

var was := "klang"                    # "klang" | "geraeusche"
var _drueber := false

static func neu(art: String, ort: Vector2) -> Control:
	var s: Control = load("res://ui/schalter.gd").new()
	s.was = art
	s.position = ort
	s.size = Vector2(44, 44)
	s.tooltip_text = "Klangfläche|an oder aus" if art == "klang" else "Geräusche|an oder aus"
	s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	s.mouse_entered.connect(func() -> void: s._drueber = true; s.queue_redraw())
	s.mouse_exited.connect(func() -> void: s._drueber = false; s.queue_redraw())
	return s

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func an() -> bool:
	return Ton.klang_an if was == "klang" else Ton.ton_an

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		Ton.schalte(was)
		Ton.spiel("klick")
		queue_redraw()

func _draw() -> void:
	var m := size / 2.0
	draw_circle(m, 21, Stil.TINTE)
	draw_circle(m, 17, Stil.TAFEL_HELL if _drueber else Stil.TAFEL)
	Zeichen.male(self, "note" if was == "klang" else "laut", m, 20, Stil.BEIN if an() else Stil.KANTE)
	if not an():
		draw_line(m + Vector2(-13, -13), m + Vector2(13, 13), Stil.ROT, 4.0, true)
