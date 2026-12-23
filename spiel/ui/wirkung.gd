class_name Wirkung
extends Node2D
## Alles, was zwischen den Dingen fliegt: Glut, Frost, Tropfen und Rauchfäden von Nachbar zu Nachbar, dazu Stöße, Druckwellen, Zahlen.
var wagen: Wagen
var _licht := Node2D.new()
var _t := 0.0

func _ready() -> void:
	_licht.material = Stil.additiv()
	add_child(_licht)
	_licht.draw.connect(_male_licht)

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()
	_licht.queue_redraw()

## Bahn eines Teilchens vom Rand der Quelle in den Empfänger hinein.
func _bahn(e: Dictionary, i: int, tempo: float, streu: float) -> Array:
	var s := fposmod(i * 0.618 + float(e.von) * 0.37 + float(e.auf) * 0.21, 1.0)
	var u := fposmod(_t * tempo * (0.8 + 0.4 * s) + s * 5.0, 1.0)
	var n := Vector2(e.n)
	var q := n.orthogonal()
	var c := wagen.mitte(e.p)
	var a := c + n * wagen.zelle * 0.62 + q * (s - 0.5) * wagen.zelle * 0.75
	var z := c - n * wagen.zelle * 0.02 + q * (fposmod(s * 7.3, 1.0) - 0.5) * wagen.zelle * 0.55
	return [a.lerp(z, u) + q * sin(u * 5.0 + s * 20.0) * wagen.zelle * streu, u, s]

func _male_licht() -> void:
	var c := wagen.zelle
	for e: Dictionary in wagen.einfluss:
		if e.kraft == "hitze" or e.kraft == "glut":
			var stark: bool = e.kraft == "hitze"
			var m := wagen.mitte(e.p) + Vector2(e.n) * c * 0.46
			var f := 0.75 + 0.25 * sin(_t * 7.0 + float(e.auf))
			_licht.draw_set_transform(m, Vector2(e.n).angle(), Vector2(0.42, 1.0))
			Stil.schein(_licht, Vector2.ZERO, c * 0.62, Color(1.0, 0.40, 0.08, (0.62 if stark else 0.34) * f))
			_licht.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
			for i in (12 if stark else 6):
				var b := _bahn(e, i, 1.15, 0.05)
				var k: float = sin(b[1] * PI)
				var r: float = c * (0.05 + 0.05 * b[2]) * (1.15 - b[1] * 0.6)
				Stil.schein(_licht, b[0], r * 2.2, Color(1.0, 0.36, 0.06, 0.8 * k))
				Stil.schein(_licht, b[0], r, Color(1.0, 0.86, 0.45, k))
		elif e.kraft == "kaelte":
			for i in 9:
				var b := _bahn(e, i, 0.38, 0.06)
				Stil.schein(_licht, b[0], c * 0.13, Color(0.35, 0.7, 1.0, 0.45 * sin(b[1] * PI)))

func _draw() -> void:
	var c := wagen.zelle
	for e: Dictionary in wagen.einfluss:
		match e.kraft:
			"naesse":
				for i in 7:
					var b := _bahn(e, i, 0.85, 0.03)
					var k: float = sin(b[1] * PI)
					var r: float = c * (0.032 + 0.028 * b[2]) * k
					if r < 0.8:
						continue
					var v := -Vector2(e.n)
					var form := PackedVector2Array([b[0] - v * r * 2.6, b[0] + v.orthogonal() * r, b[0] + v * r, b[0] - v.orthogonal() * r])
					draw_circle(b[0], r + 2.5, Stil.TINTE, true, -1, true)
					draw_colored_polygon(form, Color("8fdcff"))
					draw_circle(b[0], r, Color("6cc4f2"), true, -1, true)
			"kaelte":
				for i in 7:
					var b := _bahn(e, i, 0.38, 0.06)
					var r: float = c * (0.045 + 0.04 * b[2]) * sin(b[1] * PI)
					for j in 3:
						var a := Vector2.from_angle(_t * 0.8 + b[2] * 9.0 + j * PI / 3.0) * r
						draw_line(b[0] - a, b[0] + a, Color(0.92, 0.98, 1.0, 0.95), 2.2, true)
			"rauch":
				for i in 7:
					var b := _bahn(e, i, 0.42, 0.09)
					var k: float = sin(b[1] * PI)
					var r: float = c * (0.10 + 0.12 * b[1])
					draw_texture_rect(Stil.bild("f_dampf"), Rect2(b[0] - Vector2(r, r), Vector2(r, r) * 2), false, Color(0.80, 0.72, 0.80, 0.75 * k))

func raeume() -> void:
	for n: Node in get_children():
		if n != _licht:
			n.queue_free()

# --- Einzelne Ereignisse ------------------------------------------------------

func funken(p: Vector2, farbe: Color, n := 18, wucht := 1.0) -> void:
	var c := _stoss(p, "f_strich", n, 0.55, farbe)
	c.material = Stil.additiv()
	c.spread = 180
	c.particle_flag_align_y = true
	c.gravity = Vector2(0, 620)
	c.initial_velocity_min = wagen.zelle * 1.6 * wucht
	c.initial_velocity_max = wagen.zelle * 5.4 * wucht
	c.damping_min = 60
	c.damping_max = 160
	c.scale_amount_min = wagen.zelle * 0.0018
	c.scale_amount_max = wagen.zelle * 0.0052 * sqrt(wucht)

func dampf(p: Vector2, farbe: Color, n := 10, gross := 1.0) -> void:
	var c := _stoss(p, "f_dampf", n, 1.15, farbe)
	c.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	c.emission_sphere_radius = wagen.zelle * 0.22
	c.direction = Vector2(0, -1)
	c.spread = 60
	c.gravity = Vector2(-20, -90)
	c.initial_velocity_min = wagen.zelle * 0.5
	c.initial_velocity_max = wagen.zelle * 1.7
	c.damping_min = 90
	c.damping_max = 140
	c.angle_min = -180
	c.angle_max = 180
	c.angular_velocity_min = -60
	c.angular_velocity_max = 60
	c.scale_amount_min = wagen.zelle * 0.0022 * gross
	c.scale_amount_max = wagen.zelle * 0.0050 * gross
	var v := Gradient.new()
	v.offsets = PackedFloat32Array([0, 0.3, 1])
	v.colors = PackedColorArray([Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
	c.color_ramp = v
	c.scale_amount_curve = null

func tropfen(p: Vector2, farbe: Color, n := 14) -> void:
	var c := _stoss(p, "f_schein", n, 0.6, farbe)
	c.direction = Vector2(0, -1)
	c.spread = 75
	c.gravity = Vector2(0, 1100)
	c.initial_velocity_min = wagen.zelle * 1.5
	c.initial_velocity_max = wagen.zelle * 4.2
	c.scale_amount_min = wagen.zelle * 0.0008
	c.scale_amount_max = wagen.zelle * 0.0021

func _stoss(p: Vector2, bild: String, n: int, dauer: float, farbe: Color) -> CPUParticles2D:
	var c := CPUParticles2D.new()
	c.position = p
	c.texture = Stil.bild(bild)
	c.one_shot = true
	c.explosiveness = 0.94
	c.amount = n
	c.lifetime = dauer
	c.lifetime_randomness = 0.4
	c.color = farbe
	var kurve := Curve.new()
	kurve.add_point(Vector2(0, 1))
	kurve.add_point(Vector2(1, 0))
	c.scale_amount_curve = kurve
	add_child(c)
	c.emitting = true
	c.finished.connect(c.queue_free)
	return c

func welle(p: Vector2, r: float, farbe: Color, kraft := 1.0) -> void:
	var w := ColorRect.new()
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.position = p - Vector2(r, r)
	w.size = Vector2(r, r) * 2
	w.z_index = 2
	w.material = ShaderMaterial.new()
	w.material.shader = load("res://ui/licht/welle.gdshader")
	w.material.set_shader_parameter("farbe", Vector3(farbe.r, farbe.g, farbe.b))
	w.material.set_shader_parameter("kraft", kraft)
	w.material.set_shader_parameter("saat", randf() * 9.0)
	add_child(w)
	var tw := w.create_tween()
	tw.tween_method(func(u: float) -> void: w.material.set_shader_parameter("u", u), 0.0, 1.0, 0.5 + 0.12 * kraft)
	tw.tween_callback(w.queue_free)

## Lichtblitz mit Strahlen, für die großen Momente.
func strahlen(p: Vector2, r: float, farbe: Color) -> void:
	var s := Node2D.new()
	s.position = p
	s.material = Stil.additiv()
	s.draw.connect(func() -> void:
		Stil.schein(s, Vector2.ZERO, r, farbe)
		for i in 10:
			var a := Vector2.from_angle(i * TAU / 10.0 + 0.2 * (i % 3))
			var l := r * (1.25 if i % 2 == 0 else 0.8)
			s.draw_colored_polygon(PackedVector2Array([a.orthogonal() * r * 0.05, a * l, -a.orthogonal() * r * 0.05]), Color(farbe, 0.55)))
	add_child(s)
	s.scale = Vector2(0.3, 0.3)
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(s, "rotation", 0.7, 0.7)
	tw.tween_property(s, "modulate:a", 0.0, 0.55).set_delay(0.12)
	tw.chain().tween_callback(s.queue_free)

## Was die Verwandlung gebracht hat, fliegt als Zahl hoch.
func zahl(p: Vector2, wert: int) -> void:
	if wert == 0:
		return
	var s := Node2D.new()
	s.position = p
	s.z_index = 3
	var gross := 34 + mini(absi(wert), 20)
	s.draw.connect(func() -> void: Stil.schreibe(s, ("+%d" if wert > 0 else "%d") % wert, Vector2.ZERO, gross, Stil.GOLD if wert > 0 else Color("ff7a5c"), 900, 12))
	add_child(s)
	s.scale = Vector2(0.2, 0.2)
	s.rotation = randf_range(-0.12, 0.12)
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "scale", Vector2.ONE, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tw.tween_property(s, "position:y", p.y - wagen.zelle * 0.62, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(s, "modulate:a", 0.0, 0.3).set_delay(0.75)
	tw.chain().tween_callback(s.queue_free)
