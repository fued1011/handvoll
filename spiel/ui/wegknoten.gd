extends Control
## Ein Knoten der Wegkarte: getuschter Kreis mit Zeichen auf Pergament. Wählbare pulsieren, besuchte sind abgehakt.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

signal geklickt(id: int)

const FARBE := {"kampf": Color("6f6552"), "hart": Color("a3301c"), "haupt": Color("7a1f14"), "zuzug": Color("4f7a3a"), "schmiede": Color("47617a"), "rast": Color("b8661c"),
	"ereignis": Color("6a4a86"), "haendler": Color("a8851c")}

var k: Dictionary = {}
var hier := false
var voll := false                    # volle Farbe ohne Haken (Wegkette im Endbild)
var mass := 1.0                      # kleiner, wenn der Weg viele Reihen hat
var _drueber := false
var _zeit := 0.0

func _init() -> void:
	size = Vector2(140, 140)
	pivot_offset = size / 2.0
	mouse_entered.connect(func() -> void: _drueber = true; queue_redraw())
	mouse_exited.connect(func() -> void: _drueber = false; queue_redraw())

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func radius() -> float:
	return {"haupt": 62.0, "hart": 48.0}.get(k.get("art", ""), 40.0) * (mass if k.get("art", "") != "haupt" else 1.0)

func _process(delta: float) -> void:
	if k.get("moeglich", false):
		_zeit += delta
		queue_redraw()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and k.get("moeglich", false):
		geklickt.emit(int(k.id))

func _draw() -> void:
	var m := size / 2.0
	var r := radius() * (1.08 if _drueber and k.get("moeglich", false) else 1.0)
	var art: String = k.get("art", "kampf")
	var f: Color = FARBE.get(art, Stil.KANTE)
	var moeglich: bool = k.get("moeglich", false)
	var besucht: bool = k.get("besucht", false)
	if moeglich:
		var puls := 0.5 + 0.5 * sin(_zeit * 5.0)
		draw_circle(m, r + 14 + 5 * puls, Color(Stil.GOLD, 0.3 + 0.2 * puls))
		draw_arc(m, r + 10 + 3 * puls, 0, TAU, 48, Color("8a2416"), 4.0, true)
	draw_circle(m + Vector2(3, 5), r + 4, Color(0.2, 0.13, 0.05, 0.35))
	draw_circle(m, r + 4, Stil.TINTE)
	var grund := f if (moeglich or besucht or voll or art in ["hart", "haupt"]) else f.lerp(Color("cdb88c"), 0.45)
	draw_circle(m, r, grund)
	draw_arc(m, r - 5, -PI * 0.95, -PI * 0.3, 16, grund.lightened(0.3), 3.0, true)
	Zeichen.male(self, art, m, r * 1.15, Stil.BEIN if (moeglich or besucht or voll or art in ["hart", "haupt"]) else Color("f1e6c8"))
	if besucht:
		draw_circle(m + Vector2(r * 0.75, -r * 0.75), 17, Stil.TINTE)
		draw_circle(m + Vector2(r * 0.75, -r * 0.75), 14, Color("8a2416"))
		Zeichen.male(self, "haken", m + Vector2(r * 0.75, -r * 0.75), 17, Stil.BEIN)
	if hier:
		draw_arc(m, r + 11, 0, TAU, 48, Color("8a2416"), 5.0, true)
