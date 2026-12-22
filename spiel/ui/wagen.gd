class_name Wagen
extends Node2D
## Der aufgeschnittene Dampfwagen. Ursprung = obere linke Ecke der Ladefläche.
var b := 4
var h := 3
var zelle := 100.0
var faehrt := false
var knoten := {}        # id -> Ding
var einfluss: Array = []
var hervor: Dictionary = {}      # {felder:[Vector2i], farbe:Color}
var greifer_zeigen: Array = []   # [[vorn, hinten]]
var warnfelder: Array = []       # Felder, die das Ereignis treffen würde
var warnzeichen := ""
var _rad := 0.0
var _t := 0.0
var _beben := 0.0
var _puff := 0.0
var _inhalt := Node2D.new()
var _oben := Node2D.new()
var _basis := Vector2.ZERO

func _ready() -> void:
	add_child(_inhalt)
	add_child(_oben)
	_oben.draw.connect(_zeichne_oben)

func richte(breite: int, hoehe: int) -> void:
	b = breite
	h = hoehe
	zelle = minf(100.0, 462.0 / h)
	if h <= 3:
		zelle = 124.0
	var ganz := b * zelle + 40 + 270
	_basis = Vector2(352 + (1226 - ganz) / 2.0 + 20, 606 - h * zelle)
	position = _basis
	for k: Ding in knoten.values():
		k.queue_free()
	knoten.clear()
	queue_redraw()

func beben(k: float) -> void:
	_beben = maxf(_beben, k)

func _process(dt: float) -> void:
	_t += dt
	_beben = move_toward(_beben, 0, dt * 40)
	var v := Vector2.ZERO
	if faehrt:
		_rad += dt * 5.0
		v.y = absf(sin(_t * 9.0)) * -3.0
		queue_redraw()
		_puff -= dt
		if _puff <= 0:
			_puff = 0.24
			_dampf()
	position = _basis + v + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _beben
	_oben.queue_redraw()

func feld_bei(p: Vector2) -> Vector2i:
	var q := (p - _basis) / zelle
	return Vector2i(floori(q.x), floori(q.y))

func mitte(p: Vector2i) -> Vector2:
	return (Vector2(p) + Vector2(0.5, 0.5)) * zelle

func _draw() -> void:
	var g := Vector2(b, h) * zelle
	# Kessel vorn
	var k := Stil.bild("kessel")
	var kg := k.get_size() * 0.80
	var kp := Vector2(g.x + 14, g.y + 34 - kg.y)
	draw_texture_rect(k, Rect2(kp, kg), false)
	# Kasten
	draw_style_box(Stil.kasten(Color("7a4f2c"), Stil.TINTE, 7, 12), Rect2(-24, -24, g.x + 48, g.y + 50))
	draw_rect(Rect2(-14, -14, g.x + 28, 8), Color("a87542"))
	draw_rect(Rect2(-7, -7, g.x + 14, g.y + 14), Stil.TINTE)
	draw_rect(Rect2(Vector2.ZERO, g), Color("43301f"))
	for y in h:
		for x in b:
			var r := Rect2(Vector2(x, y) * zelle + Vector2(2, 2), Vector2(zelle - 4, zelle - 4))
			draw_rect(r, Color("553d28") if (x + y) % 2 == 0 else Color("4d3724"))
			draw_line(r.position + Vector2(10, zelle * 0.35), r.position + Vector2(zelle * 0.5, zelle * 0.35), Color(0, 0, 0, 0.13), 3)
			draw_line(r.position + Vector2(zelle * 0.4, zelle * 0.68), r.position + Vector2(zelle - 16, zelle * 0.68), Color(0, 0, 0, 0.13), 3)
	# Dach
	var dach := PackedVector2Array()
	for i in 25:
		var a := i / 24.0
		dach.append(Vector2(lerpf(-50, g.x + 50, a), -24 - sin(a * PI) * 34))
	dach.append(Vector2(g.x + 50, -12))
	dach.append(Vector2(-50, -12))
	draw_colored_polygon(dach, Color("9c3f2c"))
	dach.append(dach[0])
	draw_polyline(dach, Stil.TINTE, 7, true)
	# Laterne hinten
	draw_line(Vector2(-24, 26), Vector2(-46, 26), Stil.TINTE, 7)
	draw_style_box(Stil.kasten(Color("ffd45e"), Stil.TINTE, 5, 6), Rect2(-62, 28, 32, 40))
	# Räder
	var rad := Stil.bild("rad")
	for x: float in [70.0, g.x - 60, g.x + 180]:
		draw_set_transform(Vector2(x, g.y + 70), _rad, Vector2.ONE)
		draw_texture_rect(rad, Rect2(-64, -64, 128, 128), false)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _zeichne_oben() -> void:
	for p: Vector2i in warnfelder:
		var a := 0.18 + 0.10 * sin(_t * 4.0)
		_oben.draw_rect(Rect2(Vector2(p) * zelle, Vector2(zelle, zelle)), Color(Stil.ROT, a) if warnzeichen != "regen" else Color(Stil.BLAU, a + 0.08))
	if not hervor.is_empty():
		for p: Vector2i in hervor.felder:
			var r := Rect2(Vector2(p) * zelle + Vector2(3, 3), Vector2(zelle - 6, zelle - 6))
			_oben.draw_rect(r, Color(hervor.farbe, 0.32))
			_oben.draw_rect(r, hervor.farbe, false, 5)
	for e: Dictionary in einfluss:
		var p: Vector2 = mitte(e.p) + Vector2(e.n) * zelle * 0.5
		var s := 30.0 + 4.0 * sin(_t * 5.0)
		_oben.draw_circle(p, s * 0.62, Stil.TINTE)
		_oben.draw_circle(p, s * 0.52, Stil.PAPIER)
		Stil.zeichne(_oben, "z_" + e.kraft, p, s * 0.86)
	for q: Array in greifer_zeigen:
		_pfeil(mitte(q[0]), mitte(q[1]), 26)
		_pfeil(mitte(q[1]), mitte(q[0]), 26)

func _pfeil(a: Vector2, z: Vector2, bauch: float) -> void:
	var n := (z - a).normalized()
	var s := n.orthogonal() * bauch * 1.6
	var pts := PackedVector2Array()
	for i in 17:
		var u := i / 16.0
		pts.append(a.lerp(z, 0.12 + u * 0.76) + s * sin(u * PI))
	_oben.draw_polyline(pts, Stil.TINTE, 11, true)
	_oben.draw_polyline(pts, Stil.GOLD, 5, true)
	var e := pts[16]
	var r := (pts[16] - pts[13]).normalized()
	_oben.draw_colored_polygon(PackedVector2Array([e + r * 17, e + r.orthogonal() * 12, e - r.orthogonal() * 12]), Stil.GOLD)

## Rauchwölkchen aus dem Schornstein, ziehen nach hinten weg.
func _dampf() -> void:
	var s := Sprite2D.new()
	s.texture = Stil.bild("rauch")
	s.z_index = -1
	s.position = Vector2(b * zelle + 14 + 192, h * zelle + 34 - 368 + 6)
	s.scale = Vector2(0.14, 0.14)
	add_child(s)
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "position", s.position + Vector2(randf_range(-420, -330), randf_range(-150, -90)), 1.5)
	tw.tween_property(s, "scale", Vector2(0.55, 0.55), 1.5)
	tw.tween_property(s, "rotation", randf_range(-1, 1), 1.5)
	tw.tween_property(s, "modulate:a", 0.0, 1.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.chain().tween_callback(s.queue_free)

# --- Dinge -------------------------------------------------------------

func ding(id: int) -> Ding:
	return knoten.get(id)

func setze_ding(t: Dictionary, ploppt := false) -> Ding:
	var k := Ding.neu(t.art, t.d, zelle)
	k.position = Vector2(t.x, t.y) * zelle
	_inhalt.add_child(k)
	knoten[t.id] = k
	if ploppt:
		_ploppe(k)
	return k

func _ploppe(k: Ding) -> void:
	var m := k.groesse() / 2.0
	var ziel := k.position
	k.scale = Vector2(0.55, 0.55)
	k.position = ziel + m * 0.45
	var tw := k.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(k, "scale", Vector2.ONE, 0.22)
	tw.tween_property(k, "position", ziel, 0.22)

func entferne(id: int) -> void:
	if knoten.has(id):
		knoten[id].queue_free()
		knoten.erase(id)

## Wagen an einen Zustand angleichen (Vorschau, Packen, Ende einer Stunde).
func zeige(l: Ladung, schicksale := {}, weich := true) -> void:
	for id: int in knoten.keys():
		if not l.dinge.has(id) or l.dinge[id].art != knoten[id].art:
			entferne(id)
	for id: int in l.dinge:
		var t: Dictionary = l.dinge[id]
		var k: Ding = knoten.get(id)
		if k == null:
			k = setze_ding(t)
		var ziel := Vector2(t.x, t.y) * zelle
		k.d = t.d
		if k.position.distance_to(ziel) > 1.0 and weich:
			k.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(k, "position", ziel, 0.12)
		elif not weich:
			k.position = ziel
		k.schicksal = schicksale.get(id, "")
		k.fortschritt = fortschritt(t)
		k.queue_redraw()
	einfluss = l.einfluesse()

static func fortschritt(t: Dictionary) -> Array:
	var s := Ladung.stoff(t.art)
	var aus: Array = []
	for kraft: String in ["hitze", "naesse"]:
		if s.has(kraft) and t[kraft] > 0 and int(s[kraft][0]) > 1:
			aus.append([kraft, t[kraft], int(s[kraft][0])])
	if s.has("frisch") and t.alter >= 2:
		aus.append(["zeit", t.alter, int(s.zeit[0])])
	return aus

func stoss(p: Vector2, farbe: Color, n := 14, hoch := false, gross := 9.0) -> void:
	var c := CPUParticles2D.new()
	c.position = p
	c.one_shot = true
	c.explosiveness = 0.9
	c.amount = n
	c.lifetime = 0.8 if hoch else 0.5
	c.spread = 35 if hoch else 180
	c.direction = Vector2(0, -1)
	c.gravity = Vector2(0, -60 if hoch else 420)
	c.initial_velocity_min = 60
	c.initial_velocity_max = 160 if hoch else 260
	c.scale_amount_min = gross * 0.5
	c.scale_amount_max = gross * (2.2 if hoch else 1.0)
	c.color = farbe
	var kurve := Curve.new()
	kurve.add_point(Vector2(0, 1))
	kurve.add_point(Vector2(1, 0))
	c.scale_amount_curve = kurve
	add_child(c)
	c.emitting = true
	get_tree().create_timer(1.4).timeout.connect(c.queue_free)

func blitz(name: String, p: Vector2, gross: float) -> void:
	var s := Sprite2D.new()
	s.texture = Stil.bild(name)
	s.position = p
	var k := gross / s.texture.get_width()
	s.scale = Vector2(k, k) * 0.3
	add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2(k, k), 0.09)
	tw.tween_interval(0.1)
	tw.tween_property(s, "modulate:a", 0.0, 0.2)
	tw.tween_callback(s.queue_free)
