class_name Ding
extends Node2D
## Ein lebendes Ding: federnder Körper, Augen, und ein Material, an dem man sieht, was gerade mit ihm geschieht.
const GLUEHT := {"ofen": 1.0, "becken": 0.9, "brand": 0.85, "glut": 0.6}
const SPEZIAL := {"wasser": "wasser", "rauch": "qualm"}
const FLAMME := {"ofen": [Rect2(-0.5, -0.24, 1.0, 0.80), 1.05, 1.15, 0.0], "becken": [Rect2(-0.44, -0.62, 0.88, 0.56), 1.0, 0.95, 1.0], "brand": [Rect2(-0.36, -0.60, 0.72, 0.66), 0.95, 0.85, 1.0]}   # Fläche, Kraft, Breite, Tuscherand
const HITZEART := {"erz": 0, "roheisen": 0, "glut": 0, "kohle": 0, "pulver": 0, "holz": 1, "braten": 1, "fleisch": 2, "pilz": 2, "eis": 3}
var art := ""
var d := 0
var zelle := 100.0
var stand := {}                  # Regelzustand (hitze, naesse, rauch, kalt, alter)
var wirkt := {}                  # Kraft -> Richtung zur Quelle
var schicksal := ""              # Art bei Ankunft; "weg" = verloren; "" = nichts anzeigen
var marke := true                # Vorhersage zeigen (nur beim Packen und Halten)
var blass := false
var gehalten := false
var geist := false               # löst sich gerade auf
var _t := randf() * 9.0
var _leib := Node2D.new()
var _schatten := Node2D.new()
var _koerper := Node2D.new()
var _feuer: ColorRect
var _vorn := Node2D.new()
var _glanz := Node2D.new()
var _marken := Node2D.new()
var gesicht := Gesicht.new()
var _mat: ShaderMaterial
var _st := 0.0                   # Stauchung und ihre Geschwindigkeit
var _sv := 0.0
var _ho := 0.0                   # Hüpfen
var _hv := 0.0
var _nw := 0.0                   # Neigung
var _nv := 0.0
var arm := Vector2.ZERO          # Greifer: Ausfallschritt und Schwenk
var schwenk := 0.0
var _vor := Vector2.INF
var _w := {"hitze": 0.0, "frost": 0.0, "nass": 0.0, "rauch": 0.0, "kalt": 0.0, "alt": 0.0}
var _spannung := 0.0
var _gezeichnet := ""

static func neu(art_: String, d_: int, zelle_: float) -> Ding:
	var n := Ding.new()
	n.art = art_
	n.d = d_
	n.zelle = zelle_
	return n

func _ready() -> void:
	add_child(_leib)
	for n: Node2D in [_schatten, _koerper]:
		_leib.add_child(n)
	_koerper.light_mask = 2
	if SPEZIAL.has(art):
		var r := _platte(SPEZIAL[art], Rect2(-0.5, -0.5, 1, 1) if art == "wasser" else Rect2(-0.6, -0.6, 1.2, 1.2))
		_mat = r.material
	else:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://ui/licht/ding.gdshader")
		_koerper.material = _mat
		_mat.set_shader_parameter("mass", Vector2(Ladung.form(art, 0)))
		_mat.set_shader_parameter("h_art", HITZEART.get(art, 0))
	_mat.set_shader_parameter("saat", randf() * 40.0)
	if FLAMME.has(art):
		var f: Array = FLAMME[art]
		_feuer = _platte("flamme", f[0])
		_feuer.material.set_shader_parameter("kraft", f[1])
		_feuer.material.set_shader_parameter("breite", f[2])
		_feuer.material.set_shader_parameter("rand", f[3])
		_feuer.material.set_shader_parameter("saat", randf() * 40.0)
	_leib.add_child(_vorn)
	_glanz.material = Stil.additiv()
	_leib.add_child(_glanz)
	gesicht.art = art
	gesicht.zelle = zelle
	_leib.add_child(gesicht)
	_marken.z_index = 1
	add_child(_marken)
	_schatten.draw.connect(_male_schatten)
	_koerper.draw.connect(_male_koerper)
	_vorn.draw.connect(_male_vorn)
	_glanz.draw.connect(_male_glanz)
	_marken.draw.connect(_male_marken)
	_neu_stellen()

func _platte(shader: String, r: Rect2) -> ColorRect:
	var c := ColorRect.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = r.position * zelle
	c.size = r.size * zelle
	c.material = ShaderMaterial.new()
	c.material.shader = load("res://ui/licht/%s.gdshader" % shader)
	_leib.add_child(c)
	return c

func groesse() -> Vector2:
	return Vector2(Ladung.form(art, d)) * zelle

func flackern() -> float:
	return 0.86 + 0.09 * sin(_t * 9.1) + 0.07 * sin(_t * 14.3 + 1.0) + 0.04 * sin(_t * 27.0)

# --- Bewegung ------------------------------------------------------------

func stauche(k: float) -> void:
	_sv -= k * 14.0

func huepfe(k: float) -> void:
	_hv -= k * zelle * randf_range(2.2, 3.4)
	_nv += randf_range(-1.0, 1.0) * k * 5.0

## Luft holen kurz vor der Verwandlung.
func spanne() -> void:
	_spannung = 1.0

func blitze(farbe: Color, dauer := 0.35) -> void:
	_mat.set_shader_parameter("blitz_farbe", Vector3(farbe.r, farbe.g, farbe.b))
	create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).tween_method(func(x: float) -> void: _mat.set_shader_parameter("blitz", x), 1.0, 0.0, dauer)

## Löst sich auf und räumt sich selbst weg.
func vergehe(farbe: Color, dauer := 0.42) -> void:
	geist = true
	marke = false
	_marken.queue_redraw()
	z_index = 1
	gesicht.laune = "hin" if schicksal == "weg" else gesicht.laune
	_mat.set_shader_parameter("glut_farbe", Vector3(farbe.r, farbe.g, farbe.b))
	_schatten.hide()
	_glanz.hide()
	_vorn.hide()
	if _feuer:
		_feuer.hide()
	var tw := create_tween().set_parallel()
	tw.tween_method(func(x: float) -> void: _mat.set_shader_parameter("weg", x), 0.05, 1.05, dauer)
	tw.tween_property(gesicht, "modulate:a", 0.0, dauer * 0.35)
	tw.chain().tween_callback(queue_free)

func _process(dt: float) -> void:
	_t += dt
	dt = minf(dt, 0.033)
	_sv += (-_st * 320.0 - _sv * 15.0) * dt
	_st = clampf(_st + _sv * dt, -0.34, 0.34)
	_hv += (zelle * 26.0) * dt
	_ho += _hv * dt
	if _ho > 0.0:                 # landet: federt und staucht
		if _hv > zelle * 0.9:
			_sv -= _hv / zelle * 1.5
		_ho = 0.0
		_hv = 0.0
	if gehalten:
		var jetzt := global_position
		if _vor != Vector2.INF and dt > 0.0:
			_nv += clampf((jetzt.x - _vor.x) / dt * 0.010, -26.0, 26.0) * dt * 6.0
		_vor = jetzt
	_nv += (-_nw * (90.0 if gehalten else 210.0) - _nv * (7.0 if gehalten else 13.0)) * dt
	_nw = clampf(_nw + _nv * dt, -0.6, 0.6)
	_spannung = move_toward(_spannung, 0.0, dt * 3.2)
	var angst := gesicht.laune == "angst"
	var beb := (_spannung * 0.030 + (0.007 if angst else 0.0)) * zelle
	var atem := sin(_t * (1.5 if gesicht.laune == "schlaf" else 2.6)) * (0.022 if gesicht.laune == "schlaf" else 0.012)
	var form := Vector2(1.0 - _st * 0.8 - atem * 0.6, 1.0 + _st + atem) * (1.0 + _spannung * 0.10 + (0.07 if gehalten else 0.0))
	if art == "ofen" or art == "becken" or art == "greifer":
		form = Vector2.ONE.lerp(form, 0.45)
	if art == "wasser":
		form = Vector2.ONE
	var g := groesse()
	# Gestaucht wird zum Boden hin, nicht um die Mitte.
	_leib.position = g / 2.0 + arm * zelle + Vector2(sin(_t * 71.0) * beb, cos(_t * 63.0) * beb + _ho + g.y * 0.44 * (1.0 - form.y))
	if art == "rauch":
		_leib.position += Vector2(sin(_t * 0.9), cos(_t * 1.3)) * zelle * 0.04
	_leib.scale = form
	_leib.rotation = _nw + schwenk
	gesicht.rotation = -_leib.rotation * 0.4 if gehalten else 0.0
	_fliesse(dt)
	if GLUEHT.has(art) or art == "eis" or art == "stahl" or art == "rauchfleisch":
		_glanz.queue_redraw()

## Der sichtbare Zustand läuft dem Regelzustand weich nach. Schon das bloße Danebenliegen zeigt sich als Anflug.
func _fliesse(dt: float) -> void:
	var s := Ladung.stoff(art)
	var k := 1.0 - exp(-dt * 3.4)
	var soll := {"hitze": 0.0, "frost": 0.0, "nass": 0.0, "rauch": 0.0, "kalt": 0.0, "alt": 0.0}
	if not stand.is_empty():
		if s.has("hitze"):
			soll.hitze = float(stand.hitze) / float(s.hitze[0]) + (0.20 if wirkt.has("hitze") else 0.0)
		if s.has("naesse"):
			soll.nass = float(stand.naesse) / float(s.naesse[0]) + (0.45 if wirkt.has("naesse") else 0.0)
		if s.has("rauch"):
			soll.rauch = float(stand.rauch) / float(s.rauch[0]) + (0.45 if wirkt.has("rauch") else 0.0)
		if s.has("kalt"):
			soll.kalt = float(stand.kalt) / float(s.kalt[0]) * 0.9
		if s.has("frisch"):
			soll.alt = maxf(0.0, (float(stand.alter) - 0.6) / float(s.zeit[0]))
			soll.frost = 0.42 if wirkt.has(s.frisch) else 0.0
		elif art == "brand":
			soll.kalt = float(stand.alter) / 4.0
	soll.hitze = minf(1.0, soll.hitze + (_spannung * 0.5 if soll.hitze > 0.2 else 0.0))
	for q: String in _w:
		_w[q] = lerpf(_w[q], minf(1.0, soll[q]), k)
	if art == "wasser":
		_mat.set_shader_parameter("hitze", _w.hitze)
		_mat.set_shader_parameter("schwapp", clampf(_nw * 2.4 + _nv * 0.05, -0.6, 0.6))
		_mat.set_shader_parameter("x0", position.x / zelle)
		return
	if art == "rauch":
		return
	for q: String in _w:
		_mat.set_shader_parameter(q, _w[q])
	if wirkt.has("hitze"):
		_mat.set_shader_parameter("h_seite", _seite(wirkt.hitze))
	if s.has("frisch") and wirkt.has(s.frisch):
		_mat.set_shader_parameter("f_seite", _seite(wirkt[s.frisch]))
	if _feuer and art == "brand":
		_feuer.material.set_shader_parameter("kraft", 0.95 - 0.55 * _w.kalt)

func _seite(r: Vector2) -> Vector2:
	return r.rotated(-_dreh())

# --- Zeichnen --------------------------------------------------------------

## Nur was länglich ist oder eine Richtung hat, wird gedreht gezeichnet. Ein Ofen steht immer aufrecht.
func _dreh() -> float:
	var f := Ladung.form(art, 0)
	return d * PI / 2.0 if f.x != f.y or art == "greifer" else 0.0

func _rahmen() -> Rect2:
	var f := Vector2(Ladung.form(art, 0)) * zelle
	var rand := zelle * (0.02 if art == "ofen" else 0.055)
	return Rect2(-f / 2.0 + Vector2(rand, rand), f - Vector2(rand, rand) * 2)

func _notification(was: int) -> void:
	if was == NOTIFICATION_DRAW and is_node_ready():
		_neu_stellen()

func _neu_stellen() -> void:
	var o: Array = Gesicht.ORT.get(art, [0.5, 0.5, 0, 0])
	var f := Vector2(Ladung.form(art, 0))
	gesicht.position = ((Vector2(o[0], o[1]) - f / 2.0) * zelle * 0.94).rotated(_dreh())
	gesicht.visible = not blass
	if gehalten:
		gesicht.laune = "angst" if art != "ofen" and art != "becken" else "wild"
	_leib.modulate.a = 0.32 if blass else 1.0
	if _feuer:
		_feuer.visible = not blass and not geist
	_glanz.visible = not blass and not geist
	if not SPEZIAL.has(art):
		var hell := Color(1.05, 1.05, 1.05) if gehalten else Color(1.12, 1.14, 1.22) if art == "stahl" else Color(0.86, 0.83, 0.90)
		_mat.set_shader_parameter("ton", Color(hell.r, hell.g, hell.b, 0.32 if blass else 1.0))
	for n: Node2D in [_schatten, _koerper, _vorn, _glanz, _marken]:
		n.queue_redraw()

func _male_schatten() -> void:
	if blass or art == "rauch" or art == "wasser":
		return
	var s := 1.9 if gehalten else 1.0
	_schatten.draw_set_transform(Vector2(7, 9) * s, _dreh(), Vector2.ONE)
	_schatten.draw_texture_rect(Stil.bild(art + "_k"), _rahmen(), false, Color(0, 0, 0, 0.42 / s))

func _male_koerper() -> void:
	if SPEZIAL.has(art):
		return
	_koerper.draw_set_transform(Vector2.ZERO, _dreh(), Vector2.ONE)
	_koerper.draw_texture_rect(Stil.koerper(art), _rahmen(), false)

func _male_vorn() -> void:
	if art == "ofen" and not blass:
		_vorn.draw_texture_rect(Stil.bild("gitter_k"), _rahmen(), false)

func _male_glanz() -> void:
	if blass:
		return
	if GLUEHT.has(art):
		var k: float = GLUEHT[art] * flackern() * (1.0 - 0.7 * _w.kalt)
		Stil.schein(_glanz, Vector2(0, zelle * (0.2 if art == "ofen" else -0.1)), groesse().x * (1.0 if art == "ofen" else 0.95), Color(1.0, 0.42, 0.10, 0.50 * k))
		if art == "glut":
			_glanz.draw_texture_rect(Stil.bild("glut_k_e"), _rahmen(), false, Color(1, 0.9, 0.75, 0.6 * k))
	elif art == "eis":
		Stil.schein(_glanz, Vector2.ZERO, zelle * 0.72, Color(0.25, 0.6, 1.0, 0.20 + 0.05 * sin(_t * 1.4)))
	elif art == "stahl" or art == "rauchfleisch":
		var w := fmod(_t * 0.42, 1.0)
		if w < 0.3:
			_stern(Vector2(zelle * 0.26, -groesse().y * 0.5 + zelle * 0.27), zelle * 0.26 * sin(w / 0.3 * PI), w * 3.0)

func _stern(p: Vector2, r: float, dreh: float) -> void:
	if r < 1.5:
		return
	Stil.schein(_glanz, p, r * 1.3, Color(1, 0.95, 0.8, 0.7))
	for i in 4:
		var a := Vector2.from_angle(dreh + i * PI / 2.0)
		_glanz.draw_colored_polygon(PackedVector2Array([p + a * r, p + a.rotated(PI / 4) * r * 0.18, p + a.rotated(-PI / 4) * r * 0.18]), Color.WHITE)

func _male_marken() -> void:
	if blass or schicksal == "" or gehalten or not marke:
		return
	var g := groesse()
	var c := g - Vector2(zelle, zelle) * 0.17
	var r := zelle * 0.185
	var ring := Stil.ROT if schicksal == "weg" or (Ladung.wert(art) >= 4 and Ladung.wert(schicksal) < Ladung.wert(art)) else Stil.GRUEN if Ladung.wert(schicksal) > Ladung.wert(art) else Color("8d7a6c")
	_marken.draw_circle(c, r, Stil.TINTE, true, -1, true)
	_marken.draw_circle(c, r * 0.88, ring, true, -1, true)
	_marken.draw_circle(c, r * 0.72, Color("2a191d"), true, -1, true)
	if schicksal == "weg":
		var k := zelle * 0.065
		_marken.draw_line(c - Vector2(k, k), c + Vector2(k, k), Stil.ROT, 6, true)
		_marken.draw_line(c + Vector2(-k, k), c + Vector2(k, -k), Stil.ROT, 6, true)
	else:
		Stil.zeichne(_marken, schicksal, c, zelle * 0.255)
