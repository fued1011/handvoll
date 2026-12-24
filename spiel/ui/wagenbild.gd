class_name Wagenbild
extends Node2D
## Der aufgeschnittene Wagen mit allem, was drin liegt. Ursprung ist die linke obere Ecke der Ladefläche.
var raster: Raster
var faehrt := false
var lok := false
var verdeckt := 0                  # dieses Ding ist in der Hand
var gitter := 0.0                  # 0 ruhig, 1 deutlich (solange man etwas hält)
var leucht := {}                   # Gerät -> Farbe: nimmt, was in der Hand ist
var koerner := Koerner.new()
var _ort := {}                     # id -> angezeigte Ecke
var _pop := {}                     # id -> Restschwung
var _t := 0.0
var _rad := 0.0
var _beben := 0.0
var _grund := Vector2.ZERO
var _puffs: Array = []
var _puff := 0.0
var _hinten := Node2D.new()
var _feuer := Node2D.new()
var _linien := Node2D.new()
var _kammern := Node2D.new()
var _innen := Node2D.new()
var _tiere := Node2D.new()
var _ueber := Node2D.new()
var _stoffe: Array[ShaderMaterial] = []
var _aussen := Node2D.new()
var _glut := Node2D.new()
var _oben := Node2D.new()
var _flammen := {}
var _schwall := {}
var _qualm := Node2D.new()

func _ready() -> void:
	_glut.material = Stil.additiv()
	for n: Node in [_qualm, _hinten, _linien, _kammern, _feuer, _innen, _tiere, _ueber, koerner, _aussen, _glut, _oben]:
		add_child(n)
	_stoffe = [Stil.druck(0.05, 0.0), Stil.druck(0.80, 0.10), Stil.druck(0.46, 0.26)]      # Rückwand, Ware, Wagen
	_stoffe[0].set_shader_parameter("licht_mal", 0.62)
	_stoffe[0].set_shader_parameter("hoechst", 0.66)
	_stoffe[0].set_shader_parameter("ton", Vector3(0.62, 0.60, 0.66))
	_hinten.material = _stoffe[0]
	_innen.material = _stoffe[1]
	_aussen.material = _stoffe[2]
	_stoffe.append(Stil.druck(0.42, 0.0))
	_stoffe[3].set_shader_parameter("hoechst", 0.8)
	_tiere.draw.connect(_male_tiere)
	_kammern.material = _stoffe[3]
	_kammern.draw.connect(_male_kammern)
	_linien.draw.connect(_male_linien)
	_ueber.draw.connect(_male_ueber)
	_hinten.draw.connect(_male_hinten)
	_innen.draw.connect(_male_innen)
	_aussen.draw.connect(_male_aussen)
	_glut.draw.connect(_male_glut)
	_oben.draw.connect(_male_oben)
	_qualm.draw.connect(_male_qualm)

func richte(r: Raster, links: float, unten: float) -> void:
	raster = r
	_grund = Vector2(links, unten - r.h * Ware.Z)
	position = _grund
	_ort.clear()
	koerner.richte(r.b / 3, r.h / 3)

func masse() -> Vector2:
	return Vector2(raster.b, raster.h) * Ware.Z

func beben(k: float) -> void:
	_beben = maxf(_beben, k)

func feld_ecke(id: int) -> Vector2:
	var t: Dictionary = raster.dinge[id]
	return Vector2(t.x, t.y) * Ware.Z

func mitte(id: int) -> Vector2:
	var t: Dictionary = raster.dinge[id]
	return feld_ecke(id) + Ware.groesse(t.art, t.d) / 2.0

func pop(id: int, k := 0.35) -> void:
	_pop[id] = k

func setze_ort(id: int, p: Vector2) -> void:
	_ort[id] = p

func kammer_rechteck(id: int) -> Rect2:
	var t: Dictionary = raster.dinge[id]
	var k: Array = Raster.art(t.art).kammer
	return Rect2(Vector2(t.x + k[0], t.y + k[1]) * Ware.Z, Vector2(k[2], k[3]) * Ware.Z)

func _process(dt: float) -> void:
	if raster == null:
		return
	_t += dt
	_beben = move_toward(_beben, 0, dt * 12)
	var v := Vector2.ZERO
	if faehrt:
		_rad += dt * 3.4
		v.y = sin(_t * 6.2) * 0.3 + sin(_t * 3.7) * 0.2
	position = _grund + v + Vector2(sin(_t * 47.0), cos(_t * 39.0)) * _beben * 0.4
	koerner.tempo = 60.0 if faehrt else 0.0
	for id: int in _ort.keys():
		if not raster.dinge.has(id):
			_ort.erase(id)
			_pop.erase(id)
	for id: int in raster.dinge:
		var z := feld_ecke(id)
		_ort[id] = (_ort.get(id, z) as Vector2).lerp(z, 1.0 - exp(-dt * 22.0))
	for id: int in _pop.keys():
		_pop[id] = lerpf(_pop[id], 0.0, 1.0 - exp(-dt * 9.0))
	# Feuer in jedem Ofen
	for id: int in _flammen.keys():
		if not raster.dinge.has(id):
			_flammen[id].queue_free()
			_flammen.erase(id)
	for t: Dictionary in raster.dinge.values():
		if t.art == "ofen":
			if not _flammen.has(t.id):
				var r := ColorRect.new()
				r.mouse_filter = Control.MOUSE_FILTER_IGNORE
				r.material = ShaderMaterial.new()
				r.material.shader = load("res://ui/licht/flamme.gdshader")
				r.material.set_shader_parameter("saat", t.id * 1.7)
				r.size = Vector2(4 * Ware.Z, 3 * Ware.Z)
				r.material.set_shader_parameter("mass", r.size)
				r.material.set_shader_parameter("breite", 1.25)
				_feuer.add_child(r)
				_flammen[t.id] = r
			_flammen[t.id].position = (_ort[t.id] as Vector2) + Vector2(1, 1) * Ware.Z
			_flammen[t.id].visible = t.id != verdeckt
			_flammen[t.id].material.set_shader_parameter("kraft", 0.95 if not t.arbeit.is_empty() else 0.55)
		if t.has("arbeit") and not t.arbeit.is_empty() and randf() < dt * 5.0:
			var k := Rect2()
			if Raster.art(t.art).has("kammer"):
				k = kammer_rechteck(t.id)
			var p := k.position + Vector2(randf(), randf()) * k.size
			match t.art:
				"ofen": koerner.neu(Koerner.FUNKE, p, Vector2(randf_range(-10, 10), randf_range(-40, -15)), 0.7)
				"kessel": koerner.neu(Koerner.DAMPF, Vector2(p.x, k.position.y + 4), Vector2(randf_range(-6, 6), -16), 1.6)
				"werkbank":
					if randf() < 0.5:
						koerner.funken(p, 3, 40.0, 0.4)
	_puff -= dt
	if lok and _puff < 0.0:
		_puff = 0.34 if faehrt else 0.55
		_puffs.append([Vector2(masse().x + 14 + 70, masse().y - 96), Vector2(randf_range(-7, 7), randf_range(-46, -34)), 0.0, randi() % 5, randf() * TAU])
	for i in range(_puffs.size() - 1, -1, -1):
		var q: Array = _puffs[i]
		q[2] += dt
		q[1] = (q[1] as Vector2).lerp(Vector2(-34.0 if faehrt else 6.0, -20), dt * 0.9)
		q[0] += q[1] * dt
		if q[2] > 3.6:
			_puffs.remove_at(i)
	_beleuchte()
	for n: Node2D in [_hinten, _linien, _kammern, _innen, _tiere, _ueber, _aussen, _glut, _oben, _qualm]:
		n.queue_redraw()

## Alles Licht im Wagen: Feuer flackert langsam, Laternen stehen.
func _beleuchte() -> void:
	var li := PackedVector4Array()
	var o := global_position
	for t: Dictionary in raster.dinge.values():
		if t.art == "ofen" and t.id != verdeckt and li.size() < 5:
			var m := o + kammer_rechteck(t.id).get_center() + Vector2(0, 6)
			var an: bool = not t.arbeit.is_empty()
			_schwall[t.id] = lerpf(_schwall.get(t.id, 0.0), 1.0 if an else 0.0, 0.03)
			var f := 0.95 + 0.035 * sin(_t * 1.7 + t.id) + 0.015 * sin(_t * 2.9 + t.id * 2.0)
			li.append(Vector4(m.x, m.y, 78.0 + 130.0 * _schwall[t.id], (0.62 + 1.15 * _schwall[t.id]) * f))
	for p in _haken():
		li.append(Vector4(o.x + p.x, o.y + p.y + 18, 74, 0.85))
	li.append(Vector4(o.x + masse().x * 0.5, o.y - 6, masse().x * 0.75, 0.42))
	var n := li.size()
	while li.size() < 8:
		li.append(Vector4(0, 0, 1, 0))
	for m in _stoffe:
		m.set_shader_parameter("lichter", li)
		m.set_shader_parameter("zahl", n)

func _male_hinten() -> void:
	_hinten.draw_texture(Stil.koerper("wr_%d_%d" % [raster.b / 3, raster.h / 3]), Vector2.ZERO)

func _male_kammern() -> void:
	for t: Dictionary in raster.dinge.values():
		if t.has("arbeit") and Raster.art(t.art).has("kammer") and t.id != verdeckt:
			var k := kammer_rechteck(t.id)
			k.position += (_ort.get(t.id, feld_ecke(t.id)) as Vector2) - feld_ecke(t.id)
			_kammern.draw_texture_rect(Stil.koerper("i_rueck_" + t.art), k, false)

func _male_linien() -> void:
	var g := masse()
	var c := Color(0.95, 0.86, 0.68, 0.10 + 0.30 * gitter)
	for x in raster.b + 1:
		_linien.draw_line(Vector2(x * Ware.Z, 0), Vector2(x * Ware.Z, g.y), c, 0.25)
	for y in raster.h + 1:
		_linien.draw_line(Vector2(0, y * Ware.Z), Vector2(g.x, y * Ware.Z), c, 0.25)

func _male_ueber() -> void:
	for t: Dictionary in raster.dinge.values():
		if t.id == verdeckt or not t.has("arbeit") or not Raster.art(t.art).has("kammer"):
			continue
		var k := kammer_rechteck(t.id)
		k.position += (_ort.get(t.id, feld_ecke(t.id)) as Vector2) - feld_ecke(t.id)
		if t.art == "kessel" and not t.arbeit.is_empty():
			var ob := k.position.y + k.size.y * 0.34
			_ueber.draw_rect(Rect2(k.position.x, ob, k.size.x, k.end.y - ob), Color(0.25, 0.62, 0.55, 0.55))
			for i in 5:
				var u := fposmod(_t * (0.25 + i * 0.05) + i * 0.37, 1.0)
				var p := Vector2(k.position.x + k.size.x * (0.14 + 0.18 * i), lerpf(k.end.y, ob, u))
				Stil.kreis(_ueber, p, 1.4 + (i % 3) * 0.5, Stil.TINTE)
				Stil.kreis(_ueber, p, 0.8 + (i % 3) * 0.5, Stil.BEIN)
			_ueber.draw_line(Vector2(k.position.x, ob), Vector2(k.end.x, ob), Stil.TINTE, 1.2)
		if gitter > 0.02:
			var c := Color(0.95, 0.86, 0.68, 0.35 * gitter)
			for x in range(1, int(k.size.x / Ware.Z + 0.5)):
				_ueber.draw_line(k.position + Vector2(x * Ware.Z, 0), k.position + Vector2(x * Ware.Z, k.size.y), c, 0.25)
			for y in range(1, int(k.size.y / Ware.Z + 0.5)):
				_ueber.draw_line(k.position + Vector2(0, y * Ware.Z), k.position + Vector2(k.size.x, y * Ware.Z), c, 0.25)

func _male_innen() -> void:
	for lage in 2:
		for t: Dictionary in raster.dinge.values():
			var geraet: bool = t.has("arbeit")
			if t.id == verdeckt or geraet != (lage == 0):
				continue
			if verdeckt != 0 and not geraet and raster.geraet_von(t.id) == verdeckt:
				continue
			var p: Vector2 = _ort.get(t.id, feld_ecke(t.id))
			var s: float = 1.0 + _pop.get(t.id, 0.0) * 0.5
			var f := Color.WHITE
			if not geraet:
				var g := raster.geraet_von(t.id)
				if g != 0 and raster.dinge[g].art == "ofen":
					f = Color(1.3, 1, 1)
				if t.get("kalt", 0.0) > 0.0:
					f = f.lerp(Color(0.6, 1, 1), t.kalt)
			if Raster.ist_tier(t.art):
				continue
			Ware.male(_innen, t.art, p, t.d, f, not geraet, s)

func _male_tiere() -> void:
	for t: Dictionary in raster.tiere():
		if t.id != verdeckt:
			_male_tier(t, _ort.get(t.id, feld_ecke(t.id)))

## Tiere stehen auf ihren Füßen: Sie atmen, und wenn sie etwas tun, machen sie einen Satz.
func _male_tier(t: Dictionary, p: Vector2) -> void:
	var g := Ware.groesse(t.art)
	var k: float = _pop.get(t.id, 0.0)
	var a := sin(_t * 1.7 + t.id * 1.3) * 0.012
	var y := absf(sin(k * 6.0)) * 7.0 * minf(1.0, k * 3.0)
	_tiere.draw_set_transform(p + Vector2(g.x / 2.0, g.y - y), sin(k * 9.0) * 0.12 * minf(1.0, k * 3.0), Vector2(1.0 - a + k * 0.10, 1.0 + a + k * 0.22))
	_tiere.draw_texture_rect(Stil.bild("d_" + t.art), Rect2(Vector2(-g.x / 2.0, -g.y), g), false, Color.WHITE)
	_tiere.draw_set_transform(Vector2.ZERO)

func _male_aussen() -> void:
	var g := masse()
	var ton := Color.WHITE
	if lok:
		_aussen.draw_texture(Stil.koerper("lok"), Vector2(g.x + 14, g.y - 101), ton)
	_aussen.draw_texture(Stil.koerper("w_%d_%d" % [raster.b / 3, raster.h / 3]), Vector2(-32, -72), ton)
	for x: float in [26.0, g.x - 26] + ([g.x + 76] if lok else []):
		_aussen.draw_set_transform(Vector2(x, g.y + 24), fposmod(_rad, TAU))
		_aussen.draw_texture(Stil.koerper("rad_0"), Vector2(-21, -21), ton)
	_aussen.draw_set_transform(Vector2.ZERO)
	for p in _haken():
		_aussen.draw_texture(Stil.koerper("laterne"), p - Vector2(8, 0))

func _haken() -> Array[Vector2]:
	return [Vector2(-22, 4), Vector2(masse().x + 25, 6)]

func _male_glut() -> void:
	pass

## Fortschritt, Warnungen, Leuchten.
func _male_oben() -> void:
	for id: int in leucht:
		if raster.dinge.has(id) and Raster.art(raster.dinge[id].art).has("kammer"):
			Stil.kasten(_oben, kammer_rechteck(id).grow(1.5), Color(leucht[id], 0.10 + 0.06 * sin(_t * 5.0)), leucht[id], 1.25, 2.5)
	for t: Dictionary in raster.dinge.values():
		if t.id == verdeckt:
			continue
		if t.has("arbeit"):
			for j: Dictionary in t.arbeit:
				var m := Vector2.ZERO
				for i: int in j.ids:
					if raster.dinge.has(i):
						m += mitte(i) / j.ids.size()
				uhr(_oben, m, j.t / j.dauer, Raster.ergebnis(j.rez)[0], j.get("voll", false))
			var mc := Raster.macht(t)
			if not mc.is_empty():
				var p := feld_ecke(t.id) + Ware.groesse(t.art) * Vector2(1, 0) + Vector2(-5, 5)
				uhr(_oben, p, t.uhr / float(mc[1]), mc[0], false, 5.5)
			if int(t.get("stufe", 1)) > 1:
				var m := feld_ecke(t.id) + Vector2(5, Ware.groesse(t.art).y - 4)
				Stil.kasten(_oben, Rect2(m - Vector2(5, 4.5), Vector2(10, 9)), Color("f08a2a"), Stil.TINTE, 0.75, 0.5)
				Stil.schreibe(_oben, "II" if t.stufe == 2 else "III", m, 8, Stil.TINTE)
		elif int(t.get("g", 0)) > 0:
			Stil.sterne(_oben, (_ort.get(t.id, feld_ecke(t.id)) as Vector2) + Vector2(Ware.groesse(t.art, t.d).x / 2.0, Ware.groesse(t.art, t.d).y - 2.0), int(t.g))
		elif Raster.art(t.art).has("frisst"):
			uhr(_oben, feld_ecke(t.id) + Vector2(7, 7), minf(1.0, t.get("uhr2", 0.0) / float(Raster.art(t.art).frisst)), "", raster.beruehrt(t.id).any(func(i: int) -> bool: return not raster.dinge[i].has("arbeit")), 5.0)
		elif Raster.art(t.art).get("warm", false):
			var k: float = t.get("kalt", 0.0)
			if k > 0.0:
				var p := feld_ecke(t.id) + Vector2(4, Ware.groesse(t.art).y - 6)
				Stil.kasten(_oben, Rect2(p, Vector2(Ware.groesse(t.art).x - 8, 4)), Color("0e0a12"), Color("0e0a12"), 0.5, 2)
				Stil.kasten(_oben, Rect2(p + Vector2(0.7, 0.7), Vector2(maxf(1.0, (Ware.groesse(t.art).x - 9.4) * k), 2.6)), Color("6fb0ff"), Color.TRANSPARENT, 0, 1)

## Kleine Uhr mit dem Bild dessen, was gerade entsteht.
static func uhr(c: CanvasItem, m: Vector2, u: float, a: String, stau: bool, r := 7.5) -> void:
	Stil.kreis(c, m, r + 1.6, Stil.TINTE)
	Stil.kreis(c, m, r + 0.6, Color("5b2a18"))
	if u > 0.01:
		var g := PackedVector2Array([m * 4.0])
		for i in 33:
			g.append((m + Vector2.from_angle(-PI / 2 + TAU * minf(u, 0.999) * i / 32.0) * (r + 0.6)) * 4.0)
		c.draw_set_transform(Vector2.ZERO, 0, Vector2(0.25, 0.25))
		c.draw_colored_polygon(g, Stil.ROT if stau else Color("f7bf3a"))
		c.draw_set_transform(Vector2.ZERO)
	Stil.kreis(c, m, r - 1.3, Stil.TINTE)
	Stil.kreis(c, m, r - 2.0, Stil.BEIN)
	if a != "":
		Ware.klein(c, a, m, Vector2(r, r) * 1.3)

func _male_qualm() -> void:
	for p: Array in _puffs:
		var u: float = p[2] / 3.6
		var c := Color(1, 1, 1, smoothstep(1.0, 0.75, u))
		var r := (5.0 + 15.0 * sqrt(u)) * smoothstep(1.05, 0.55, u)
		_qualm.draw_set_transform(p[0], p[4] * 0.05 + u * 0.4)
		_qualm.draw_texture_rect(Stil.bild("dampf_%d" % p[3]), Rect2(-r, -r, r * 2, r * 2), false, c)
	_qualm.draw_set_transform(Vector2.ZERO)
