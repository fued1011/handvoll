extends Control
## Ein Kartenstoß (Stapel oder Ablage): gestapelte Rücken, Zahl. Ein Klick zeigt die Karten darin.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

signal geklickt

var anzahl := 0
var ablage := false
var verbraucht := 0                # Karten, die für diesen Kampf weg sind (kleine Flamme mit Zahl)
var _drueber := false

func _init() -> void:
	size = Vector2(96, 124)
	pivot_offset = size / 2.0
	mouse_entered.connect(func() -> void: _drueber = true; queue_redraw())
	mouse_exited.connect(func() -> void: _drueber = false; queue_redraw())

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func setze(n: int) -> void:
	if n != anzahl:
		anzahl = n
		queue_redraw()

func mitte() -> Vector2:
	return global_position + size / 2.0

func hupf() -> void:
	scale = Vector2(1.2, 1.2)
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.2)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		geklickt.emit()

func _draw() -> void:
	var lagen := clampi((anzahl + 2) / 3, 0, 4)
	var grund := Color("27384a") if not ablage else Color("3a2f2a")
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0.25), Color(1, 1, 1, 0.1), 2, 10), Rect2(8, 12, 80, 108))
	for i in lagen:
		var r := Rect2(8 + (lagen - 1 - i) * 3.0, 12 - i * 4.0, 80, 108)
		draw_style_box(Stil.kasten(grund.lightened(0.05 * i), Stil.BEIN if _drueber and i == lagen - 1 else Stil.TINTE, 3, 10), r)
		if i == lagen - 1:
			Zeichen.male(self, "haus" if not ablage else "kreuzchen", r.get_center() + Vector2(0, -16), 34, grund.lightened(0.3))
	Zeichen.schreibe(self, Vector2(48, 92 - maxi(0, lagen - 1) * 4.0), str(anzahl), 34, Stil.BEIN if anzahl > 0 else Stil.KANTE)
	if verbraucht > 0:
		draw_circle(Vector2(-26, 96), 24, Stil.TINTE)
		draw_circle(Vector2(-26, 96), 20, Stil.TAFEL)
		Zeichen.male(self, "feuer", Vector2(-32, 96), 24, Stil.GLUT)
		Zeichen.schreibe(self, Vector2(-14, 104), str(verbraucht), 20, Stil.BEIN)
