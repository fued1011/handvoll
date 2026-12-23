class_name Wagen
extends Node2D
## Der aufgeschnittene Wagen. Ursprung = obere linke Ecke der Ladefläche, ein Feld = 32 Pixel.
const RAND := 14.0                # Abstand Wagen - Lok
var b := 4
var h := 3
var zelle := 32.0
var faehrt := false: set = _setze_faehrt
var knoten := {}                  # id -> Ding
var einfluss: Array = []: set = _setze_einfluss
var marken := true
var hervor: Dictionary = {}       # {felder:[Vector2i], farbe:Color}
var greifer_zeigen: Array = []
var warnfelder: Array = []
var warnzeichen := ""
var blick := 0.0: set = _setze_blick
var koerner := Koerner.new()
var hitze := 0.0
var _basis := Vector2.ZERO
var _grund := Vector2.ZERO
var _rad := 0.0
var _t := 0.0
var _beben := 0.0
var _holper := 0.0
var _takt := 0.0
var _spuren: Array = []
var _innen := Node2D.new()
var _spur := Node2D.new()
var _inhalt := Node2D.new()
var _bau := Node2D.new()
var _glut := Node2D.new()
var _oben := Node2D.new()
var _kegel := ColorRect.new()
var _qualm := Node2D.new()
var _puffs: Array = []
var _puff := 0.0
var _lichter: Array[PointLight2D] = []

func _ready() -> void:
	for n: CanvasItem in [_innen, _bau]:
		n.light_mask = 2
	_glut.material = Stil.additiv()
	_oben.z_index = 2
	_spur.show_behind_parent = false
	for n: Node in [_qualm, _innen, _spur, _inhalt, koerner, _bau, _glut, _oben]:
		add_child(n)
	_qualm.draw.connect(_male_qualm)
	_innen.draw.connect(func() -> void:
		_innen.draw_rect(Rect2(-6, -8, b * zelle + 12, h * zelle + 18), Color("12121f"))
		_innen.draw_texture(Stil.koerper("wi_%d_%d" % [b, h]), Vector2.ZERO, Color(0.50, 0.47, 0.62)))
	_spur.draw.connect(_male_spuren)
	_bau.draw.connect(_male_bau)
	_glut.draw.connect(_male_glut)
	_oben.draw.connect(_male_oben)
	_kegel.material = ShaderMaterial.new()
	_kegel.material.shader = load("res://ui/licht/kegel.gdshader")
	_kegel.size = Vector2(230, 130)
	_kegel.material.set_shader_parameter("mass", _kegel.size)
	_kegel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_kegel)
	for i in 14:
		var l := PointLight2D.new()
		l.texture = Stil.bild("schein")
		l.range_item_cull_mask = 2
		l.height = 14
		l.enabled = false
		add_child(l)
		_lichter.append(l)

static func pixel(breite: int, hoehe: int) -> int:
	return 4 if breite <= 5 and hoehe <= 3 else 3

func richte(breite: int, hoehe: int) -> void:
	b = breite
	h = hoehe
	var g := Vector2(b, h) * zelle
	var platz := Stil.b - 98.0 - 90.0
	var ganz := 28.0 + g.x + RAND + 126.0
	_grund = Vector2(roundf(98.0 + maxf(0.0, (platz - ganz) / 2.0) + 28.0), Stil.h - 104.0 - g.y)
	_setze_blick(blick)
	position = _basis
	for k: Ding in knoten.values():
		k.queue_free()
	knoten.clear()
	_spuren.clear()
	marken = true
	koerner.richte(b, h)
	_kegel.position = Vector2(g.x + RAND + 110, g.y - 67 - 65)
	for n: Node2D in [_innen, _bau, _spur]:
		n.queue_redraw()

func _setze_blick(x: float) -> void:
	blick = x
	_basis = _grund + Vector2(0, roundf(28.0 * x))

func strassenhoehe() -> float:
	return _basis.y + h * zelle + 20.0

func beben(k: float) -> void:
	_beben = maxf(_beben, k)
	for q: Ding in knoten.values():
		q.huepfe(k * 0.055)

func _setze_faehrt(x: bool) -> void:
	if x != faehrt:
		for q: Ding in knoten.values():
			q._nv += -5.0 if x else 5.0
	faehrt = x

func _setze_einfluss(e: Array) -> void:
	einfluss = e
	for q: Ding in knoten.values():
		q.wirkt = {}
	for x: Dictionary in e:
		var q: Ding = knoten.get(x.auf)
		if q:
			q.wirkt["hitze" if x.kraft == "glut" else x.kraft] = Vector2(x.n)

func _process(dt: float) -> void:
	_t += dt
	_beben = move_toward(_beben, 0, dt * 14)
	var v := Vector2.ZERO
	if faehrt:
		_rad += dt * 5.0
		v.y = -1.0 if sin(_t * 9.0) > 0.6 else 0.0
		_holper -= dt
		if _holper < 0.0:
			_holper = randf_range(0.35, 0.8)
			for q: Ding in knoten.values():
				q.huepfe(randf_range(0.10, 0.30))
	koerner.tempo = 100.0 if faehrt else 0.0
	position = _basis + v + (Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _beben).round()
	_stroeme_kraefte(dt)
	_puff -= dt
	if _puff < 0.0:
		_puff = 0.045 if faehrt else 0.13
		_puffs.append([_schlot() + Vector2(randf_range(-5, 5), randf_range(-3, 2)), Vector2(randf_range(-12, 12), randf_range(-58, -36)), 0.0, randi() % 3])
		if hitze > 0.3 and randf() < 0.7:
			koerner.neu(Koerner.FUNKE, Vector2(b * zelle - 20, -66), Vector2(randf_range(-14, 14), randf_range(-60, -30)), randf_range(0.5, 1.1))
	for i in range(_puffs.size() - 1, -1, -1):
		var p: Array = _puffs[i]
		p[2] += dt
		p[1].x = lerpf(p[1].x, -84.0 if faehrt else -8.0 + 5.0 * p[3], dt * 1.4)
		p[1].y = lerpf(p[1].y, -9.0, dt * 1.3)
		p[0] += p[1] * dt
		if p[2] > 2.6:
			_puffs.remove_at(i)
	for n: Node2D in [_qualm, _bau, _glut, _oben]:
		n.queue_redraw()
	_kegel.material.set_shader_parameter("kraft", 0.62 if faehrt else 0.28)
	_kegel.material.set_shader_parameter("weg", _rad * 20.0)
	_leuchte()

func _schlot() -> Vector2:
	return Vector2(b * zelle + RAND + 80, h * zelle - 97)

## Jede Hitzequelle ist eine echte Lampe, dazu zwei Laternen.
func _leuchte() -> void:
	var n := 0
	var heiss := 0.0
	for x in 2:
		_lampe(n, Vector2((0.2 + 0.6 * x) * b * zelle, -2), 3.4 * zelle, Color(1.0, 0.80, 0.55), 0.75)
		n += 1
	for x: float in [-22.0, b * zelle + 24]:
		_lampe(n, Vector2(x, 26), 52, Color(1.0, 0.66, 0.32), 0.9)
		n += 1
	_lampe(n, Vector2(b * zelle + RAND + 50, h * zelle - 16), 60, Color(1.0, 0.45, 0.14), 0.9)
	n += 1
	for k: Ding in knoten.values():
		var s: float = maxf(Ding.GLUEHT.get(k.art, 0.0), k.nachglut * 0.6)
		if s > 0.0:
			heiss += s
			if n < _lichter.size():
				_lampe(n, k.position + k.groesse() * Vector2(0.5, 0.58), zelle * (3.6 if k.art == "ofen" else 1.9 + 0.9 * s), Color(1.0, 0.50, 0.17), 1.35 * s * k.flackern())
				n += 1
	hitze = lerpf(hitze, minf(1.0, heiss), 0.08)
	for i in range(n, _lichter.size()):
		_lichter[i].enabled = false

func _lampe(i: int, p: Vector2, r: float, farbe: Color, kraft: float) -> void:
	var l := _lichter[i]
	l.enabled = true
	l.position = p
	l.texture_scale = r / 64.0
	l.color = farbe
	l.energy = kraft

## Von Nachbar zu Nachbar: Funken, Tropfen, Schnee und Rauchfäden zeigen, was worauf wirkt.
func _stroeme_kraefte(dt: float) -> void:
	_takt += dt
	while _takt > 0.05:
		_takt -= 0.05
		for e: Dictionary in einfluss:
			var n := Vector2(e.n)
			var q := n.orthogonal()
			var p := mitte(e.p) + n * 15.0 + q * randf_range(-11, 11)
			match e.kraft:
				"hitze", "glut":
					if randf() < (0.75 if e.kraft == "hitze" else 0.35):
						koerner.neu(Koerner.FUNKE, p + n * 3.0, -n * randf_range(28, 60) + Vector2(0, randf_range(-34, -4)) + q * randf_range(-10, 10), randf_range(0.25, 0.6))
				"naesse":
					if randf() < 0.45:
						koerner.neu(Koerner.TROPFEN, p, -n * randf_range(20, 60) + Vector2(0, randf_range(-40, 0)), randf_range(0.3, 0.7), Color("a9d8ee") if randf() < 0.3 else Color("5a7cab"))
				"kaelte":
					if randf() < 0.40:
						koerner.neu(Koerner.SCHNEE, p, -n * randf_range(8, 26) + Vector2(0, randf_range(-14, 4)), randf_range(0.6, 1.3), Color("ece8e6") if randf() < 0.6 else Color("86a9c9"))
				"rauch":
					if randf() < 0.5:
						koerner.neu(Koerner.DAMPF, p, -n * randf_range(24, 50), randf_range(0.5, 1.0), Color("6c6678") if randf() < 0.6 else Color("948fa0"))
		for k: Ding in knoten.values():
			if Ding.GLUEHT.has(k.art) and randf() < Ding.GLUEHT[k.art] * 0.10:
				koerner.neu(Koerner.FUNKE, k.position + k.groesse() * Vector2(randf_range(0.3, 0.7), 0.45 if k.art == "ofen" else 0.15), Vector2(randf_range(-10, 10), randf_range(-50, -25)), randf_range(0.4, 0.9))
			elif k.art == "eis" and k.wirkt.has("hitze") and randf() < 0.3:
				koerner.neu(Koerner.TROPFEN, k.position + Vector2(randf_range(5, 27), 28), Vector2(randf_range(-8, 8), 10), 0.8, Color("86a9c9"))
			elif k.art == "wasser" and k._w.hitze > 0.25 and randf() < k._w.hitze * 0.5:
				koerner.neu(Koerner.DAMPF, k.position + Vector2(randf_range(4, 28), 12), Vector2(0, -20), randf_range(0.5, 1.2))
			elif k.art in ["asche", "faul"] and randf() < 0.03:
				koerner.neu(Koerner.DAMPF, k.position + k.groesse() * Vector2(randf_range(0.3, 0.7), 0.4), Vector2(0, -14), 0.9, Color("6c6678") if k.art == "asche" else Color("5f7a3a"))

# --- Zeichnen ----------------------------------------------------------------

func feld_bei(p: Vector2) -> Vector2i:
	var q := (p - _basis) / zelle
	return Vector2i(floori(q.x), floori(q.y))

func mitte(p: Vector2i) -> Vector2:
	return (Vector2(p) + Vector2(0.5, 0.5)) * zelle

func spur(p: Vector2, r: float, farbe: Color) -> void:
	_spuren.append([p, r, farbe])
	if _spuren.size() > 30:
		_spuren.pop_front()
	_spur.queue_redraw()

func _male_spuren() -> void:
	for q: Array in _spuren:
		var r := Rect2(q[0] - Vector2(q[1], q[1]), Vector2(q[1], q[1]) * 2)
		var s := r.intersection(Rect2(Vector2.ZERO, Vector2(b, h) * zelle))
		_spur.draw_texture_rect_region(Stil.bild("schein"), s, Rect2((s.position - r.position) / r.size * 128.0, s.size / r.size * 128.0), q[2])

func _male_qualm() -> void:
	for p: Array in _puffs:
		var u: float = p[2] / 2.6
		var t := Stil.bild("dampf_%d" % clampi(int(u * 5.0) + int(p[3]) - 1, 0, 4))
		var c := Color("fb9c34").lerp(Color("948fa0"), minf(1.0, u * 9.0)) if u < 0.1 else Color(0.86, 0.84, 0.90).lerp(Color(0.50, 0.54, 0.76), minf(1.0, u * 1.3))
		c.a = minf(1.0, (1.0 - u) * 1.3) * 0.9
		_qualm.draw_texture(t, (p[0] - t.get_size() / 2.0).floor(), c)

func _male_bau() -> void:
	var g := Vector2(b, h) * zelle
	var ton := Color(0.64, 0.62, 0.80)
	_bau.draw_texture(Stil.koerper("lok"), Vector2(g.x + RAND, g.y - 101), ton)
	_bau.draw_texture(Stil.koerper("w_%d_%d" % [b, h]), Vector2(-32, -72), ton)
	var r := Stil.koerper("rad_%d" % (int(fposmod(_rad, PI / 4.0) / (PI / 4.0) * 6.0) % 6))
	for x: float in [26.0, g.x - 26, g.x + RAND + 62]:
		_bau.draw_texture(r, Vector2(roundf(x) - 21, g.y + 3), ton)
	for i in 3:
		var p := _haken(i) + Vector2(roundf(sin(_t * (2.6 if faehrt else 1.1) + i * 1.7) * (1.6 if faehrt else 0.6)), 0)
		_bau.draw_texture(Stil.bild("laterne"), p - Vector2(8, 0))

func _haken(i: int) -> Vector2:
	return [Vector2(-22, 4), Vector2(b * zelle + 25, 6), Vector2(b * zelle * 0.5, h * zelle + 12)][i]

func _male_glut() -> void:
	var g := Vector2(b, h) * zelle
	var f := 0.92 + 0.08 * sin(floorf(_t * 10.0) * 1.9)
	for i in 3:
		var p := _haken(i) + Vector2(0, 18)
		Stil.schein(_glut, p, 30, Color(1, 0.62, 0.24, 0.42 * f))
	Stil.schein(_glut, Vector2(g.x + RAND + 51, g.y - 16), 24, Color(1, 0.38, 0.08, 0.75 * f))
	Stil.schein(_glut, Vector2(g.x + RAND + 110, g.y - 67), 20, Color(1, 0.84, 0.55, 0.9))

func _male_oben() -> void:
	for p: Vector2i in warnfelder:
		var an := sin(_t * 5.0) > -0.2
		var c := Color("5a7cab") if warnzeichen == "regen" else Color("cc3f1f")
		_raster(Rect2(Vector2(p) * zelle, Vector2(zelle, zelle)), Color(c, 0.55 if an else 0.3))
	if not hervor.is_empty():
		for p: Vector2i in hervor.felder:
			_raster(Rect2(Vector2(p) * zelle, Vector2(zelle, zelle)), Color(hervor.farbe, 0.45))
		var a: Vector2i = hervor.felder[0]
		var z: Vector2i = hervor.felder[-1]
		var r := Rect2(Vector2(a) * zelle, Vector2(z - a + Vector2i.ONE) * zelle)
		for e: Array in [[r.position, 1, 1], [r.position + Vector2(r.size.x, 0), -1, 1], [r.position + Vector2(0, r.size.y), 1, -1], [r.end, -1, -1]]:
			_oben.draw_rect(Rect2(e[0] - Vector2(0 if e[1] > 0 else 9, 0 if e[2] > 0 else 2), Vector2(9, 2)), hervor.farbe)
			_oben.draw_rect(Rect2(e[0] - Vector2(0 if e[1] > 0 else 2, 0 if e[2] > 0 else 9), Vector2(2, 9)), hervor.farbe)
	for q: Array in greifer_zeigen:
		_pfeil(mitte(q[0]), mitte(q[1]))
		_pfeil(mitte(q[1]), mitte(q[0]))

func _raster(r: Rect2, c: Color) -> void:
	for y in range(0, int(r.size.y), 2):
		_oben.draw_rect(Rect2(r.position + Vector2(0, y), Vector2(r.size.x, 1)), c)

func _pfeil(a: Vector2, z: Vector2) -> void:
	var s := (z - a).normalized().orthogonal() * 11.0
	for i in 15:
		var u := i / 14.0
		var p := (a.lerp(z, 0.12 + u * 0.76) + s * sin(u * PI)).round()
		if int(i - _t * 9.0) % 3 != 0:
			_oben.draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Stil.TINTE)
			_oben.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Stil.GOLD)

# --- Dinge ---------------------------------------------------------------------

func ding(id: int) -> Ding:
	return knoten.get(id)

func setze_ding(t: Dictionary) -> Ding:
	var k := Ding.neu(t.art, t.d, zelle)
	k.position = Vector2(t.x, t.y) * zelle
	k.stand = t
	k.marke = marken
	_inhalt.add_child(k)
	knoten[t.id] = k
	return k

func aufgesetzt(id: int) -> void:
	var k: Ding = knoten.get(id)
	if k:
		k.stauche(0.8)
		for i in 10:
			koerner.neu(Koerner.DAMPF, k.position + Vector2(randf() * k.groesse().x, k.groesse().y - 2), Vector2(randf_range(-30, 30), -6), randf_range(0.2, 0.5), Color("7d4632") if i % 2 else Color("5c3228"))

func entferne(id: int) -> void:
	if knoten.has(id):
		knoten[id].queue_free()
		knoten.erase(id)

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

# --- Was passiert ------------------------------------------------------------------

func welle(p: Vector2, r: float, farbe: Color, kraft := 1.0) -> void:
	var w := ColorRect.new()
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.position = (p - Vector2(r, r)).round()
	w.size = Vector2(r, r) * 2
	w.z_index = 2
	w.material = ShaderMaterial.new()
	w.material.shader = load("res://ui/licht/welle.gdshader")
	w.material.set_shader_parameter("farbe", Vector3(farbe.r, farbe.g, farbe.b))
	w.material.set_shader_parameter("kraft", kraft)
	w.material.set_shader_parameter("saat", randf() * 9.0)
	add_child(w)
	var tw := w.create_tween()
	tw.tween_method(func(u: float) -> void: w.material.set_shader_parameter("u", u), 0.0, 1.0, 0.45)
	tw.tween_callback(w.queue_free)

func lichtblitz(p: Vector2, r: float, farbe: Color, dauer := 0.3) -> void:
	var s := Node2D.new()
	s.position = p
	s.material = Stil.additiv()
	s.draw.connect(func() -> void: Stil.schein(s, Vector2.ZERO, r, farbe))
	add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "modulate", Color.BLACK, dauer)
	tw.tween_callback(s.queue_free)

func zahl(p: Vector2, wert: int) -> void:
	var s := Node2D.new()
	s.position = p.round()
	s.z_index = 3
	s.draw.connect(func() -> void: Stil.schreibe(s, ("+%d" if wert > 0 else "%d") % wert, Vector2.ZERO, 27 if wert >= 10 else 19, Stil.GOLD if wert > 0 else Color("d98a7c"), true))
	add_child(s)
	var tw := s.create_tween().set_parallel()
	tw.tween_property(s, "position:y", s.position.y - 22, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(s, "modulate:a", 0.0, 0.2).set_delay(0.75)
	tw.chain().tween_callback(s.queue_free)

## Ein Ding wird ein anderes. Das alte zerfällt in seine Bildpunkte, und die tun, was der Stoff tut: tropfen, bröckeln, verdampfen.
func verwandle(z: Dictionary) -> void:
	var alt: Ding = knoten.get(z.id)
	var neu: String = "" if z.dinge.is_empty() else z.dinge[0].art
	var p := mitte(Vector2i(z.x, z.y))
	var ecke := Vector2(z.x, z.y) * zelle
	var bild: Image = null
	if alt:
		p = alt.position + alt.groesse() / 2.0
		ecke = alt.position
		bild = alt.bild()
		knoten.erase(z.id)
		alt.queue_free()
	var wert := -Ladung.wert(z.art)
	var frisch: Array[Ding] = []
	for t: Dictionary in z.dinge:
		var k := setze_ding(t)
		frisch.append(k)
		wert += Ladung.wert(t.art)
	if wert > 1 or wert < -2:
		zahl(p - Vector2(0, 6), wert)
	match neu:
		"stahl":
			frisch[0].nachglut = 1.0
			frisch[0].blitze(Color("bcd7e2"), 0.22)
			koerner.dampf(p, 150, 13.0, Color.WHITE, 2.2)
			koerner.funken(p, 46, 150.0, 0.7)
			welle(p, 46, Color("86a9c9"), 1.0)
			lichtblitz(p, 70, Color(0.55, 0.8, 1.0, 0.9))
			spur(p, 30, Color(0.02, 0.03, 0.08, 0.5))
			_beben = maxf(_beben, 1.6)
		"glut":
			frisch[0].blitze(Color("fff2b4"), 0.3)
			if bild:
				koerner.zerfalle(bild, ecke, Koerner.TRUEMMER, 0.22, 70.0, 1.3)
			koerner.funken(p, 40, 110.0, 0.8)
			lichtblitz(p, 54, Color(1.0, 0.5, 0.15, 0.9))
			spur(p, 26, Color(0.03, 0.01, 0.02, 0.45))
		"brand", "kohle":
			for k in frisch:
				k.blitze(Color("fb9c34"), 0.3)
			if bild:
				koerner.zerfalle(bild, ecke, Koerner.TRUEMMER, 0.14, 55.0, 1.2, Vector2.INF, Color("2f2a38"))
			koerner.funken(p, 44, 90.0, 0.9)
			koerner.dampf(p, 34, 14.0, Color("4a4456"), 1.6)
			lichtblitz(p, 50, Color(1.0, 0.42, 0.12, 0.8))
			spur(p, 30, Color(0.02, 0.01, 0.02, 0.5))
		"wasser":
			frisch[0].fuellung = 0.0
			frisch[0]._nv = randf_range(-9, 9)
			if bild:
				koerner.zerfalle(bild, ecke, Koerner.TROPFEN, 0.42, 26.0, 0.9)
			koerner.dampf(p, 16, 10.0, Color.WHITE, 0.9)
			spur(p + Vector2(0, 8), 24, Color(0.01, 0.03, 0.08, 0.4))
		"glas", "glutstein", "froststein":
			frisch[0].blitze(Color("fff2b4") if neu != "froststein" else Color("bcd7e2"), 0.35)
			koerner.glitzer(p, 40, 18.0, Color("fb9c34") if neu == "glutstein" else Color("a9e3c3") if neu == "glas" else Color("bcd7e2"))
			lichtblitz(p, 60, Color(1.0, 0.6, 0.25, 0.8) if neu != "froststein" else Color(0.4, 0.75, 1.0, 0.9))
			welle(p, 34, Color("bcd7e2"), 0.8)
		"rauchfleisch", "braten", "trockenpilz":
			frisch[0].blitze(Color("fff2b4"), 0.35)
			koerner.glitzer(p, 70 if neu == "rauchfleisch" else 34, 20.0)
			koerner.dampf(p, 30, 16.0, Color("948fa0"), 1.3)
			welle(p, 44 if neu == "rauchfleisch" else 30, Color("ffce5c"), 1.0)
			lichtblitz(p, 64, Color(1.0, 0.75, 0.3, 0.8))
		"faul", "schlamm":
			koerner.dampf(p, 60, 14.0, Color("5f7a3a") if neu == "faul" else Color("5c3228"), 1.8)
			if bild:
				koerner.zerfalle(bild, ecke, Koerner.TRUEMMER, 0.08, 30.0, 0.9)
			spur(p, 26, Color(0.08, 0.12, 0.02, 0.45))
		"":
			koerner.dampf(p, 70, 14.0, Color.WHITE, 1.4)
		_:
			if bild:
				koerner.zerfalle(bild, ecke, Koerner.TRUEMMER, 0.16, 40.0, 1.0)
			koerner.dampf(p, 18, 11.0, Color("948fa0"), 1.0)
	for k in frisch:
		k.stauche(-0.9)
		k.huepfe(0.7)

func erscheine(t: Dictionary) -> void:
	var k := setze_ding(t)
	k.fuellung = 0.0
	k.stauche(-0.9)
	if t.art == "rauch":
		koerner.dampf(k.position + Vector2(16, 16), 46, 12.0, Color("948fa0"), 1.2)
	else:
		k.huepfe(1.0)
		koerner.glitzer(k.position + Vector2(16, 16), 16, 12.0, Color("96a854"))

func knall(z: Dictionary) -> void:
	var p := mitte(Vector2i(z.x, z.y))
	for i: int in z.weg:
		var k: Ding = knoten.get(i)
		if k:
			var q := k.bild()
			if q:
				koerner.zerfalle(q, k.position, Koerner.TRUEMMER, 0.30, 330.0, 2.0, p)
			entferne(i)
	koerner.funken(p, 220, 330.0, 1.1)
	koerner.dampf(p, 240, 38.0, Color("2f2a38"), 2.8)
	koerner.dampf(p, 80, 26.0, Color("5c3228"), 1.6)
	welle(p, 120, Color("fb9c34"), 1.4)
	welle(p, 70, Color("fff2b4"), 1.2)
	lichtblitz(p, 190, Color(1.0, 0.7, 0.35, 1.0), 0.45)
	spur(p, 62, Color(0.01, 0.0, 0.01, 0.85))
	spur(p, 34, Color(0.0, 0.0, 0.0, 0.8))
	beben(9)

## Werkbank: Beide Teile springen auf die Bank, Funken, fertig.
func baue(z: Dictionary) -> void:
	var bank: Ding = knoten.get(z.bank)
	if bank == null:
		return
	var m := bank.position + Vector2(16, 8)
	for t: Dictionary in [z.a, z.b]:
		var k: Ding = knoten.get(t.id)
		if k:
			knoten.erase(t.id)
			k.marke = false
			k.z_index = 2
			var tw := k.create_tween()
			tw.tween_property(k, "position", m - k.groesse() / 2.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			tw.tween_callback(k.queue_free)
	for i in 3:
		get_tree().create_timer(0.16 + i * 0.10, false).timeout.connect(func() -> void:
			koerner.funken(m, 22, 120.0, 0.5)
			bank.stauche(0.8)
			lichtblitz(m, 40, Color(1.0, 0.75, 0.4, 0.8), 0.12))
	get_tree().create_timer(0.44, false).timeout.connect(func() -> void:
		var k := setze_ding(z.ding)
		k.blitze(Color("fff2b4"), 0.35)
		var ziel := k.position
		k.position = m - Vector2(16, 16)
		k.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(k, "position", ziel, 0.25)
		koerner.glitzer(m, 90, 26.0)
		welle(m, 56, Color("ffce5c"), 1.2)
		lichtblitz(m, 90, Color(1.0, 0.75, 0.3, 0.9))
		zahl(m - Vector2(0, 14), Ladung.wert(z.ding.art) - Ladung.wert(z.a.art) - Ladung.wert(z.b.art)))

## Der Nimmersatt reißt sich etwas durch die Stäbe.
func friss(z: Dictionary) -> void:
	var g: Ding = knoten.get(z.von)
	var k: Ding = knoten.get(z.id)
	if g == null or k == null:
		return
	var m := g.position + g.groesse() / 2.0
	knoten.erase(z.id)
	k.marke = false
	k.z_index = 2
	k.spanne()
	g.stauche(-1.2)
	var tw := k.create_tween()
	tw.tween_interval(0.14)
	tw.tween_property(k, "position", m - k.groesse() / 2.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		var q := k.bild()
		if q:
			koerner.zerfalle(q, k.position, Koerner.TRUEMMER, 0.35, 90.0, 1.4)
		g.stauche(1.4)
		g.huepfe(0.8)
		_beben = maxf(_beben, 3.0 if z.wild else 1.4)
		if Ladung.wert(z.art) > 0:
			zahl(m - Vector2(0, 20), -Ladung.wert(z.art))
		k.queue_free())

## Der Greifer schnappt zu und schwenkt seinen Fang im Bogen herum.
func schwinge(z: Dictionary) -> void:
	var g: Ding = knoten.get(z.greifer)
	if g == null:
		return
	var m := g.position + g.groesse() / 2.0
	var r := (Vector2(z.vx, z.vy) - Vector2(z.x, z.y)).normalized()
	var tw := g.create_tween()
	tw.tween_property(g, "arm", r * 0.30, 0.09).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: koerner.funken(m + r * 20.0, 12, 60.0, 0.4))
	for q: Array in [[z.id, 0.0], [z.mit, PI]]:
		var k: Ding = knoten.get(q[0])
		if k:
			k.z_index = 1
			var halb := k.groesse() / 2.0
			var b2 := k.create_tween()
			b2.tween_interval(0.09)
			b2.tween_method(func(u: float) -> void:
				k.position = m + r.rotated(q[1] + u * PI) * zelle * (1.0 + 0.22 * sin(u * PI)) - halb, 0.0, 1.0, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			b2.tween_callback(func() -> void: k.z_index = 0; k.stauche(0.7))
	tw.tween_property(g, "arm", Vector2.ZERO, 0.08)
	tw.parallel().tween_property(g, "schwenk", PI, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(g, "schwenk", 0.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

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
			for i in 34:
				koerner.neu(Koerner.TROPFEN, mitte(ziel) + Vector2(randf_range(-14, 14), 0), Vector2(randf_range(-70, 70), randf_range(-130, -30)), randf_range(0.4, 0.9), Color("bcd7e2") if i % 3 == 0 else Color("5a7cab"))
			k._nv += randf_range(-9, 9))

## Der Räuber greift hinten herein und verschwindet mit der Beute in der Nacht.
func raube(k: Ding) -> void:
	var m := k.position + k.groesse() / 2.0
	var s := Sprite2D.new()
	s.texture = Stil.bild("raeuber")
	s.position = Vector2(-150, m.y + 4)
	s.z_index = 3
	add_child(s)
	k.z_index = 4
	k.marke = false
	k.queue_redraw()
	var tw := s.create_tween()
	tw.tween_property(s, "position", Vector2(m.x - 26, m.y + 6), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.10)
	tw.tween_callback(func() -> void:
		koerner.dampf(m, 26, 14.0, Color("7d4632"), 0.8)
		k.spanne()
		beben(2))
	tw.tween_interval(0.10)
	tw.tween_property(s, "position", Vector2(-300, m.y - 60), 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(k, "position", Vector2(-270, m.y - 66) - k.groesse() / 2.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(s.queue_free)
	tw.tween_callback(k.queue_free)

## Schriftzug über dem Dach: neue Ware, Lohn.
func lerne(text: String, neu := true) -> void:
	var s := Node2D.new()
	s.position = Vector2(roundf(b * zelle / 2.0), -34)
	s.z_index = 4
	s.draw.connect(func() -> void:
		if neu:
			Stil.schreibe(s, "Neu", Vector2(0, -15), 19, Color("a9e3c3"), true)
		Stil.schreibe(s, text, Vector2.ZERO, 27, Stil.GOLD, true))
	add_child(s)
	koerner.glitzer(Vector2(b * zelle / 2.0, -34), 40, 50.0)
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", -44, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.1)
	tw.tween_property(s, "modulate:a", 0.0, 0.2)
	tw.tween_callback(s.queue_free)

## Ein Zeichen springt über dem Dach auf (Ausguck).
func melde(name: String) -> void:
	var s := Node2D.new()
	s.position = Vector2(roundf(b * zelle / 2.0), -40)
	s.z_index = 3
	s.draw.connect(func() -> void:
		Stil.zeichne(s, "u_marke_hell", Vector2.ZERO)
		Stil.zeichne(s, name, Vector2.ZERO))
	add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", -52, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.7)
	tw.tween_callback(s.queue_free)
