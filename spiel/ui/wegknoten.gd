extends Control
## Ein Knoten der Wegkarte: Zeichen im Kreis. Wählbare pulsieren, besuchte sind gedämpft.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

signal geklickt(id: int)

const FARBE := {"kampf": Stil.BEIN, "hart": Stil.ROT, "haupt": Stil.ROT, "zuzug": Stil.GRUEN, "schmiede": Stil.STAHL, "rast": Stil.GLUT, "ereignis": Color("c9a3e6"), "haendler": Stil.GOLD}

var k: Dictionary = {}
var hier := false
var _drueber := false
var _zeit := 0.0

func _init() -> void:
	size = Vector2(120, 120)
	pivot_offset = size / 2.0
	mouse_entered.connect(func() -> void: _drueber = true; queue_redraw())
	mouse_exited.connect(func() -> void: _drueber = false; queue_redraw())

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func radius() -> float:
	return {"haupt": 56.0, "hart": 42.0}.get(k.get("art", ""), 35.0)

func _process(delta: float) -> void:
	if k.get("moeglich", false):
		_zeit += delta
		queue_redraw()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and k.get("moeglich", false):
		geklickt.emit(int(k.id))

func _draw() -> void:
	var m := size / 2.0
	var r := radius()
	var art: String = k.get("art", "kampf")
	var f: Color = FARBE.get(art, Stil.BEIN)
	var moeglich: bool = k.get("moeglich", false)
	var besucht: bool = k.get("besucht", false)
	if moeglich:
		var puls := 0.5 + 0.5 * sin(_zeit * 5.0)
		draw_circle(m, r + 12 + 5 * puls, Color(Stil.GOLD, 0.16 + 0.12 * puls))
		draw_arc(m, r + 8 + 3 * puls, 0, TAU, 48, Color(Stil.GOLD, 0.7 + 0.3 * puls), 3.0, true)
	draw_circle(m + Vector2(0, 5), r + 3, Color(0, 0, 0, 0.5))
	draw_circle(m, r + 3, Stil.TINTE)
	var grund := Stil.TAFEL_HELL if moeglich else Stil.TAFEL
	if besucht:
		grund = Stil.GOLD_TIEF.darkened(0.3)
	if _drueber and moeglich:
		grund = grund.lightened(0.15)
	draw_circle(m, r, grund)
	draw_arc(m, r, 0, TAU, 48, f if (moeglich or art in ["hart", "haupt"]) else Stil.KANTE, 2.5, true)
	var zf := f
	if besucht:
		zf = Stil.GOLD
	elif not moeglich:
		zf = f.lerp(Stil.TAFEL, 0.35)
	Zeichen.male(self, art, m, r * 1.15, zf)
	if hier:
		draw_arc(m, r + 9, 0, TAU, 48, Stil.GOLD, 4.0, true)
