extends Control
## Wegkarte: vom Dorf links zum Hauptgegner rechts. Man sieht alles, was kommt, und klickt den nächsten Knoten.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Knoten := preload("res://ui/wegknoten.gd")

signal gewaehlt(id: int)

const NAME := {"kampf": "Überfall", "hart": "Harter Gegner", "haupt": "Hauptgegner", "zuzug": "Zuzug", "schmiede": "Schmiede", "rast": "Rast", "ereignis": "Ereignis", "haendler": "Händler"}
const WAS := {"kampf": "Beute: Essen und eine Karte.", "hart": "Gefährlich. Bringt ein Haus.", "haupt": "Das Ende des Wegs.", "zuzug": "Ein Mensch gegen Essen.",
	"schmiede": "Eine Karte wird besser.", "rast": "Dorf ausbessern oder Wunden pflegen.", "ereignis": "Eine Entscheidung.", "haendler": "Karten und Häuser gegen Essen."}

var knoten := {}                      # id -> Knoten
var a: Dictionary = {}
var _zeit := 0.0
var _pfade: Control

func _init() -> void:
	size = Vector2(1920, 1080)
	add_child(Grund.neu("res://art/lagen/jagd.jpg", Color(0.03, 0.045, 0.07, 0.66)))
	_pfade = Control.new()
	_pfade.size = size
	_pfade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pfade.draw.connect(_male)
	add_child(_pfade)

func _ort(k: Dictionary, reihen: int) -> Vector2:
	var x := 270.0 + float(k.reihe) * (1500.0 / maxf(1.0, reihen - 1.0))
	var sp := float(k.get("spalten", 4))
	var y := 580.0 + (float(k.spalte) - (sp - 1.0) / 2.0) * minf(200.0, 760.0 / sp)
	var w := float((int(k.id) * 7919) % 100) / 100.0
	if k.art == "haupt":
		return Vector2(x, 580)
	return Vector2(x + (w - 0.5) * 36.0, y + (fmod(w * 7.0, 1.0) - 0.5) * 44.0)

## ansicht = lauf.weg_ansicht(), vorschau = Callable(id) -> {art, name, bild}
func setze(ansicht: Dictionary, vorschau: Callable) -> void:
	a = ansicht
	var reihen := 1
	for k: Dictionary in a.knoten:
		reihen = maxi(reihen, int(k.reihe) + 1)
	for k: Dictionary in a.knoten:
		var n: Control = Knoten.new()
		n.k = k
		n.hier = int(k.id) == int(a.ort)
		n.position = _ort(k, reihen) - n.size / 2.0
		var v: Dictionary = vorschau.call(int(k.id))
		var art: String = k.art
		n.tooltip_text = "%s|%s" % [NAME.get(art, art), v.get("name", "") if v.get("name", "") != "" else WAS.get(art, "")]
		n.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if k.moeglich else Control.CURSOR_ARROW
		n.geklickt.connect(func(id: int) -> void: gewaehlt.emit(id))
		add_child(n)
		knoten[int(k.id)] = n
	queue_redraw()

func mitte(id: int) -> Vector2:
	return knoten[id].position + knoten[id].size / 2.0

func _process(delta: float) -> void:
	_zeit += delta
	_pfade.queue_redraw()

func _male() -> void:
	var c := _pfade
	if a.is_empty():
		return
	var dorf := Vector2(100, 580)
	for k: Dictionary in a.knoten:
		var von := mitte(int(k.id))
		if int(k.reihe) == 0:
			_pfad(dorf, von, 56.0, knoten[int(k.id)].radius() + 8, k.besucht, k.moeglich)
		for nach: Variant in k.nach:
			var ziel: Dictionary = knoten[int(nach)].k
			_pfad(von, mitte(int(nach)), knoten[int(k.id)].radius() + 8, knoten[int(nach)].radius() + 8, k.besucht and ziel.besucht, int(k.id) == int(a.ort) and ziel.moeglich)
	c.draw_circle(dorf + Vector2(0, 5), 49, Color(0, 0, 0, 0.5))
	c.draw_circle(dorf, 48, Stil.TINTE)
	c.draw_circle(dorf, 44, Stil.GOLD_TIEF.darkened(0.3))
	c.draw_arc(dorf, 44, 0, TAU, 48, Stil.GOLD, 3.0, true)
	Zeichen.male(c, "haus", dorf, 52, Stil.GOLD)

## Gestrichelter Pfad; der gegangene Weg golden, die nächsten Schritte laufen sichtbar.
func _pfad(von: Vector2, nach: Vector2, r1: float, r2: float, gegangen: bool, offen: bool) -> void:
	var richtung := (nach - von).normalized()
	var p1 := von + richtung * r1
	var p2 := nach - richtung * r2
	var laenge := p1.distance_to(p2)
	var f := Color(1, 1, 1, 0.16)
	var breit := 3.0
	if gegangen:
		f = Color(Stil.GOLD, 0.85)
		breit = 5.0
	elif offen:
		f = Color(Stil.GOLD, 0.6)
		breit = 4.0
	var start := fmod(_zeit * 30.0, 24.0) if offen else 0.0
	var s := start - 24.0
	while s < laenge:
		var x1 := maxf(0.0, s)
		var x2 := minf(laenge, s + 13.0)
		if x2 > x1:
			_pfade.draw_line(p1 + richtung * x1, p1 + richtung * x2, f, breit, true)
		s += 24.0
