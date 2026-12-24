class_name Szene
extends Node2D
## Die Welt draußen in kleinen Pixeln: Himmel, Hügel, Bäume, Straße, Vordergrund. "zeit" 0 = Abend, 0.5 = Nacht, 1 = Morgen.
const F := {   # oben, mitte, horizont, nebel, licht, mond
	"wiese": [["2b5a6e", "5a9a9a", "f6bf7a", "3f7f80", "ffd9a0", "fff1d2"], ["1c3352", "2f5c78", "6fa9a0", "2b5a6a", "9fd0c4", "fbf3da"], ["62a8b4", "a9d8c4", "ffe3a8", "7fb8a8", "fff2cc", "fffaf0"]],
	"wald": [["27504c", "5c8f62", "f3cd78", "447660", "f4e0a0", "fff3d0"], ["15303c", "2a5a56", "86b07c", "264f4a", "b4d6a0", "f8f4d4"], ["62a486", "b6d494", "fff0b4", "82b084", "fff6d0", "fffaf0"]],
	"pass": [["34457a", "7488c4", "f8c4ac", "5f76b0", "ffe0cc", "fff2e4"], ["1a2650", "38549a", "90c4dc", "30488a", "bcd8f0", "f6fafc"], ["78a4d8", "bcd6ee", "ffead2", "98b8de", "ffffff", "ffffff"]],
	"wueste": [["5e2f55", "c06054", "fdb95e", "95475a", "ffcf92", "ffefc8"], ["2e2050", "663a6a", "de8a8e", "56305e", "eab0a0", "ffe8cc"], ["d27a62", "f4b074", "ffe6a8", "cf8462", "ffedc4", "fff8e4"]]}
var gegend := "wiese": set = _setze_gegend
var tempo := 0.0
var weg := 0.0
var wetter := ""
var zeit := 0.0
var zeit_ziel := 0.0
var mond := Vector2(0.735, 0.20)
var mond_r := 0.10
var blick := 0.0
var strasse := 200.0               # Oberkante der Straße; gibt der Wagen vor
var glut := 0.4
var zieht_ab := false              # der Ort bleibt zurück
var licht_ort := Vector2(200, 30)
var vorne := Node2D.new()
var farben: Array = []
var _himmel := ColorRect.new()
var _ebenen: Array[ColorRect] = []
var _nebel: Array[ColorRect] = []
var _rand := ColorRect.new()
var _wetterbild := Node2D.new()
var _stadt := Node2D.new()          # Häuser am Halt, ziehen mit der Straße vorbei
var _haeuser: Array[Sprite2D] = []
var _hell := 0.0
var _t := 0.0

func _rechteck(shader: String) -> ColorRect:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = ShaderMaterial.new()
	r.material.shader = load("res://ui/licht/%s.gdshader" % shader)
	return r

func _init() -> void:
	_himmel = _rechteck("himmel")
	add_child(_himmel)
	for i in 5:
		_ebenen.append(_rechteck("ebene"))
	for i in 2:
		_nebel.append(_rechteck("nebel"))
	for n: Node in [_ebenen[0], _ebenen[1], _nebel[0], _ebenen[2], _stadt, _ebenen[3]]:
		add_child(n)
	vorne.z_index = 3
	add_child(vorne)
	_rand = _rechteck("rand")
	for n: Node in [_nebel[1], _wetterbild, _ebenen[4], _rand]:
		vorne.add_child(n)
	_wetterbild.draw.connect(_male_wetter)
	_setze_gegend(gegend)

func _setze_gegend(g: String) -> void:
	gegend = g
	for i in 5:
		var t := Stil.bild("l_%s_%d" % [g, i + 1])
		_ebenen[i].material.set_shader_parameter("form", t)
		_ebenen[i].material.set_shader_parameter("bild", t.get_size())
		_ebenen[i].size = Vector2(Stil.b, t.get_height() + (70 if i < 3 else 0))
		_ebenen[i].material.set_shader_parameter("mass", _ebenen[i].size)

## Stellt den Ort auf. "von_rechts": Er rollt ins Bild, während der Wagen bremst.
func stadt(bau: String, faehrt_ein := false) -> void:
	zieht_ab = false
	for q in _haeuser:
		q.queue_free()
	_haeuser.clear()
	var liste: Array = [[bau, Stil.b - 196.0 if bau != "turm" else Stil.b - 150.0]]
	if bau != "burg" and bau != "mine":
		liste.append(["haus" if bau != "haus" else "gasthaus", 40.0])
	for z: Array in liste:
		var s := Sprite2D.new()
		s.texture = Stil.koerper("o_" + z[0])
		s.centered = false
		s.position = Vector2(z[1], -s.texture.get_height())
		s.material = Stil.licht(1.0)
		_stadt.add_child(s)
		_haeuser.append(s)
	if faehrt_ein:
		_stadt.position.x = -Stil.b - 20.0
		create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(_stadt, "position:x", 0.0, 2.6)
	else:
		_stadt.position.x = 0.0

func richte() -> void:
	_himmel.size = Vector2(Stil.b, Stil.h)
	_himmel.material.set_shader_parameter("mass", _himmel.size)
	_rand.size = _himmel.size
	for n in _nebel:
		n.visible = false
		n.size = Vector2(Stil.b, 70)
		n.material.set_shader_parameter("mass", n.size)
	_setze_gegend(gegend)

static func _v(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)

func _process(dt: float) -> void:
	_t += dt
	weg += tempo * dt
	zeit = lerpf(zeit, zeit_ziel, 1.0 - exp(-dt * 1.6))
	_hell = move_toward(_hell, 1.0 if wetter == "sonne" else 0.0, dt * 2.5)
	var u := clampf(zeit, 0, 1)
	var g: Array = F[gegend]
	var a: Array = g[0] if u < 0.5 else g[1]
	var z: Array = g[1] if u < 0.5 else g[2]
	var t := smoothstep(0.0, 1.0, fmod(u * 2.0, 1.0) if u < 1.0 else 1.0)
	farben.clear()
	for i in 6:
		var c := Color(a[i]).lerp(Color(z[i]), t).lerp(Color(g[2][i]), _hell * 0.7)
		if wetter == "regen":
			c = c.darkened(0.25).lerp(Color("2e3d66"), 0.25)
		farben.append(c)
	var nacht := sin(u * PI)
	var h: ShaderMaterial = _himmel.material
	for q: Array in [["oben", 0], ["mitte", 1], ["horizont", 2], ["mond_farbe", 5]]:
		h.set_shader_parameter(q[0], _v(farben[q[1]]))
	h.set_shader_parameter("mond", mond + Vector2(-0.12 * (u - 0.5), 0.06 * absf(u - 0.5)))
	h.set_shader_parameter("mond_r", mond_r)
	h.set_shader_parameter("nacht", 0.3 + 0.7 * nacht)
	h.set_shader_parameter("weg", weg)
	h.set_shader_parameter("polarlicht", nacht * 0.8 if gegend == "pass" else 0.0)
	h.set_shader_parameter("wolken", 1.0 if wetter == "regen" else 0.5)
	var y := strasse
	var lage := [y - 158.0, y - 142.0, y - 226.0, y - 26.0, Stil.h - 108.0 + 16.0 * (1.0 - blick)]
	for i in 5:
		var m: ShaderMaterial = _ebenen[i].material
		_ebenen[i].position = Vector2(0, lage[i])
		m.set_shader_parameter("versatz", fposmod(weg * [0.05, 0.16, 0.45, 1.0, 1.9][i], 1024.0))
		var nah := farben[0].darkened(0.34).lerp(Color("2a1c2e"), 0.22) as Color
		var grund := nah.lerp(farben[3], [0.88, 0.60, 0.22, 0.10, 0.0][i])
		if i == 3:      # die Straße: warmer Sand im Licht der Tageszeit
			m.set_shader_parameter("hell", _v(Color("b98a62").lerp(farben[3], 0.42).darkened(0.12)))
		else:
			m.set_shader_parameter("hell", _v(grund.lerp(farben[4], [0.26, 0.20, 0.17, 0.0, 0.0][i])))
		m.set_shader_parameter("dunkel", _v(grund))
		m.set_shader_parameter("nebel", _v(farben[3].lerp(farben[2], 0.35)))
		m.set_shader_parameter("dunst", [0.55, 0.40, 0.0, 0.0, 0.0][i])
	var s: ShaderMaterial = _ebenen[3].material
	s.set_shader_parameter("schein_ort", licht_ort)
	s.set_shader_parameter("glut", glut)
	if zieht_ab:
		_stadt.position.x -= tempo * dt * 0.9
	_stadt.position.y = y + 6.0
	for q in _haeuser:
		q.material.set_shader_parameter("ton", _v(farben[3]))
		q.material.set_shader_parameter("fern", 0.42)
	_nebel[0].position.y = y - 62
	_nebel[1].position.y = y - 14
	for i in 2:
		_nebel[i].material.set_shader_parameter("farbe", _v(farben[3].lerp(farben[2], 0.2)))
		_nebel[i].material.set_shader_parameter("weg", weg * [0.3, 1.2][i])
		_nebel[i].material.set_shader_parameter("dichte", [0.55, 0.20][i])
		_nebel[i].material.set_shader_parameter("saat", i * 4.0)
	_wetterbild.queue_redraw()

func _male_wetter() -> void:
	if wetter == "regen":
		for i in 110:
			var k := 0.6 + fmod(i * 0.37, 1.0) * 0.8
			var p := Vector2(fposmod(i * 157.3 - _t * 110.0 * k, Stil.b + 20.0) - 10, fposmod(i * 311.7 + _t * 380.0 * k, Stil.h * 0.86))
			_wetterbild.draw_line(p, p + Vector2(-2.6, 9.0) * k, Color(0.62, 0.74, 0.90, 0.16 + 0.20 * (k - 0.6)), 0.4 * k, true)
	var n: int = {"wiese": 10, "wald": 14, "pass": 60, "wueste": 16}[gegend]
	for i in n:
		var s := fmod(i * 0.6180, 1.0)
		if gegend == "pass":
			var p := Vector2(fposmod(i * 97.1 - _t * (8.0 + 9.0 * s) - weg * 0.5, Stil.b), fposmod(i * 61.7 + _t * (12.0 + 14.0 * s), Stil.h))
			Stil.schein(_wetterbild, p, 1.2 + 2.2 * s, Color(0.9, 0.95, 1.0, 0.30 + 0.4 * s))
		else:
			var p := Vector2(fposmod(i * 97.1 + sin(_t * 0.4 + i) * 14.0 - weg * 0.45, Stil.b), strasse - 90 + (i * 41) % 110 + sin(_t * 0.5 + i * 2.0) * 6.0)
			var a := maxf(0.0, sin(_t * 0.8 + i * 1.9))
			Stil.schein(_wetterbild, p, 2.6, Color(1.0, 0.82, 0.42, 0.55 * a) if gegend != "wald" else Color(0.66, 0.95, 0.72, 0.6 * a))
