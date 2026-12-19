extends Control
## Flüchtige Wirkungen über allem: fliegende Zahlen, Splitter, Hiebe, Blenden, große Momente, Beben.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

var tempo := 1.0                       # > 1 = schneller (beim Überspringen)
var _teile: Array = []                 # Splitter: {p, v, f, g, t, dauer}
var _hiebe: Array = []                 # Hiebe: {p, w, f, t}
var _blende := Color(0, 0, 0, 0)
var _bebt: Control = null
var _beben := 0.0
var _funken: Array = []               # Striche, die vom Aufprall wegfliegen: {p, v, f, t, dauer}
var _ringe: Array = []                # Stoßringe: {p, f, t, r}
var _rand := 0.0                      # roter Blitz an den Bildrändern (Dorfschaden)
var _rand_farbe := Color.RED
var _zittern := {}                    # Knoten -> {staerke, heim}: mehrere Dinge können zugleich beben
var _zuletzt: Array = []              # {p, t}: wo gerade Zahlen aufgestiegen sind, damit sich die nächste nicht darüberlegt

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 100

func d(sek: float) -> float:
	return sek / tempo

## Zahl oder kurzes Wort, das aufsteigt und verblasst.
func zahl(p: Vector2, t: String, f: Color, groesse: int = 54, zeichen: String = "") -> void:
	var jetzt := Time.get_ticks_msec()
	_zuletzt = _zuletzt.filter(func(z: Dictionary) -> bool: return jetzt - int(z.t) < 450 / tempo)
	var frei := false
	while not frei:
		frei = true
		for z: Dictionary in _zuletzt:
			if absf(z.p.x - p.x) < 96.0 and absf(z.p.y - p.y) < groesse * 0.7:
				p += Vector2(54 if _zuletzt.size() % 2 == 0 else -54, -groesse * 0.75)
				frei = false
				break
	_zuletzt.append({"p": p, "t": jetzt})
	var l := Stil.zahl(t, groesse, f)
	l.size = Vector2(300, groesse + 20)
	l.position = p - l.size / 2.0
	l.pivot_offset = l.size / 2.0
	add_child(l)
	if zeichen != "":
		var z := Zeichen.neu(zeichen, groesse * 0.7, f)
		z.position = Vector2(150 - groesse * 0.55 - t.length() * groesse * 0.3, 10 + groesse * 0.15) if t != "" else Vector2(150 - groesse * 0.35, 10 + groesse * 0.15)
		l.add_child(z)
	l.rotation = randf_range(-0.12, 0.12)
	l.scale = Vector2(2.3, 2.3)
	l.modulate = Color(1.6, 1.6, 1.6, 0.0)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(0.9, 0.9), d(0.09)).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(l, "modulate", Color.WHITE, d(0.07))
	tw.tween_property(l, "scale", Vector2(1.12, 1.12), d(0.05))
	tw.tween_property(l, "scale", Vector2.ONE, d(0.06))
	tw.tween_interval(d(0.22))
	tw.tween_property(l, "position", l.position + Vector2(0, -46), d(0.3)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(l, "modulate:a", 0.0, d(0.3))
	tw.tween_callback(l.queue_free)

## Bruchstücke, die auseinanderfliegen (Schild zerspringt, Angreifer zerfällt).
func splitter(p: Vector2, f: Color, anzahl: int = 12, wucht: float = 420.0) -> void:
	for i in anzahl:
		var w := randf() * TAU
		_teile.append({"p": p + Vector2(cos(w), sin(w)) * randf_range(4, 30), "v": Vector2(cos(w), sin(w)) * randf_range(0.4, 1.0) * wucht + Vector2(0, -120),
			"f": f.lerp(Color.WHITE, randf() * 0.4), "g": randf_range(6, 16), "t": 0.0, "dauer": randf_range(0.35, 0.6), "w": randf() * TAU})

## Schräger Hieb über dem Getroffenen.
func hieb(p: Vector2, f: Color = Color.WHITE, von_rechts: bool = false) -> void:
	_hiebe.append({"p": p, "w": -0.9 if von_rechts else -2.25, "f": f, "t": 0.0})

func blende(f: Color, dauer: float = 0.35) -> void:
	_blende = f
	var tw := create_tween()
	tw.tween_property(self, "_blende", Color(f, 0.0), d(dauer))

## Funken in Schlagrichtung (richtung = Einheitsvektor, ZERO = rundum).
func funken(p: Vector2, f: Color, anzahl: int = 10, richtung: Vector2 = Vector2.ZERO, wucht: float = 700.0) -> void:
	for i in anzahl:
		var w := richtung.angle() + randf_range(-0.9, 0.9) if richtung != Vector2.ZERO else randf() * TAU
		_funken.append({"p": p, "v": Vector2(cos(w), sin(w)) * randf_range(0.35, 1.0) * wucht, "f": f.lerp(Color.WHITE, randf() * 0.6), "t": 0.0, "dauer": randf_range(0.14, 0.3)})

## Stoßring am Aufprall.
func ring(p: Vector2, f: Color, radius: float = 90.0) -> void:
	_ringe.append({"p": p, "f": f, "t": 0.0, "r": radius})

## Die Bildränder blitzen in einer Farbe auf (Dorf getroffen).
func rand_blitz(f: Color, staerke: float = 1.0) -> void:
	_rand_farbe = f
	_rand = maxf(_rand, staerke)

## Kurzer Stillstand beim Aufprall: Die Zeit des Spiels hält fast an, Ton läuft weiter.
func stopp(sek: float) -> void:
	if tempo > 1.5 or sek <= 0.0 or not is_inside_tree():
		return
	Engine.time_scale = 0.05
	get_tree().create_timer(sek, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)

func _exit_tree() -> void:
	Engine.time_scale = 1.0

## Lässt irgendeinen Knoten zittern und kehrt an seinen Platz zurück (Dorf, Palisade, Knopf).
func zittere(knoten: Control, staerke: float) -> void:
	if knoten == null or not is_instance_valid(knoten):
		return
	var alt: Dictionary = _zittern.get(knoten, {"staerke": 0.0, "heim": knoten.position})
	alt.staerke = maxf(alt.staerke, staerke)
	_zittern[knoten] = alt

## Lässt einen Knoten zittern (Bildschirm bei Dorfschaden).
func beben(knoten: Control, staerke: float) -> void:
	_bebt = knoten
	_beben = maxf(_beben, staerke)

## Rückstoß: Die getroffene Einheit blitzt auf, wird in Schlagrichtung gestoßen und federt zurück.
func wackel(n: Control, heim: Vector2, staerke: float = 12.0, richtung: float = 1.0) -> void:
	if n == null or not is_instance_valid(n):
		return
	n.set("blitz", 1.0)
	var tw := n.create_tween()
	tw.tween_property(n, "position", heim + Vector2(staerke * 2.2 * richtung, 0), d(0.045)).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "position", heim, d(0.24)).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	n.create_tween().tween_property(n, "blitz", 0.0, d(0.2))

## Großer Moment in der Bildmitte: Wort fährt herein, steht kurz, verschwindet.
func moment(t: String, f: Color, unterzeile: String = "", halten: float = 0.8) -> void:
	var band := ColorRect.new()
	band.color = Color(0.02, 0.03, 0.05, 0.82)
	band.size = Vector2(1920, 190)
	band.position = Vector2(0, 330)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	var strich := ColorRect.new()
	strich.color = f
	strich.size = Vector2(1920, 4)
	strich.position = Vector2(0, 186)
	band.add_child(strich)
	var l := Stil.zahl(t, 96, f)
	l.size = Vector2(1920, 130)
	l.position = Vector2(0, 14 if unterzeile != "" else 30)
	band.add_child(l)
	if unterzeile != "":
		var u := Stil.text(unterzeile, 30, Stil.BEIN, 700)
		u.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		u.size = Vector2(1920, 40)
		u.position = Vector2(0, 134)
		band.add_child(u)
	band.modulate.a = 0.0
	l.pivot_offset = l.size / 2.0
	l.scale = Vector2(1.6, 1.6)
	var tw := band.create_tween()
	tw.tween_property(band, "modulate:a", 1.0, d(0.12))
	tw.parallel().tween_property(l, "scale", Vector2.ONE, d(0.22)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(d(halten))
	tw.tween_property(band, "modulate:a", 0.0, d(0.2))
	tw.tween_callback(band.queue_free)

func _process(delta: float) -> void:
	var dt := delta * tempo
	if _beben > 0.0 and _bebt != null and is_instance_valid(_bebt):
		_beben = maxf(0.0, _beben - dt * 60.0)
		_bebt.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _beben if _beben > 0.0 else Vector2.ZERO
	for k: Variant in _zittern.keys():
		var z: Dictionary = _zittern[k]
		if not is_instance_valid(k):
			_zittern.erase(k)
			continue
		z.staerke = maxf(0.0, z.staerke - dt * 50.0)
		k.position = z.heim + (Vector2(randf_range(-1, 1), randf_range(-0.4, 0.4)) * z.staerke if z.staerke > 0.0 else Vector2.ZERO)
		if z.staerke <= 0.0:
			_zittern.erase(k)
	if _teile.is_empty() and _hiebe.is_empty() and _funken.is_empty() and _ringe.is_empty() and _blende.a <= 0.0 and _rand <= 0.0:
		return
	_rand = maxf(0.0, _rand - dt * 2.6)
	for s: Dictionary in _teile:
		s.t += dt
		s.v.y += 1500.0 * dt
		s.p += s.v * dt
		s.w += dt * 9.0
	_teile = _teile.filter(func(s: Dictionary) -> bool: return s.t < s.dauer)
	for s: Dictionary in _funken:
		s.t += dt
		s.p += s.v * dt
		s.v *= 1.0 - minf(1.0, dt * 5.0)
	_funken = _funken.filter(func(s: Dictionary) -> bool: return s.t < s.dauer)
	for r: Dictionary in _ringe:
		r.t += dt
	_ringe = _ringe.filter(func(r: Dictionary) -> bool: return r.t < 0.26)
	for h: Dictionary in _hiebe:
		h.t += dt
	_hiebe = _hiebe.filter(func(h: Dictionary) -> bool: return h.t < 0.22)
	queue_redraw()

func _draw() -> void:
	if _blende.a > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), _blende)
	if _rand > 0.0:
		var a := Color(_rand_farbe, 0.75 * minf(1.0, _rand))
		var b := Color(_rand_farbe, 0.0)
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, 150), Vector2(0, 150)]), PackedColorArray([a, a, b, b]))
		draw_polygon(PackedVector2Array([Vector2(0, size.y - 150), Vector2(size.x, size.y - 150), size, Vector2(0, size.y)]), PackedColorArray([b, b, a, a]))
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(190, 0), Vector2(190, size.y), Vector2(0, size.y)]), PackedColorArray([a, b, b, a]))
		draw_polygon(PackedVector2Array([Vector2(size.x - 190, 0), Vector2(size.x, 0), size, Vector2(size.x - 190, size.y)]), PackedColorArray([b, a, a, b]))
	for r: Dictionary in _ringe:
		var k: float = r.t / 0.26
		draw_arc(r.p, r.r * (0.25 + 0.75 * sqrt(k)), 0, TAU, 40, Color(r.f, 1.0 - k), 10.0 * (1.0 - k) + 1.0, true)
	for s: Dictionary in _funken:
		var al: float = 1.0 - s.t / s.dauer
		draw_line(s.p, s.p - s.v * 0.035, Color(s.f, al), 4.0 * al + 1.0, true)
	for s: Dictionary in _teile:
		var al: float = 1.0 - s.t / s.dauer
		draw_set_transform(s.p, s.w, Vector2.ONE)
		draw_colored_polygon(PackedVector2Array([Vector2(-s.g, -s.g * 0.5), Vector2(s.g, -s.g * 0.2), Vector2(0, s.g)]), Color(s.f, al))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for h: Dictionary in _hiebe:
		var k: float = h.t / 0.22
		var r := Vector2(cos(h.w), sin(h.w))
		var a: Vector2 = h.p - r * 110.0
		var b: Vector2 = a + r * 220.0 * minf(1.0, k * 2.2)
		var a2: Vector2 = a + r * 220.0 * maxf(0.0, k * 2.0 - 1.0)
		draw_line(a2, b, Color(h.f, 1.0 - k * 0.6), 16.0 * (1.0 - k * 0.5))
		draw_line(a2, b, Color(1, 1, 1, 1.0 - k), 6.0)
