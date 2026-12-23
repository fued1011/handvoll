class_name Wagen
extends Node2D
## Der aufgeschnittene Dampfwagen. Ursprung = obere linke Ecke der Ladefläche.
var b := 4
var h := 3
var zelle := 100.0
var faehrt := false: set = _setze_faehrt
var knoten := {}        # id -> Ding
var einfluss: Array = []: set = _setze_einfluss
var marken := true               # Vorhersage an den Dingen zeigen
var blickpunkt := Vector2.INF    # wohin alle schauen (Weltpunkt)
var wirkung := Wirkung.new()
var _aufmerksam := 0.0
var _merkpunkt := Vector2.ZERO
var _spuren: Array = []          # Ruß, Nässe und Reif an der Rückwand
var _holper := 0.0
var _puls := 0.0
var hervor: Dictionary = {}      # {felder:[Vector2i], farbe:Color}
var greifer_zeigen: Array = []   # [[vorn, hinten]]
var warnfelder: Array = []       # Felder, die das Ereignis treffen würde
var warnzeichen := ""
var _rad := 0.0
var _t := 0.0
var _beben := 0.0
var _inhalt := Node2D.new()
var _oben := Node2D.new()
var _basis := Vector2.ZERO: set = _setze_basis
var blick := 0.0: set = _setze_blick     # wie weit der Wagen beim Fahren nach unten rückt
var _grund := Vector2.ZERO
var _bau := Node2D.new()
var _glut := Node2D.new()
var _kegel := ColorRect.new()
var _funken := CPUParticles2D.new()
var _lichter: Array[PointLight2D] = []
var _hitze := 0.0
var _rauch := CPUParticles2D.new()

func _ready() -> void:
	light_mask = 2
	_bau.light_mask = 2
	_glut.material = Stil.additiv()
	_oben.z_index = 2
	wirkung.wagen = self
	for n: Node2D in [_inhalt, wirkung, _bau, _glut, _oben]:
		add_child(n)
	_bau.draw.connect(_male_bau)
	_glut.draw.connect(_male_glut)
	_oben.draw.connect(_zeichne_oben)
	_kegel.material = ShaderMaterial.new()
	_kegel.material.shader = load("res://ui/licht/kegel.gdshader")
	_kegel.size = Vector2(1000, 620)
	_kegel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_kegel)
	for i in 12:
		var l := PointLight2D.new()
		l.texture = Stil.bild("f_schein")
		l.range_item_cull_mask = 2
		l.height = 46
		l.enabled = false
		add_child(l)
		_lichter.append(l)
	_rauch.texture = Stil.bild("f_dampf")
	_rauch.show_behind_parent = true
	_rauch.amount = 48
	_rauch.lifetime = 2.6
	_rauch.direction = Vector2(-0.25, -1)
	_rauch.spread = 14
	_rauch.initial_velocity_min = 170
	_rauch.initial_velocity_max = 240
	_rauch.angle_min = -180
	_rauch.angle_max = 180
	_rauch.angular_velocity_min = -30
	_rauch.angular_velocity_max = 30
	_rauch.scale_amount_min = 0.9
	_rauch.scale_amount_max = 1.3
	var wuchs := Curve.new()
	wuchs.add_point(Vector2(0, 0.24))
	wuchs.add_point(Vector2(1, 1.0))
	_rauch.scale_amount_curve = wuchs
	var ton := Gradient.new()
	ton.offsets = PackedFloat32Array([0, 0.12, 0.45, 1])
	ton.colors = PackedColorArray([Color(1.0, 0.74, 0.54, 0.7), Color(0.86, 0.76, 0.84, 0.75), Color(0.72, 0.66, 0.82, 0.42), Color(0.5, 0.46, 0.62, 0)])
	_rauch.color_ramp = ton
	_rauch.local_coords = false
	add_child(_rauch)
	_funken.texture = Stil.bild("f_schein")
	_funken.material = Stil.additiv()
	_funken.amount = 26
	_funken.lifetime = 1.9
	_funken.direction = Vector2(-0.5, -1)
	_funken.spread = 24
	_funken.gravity = Vector2(-60, -30)
	_funken.initial_velocity_min = 40
	_funken.initial_velocity_max = 130
	_funken.scale_amount_min = 0.02
	_funken.scale_amount_max = 0.07
	_funken.color = Color(1, 0.6, 0.2)
	_funken.local_coords = false
	add_child(_funken)

func richte(breite: int, hoehe: int) -> void:
	b = breite
	h = hoehe
	zelle = minf(100.0, 420.0 / h)
	if h <= 3:
		zelle = 124.0
	var ganz := b * zelle + 40 + 330
	_basis = Vector2(352 + (1226 - ganz) / 2.0 + 40, 606 - h * zelle)
	position = _basis
	for k: Ding in knoten.values():
		k.queue_free()
	knoten.clear()
	_spuren.clear()
	wirkung.raeume()
	marken = true
	var g := Vector2(b, h) * zelle
	_kegel.position = Vector2(g.x + 34 + 330, g.y - 319 + 103 - 310)
	_funken.position = Vector2(g.x - 84, -190)
	_rauch.position = Vector2(g.x + 34 + 246, g.y - 300)
	queue_redraw()

func _setze_basis(p: Vector2) -> void:
	_grund = p
	_basis = p + Vector2(0, 96.0 * blick)

func _setze_blick(x: float) -> void:
	blick = x
	_setze_basis(_grund)

func beben(k: float) -> void:
	_beben = maxf(_beben, k)
	for q: Ding in knoten.values():
		q.huepfe(k * 0.055)

func puls(k: float) -> void:
	_puls = maxf(_puls, k)

## Anfahren und Halten: alles lehnt sich kurz.
func _setze_faehrt(x: bool) -> void:
	if x != faehrt:
		for q: Ding in knoten.values():
			q._nv += -7.0 if x else 7.0
	faehrt = x

func _setze_einfluss(e: Array) -> void:
	einfluss = e
	for q: Ding in knoten.values():
		q.wirkt = {}
	for x: Dictionary in e:
		var q: Ding = knoten.get(x.auf)
		if q:
			q.wirkt["hitze" if x.kraft == "glut" else x.kraft] = Vector2(x.n)
	for q: Ding in knoten.values():
		q.gesicht.laune = _laune(q)

static func _laune(q: Ding) -> String:
	if q.art in ["asche", "schlamm", "faul"]:
		return "hin"
	if q.art in ["ofen", "becken", "brand"]:
		return "wild"
	if q.schicksal == "weg" or (q.schicksal != "" and Ladung.wert(q.schicksal) < Ladung.wert(q.art)):
		return "angst"
	if q.wirkt.has("hitze") and q.art in ["eis", "pulver"]:
		return "angst"
	if q.art == "fleisch" and q.wirkt.has("kaelte"):
		return "schlaf"
	return "froh" if q.art in ["stahl", "rauchfleisch", "braten", "trockenpilz", "rauch"] else "ruhig"

func schaut_her(p: Vector2, dauer := 0.9) -> void:
	_merkpunkt = p
	_aufmerksam = dauer

func _blicke(dt: float) -> void:
	_aufmerksam -= dt
	for q: Ding in knoten.values():
		var z := Vector2.INF
		if blickpunkt != Vector2.INF:
			z = blickpunkt
		elif _aufmerksam > 0.0:
			z = to_global(_merkpunkt)
		elif not q.wirkt.is_empty():
			z = q.gesicht.global_position + Vector2(q.wirkt.values()[0]) * 200.0
		q.gesicht.ziel = z
		if q.art == "wasser":
			for r: Array in [["links", -1.0], ["rechts", 1.0]]:
				var nah := knoten.values().any(func(o: Ding) -> bool: return o.art == "wasser" and o.position.distance_to(q.position + Vector2(r[1] * zelle, 0)) < zelle * 0.1)
				q._mat.set_shader_parameter(r[0], 0.0 if nah else 1.0)

func _process(dt: float) -> void:
	_t += dt
	_beben = move_toward(_beben, 0, dt * 40)
	var v := Vector2.ZERO
	if faehrt:
		_rad += dt * 5.0
		v.y = absf(sin(_t * 9.0)) * -3.0
		_holper -= dt
		if _holper < 0.0:
			_holper = randf_range(0.35, 0.8)
			for q: Ding in knoten.values():
				q.huepfe(randf_range(0.10, 0.34))
	_blicke(dt)
	_rauch.emitting = visible
	_rauch.gravity = Vector2(-300, 40) if faehrt else Vector2(-14, -8)
	_rauch.speed_scale = 1.0 if faehrt else 0.55
	_puls = move_toward(_puls, 0.0, dt * 0.16)
	var mass := Vector2(b, h) * zelle
	if faehrt or _puls > 0.0:
		scale = Vector2.ONE * (scale.x if scale.x < 0.9 else 1.0 + _puls)
	position = _basis + v + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _beben - mass * 0.5 * _puls
	_oben.queue_redraw()
	_bau.queue_redraw()
	_glut.queue_redraw()
	_kegel.material.set_shader_parameter("kraft", 0.62 if faehrt else 0.24)
	_kegel.material.set_shader_parameter("weg", _rad * 84.0)
	_leuchte()

## Jede Hitzequelle im Wagen ist eine echte Lampe. Dazu zwei Laternen, damit man immer alles erkennt.
func _leuchte() -> void:
	var n := 0
	var heiss := 0.0
	for x in 2:
		_lampe(n, Vector2((0.22 + 0.56 * x) * b, 0.0) * zelle, 3.6 * zelle, Color(1.0, 0.80, 0.56), 0.62)
		n += 1
	for k: Ding in knoten.values():
		if Ding.GLUEHT.has(k.art):
			var s: float = Ding.GLUEHT[k.art]
			heiss += s
			if n < _lichter.size() and is_instance_valid(k):
				_lampe(n, k.position + k.groesse() * Vector2(0.5, 0.58), zelle * (3.4 if k.art == "ofen" else 1.6 + 0.9 * s), Color(1.0, 0.50, 0.17), 1.25 * s * k.flackern())
				n += 1
	_hitze = lerpf(_hitze, minf(1.0, heiss), 0.08)
	_funken.emitting = _hitze > 0.3
	for i in range(n, _lichter.size()):
		_lichter[i].enabled = false

func _lampe(i: int, p: Vector2, r: float, farbe: Color, kraft: float) -> void:
	var l := _lichter[i]
	l.enabled = true
	l.position = p
	l.texture_scale = r / 128.0
	l.color = farbe
	l.energy = kraft

func feld_bei(p: Vector2) -> Vector2i:
	var q := (p - _basis) / zelle
	return Vector2i(floori(q.x), floori(q.y))

func mitte(p: Vector2i) -> Vector2:
	return (Vector2(p) + Vector2(0.5, 0.5)) * zelle

func _draw() -> void:
	var g := Vector2(b, h) * zelle
	draw_texture_rect(Stil.bild("w_%d_%d_innen" % [b, h]), Rect2(Vector2.ZERO, g), false, Color(0.62, 0.56, 0.70))
	for q: Array in _spuren:
		draw_texture_rect(Stil.bild(q[3]), Rect2(q[0] - Vector2(q[1], q[1]), Vector2(q[1], q[1]) * 2), false, q[2])

func spur(p: Vector2, r: float, farbe: Color, bild := "f_schein") -> void:
	_spuren.append([p, r * zelle, farbe, bild])
	if _spuren.size() > 40:
		_spuren.pop_front()
	queue_redraw()

## Alles vor der Ladung: Aufbau, Maschine, Räder. Die Ladefläche selbst ist im Bild ausgespart.
func _male_bau() -> void:
	var g := Vector2(b, h) * zelle
	var ton := Color(0.80, 0.74, 0.86)
	_bau.draw_texture_rect(Stil.bild("maschine"), Rect2(g.x + 34, g.y - 319, 362, 452), false, ton)
	_bau.draw_texture_rect(Stil.bild("w_%d_%d" % [b, h]), Rect2(-90, -250, g.x + 180, g.y + 360), false, ton)
	for x: float in [70.0, g.x - 60, g.x + 190]:
		_bau.draw_set_transform(Vector2(x, g.y + 82), _rad, Vector2.ONE)
		_bau.draw_texture_rect(Stil.bild("rad"), Rect2(-62, -62, 124, 124), false, ton)
	_bau.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for i in 3:
		var p := _haken(i)
		_bau.draw_set_transform(p, sin(_t * (2.6 if faehrt else 1.1) + i * 1.7) * (0.16 if faehrt else 0.05), Vector2.ONE)
		_bau.draw_line(Vector2(0, -8), Vector2(0, 10), Stil.TINTE, 4)
		_bau.draw_texture_rect(Stil.bild("laterne"), Rect2(-27, 4, 54, 72), false)
	_bau.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _haken(i: int) -> Vector2:
	var g := Vector2(b, h) * zelle
	return [Vector2(-66, -8), Vector2(g.x + 66, -8), Vector2(g.x * 0.5, g.y + 56)][i]

## Leuchten, das nur addiert wird: Laternen, Feuerbüchse, Scheinwerfer, Widerschein auf der Straße.
func _male_glut() -> void:
	var g := Vector2(b, h) * zelle
	var f := 0.9 + 0.06 * sin(_t * 8.0) + 0.04 * sin(_t * 19.0)
	for i in 3:
		var p := _haken(i) + Vector2(0, 42)
		Stil.schein(_glut, p, 150, Color(1, 0.62, 0.22, 0.42 * f))
		Stil.schein(_glut, p, 36, Color(1, 0.9, 0.6, 0.8 * f))
	Stil.schein(_glut, Vector2(g.x + 34 + 112, g.y - 319 + 316), 120, Color(1, 0.4, 0.08, 0.6 * f))
	Stil.schein(_glut, Vector2(g.x + 34 + 334, g.y - 319 + 103), 110, Color(1, 0.82, 0.5, 0.75))
	_glut.draw_set_transform(Vector2(g.x * 0.5 + 40, g.y + 148), 0, Vector2(1, 0.17))
	Stil.schein(_glut, Vector2.ZERO, g.x * 0.95 + 190, Color(1, 0.48, 0.16, 0.34 + 0.22 * _hitze * f))
	_glut.draw_set_transform(Vector2(g.x + 760, g.y + 150), 0, Vector2(1, 0.15))
	Stil.schein(_glut, Vector2.ZERO, 470, Color(1, 0.78, 0.45, 0.42 if faehrt else 0.2))
	_glut.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _zeichne_oben() -> void:
	for p: Vector2i in warnfelder:
		var a := 0.18 + 0.10 * sin(_t * 4.0)
		_oben.draw_rect(Rect2(Vector2(p) * zelle, Vector2(zelle, zelle)), Color(Stil.ROT, a) if warnzeichen != "regen" else Color(Stil.BLAU, a + 0.08))
	if not hervor.is_empty():
		for p: Vector2i in hervor.felder:
			var r := Rect2(Vector2(p) * zelle + Vector2(3, 3), Vector2(zelle - 6, zelle - 6))
			_oben.draw_rect(r, Color(hervor.farbe, 0.32))
			_oben.draw_rect(r, hervor.farbe, false, 5)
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
	k.stauche(0.9)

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
		if k.position.distance_to(ziel) > 1.0 and weich and not faehrt:
			k.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(k, "position", ziel, 0.12)
		elif not weich:
			k.position = ziel
		k.schicksal = schicksale.get(id, "")
		k.marke = marken
		k.stand = t
		k.queue_redraw()
	einfluss = l.einfluesse()

## Ein Ding wird ein anderes. Das alte löst sich auf, darunter steht schon das neue, und der ganze Wagen schaut hin.
const FARBE := {"glut": Color("ff8a2a"), "brand": Color("ff7a1f"), "kohle": Color("ff6a1a"), "stahl": Color("a8e4ff"), "wasser": Color("7fd0f5"), "rauchfleisch": Color("ffc257"), "braten": Color("ffb347"), "trockenpilz": Color("ffcf6a"), "roheisen": Color("c98a5a"), "faul": Color("9ab54a"), "schlamm": Color("8a7a4a"), "asche": Color("b5a9a5")}

func verwandle(z: Dictionary) -> void:
	var alt: Ding = knoten.get(z.id)
	var neu: String = "" if z.dinge.is_empty() else z.dinge[0].art
	var farbe: Color = FARBE.get(neu, Color("dfe9f5"))
	var p := mitte(Vector2i(z.x, z.y))
	if alt:
		p = alt.position + alt.groesse() / 2.0
		knoten.erase(z.id)
		alt.vergehe(farbe, 0.42 if neu != "" else 0.55)
	var wert := -Ladung.wert(z.art)
	for t: Dictionary in z.dinge:
		var k := setze_ding(t)
		k.marke = marken
		k.stand = t
		k.gesicht.laune = _laune(k)
		k.blitze(farbe.lightened(0.35), 0.5 if neu == "stahl" else 0.34)
		k.stauche(-1.3)
		k.huepfe(0.9)
		wert += Ladung.wert(t.art)
	schaut_her(p)
	if wert > 1 or wert < -2:
		wirkung.zahl(p - Vector2(0, zelle * 0.25), wert)
	match neu:
		"stahl":
			wirkung.welle(p, zelle * 1.7, Color(0.42, 0.78, 1.0), 1.2)
			wirkung.strahlen(p, zelle * 0.95, Color(0.35, 0.72, 1.0, 0.75))
			wirkung.dampf(p, Color(0.93, 0.97, 1.0), 20, 1.5)
			wirkung.funken(p, Color("fff0c0"), 26, 1.25)
			puls(0.022)
			spur(p, 0.8, Color(0.05, 0.08, 0.14, 0.45))
		"glut", "brand", "kohle":
			wirkung.welle(p, zelle * 1.35, farbe, 0.8)
			wirkung.funken(p, Color("ffb04a"), 26 if neu != "kohle" else 14)
			spur(p, 0.75, Color(0.03, 0.01, 0.02, 0.42))
			if neu == "kohle":
				wirkung.dampf(p, Color(0.34, 0.28, 0.32), 8, 1.1)
		"rauchfleisch", "braten", "trockenpilz":
			wirkung.welle(p, zelle * (2.0 if neu == "rauchfleisch" else 1.3), farbe, 1.2 if neu == "rauchfleisch" else 0.7)
			wirkung.strahlen(p, zelle * (1.25 if neu == "rauchfleisch" else 0.8), Color(1.0, 0.75, 0.3, 0.9))
			wirkung.funken(p, farbe, 22, 0.9)
			puls(0.022 if neu == "rauchfleisch" else 0.0)
		"wasser":
			wirkung.tropfen(p, Color("9fe0ff"), 18)
			wirkung.dampf(p, Color(0.85, 0.93, 1.0, 0.6), 5, 0.8)
			spur(p + Vector2(0, zelle * 0.3), 0.7, Color(0.02, 0.05, 0.12, 0.38))
		"faul", "schlamm":
			wirkung.dampf(p, Color("7f9440") if neu == "faul" else Color("5f4d38"), 11, 1.1)
			spur(p, 0.7, Color(0.16, 0.22, 0.05, 0.4))
		"":
			wirkung.dampf(p, Color(0.9, 0.94, 1.0), 12, 1.2)
		_:
			wirkung.dampf(p, Color(farbe, 0.8), 7, 0.9)
			wirkung.funken(p, farbe, 8, 0.6)

func erscheine(t: Dictionary) -> void:
	var k := setze_ding(t)
	k.stand = t
	k.marke = marken
	k.gesicht.laune = _laune(k)
	k.stauche(-1.0)
	k.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).tween_property(k, "scale", Vector2.ONE, 0.3).from(Vector2(0.2, 0.2))
	k.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).tween_property(k, "position", k.position, 0.3).from(k.position + Vector2(zelle, zelle) * 0.4)
	if t.art == "rauch":
		wirkung.dampf(k.position + Vector2(zelle, zelle) / 2.0, Color(0.75, 0.68, 0.76), 9, 1.0)

## Der Räuber lugt hinten herein, packt zu und verschwindet mit der Beute in der Nacht.
func raube(k: Ding) -> void:
	var m := k.position + k.groesse() / 2.0
	var s := Sprite2D.new()
	s.texture = Stil.bild("z_raeuber")
	s.scale = Vector2.ONE * zelle * 1.7 / s.texture.get_width()
	s.position = Vector2(-460, m.y - 60)
	s.z_index = 3
	add_child(s)
	k.gesicht.laune = "angst"
	k.z_index = 4
	k.marke = false
	k.queue_redraw()
	schaut_her(Vector2(-200, m.y), 1.8)
	var tw := s.create_tween()
	tw.tween_property(s, "position", Vector2(-zelle * 0.55, m.y), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "rotation", 0.18, 0.10)
	tw.tween_callback(func() -> void:
		wirkung.funken(m, Color("fff0c0"), 12, 0.7)
		k.spanne()
		beben(5))
	tw.tween_interval(0.10)
	tw.tween_property(s, "position", Vector2(-1100, m.y - 260), 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(s, "rotation", -0.5, 0.5)
	tw.parallel().tween_property(k, "position", Vector2(-1100 + zelle * 0.5, m.y - 260), 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(s.queue_free)
	tw.tween_callback(k.queue_free)

## Der Greifer schnappt zu und schwenkt seinen Fang im Bogen herum.
func schwinge(z: Dictionary) -> void:
	var g: Ding = knoten.get(z.greifer)
	if g == null:
		return
	var m := g.position + g.groesse() / 2.0
	var r := (Vector2(z.vx, z.vy) - Vector2(z.x, z.y)).normalized()
	schaut_her(m, 0.8)
	var tw := g.create_tween()
	tw.tween_property(g, "arm", r * 0.34, 0.09).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: wirkung.funken(m + r * zelle * 0.6, Color("ffe6a0"), 9, 0.6))
	for q: Array in [[z.id, 0.0], [z.mit, PI]]:
		var k: Ding = knoten.get(q[0])
		if k:
			k.z_index = 1
			var halb := k.groesse() / 2.0
			var b2 := k.create_tween()
			b2.tween_interval(0.09)
			b2.tween_method(func(u: float) -> void:
				k.position = m + r.rotated(q[1] + u * PI) * zelle * (1.0 + 0.22 * sin(u * PI)) - halb, 0.0, 1.0, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			b2.tween_callback(func() -> void: k.z_index = 0; k.stauche(0.8))
	tw.tween_property(g, "arm", Vector2.ZERO, 0.08)
	tw.parallel().tween_property(g, "schwenk", PI, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(g, "schwenk", 0.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Wasser fällt, Rauch steigt.
func stroeme(id: int, ziel: Vector2i) -> void:
	var k: Ding = knoten.get(id)
	if k == null:
		return
	var weg := absf(k.position.y / zelle - ziel.y)
	var faellt := k.art == "wasser"
	var tw := k.create_tween()
	tw.tween_property(k, "position", Vector2(ziel) * zelle, (0.13 if faellt else 0.34) * sqrt(maxf(1.0, weg))).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if faellt else Tween.EASE_OUT)
	if faellt:
		tw.tween_callback(func() -> void:
			wirkung.tropfen(mitte(ziel) + Vector2(0, zelle * 0.2), Color("9fe0ff"), 16)
			k._nv += randf_range(-9, 9))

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
