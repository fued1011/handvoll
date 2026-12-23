class_name Szene
extends Node2D
## Die Welt draußen: Himmel, vier Ebenen Landschaft, Straße, Nebel, Vordergrund. "zeit" 0 = Abend, 0.5 = Nacht, 1 = Morgen.
const F := {
	"wiese": [["1c1546", "7a3a86", "ff9d6c", "a85a8c", "1a1030", "ffc6a2", "fff0d2"], ["090a26", "2b2160", "7d4fa4", "4d3c80", "0f0b22", "c6b0ff", "fdf3dc"], ["2d3f80", "b56e9e", "ffd592", "cf93a0", "251838", "ffe9b8", "fff8e6"]],
	"wald": [["0a2b36", "227069", "e0d68c", "4f8f7c", "081b1e", "f0f2b4", "fff6cf"], ["03131b", "0d3a43", "43988c", "2a6a68", "041215", "a8f2da", "eafff2"], ["1c5a64", "60b092", "ffe9a6", "8cc4a2", "102a2b", "fff5c6", "fffbe2"]],
	"pass": [["141f4c", "4f5ea2", "ffb9a2", "7f84ba", "111a38", "ffdacd", "fff0e2"], ["040b22", "102d66", "3f7cbc", "35609e", "080f2a", "c2e8ff", "f2faff"], ["3c5d9e", "93b6dc", "ffe4c4", "aec4e0", "1e2c54", "fff2e0", "ffffff"]],
	"wueste": [["3a0f30", "ac3c3c", "ffb44c", "cc6248", "240a1a", "ffd48e", "ffe2ac"], ["12091f", "4b1f4b", "c8564c", "7e354e", "150716", "ffb4a2", "ffd9b8"], ["4c2b5c", "dc6e52", "ffe28c", "e2946a", "341424", "ffe9b4", "fff2cc"]]}
const LAGE := [[1, 140.0, 620.0, 0.04, 0.80, 0.75, 0.30], [2, 215.0, 560.0, 0.10, 0.56, 0.70, 0.42], [3, 296.0, 480.0, 0.24, 0.32, 0.62, 0.52], [4, 345.0, 420.0, 0.52, 0.12, 0.40, 0.60], [5, 646.0, 520.0, 1.0, 0.13, 0.0, 1.0]]
var gegend := "wiese": set = _setze_gegend
var tempo := 0.0
var weg := 0.0
var wetter := ""
var zeit := 0.0
var zeit_ziel := 0.0
var mond := Vector2(1395, 225)
var mond_r := 112.0
var blick := 0.0                    # 1 = unterwegs: Kamera hebt sich, die Theke ist weg
var vorne := Node2D.new()          # liegt vor dem Wagen
var farben: Array = []
var _himmel := ColorRect.new()
var _ebenen: Array = []
var _nebel: Array = []
var _vorder := ColorRect.new()
var _rand := ColorRect.new()
var _strahlen := ColorRect.new()
var _regen := Node2D.new()
var _schweben: CPUParticles2D
var _hell := 0.0
var _langsam := 0.0
var _sparstufe := 0

func _flaeche(shader: String, y: float, h: float) -> ColorRect:
	return _rechteck(ColorRect.new(), shader, y, h)

func _rechteck(r: ColorRect, shader: String, y: float, h: float) -> ColorRect:
	r.position = Vector2(0, y)
	r.size = Vector2(1920, h)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://ui/licht/%s.gdshader" % shader)
	r.material = m
	return r

func _init() -> void:
	add_child(_rechteck(_himmel, "himmel", 0, 1080))
	for l: Array in LAGE:
		if l[0] == 5:
			_nebel.append(_flaeche("nebel", 470, 250))
			add_child(_nebel[-1])
		var e := _flaeche("ebene", l[1], l[2])
		e.material.set_shader_parameter("tiefe", l[4])
		e.material.set_shader_parameter("dunst", l[5])
		e.material.set_shader_parameter("kraft", l[6])
		add_child(e)
		_ebenen.append(e)
	vorne.z_index = 3
	add_child(vorne)
	_nebel.append(_flaeche("nebel", 640, 300))
	vorne.add_child(_nebel[-1])
	vorne.add_child(_regen)
	_regen.draw.connect(_male_regen)
	vorne.add_child(_rechteck(_vorder, "ebene", 566, 520))
	_vorder.material.set_shader_parameter("tiefe", 0.0)
	_vorder.material.set_shader_parameter("dunst", 0.0)
	_vorder.material.set_shader_parameter("kraft", 0.30)
	_vorder.material.set_shader_parameter("lichter", 0.0)
	vorne.add_child(_rechteck(_strahlen, "strahlen", 0, 1080))
	vorne.add_child(_rechteck(_rand, "rand", 0, 1080))
	_setze_gegend(gegend)

func _setze_gegend(g: String) -> void:
	gegend = g
	for i in 5:
		_ebenen[i].material.set_shader_parameter("form", Stil.bild("n_%s_%d" % [g, i + 1]))
	_vorder.material.set_shader_parameter("form", Stil.bild("n_%s_6" % g))
	if _schweben:
		_schweben.queue_free()
	_schweben = _teilchen(g)
	vorne.add_child(_schweben)
	vorne.move_child(_schweben, 1)

func _teilchen(g: String) -> CPUParticles2D:
	var c := CPUParticles2D.new()
	c.position = Vector2(960, 520 if g != "pass" else -20)
	c.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	c.emission_rect_extents = Vector2(1100, 240) if g != "pass" else Vector2(1200, 10)
	c.amount = {"wiese": 46, "wald": 60, "pass": 190, "wueste": 70}[g]
	c.lifetime = 7.0 if g != "pass" else 11.0
	c.preprocess = 11.0
	c.texture = Stil.bild("f_schein")
	c.gravity = Vector2.ZERO
	c.direction = Vector2(-1, 0.1) if g != "pass" else Vector2(-0.35, 1)
	c.spread = 60 if g != "pass" else 16
	c.initial_velocity_min = 8.0 if g != "pass" else 80.0
	c.initial_velocity_max = 34.0 if g != "pass" else 150.0
	c.scale_amount_min = 0.03
	c.scale_amount_max = {"wiese": 0.09, "wald": 0.06, "pass": 0.075, "wueste": 0.06}[g]
	c.color = {"wiese": Color(1, 0.86, 0.4), "wald": Color(0.65, 1, 0.75), "pass": Color(0.95, 0.98, 1, 0.9), "wueste": Color(1, 0.66, 0.36)}[g]
	if g != "pass":
		var v := Gradient.new()
		v.offsets = PackedFloat32Array([0, 0.25, 0.5, 0.75, 1])
		v.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color(1, 1, 1, 0.25), Color.WHITE, Color(1, 1, 1, 0)])
		c.color_ramp = v
		c.material = Stil.additiv()
	return c

## Kommt die Grafikkarte dauerhaft nicht mit, fallen Feinheiten weg, bevor es ruckelt.
func _spare(dt: float) -> void:
	_langsam = _langsam + dt if Engine.get_frames_per_second() < 45 and Time.get_ticks_msec() > 5000 else 0.0
	if _langsam > 3.0 and _sparstufe < 2:
		_langsam = 0.0
		_sparstufe += 1
		_himmel.material.set_shader_parameter("stufen", 3 if _sparstufe == 1 else 2)
		_nebel[1].visible = false
		_nebel[0].visible = _sparstufe < 2
		_rand.visible = _sparstufe < 2

func _process(dt: float) -> void:
	if not Probe.aus:
		_spare(dt)
	weg += tempo * dt
	zeit = lerpf(zeit, zeit_ziel, 1.0 - exp(-dt * 1.6))
	_hell = move_toward(_hell, 1.0 if wetter == "sonne" else 0.0, dt * 2.5)
	var u := clampf(zeit, 0, 1)
	var g: Array = F[gegend]
	var a: Array = g[0] if u < 0.5 else g[1]
	var z: Array = g[1] if u < 0.5 else g[2]
	var t := smoothstep(0.0, 1.0, fmod(u * 2.0, 1.0) if u < 1.0 else 1.0)
	farben.clear()
	for i in 7:
		var c := Color(a[i]).lerp(Color(z[i]), t).lerp(Color(g[2][i]), _hell * 0.7)
		if wetter == "regen":
			c = c.darkened(0.28).lerp(Color("34455e"), 0.25)
		farben.append(c)
	var nacht := sin(u * PI)
	var h: ShaderMaterial = _himmel.material
	for q: Array in [["oben", 0], ["mitte", 1], ["horizont", 2], ["mond_farbe", 6]]:
		h.set_shader_parameter(q[0], _v(farben[q[1]]))
	h.set_shader_parameter("mond", mond + Vector2(-240.0 * (u - 0.5), 70.0 * absf(u - 0.5)))
	h.set_shader_parameter("mond_r", mond_r)
	h.set_shader_parameter("nacht", 0.25 + 0.75 * nacht)
	h.set_shader_parameter("weg", weg)
	h.set_shader_parameter("polarlicht", nacht * 0.75 if gegend == "pass" else 0.0)
	h.set_shader_parameter("wolken", 1.0 if wetter == "regen" else 0.5)
	for i in 5:
		_ebenen[i].position.y = LAGE[i][1] + blick * [22.0, 34.0, 52.0, 74.0, 96.0][i]
		_faerbe(_ebenen[i], LAGE[i][3])
	_nebel[0].position.y = 470 + blick * 84
	_nebel[1].position.y = 640 + blick * 96
	_vorder.position.y = 572 + blick * 14
	_faerbe(_vorder, 1.7)
	for n: ColorRect in _nebel:
		n.material.set_shader_parameter("farbe", _v(farben[3].lerp(farben[2], 0.25)))
		n.material.set_shader_parameter("weg", weg)
	_nebel[0].material.set_shader_parameter("dichte", 0.62)
	_nebel[1].material.set_shader_parameter("dichte", 0.26)
	_nebel[1].material.set_shader_parameter("saat", 4.0)
	_strahlen.material.set_shader_parameter("kraft", _hell * 0.55)
	if wetter == "regen" or _regen.visible:
		_regen.visible = wetter == "regen"
		_regen.queue_redraw()
	if _schweben:
		_schweben.speed_scale = 1.0
		_schweben.gravity = Vector2(-tempo * 0.22, 0)

func _faerbe(e: ColorRect, k: float) -> void:
	var m: ShaderMaterial = e.material
	m.set_shader_parameter("nah", _v(farben[4]))
	m.set_shader_parameter("nebel", _v(farben[3]))
	m.set_shader_parameter("kante", _v(farben[5]))
	m.set_shader_parameter("versatz", fposmod(weg * k / 2560.0, 1.0))

static func _v(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)

func _male_regen() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for i in 150:
		var k := 0.6 + fmod(i * 0.37, 1.0) * 0.8
		var p := Vector2(fposmod(i * 157.3 - t * 620.0 * k, 2040.0) - 40, fposmod(i * 311.7 + t * 1650.0 * k, 900.0) - 60)
		_regen.draw_line(p, p + Vector2(-15, 42) * k, Color(0.72, 0.86, 1.0, 0.42 * k), 2.4 * k, true)
	for i in 40:
		var w := fmod(t * 2.3 + i * 0.41, 1.0)
		var p := Vector2(fposmod(i * 211.0 + floorf(t * 2.3 + i * 0.41) * 97.0, 1920.0), 700 + (i * 37) % 130)
		_regen.draw_arc(p, 3 + w * 13, PI, TAU, 8, Color(0.8, 0.92, 1, 0.5 * (1 - w)), 2, true)
