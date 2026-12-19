extends Control
## Ein anklickbares Angebot: hebt seinen Inhalt (Karte, Haus, Tafel) unter der Maus, zeigt darunter einen Preis.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Ton := preload("res://ui/ton.gd")

signal geklickt

var inhalt: Control
var preis := -1                       # < 0: kein Preisschild
var moeglich := true
var verkauft := false
var mass := 1.0
var _drueber := false

static func neu(knoten: Control, m: float = 1.0, p: int = -1, geht: bool = true) -> Control:
	var w: Control = load("res://ui/wahlfeld.gd").new()
	w.inhalt = knoten
	w.mass = m
	w.preis = p
	w.moeglich = geht
	w.custom_minimum_size = knoten.size * m + Vector2(0, 64 if p >= 0 else 0)
	w.size = w.custom_minimum_size
	knoten.mouse_filter = Control.MOUSE_FILTER_PASS
	knoten.pivot_offset = knoten.size / 2.0
	knoten.scale = Vector2(m, m)
	knoten.position = (knoten.size * m - knoten.size) / 2.0
	w.add_child(knoten)
	w.mouse_entered.connect(w._maus.bind(true))
	w.mouse_exited.connect(w._maus.bind(false))
	w.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if geht else Control.CURSOR_ARROW
	if not geht:
		knoten.modulate = Color(0.55, 0.55, 0.6)
	return w

func mitte() -> Vector2:
	return global_position + inhalt.size * mass / 2.0

func _maus(an: bool) -> void:
	_drueber = an
	if not moeglich or verkauft:
		return
	inhalt.z_index = 5 if an else 0
	var t := inhalt.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(inhalt, "scale", Vector2.ONE * mass * (1.07 if an else 1.0), 0.12)
	t.tween_property(inhalt, "position:y", (inhalt.size.y * mass - inhalt.size.y) / 2.0 - (14.0 if an else 0.0), 0.12)
	if inhalt.has_method("setze_glanz"):
		inhalt.setze_glanz(1.0 if an else 0.0)
	if an:
		Ton.spiel("pip", 1.2, -16.0)

func setze_verkauft() -> void:
	verkauft = true
	inhalt.modulate = Color(0.3, 0.3, 0.34)
	inhalt.scale = Vector2.ONE * mass
	queue_redraw()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not verkauft:
		if moeglich:
			geklickt.emit()
		else:
			Ton.spiel("nein")

func _draw() -> void:
	if preis < 0 or verkauft:
		return
	var m := Vector2(size.x / 2.0, size.y - 26)
	var f := Stil.BEIN if moeglich else Stil.ROT.lightened(0.2)
	draw_style_box(Stil.kasten(Stil.TINTE, Stil.GOLD_TIEF if moeglich else Stil.ROT_TIEF, 2, 22), Rect2(m + Vector2(-62, -22), Vector2(124, 44)))
	Zeichen.male(self, "brot", m + Vector2(-28, 0), 30, Stil.GOLD if moeglich else Stil.KANTE)
	Zeichen.schreibe(self, m + Vector2(20, -1), str(preis), 28, f, 0)
