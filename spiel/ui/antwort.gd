extends Control
## Eine Antwort im Ereignis: Zeichen, kurzes Wort, rechts Preis (rot) und Lohn (golden).

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Ton := preload("res://ui/ton.gd")

signal geklickt

var a: Dictionary = {}
var _drueber := false

static func neu(antwort: Dictionary) -> Control:
	var n: Control = load("res://ui/antwort.gd").new()
	n.a = antwort
	n.custom_minimum_size = Vector2(820, 92)
	n.size = n.custom_minimum_size
	n.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if antwort.get("moeglich", true) else Control.CURSOR_ARROW
	n.mouse_entered.connect(func() -> void: n._drueber = true; n.queue_redraw())
	n.mouse_exited.connect(func() -> void: n._drueber = false; n.queue_redraw())
	return n

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if a.get("moeglich", true):
			geklickt.emit()
		else:
			Ton.spiel("nein")

func _draw() -> void:
	var geht: bool = a.get("moeglich", true)
	var an := _drueber and geht
	draw_style_box(Stil.kasten(Stil.TAFEL_HELL if an else Stil.TAFEL, Stil.GOLD if an else Stil.KANTE, 3 if an else 2, 14), Rect2(Vector2.ZERO, size))
	var m := Vector2(52, size.y / 2.0)
	draw_circle(m, 30, Stil.TINTE)
	Zeichen.male(self, str(a.get("zeichen", "weiter")) if a.get("zeichen", "") != "" else "weiter", m, 34, Stil.GOLD if geht else Stil.KANTE)
	var s := Stil.schrift(800)
	draw_string(s, Vector2(100, size.y / 2.0 + 11), str(a.get("text", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Stil.BEIN if geht else Stil.KANTE)
	var x := size.x - 24.0
	var klein := Stil.schrift(700)
	for paar: Array in [[str(a.get("lohn", "")), Stil.GOLD], [str(a.get("preis", "")), Stil.ROT.lightened(0.25)]]:
		if paar[0] == "":
			continue
		var br := klein.get_string_size(paar[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		x -= br + 28
		draw_style_box(Stil.kasten(Stil.TINTE, Color(paar[1], 0.6), 2, 18), Rect2(x, size.y / 2.0 - 20, br + 28, 40))
		draw_string(klein, Vector2(x + 14, size.y / 2.0 + 8), paar[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, paar[1] if geht else Stil.KANTE)
		x -= 12
