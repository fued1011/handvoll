extends Control
## Zeichen mit Zahl (Kopfleiste, Preise). Optional klickbar.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

signal geklickt

var zeichen := ""
var text := ""
var farbe := Stil.BEIN
var zeichen_farbe := Stil.GOLD
var groesse := 30
var klickbar := false
var scheibe := false                   # Zeichen auf farbiger Scheibe (Familien)
var _drueber := false
var _stoss := 0.0

static func neu(z: String, zf: Color, hinweis: String = "", gr: int = 30) -> Control:
	var w: Control = load("res://ui/wert.gd").new()
	w.zeichen = z
	w.zeichen_farbe = zf
	w.groesse = gr
	w.tooltip_text = hinweis
	w.mouse_entered.connect(func() -> void: w._drueber = true; w.queue_redraw())
	w.mouse_exited.connect(func() -> void: w._drueber = false; w.queue_redraw())
	w.setze("")
	return w

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func setze(t: String, f: Color = Stil.BEIN) -> void:
	var anders := t != text and text != ""
	text = t
	farbe = f
	var br := Stil.schrift(900).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
	custom_minimum_size = Vector2(groesse * 1.5 + br + 14, groesse * 1.6)
	size = custom_minimum_size
	if anders:
		_stoss = 1.0
		create_tween().tween_property(self, "_stoss", 0.0, 0.3)
	queue_redraw()

func _process(_d: float) -> void:
	if _stoss > 0.0:
		queue_redraw()

func _gui_input(ev: InputEvent) -> void:
	if klickbar and ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		geklickt.emit()

func _draw() -> void:
	if klickbar:
		draw_style_box(Stil.kasten(Stil.TAFEL_HELL if _drueber else Stil.TAFEL, Stil.BEIN if _drueber else Stil.KANTE, 2, 10), Rect2(Vector2(-6, 0), size + Vector2(8, 0)))
	var g := groesse * (1.0 + 0.35 * _stoss)
	if scheibe:
		draw_circle(Vector2(groesse * 0.75, size.y / 2.0), groesse * 0.72, Stil.TINTE)
		draw_circle(Vector2(groesse * 0.75, size.y / 2.0), groesse * 0.6, zeichen_farbe)
		Zeichen.male(self, zeichen, Vector2(groesse * 0.75, size.y / 2.0), g * 0.72, Stil.TINTE)
	else:
		Zeichen.male(self, zeichen, Vector2(groesse * 0.75, size.y / 2.0), g * 1.05, zeichen_farbe)
	var s := Stil.schrift(900)
	draw_string(s, Vector2(groesse * 1.5 + 4, size.y / 2.0 + groesse * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe.lerp(Stil.GOLD, _stoss))
