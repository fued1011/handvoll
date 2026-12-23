class_name Ding
extends Node2D
## Eine Ware im Wagen oder in der Hand. Was gerade mit ihr geschieht, sieht man am Material.
const GLUEHT := {"ofen": 1.0, "becken": 0.9, "brand": 0.85, "glut": 0.6, "glutstein": 0.7, "drachenei": 0.8, "brandflasche": 0.3}
const SPEZIAL := {"wasser": "wasser", "rauch": "qualm"}
const FLAMME := {"ofen": [Rect2(14, 15, 36, 37), 0.92, 1.05], "becken": [Rect2(4, -10, 24, 24), 0.95, 0.95], "brand": [Rect2(4, -6, 24, 28), 0.95, 0.9]}   # Fläche in Pixeln, Kraft, Breite
const HITZEART := {"erz": 0, "roheisen": 0, "glut": 0, "stahl": 0, "sand": 0, "kristall": 0, "brandflasche": 0, "sturm": 0, "heiltrank": 0, "kohle": 0, "pulver": 0, "holz": 1, "braten": 1, "fleisch": 2, "pilz": 2, "eis": 3}
var art := ""
var d := 0
var zelle := 32.0
var stand := {}                  # Regelzustand (hitze, naesse, rauch, kalt, alter)
var wirkt := {}                  # Kraft -> Richtung zur Quelle
var schicksal := ""              # Art bei Ankunft; "weg" = verloren; "" = nichts anzeigen
var marke := true
var blass := false
var gehalten := false
var arm := Vector2.ZERO          # Greifer: Ausfallschritt und Schwenk
var schwenk := 0.0
var _t := randf() * 9.0
var _leib := Node2D.new()
var _hinten := Node2D.new()
var _koerper := Node2D.new()
var _feuer: ColorRect
var _vorn := Node2D.new()
var _glanz := Node2D.new()
var _marken := Node2D.new()
var _mat: ShaderMaterial
var _st := 0.0
var _sv := 0.0
var _ho := 0.0
var _hv := 0.0
var _nw := 0.0
var _nv := 0.0
var _vor := Vector2.INF
var _w := {"hitze": 0.0, "frost": 0.0, "nass": 0.0, "rauch": 0.0, "kalt": 0.0, "alt": 0.0}
var _spannung := 0.0
var nachglut := 0.0              # frisch abgeschreckter Stahl glimmt noch
var fuellung := 1.0              # Wasser läuft erst ein

static func neu(art_: String, d_: int, zelle_: float) -> Ding:
	var n := Ding.new()
	n.art = art_
	n.d = d_
	n.zelle = zelle_
	return n

static func bildname(a: String, r: int) -> String:
	if a == "greifer":
		return "greifer" if r % 4 == 0 else "greifer_%d" % (r % 4)
	return a + "_1" if r % 2 == 1 and Stil.hat(a + "_1") else a

func _ready() -> void:
	add_child(_leib)
	_leib.add_child(_hinten)
	if FLAMME.has(art):
		var f: Array = FLAMME[art]
		_feuer = _platte("flamme", f[0])
		_feuer.material.set_shader_parameter("kraft", f[1])
		_feuer.material.set_shader_parameter("breite", f[2])
		_feuer.material.set_shader_parameter("mass", f[0].size)
		_feuer.material.set_shader_parameter("saat", randf() * 40.0)
	if SPEZIAL.has(art):
		_mat = _platte(SPEZIAL[art], Rect2(0, 0, 32, 32) if art == "wasser" else Rect2(-8, -8, 48, 48)).material
	else:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://ui/licht/ding.gdshader")
		_koerper.material = _mat
		_mat.set_shader_parameter("mass", Vector2(Ladung.form(art, 0)))
		_mat.set_shader_parameter("h_art", HITZEART.get(art, 0))
	_mat.set_shader_parameter("saat", floorf(randf() * 40.0))
	_koerper.light_mask = 2
	_leib.add_child(_koerper)
	if _feuer and art != "ofen":      # Becken und Kohle: Flammen vor dem Körper
		_leib.move_child(_koerper, 1)
	_leib.add_child(_vorn)
	_glanz.material = Stil.additiv()
	_leib.add_child(_glanz)
	_marken.z_index = 1
	add_child(_marken)
	_hinten.draw.connect(_male_hinten)
	_koerper.draw.connect(_male_koerper)
	_vorn.draw.connect(_male_vorn)
	_glanz.draw.connect(_male_glanz)
	_marken.draw.connect(_male_marken)
	_neu_stellen()

func _platte(shader: String, r: Rect2) -> ColorRect:
	var c := ColorRect.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = r.position - groesse() / 2.0
	c.size = r.size
	c.material = ShaderMaterial.new()
	c.material.shader = load("res://ui/licht/%s.gdshader" % shader)
	_leib.add_child(c)
	return c

func groesse() -> Vector2:
	return Vector2(Ladung.form(art, d)) * zelle

func flackern() -> float:
	return 0.94 + 0.04 * sin(_t * 2.3) + 0.03 * sin(_t * 3.7 + 1.0)

func bild() -> Image:
	if SPEZIAL.has(art):
		return null
	var i := (load("res://px/%s.png" % bildname(art, d)) as Texture2D).get_image()      # halbe Einheiten reichen für die Bröckchen
	i.resize(int(groesse().x / 2), int(groesse().y / 2), Image.INTERPOLATE_BILINEAR)
	return i

# --- Bewegung ------------------------------------------------------------

func stauche(k: float) -> void:
	_sv -= k * 11.0

func huepfe(k: float) -> void:
	_hv -= k * zelle * randf_range(2.2, 3.4)
	if art != "ofen":
		_nv += randf_range(-1.0, 1.0) * k * 4.0

func spanne() -> void:
	_spannung = 1.0

func blitze(farbe: Color, dauer := 0.25) -> void:
	if SPEZIAL.has(art):
		return
	_mat.set_shader_parameter("blitz_farbe", Vector3(farbe.r, farbe.g, farbe.b))
	create_tween().tween_method(func(x: float) -> void: _mat.set_shader_parameter("blitz", x), 1.0, 0.0, dauer)

func _process(dt: float) -> void:
	_t += dt
	dt = minf(dt, 0.033)
	_sv += (-_st * 320.0 - _sv * 17.0) * dt
	_st = clampf(_st + _sv * dt, -0.22, 0.22)
	_hv += zelle * 26.0 * dt
	_ho += _hv * dt
	if _ho > 0.0:
		if _hv > zelle * 0.9:
			_sv -= _hv / zelle * 1.2
		_ho = 0.0
		_hv = 0.0
	if gehalten:
		var jetzt := global_position
		if _vor != Vector2.INF and dt > 0.0:
			_nv += clampf((jetzt.x - _vor.x) / dt * 0.04, -26.0, 26.0) * dt * 6.0
		_vor = jetzt
	_nv += (-_nw * (90.0 if gehalten else 260.0) - _nv * (7.0 if gehalten else 15.0)) * dt
	_nw = clampf(_nw + _nv * dt, -0.5, 0.5)
	_spannung = move_toward(_spannung, 0.0, dt * 3.2)
	nachglut = move_toward(nachglut, 0.0, dt * 0.8)
	fuellung = move_toward(fuellung, 1.0, dt * 2.2)
	var form := Vector2(1.0 - _st * 0.8, 1.0 + _st)
	if art in ["ofen", "becken", "greifer", "wasser"]:
		form = Vector2.ONE
	var g := groesse()
	var beb := Vector2(sin(_t * 44.0) * 0.5, 0) if _spannung > 0.25 else Vector2.ZERO
	_leib.position = g / 2.0 + arm * zelle + beb + Vector2(0, _ho + g.y * 0.44 * (1.0 - form.y))
	_leib.scale = form
	var fest := art in ["ofen", "becken", "greifer", "wasser", "rauch"] and not gehalten
	_leib.rotation = (0.0 if fest else _nw if gehalten else clampf(_nw, -0.16, 0.16)) + schwenk
	_fliesse(dt)
	if GLUEHT.has(art) or nachglut > 0.0 or art == "sturm":
		_glanz.queue_redraw()
	if art == "nimmersatt" and randf() < dt * 0.8:
		stauche(0.35)

## Der sichtbare Zustand läuft dem Regelzustand weich nach. Schon das Danebenliegen zeigt sich als Anflug.
func _fliesse(dt: float) -> void:
	var s := Ladung.stoff(art)
	var k := 1.0 - exp(-dt * 3.4)
	var soll := {"hitze": 0.0, "frost": 0.0, "nass": 0.0, "rauch": 0.0, "kalt": 0.0, "alt": 0.0}
	if not stand.is_empty():
		if s.has("hitze"):
			soll.hitze = float(stand.get("hitze", 0)) / float(s.hitze[0]) + (0.22 if wirkt.has("hitze") else 0.0)
		if s.has("naesse"):
			soll.nass = float(stand.get("naesse", 0)) / float(s.naesse[0]) + (0.45 if wirkt.has("naesse") else 0.0)
		if s.has("rauch"):
			soll.rauch = float(stand.get("rauch", 0)) / float(s.rauch[0]) + (0.45 if wirkt.has("rauch") else 0.0)
		if s.has("kalt"):
			soll.kalt = float(stand.get("kalt", 0)) / float(s.kalt[0]) * 0.9
		if s.has("frisch"):
			soll.alt = maxf(0.0, (float(stand.get("alter", 0)) - 0.6) / float(s.zeit[0]))
			soll.frost = 0.45 if wirkt.has(s.frisch) else 0.0
		elif art == "brand":
			soll.kalt = float(stand.get("alter", 0)) / 4.0
	if _spannung > 0.0 and soll.hitze > 0.2:
		soll.hitze = 1.0
		k *= 1.8
	for q: String in _w:
		_w[q] = lerpf(_w[q], minf(1.0, soll[q]), k)
	if art == "wasser":
		_mat.set_shader_parameter("hitze", _w.hitze)
		_mat.set_shader_parameter("schwapp", clampf(_nw * 2.4 + _nv * 0.05, -0.6, 0.6))
		_mat.set_shader_parameter("x0", position.x / zelle)
		_mat.set_shader_parameter("weg", 1.0 - fuellung)
		return
	if art == "rauch":
		_mat.set_shader_parameter("weg", 1.0 - fuellung)
		return
	for q: String in _w:
		_mat.set_shader_parameter(q, maxf(_w[q], nachglut) if q == "hitze" else _w[q])
	if wirkt.has("hitze"):
		_mat.set_shader_parameter("h_seite", wirkt.hitze)
	if s.has("frisch") and wirkt.has(s.frisch):
		_mat.set_shader_parameter("f_seite", wirkt[s.frisch])
	if _feuer and art == "brand":
		_feuer.material.set_shader_parameter("kraft", 0.95 - 0.6 * _w.kalt)

# --- Zeichnen --------------------------------------------------------------

func _notification(was: int) -> void:
	if was == NOTIFICATION_DRAW and is_node_ready():
		_neu_stellen()

func _neu_stellen() -> void:
	if _feuer:
		_feuer.visible = not blass
	_glanz.visible = not blass
	if not SPEZIAL.has(art):
		_mat.set_shader_parameter("ton", Color(1.02, 1.0, 1.0, 1.0) if gehalten else Color(0.74, 0.72, 0.86, 0.3 if blass else 1.0))
		_mat.set_shader_parameter("mass", Vector2(Ladung.form(art, d)))
	for n: Node2D in [_hinten, _koerper, _vorn, _glanz, _marken]:
		n.queue_redraw()

func _male_hinten() -> void:
	if blass or SPEZIAL.has(art):
		return
	if art == "ofen":
		_hinten.draw_circle(Vector2(0, 3), 17.5, Color("120608"))
		Stil.schein(_hinten, Vector2(0, 12), 22, Color(0.7, 0.16, 0.04, 0.9))
		return
	_hinten.draw_texture(Stil.bild(bildname(art, d)), -groesse() / 2.0 + (Vector2(4, 6) if gehalten else Vector2(2, 1)), Color(0, 0, 0, 0.35))

func _male_koerper() -> void:
	if not SPEZIAL.has(art):
		_koerper.draw_texture(Stil.koerper(bildname(art, d)), -groesse() / 2.0)

func _male_vorn() -> void:
	if art == "ofen" and not blass:
		_vorn.draw_texture(Stil.bild("gitter"), -groesse() / 2.0)

func _male_glanz() -> void:
	if GLUEHT.has(art):
		var k: float = GLUEHT[art] * flackern() * (1.0 - 0.7 * _w.kalt)
		Stil.schein(_glanz, Vector2(0, 4 if art == "ofen" else -4 if art != "drachenei" else 2), (40.0 if art == "ofen" else 44.0 + 6.0 * minf(4.0, float(stand.get("stunde_", 0))) if art == "drachenei" else 26.0), Color(1.0, 0.40, 0.10, 0.42 * k))
	elif art in ["froststein", "sturm", "eiskiste"]:
		Stil.schein(_glanz, Vector2.ZERO, 24, Color(0.25, 0.6, 1.0, 0.34 + 0.10 * sin(_t * 3.0)))
	elif nachglut > 0.0:
		Stil.schein(_glanz, Vector2(0, 2), 24, Color(1.0, 0.45, 0.15, 0.5 * nachglut))

func _male_marken() -> void:
	if blass or schicksal == "" or gehalten or not marke:
		return
	var c := groesse() - Vector2(7, 7)
	var ring := Stil.ROT if schicksal == "weg" or (Ladung.wert(art) >= 4 and Ladung.wert(schicksal) < Ladung.wert(art)) else Stil.GRUEN if Ladung.wert(schicksal) > Ladung.wert(art) else Color("6c6678")
	Stil.kasten(_marken, Rect2(c - Vector2(9, 8), Vector2(18, 18)), Color(0, 0, 0, 0.45), Color.TRANSPARENT, 0, 4)
	Stil.kasten(_marken, Rect2(c - Vector2(8.5, 8.5), Vector2(17, 17)), Color("21130f"), ring, 1.0, 3.5)
	if schicksal == "weg":
		for q: int in [-1, 1]:
			_marken.draw_line(c + Vector2(-3.6, -3.6 * q), c + Vector2(3.6, 3.6 * q), Stil.ROT, 1.6, true)
	else:
		Stil.zeichne(_marken, "s_" + schicksal, c)
