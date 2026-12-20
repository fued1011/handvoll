extends Control
## Die Hand als Fächer am unteren Rand. Ordnet die Karten, hebt die Karte unter der Maus, gibt Karten zum Ziehen her.

const Karte := preload("res://ui/karte.gd")
const Stil := preload("res://ui/stil.gd")

const MITTE := Vector2(960, 898)
const MASS := 0.9
const BREITE := 960.0

var karten: Array[Control] = []       # in Reihenfolge der Hand
var gezogen: Control = null           # wird gerade mit der Maus gehalten, nimmt nicht am Fächer teil
var schwebt: Control = null           # Karte unter der Maus
var _maus := Vector2(-1, -1)          # letzte Mausstelle aus den Ereignissen (auch bei eingespeisten Ereignissen richtig)
var _erklaerung: Control = null       # Tafel mit den Erklärungen neben der angehobenen Karte
var gesperrt := false                 # während ein Ablauf spielt: keine Hervorhebung

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func knoten(uid: int) -> Control:
	for c in karten:
		if int(c.k.get("uid", 0)) == uid:
			return c
	return null

const ENG_AB := 9                      # ab so vielen Karten liegt die Hand eng: größer, überlappend, nur Kopf der Karte im Bild

## Schritt zwischen zwei Karten: bis sechs locker gefächert, sieben und acht nebeneinander, ab neun überlappend.
func _schritt(n: int) -> float:
	if n <= 1:
		return 0.0
	if n >= ENG_AB:
		return 1180.0 / (n - 1.0)
	return minf(178.0, BREITE / (n - 1.0)) if n < 7 else minf(172.0, 1170.0 / (n - 1.0))

func _mass(n: int) -> float:
	if n >= ENG_AB:
		return 0.8
	return MASS if n < 7 else clampf((_schritt(n) - 4.0) / Karte.MASS.x, 0.44, 0.78)

func _platz(i: int, n: int) -> Dictionary:
	var ab := i - (n - 1) / 2.0
	if n >= ENG_AB:                                           # Kopf der Karte (Bild, Werte, Name) im Bild, der Text darunter erst beim Anheben
		return {"pos": Vector2(905 + ab * _schritt(n), 1038) - Karte.MASS / 2.0, "dreh": 0.0}
	var mitte := MITTE if n < 7 else Vector2(915, MITTE.y + 10)
	return {"pos": mitte + Vector2(ab * _schritt(n), ab * ab * (1.8 if n < 7 else 0.9)) - Karte.MASS / 2.0, "dreh": deg_to_rad(ab * (1.8 if n < 7 else 1.0))}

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
			c.ohne_hinweis = true
			c.tooltip_text = ""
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
		c.setze_eng(false)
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
		var eng := liegend.size() >= ENG_AB and not hoch
		c.setze_eng(eng, _schritt(liegend.size()) / 0.8 if i < liegend.size() - 1 else 220.0)
		var pos: Vector2 = Vector2(clampf(p.pos.x, 120.0, 1580.0), 840.0 - Karte.MASS.y / 2.0) if hoch else p.pos   # angehoben: ganz im Bild, ganz lesbar
		c.z_index = 20 if hoch else i
		var t := c.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "position", pos, dauer)
		t.tween_property(c, "rotation", 0.0 if hoch else float(p.dreh), dauer)
		t.tween_property(c, "scale", Vector2.ONE * (1.3 if hoch else _mass(liegend.size())), dauer)
		c.setze_glanz(1.0 if hoch and not c.matt else 0.0)

## Oberste Karte unter dem Punkt (die schwebende zuerst).
func karte_bei(p: Vector2) -> Control:
	if schwebt != null and karten.has(schwebt) and _trifft(schwebt, p):
		return schwebt
	for i in range(karten.size() - 1, -1, -1):
		if karten[i] != gezogen and _trifft(karten[i], p):
			return karten[i]
	return null

## Bei enger Hand ist nur der linke Streifen jeder Karte frei: seine Mitte liegt links von der Kartenmitte.
func _ueberhang(n: int) -> float:
	return (Karte.MASS.x * 0.8 - _schritt(n)) / 2.0 if n >= ENG_AB else 0.0

func _trifft(c: Control, p: Vector2) -> bool:
	var m := c.position + Karte.MASS / 2.0
	var h := Karte.MASS * c.scale / 2.0
	if c == schwebt:                                          # die angehobene Karte hält, solange die Maus über ihrem Platz in der Hand bleibt
		var i := karten.find(c)                                 # Streifen der Karte in der Hand, nicht ihre angehobene Fläche
		var ruhe: Vector2 = _platz(i, karten.size()).pos + Karte.MASS / 2.0
		return absf(p.x - ruhe.x + (_ueberhang(karten.size()))) <= _schritt(karten.size()) * 0.5 + 6.0 and p.y >= 760.0
	return absf(p.x - m.x) <= h.x and absf(p.y - m.y) <= h.y

func _input(ev: InputEvent) -> void:
	if ev is InputEventMouse:
		_maus = ev.position

func _process(_delta: float) -> void:
	if gezogen != null or gesperrt:
		if schwebt != null:
			schwebt = null
			ordne()
			_zeige_erklaerung()
		return
	if not (is_instance_valid(schwebt) and karten.has(schwebt)):   # ein freigegebenes Objekt gilt als null: eigens prüfen
		schwebt = null
		if _erklaerung != null:
			_zeige_erklaerung()
	var k := karte_bei(_maus)
	if k != schwebt:
		schwebt = k
		ordne(0.12)
		_zeige_erklaerung()

## Erklärungen zu Familie und Schlagworten als Tafel neben der angehobenen Karte (verdeckt die Karte nicht).
func _zeige_erklaerung() -> void:
	if _erklaerung != null:
		_erklaerung.queue_free()
		_erklaerung = null
	if schwebt == null or not is_instance_valid(schwebt) or schwebt.hinweis_text == "":
		return
	var tafel := PanelContainer.new()
	tafel.add_theme_stylebox_override("panel", Stil.thema().get_stylebox("panel", "TooltipPanel"))
	tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tafel.z_index = 30
	tafel.add_child(Stil.hinweis(schwebt.hinweis_text))
	add_child(tafel)
	_erklaerung = tafel
	tafel.modulate.a = 0.0
	await get_tree().process_frame
	if not is_instance_valid(tafel) or schwebt == null or not is_instance_valid(schwebt):
		return
	var i := karten.find(schwebt)
	var mitte_x: float = clampf(_platz(i, karten.size()).pos.x, 120.0, 1580.0) + Karte.MASS.x / 2.0
	var halb := Karte.MASS.x * 1.3 / 2.0 + 14.0
	var x := mitte_x + halb if mitte_x + halb + tafel.size.x < 1900.0 else mitte_x - halb - tafel.size.x
	tafel.position = Vector2(x, 640.0)
	tafel.create_tween().tween_property(tafel, "modulate:a", 1.0, 0.1)
