class_name Szene
extends Node2D
## Die Welt draußen in kleinen Pixeln: Himmel, Hügel, Bäume, Straße, Vordergrund. "zeit" 0 = Abend, 0.5 = Nacht, 1 = Morgen.
const F := {   # oben, mitte, horizont, nebel, licht, mond
	"wiese": [["12142e", "3a2f5c", "c8644c", "4a3a5e", "a08088", "ffe0b4"], ["0a0a1c", "20285a", "4a62a0", "34487e", "7a92c8", "f2ecd8"], ["1e3260", "5c5a88", "f0a060", "6e6484", "c8aa98", "fff0d0"]],
	"wald": [["0c2030", "1f5058", "b8a868", "3a6a62", "a0b890", "f8f0c8"], ["060c16", "10303c", "2f7a72", "20524f", "68a898", "e0f8ea"], ["1c4a58", "4a907c", "f0d890", "78a88c", "d8d8a8", "fff6d8"]],
	"pass": [["141c44", "4a5890", "e8a090", "6a74a4", "c0b4c8", "ffe8dc"], ["070a1c", "142a5c", "3c70ac", "2c5088", "88aee0", "eef6ff"], ["2a4680", "6a8cc0", "f8c8a0", "7c94c0", "d8d4dc", "ffffff"]],
	"wueste": [["30102c", "983a3c", "ffa044", "b05040", "e8a070", "ffdca0"], ["100a1c", "44204a", "b44c48", "6c3048", "c08088", "ffd4b0"], ["382450", "a04c48", "f8b860", "a06050", "e0a880", "ffeec4"]]}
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
		_ebenen[i].size = Vector2(Stil.b, t.get_height())
		_ebenen[i].material.set_shader_parameter("mass", _ebenen[i].size)

## Stellt den Ort auf. "von_rechts": Er rollt ins Bild, während der Wagen bremst.
func stadt(bau: String, von_rechts := false) -> void:
	for q in _haeuser:
		q.queue_free()
	_haeuser.clear()
	var liste: Array = [[bau, Stil.b - 196.0 if bau != "turm" else Stil.b - 150.0]]
	if bau != "burg" and bau != "mine":
		liste.append(["haus" if bau != "haus" else "gasthaus", 40.0])
	for z: Array in liste:
		var s := Sprite2D.new()
		s.texture = Stil.bild("o_" + z[0])
		s.centered = false
		s.position = Vector2(z[1], -s.texture.get_height())
		s.material = ShaderMaterial.new()
		s.material.shader = load("res://ui/licht/haus.gdshader")
		_stadt.add_child(s)
		_haeuser.append(s)
	if von_rechts:
		_stadt.position.x = Stil.b + 20.0
		create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(_stadt, "position:x", 0.0, 2.6)
	else:
		_stadt.position.x = 0.0

func richte() -> void:
	_himmel.size = Vector2(Stil.b, Stil.h)
	_himmel.material.set_shader_parameter("mass", _himmel.size)
	_rand.size = _himmel.size
	for n in _nebel:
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
	var y := roundf(strasse)
	var lage := [y - 158.0, y - 142.0, y - 226.0, y - 4.0, Stil.h - 108.0 + 16.0 * (1.0 - blick)]
	for i in 5:
		var m: ShaderMaterial = _ebenen[i].material
		_ebenen[i].position = Vector2(0, roundf(lage[i]))
		m.set_shader_parameter("versatz", fposmod(weg * [0.05, 0.16, 0.45, 1.0, 1.9][i], 1024.0))
		m.set_shader_parameter("licht", _v(farben[4]))
		m.set_shader_parameter("nebel", _v(farben[3]))
		m.set_shader_parameter("tiefe", [0.74, 0.55, 0.24, 0.06, 0.0][i])
		m.set_shader_parameter("dunst", [0.25, 0.35, 0.30, 0.0, 0.0][i])
	var s: ShaderMaterial = _ebenen[3].material
	s.set_shader_parameter("schein_ort", licht_ort)
	s.set_shader_parameter("glut", glut)
	s.set_shader_parameter("schein", 0.55 if gegend == "wueste" else 1.5)
	if tempo > 40.0 and _stadt.position.x <= 0.0:
		_stadt.position.x -= tempo * dt * 0.9
	_stadt.position.y = y + 6.0
	for q in _haeuser:
		q.material.set_shader_parameter("licht", _v(farben[4]))
		q.material.set_shader_parameter("nebel", _v(farben[3]))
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
		for i in 130:
			var k := 0.6 + fmod(i * 0.37, 1.0) * 0.8
			var p := Vector2(fposmod(i * 157.3 - _t * 150.0 * k, Stil.b + 20.0) - 10, fposmod(i * 311.7 + _t * 420.0 * k, Stil.h * 0.86))
			_wetterbild.draw_rect(Rect2(p.floor(), Vector2(1, 3)), Color("86a9c9") if k > 0.9 else Color("5a7cab"))
			_wetterbild.draw_rect(Rect2(p.floor() + Vector2(-1, 3), Vector2(1, 3)), Color("5a7cab") if k > 0.9 else Color("3f5688"))
		for i in 36:
			var w := fmod(_t * 2.6 + i * 0.41, 1.0)
			var p := Vector2(fposmod(i * 53.0 + floorf(_t * 2.6 + i * 0.41) * 97.0, Stil.b), strasse + 8 + (i * 37) % 44).floor()
			_wetterbild.draw_rect(Rect2(p + Vector2(-1 - int(w * 3), -int(w * 2)), Vector2(1, 1)), Color("86a9c9"))
			_wetterbild.draw_rect(Rect2(p + Vector2(1 + int(w * 3), -int(w * 2)), Vector2(1, 1)), Color("86a9c9"))
	var n: int = {"wiese": 16, "wald": 22, "pass": 90, "wueste": 34}[gegend]
	for i in n:
		var s := fmod(i * 0.6180, 1.0)
		if gegend == "pass":
			var p := Vector2(fposmod(i * 97.1 - _t * (12.0 + 14.0 * s) - weg * 0.5, Stil.b), fposmod(i * 61.7 + _t * (22.0 + 26.0 * s), Stil.h))
			_wetterbild.draw_rect(Rect2(p.floor(), Vector2.ONE * (2 if s > 0.86 else 1)), Color("bcd7e2") if s > 0.4 else Color("86a9c9"))
		else:
			var p := Vector2(fposmod(i * 97.1 + sin(_t * 0.7 + i) * 14.0 - weg * 0.45, Stil.b), strasse - 90 + (i * 41) % 110 + sin(_t * 0.9 + i * 2.0) * 6.0)
			if sin(_t * 1.7 + i * 1.9) > 0.1:
				_wetterbild.draw_rect(Rect2(p.floor(), Vector2.ONE), Color("ffce5c") if gegend != "wald" else Color("a9e3c3"))
