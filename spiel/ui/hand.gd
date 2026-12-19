extends Control
## Die Hand als Fächer am unteren Rand. Ordnet die Karten, hebt die Karte unter der Maus, gibt Karten zum Ziehen her.

const Karte := preload("res://ui/karte.gd")

const MITTE := Vector2(960, 898)
const MASS := 0.9
const BREITE := 960.0

var karten: Array[Control] = []       # in Reihenfolge der Hand
var gezogen: Control = null           # wird gerade mit der Maus gehalten, nimmt nicht am Fächer teil
var schwebt: Control = null           # Karte unter der Maus
var gesperrt := false                 # während ein Ablauf spielt: keine Hervorhebung

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func knoten(uid: int) -> Control:
	for c in karten:
		if int(c.k.get("uid", 0)) == uid:
			return c
	return null

func _platz(i: int, n: int) -> Dictionary:
	var schritt := minf(178.0, (BREITE if n < 7 else 1010.0) / maxf(1.0, n - 1.0)) if n > 1 else 0.0
	var ab := i - (n - 1) / 2.0
	return {"pos": MITTE + Vector2(ab * schritt, ab * ab * 1.8) - Karte.MASS / 2.0, "dreh": deg_to_rad(ab * 1.8)}

## Bringt die Hand auf den Stand der Ansicht. Neue Karten erscheinen an "von" und gleiten an ihren Platz.
func setze(ansichten: Array, kraft: int, von: Vector2 = Vector2(-1, -1)) -> void:
	var alt := {}
	for c in karten:
		alt[int(c.k.get("uid", 0))] = c
	var neu: Array[Control] = []
	for a: Dictionary in ansichten:
		var uid := int(a.get("uid", 0))
		var c: Control = alt.get(uid)
		if c == null:
			c = Karte.neu(a)
			c.scale = Vector2(MASS, MASS)
			c.position = (von if von.x >= 0 else MITTE + Vector2(0, 300)) - Karte.MASS / 2.0
			c.mouse_filter = Control.MOUSE_FILTER_PASS
			add_child(c)
		else:
			alt.erase(uid)
			c.setze(a)
		c.matt = not a.get("spielbar", true)
		c.teuer = int(a.get("kosten", 0)) > kraft
		c.queue_redraw()
		neu.append(c)
	for c: Control in alt.values():
		if c != gezogen:
			c.queue_free()
	karten = neu
	if gezogen != null and not karten.has(gezogen):
		gezogen = null
	ordne()

## Nimmt eine Karte aus der Hand, ohne sie zu löschen (der Ablauf bewegt sie weiter).
func nimm(uid: int) -> Control:
	var c := knoten(uid)
	if c != null:
		karten.erase(c)
		if gezogen == c:
			gezogen = null
		if schwebt == c:
			schwebt = null
		ordne()
	return c

func ordne(dauer: float = 0.18) -> void:
	var liegend: Array[Control] = []
	for c in karten:
		if c != gezogen:
			liegend.append(c)
	for i in liegend.size():
		var c := liegend[i]
		var p := _platz(i, liegend.size())
		var hoch := c == schwebt and not gesperrt
		var pos: Vector2 = p.pos + (Vector2(0, -78 - absf(p.pos.y + Karte.MASS.y / 2.0 - MITTE.y)) if hoch else Vector2.ZERO)
		c.z_index = 20 if hoch else i
		var t := c.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "position", pos, dauer)
		t.tween_property(c, "rotation", 0.0 if hoch else float(p.dreh), dauer)
		t.tween_property(c, "scale", Vector2.ONE * (1.16 if hoch else (MASS if liegend.size() < 7 else 0.78)), dauer)
		c.setze_glanz(1.0 if hoch and not c.matt else 0.0)

## Oberste Karte unter dem Punkt (die schwebende zuerst).
func karte_bei(p: Vector2) -> Control:
	if schwebt != null and karten.has(schwebt) and _trifft(schwebt, p):
		return schwebt
	for i in range(karten.size() - 1, -1, -1):
		if karten[i] != gezogen and _trifft(karten[i], p):
			return karten[i]
	return null

func _trifft(c: Control, p: Vector2) -> bool:
	var m := c.position + Karte.MASS / 2.0
	var h := Karte.MASS * c.scale / 2.0
	return absf(p.x - m.x) <= h.x and absf(p.y - m.y) <= h.y + (40.0 if c == schwebt else 0.0)

func _process(_delta: float) -> void:
	if gezogen != null or gesperrt:
		if schwebt != null:
			schwebt = null
			ordne()
		return
	var k := karte_bei(get_viewport().get_mouse_position())
	if k != schwebt:
		schwebt = k
		ordne(0.12)
