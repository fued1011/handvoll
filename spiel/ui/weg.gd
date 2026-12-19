extends Control
## Wegkarte auf Pergament: links das Dorf, rechts das Winterheer. Man sieht alles, was kommt, und klickt den nächsten Knoten.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Knoten := preload("res://ui/wegknoten.gd")
const Landkarte := preload("res://ui/landkarte.gd")

signal gewaehlt(id: int)

const NAME := {"kampf": "Überfall", "hart": "Harter Gegner", "haupt": "Hauptgegner", "zuzug": "Zuzug", "schmiede": "Schmiede", "rast": "Rast", "ereignis": "Ereignis", "haendler": "Händler"}
const WAS := {"kampf": "Beute: Essen und eine Karte.", "hart": "Gefährlich. Bringt ein Haus.", "haupt": "Das Ende des Wegs.", "zuzug": "Ein Mensch gegen Essen.",
	"schmiede": "Eine Karte wird besser.", "rast": "Dorf ausbessern oder Wunden pflegen.", "ereignis": "Eine Entscheidung.", "haendler": "Karten und Häuser gegen Essen."}
const DORF := Vector2(150, 590)

var knoten := {}                      # id -> Knoten
var a: Dictionary = {}
var _zeit := 0.0
var _pfade: Control

func _init() -> void:
	size = Vector2(1920, 1080)

func _ort(k: Dictionary, reihen: int) -> Vector2:
	var x := 330.0 + float(k.reihe) * (1400.0 / maxf(1.0, reihen - 1.0))
	var sp := float(k.get("spalten", 4))
	var y := 590.0 + (float(k.spalte) - (sp - 1.0) / 2.0) * minf(196.0, 760.0 / sp)
	var w := float((int(k.id) * 7919) % 100) / 100.0
	if k.art == "haupt":
		return Vector2(x, 590)
	return Vector2(x + (w - 0.5) * 16.0, y + (fmod(w * 7.0, 1.0) - 0.5) * 44.0)

## ansicht = lauf.weg_ansicht(), vorschau = Callable(id) -> {art, name, bild}
func setze(ansicht: Dictionary, vorschau: Callable) -> void:
	a = ansicht
	var reihen := 1
	for k: Dictionary in a.knoten:
		reihen = maxi(reihen, int(k.reihe) + 1)
	var orte: Array = [DORF]
	for k: Dictionary in a.knoten:
		orte.append(_ort(k, reihen))
	var karte: Control = Landkarte.new()
	for k: Dictionary in a.knoten:
		if k.art == "haupt":
			karte.lager = _ort(k, reihen)
	karte.setze(orte, int(ansicht.get("reihen", reihen)))
	add_child(karte)
	_pfade = Control.new()
	_pfade.size = size
	_pfade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pfade.draw.connect(_male)
	add_child(_pfade)
	for k: Dictionary in a.knoten:
		var n: Control = Knoten.new()
		n.k = k
		n.mass = clampf(1400.0 / maxf(1.0, reihen - 1.0) / 118.0, 0.7, 1.0)
		n.hier = int(k.id) == int(a.ort)
		n.position = _ort(k, reihen) - n.size / 2.0
		var v: Dictionary = vorschau.call(int(k.id))
		var art: String = k.art
		n.tooltip_text = "%s|%s" % [NAME.get(art, art), v.get("name", "") if v.get("name", "") != "" else WAS.get(art, "")]
		n.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if k.moeglich else Control.CURSOR_ARROW
		n.geklickt.connect(func(id: int) -> void: gewaehlt.emit(id))
		add_child(n)
		knoten[int(k.id)] = n

func mitte(id: int) -> Vector2:
	return knoten[id].position + knoten[id].size / 2.0

func _process(delta: float) -> void:
	_zeit += delta
	if _pfade != null:
		_pfade.queue_redraw()

func _male() -> void:
	if a.is_empty():
		return
	for durchgang in 2:                                       # erst die offenen Wege, darüber der gegangene
		for k: Dictionary in a.knoten:
			var von := mitte(int(k.id))
			if int(k.reihe) == 0:
				_pfad(DORF, von, 66.0, knoten[int(k.id)].radius() + 8, k.besucht, k.moeglich, durchgang)
			for nach: Variant in k.nach:
				var ziel: Dictionary = knoten[int(nach)].k
				_pfad(von, mitte(int(nach)), knoten[int(k.id)].radius() + 8, knoten[int(nach)].radius() + 8, k.besucht and ziel.besucht, int(k.id) == int(a.ort) and ziel.moeglich, durchgang)

## Offene Wege gestrichelt in brauner Tusche, die nächsten Schritte laufen, der gegangene Weg ist eine dicke rote Linie.
func _pfad(von: Vector2, nach: Vector2, r1: float, r2: float, gegangen: bool, offen: bool, durchgang: int) -> void:
	if (durchgang == 1) != gegangen:
		return
	var richtung := (nach - von).normalized()
	var p1 := von + richtung * r1
	var p2 := nach - richtung * r2
	if gegangen:
		_pfade.draw_line(p1 - richtung * 6.0, p2 + richtung * 6.0, Stil.TINTE, 13.0, true)
		_pfade.draw_line(p1 - richtung * 6.0, p2 + richtung * 6.0, Color("a3301c"), 7.0, true)
		return
	var laenge := p1.distance_to(p2)
	var f := Color(0.3, 0.2, 0.1, 0.55)
	var breit := 4.0
	if offen:
		f = Color("8a2416")
		breit = 6.0
	var s := (fmod(_zeit * 30.0, 26.0) if offen else 0.0) - 26.0
	while s < laenge:
		var x1 := maxf(0.0, s)
		var x2 := minf(laenge, s + 15.0)
		if x2 > x1:
			_pfade.draw_line(p1 + richtung * x1, p1 + richtung * x2, f, breit, true)
		s += 26.0
