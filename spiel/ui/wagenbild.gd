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
var _innen := Node2D.new()
var _aussen := Node2D.new()
var _glut := Node2D.new()
var _oben := Node2D.new()
var _flammen := {}
var _qualm := Node2D.new()

func _ready() -> void:
	_glut.material = Stil.additiv()
	for n: Node in [_qualm, _hinten, _feuer, _innen, koerner, _aussen, _glut, _oben]:
		add_child(n)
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
		_puff = 0.12 if faehrt else 0.26
		_puffs.append([Vector2(masse().x + 14 + 70, masse().y - 96), Vector2(randf_range(-7, 7), randf_range(-46, -34)), 0.0, randi() % 5, randf() * TAU])
	for i in range(_puffs.size() - 1, -1, -1):
		var q: Array = _puffs[i]
		q[2] += dt
		q[1] = (q[1] as Vector2).lerp(Vector2(-34.0 if faehrt else 6.0, -20), dt * 0.9)
		q[0] += q[1] * dt
		if q[2] > 3.6:
			_puffs.remove_at(i)
	for n: Node2D in [_hinten, _innen, _aussen, _glut, _oben, _qualm]:
		n.queue_redraw()

func _male_hinten() -> void:
	var g := masse()
	_hinten.draw_rect(Rect2(-6, -8, g.x + 12, g.y + 18), Color("0c0a10"))
	_hinten.draw_texture(Stil.bild("wr_%d_%d" % [raster.b / 3, raster.h / 3]), Vector2.ZERO, Color(0.72, 0.62, 0.60))
	var c := Color(1, 0.86, 0.66, 0.15 + 0.16 * gitter)
	for x in raster.b + 1:
		_hinten.draw_line(Vector2(x * Ware.Z, 0), Vector2(x * Ware.Z, g.y), c, 0.25)
	for y in raster.h + 1:
		_hinten.draw_line(Vector2(0, y * Ware.Z), Vector2(g.x, y * Ware.Z), c, 0.25)
	for t: Dictionary in raster.dinge.values():
		if t.has("arbeit") and Raster.art(t.art).has("kammer") and t.id != verdeckt:
			var k := kammer_rechteck(t.id)
			k.position += (_ort.get(t.id, feld_ecke(t.id)) as Vector2) - feld_ecke(t.id)
			_hinten.draw_texture_rect(Stil.bild("i_rueck_" + t.art), k, false)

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
					f = Color(1.25, 0.95, 0.78)
				if t.get("kalt", 0.0) > 0.0:
					f = f.lerp(Color(0.45, 0.62, 0.95), t.kalt)
			Ware.male(_innen, t.art, p, t.d, f, not geraet, s)
			if geraet and Raster.art(t.art).has("kammer"):
				var k := kammer_rechteck(t.id)
				k.position += p - feld_ecke(t.id)
				if t.art == "kessel" and not t.arbeit.is_empty():
					_innen.draw_rect(Rect2(k.position + Vector2(0, k.size.y * 0.3), k.size * Vector2(1, 0.7)), Color(0.25, 0.62, 0.55, 0.30))
				if gitter > 0.02:
					for x in range(1, int(k.size.x / Ware.Z + 0.5)):
						_innen.draw_line(k.position + Vector2(x * Ware.Z, 0), k.position + Vector2(x * Ware.Z, k.size.y), Color(1, 0.9, 0.7, 0.14 * gitter), 0.25)
					for y in range(1, int(k.size.y / Ware.Z + 0.5)):
						_innen.draw_line(k.position + Vector2(0, y * Ware.Z), k.position + Vector2(k.size.x, y * Ware.Z), Color(1, 0.9, 0.7, 0.14 * gitter), 0.25)

func _male_aussen() -> void:
	var g := masse()
	var ton := Color(0.74, 0.68, 0.74)
	if lok:
		_aussen.draw_texture(Stil.bild("lok"), Vector2(g.x + 14, g.y - 101), ton)
	_aussen.draw_texture(Stil.bild("w_%d_%d" % [raster.b / 3, raster.h / 3]), Vector2(-32, -72), ton)
	for x: float in [26.0, g.x - 26] + ([g.x + 76] if lok else []):
		_aussen.draw_set_transform(Vector2(x, g.y + 24), fposmod(_rad, TAU))
		_aussen.draw_texture(Stil.bild("rad_0"), Vector2(-21, -21), ton)
	_aussen.draw_set_transform(Vector2.ZERO)
	for p in _haken():
		_aussen.draw_texture(Stil.bild("laterne"), p - Vector2(8, 0))

func _haken() -> Array[Vector2]:
	return [Vector2(-22, 4), Vector2(masse().x + 25, 6)]

func _male_glut() -> void:
	var f := 0.96 + 0.04 * sin(_t * 2.1)
	var g := masse()
	for p in _haken():
		Stil.schein(_glut, p + Vector2(0, 18), 32, Color(1, 0.62, 0.24, 0.42 * f))
	Stil.schein(_glut, Vector2(g.x * 0.5, 4), g.x * 0.55, Color(1, 0.62, 0.3, 0.20 * f))
	if lok:
		Stil.schein(_glut, Vector2(g.x + 65, g.y - 16), 24, Color(1, 0.38, 0.08, 0.75 * f))
		Stil.schein(_glut, Vector2(g.x + 124, g.y - 67), 20, Color(1, 0.84, 0.55, 0.9))
	for t: Dictionary in raster.dinge.values():
		if t.art == "ofen" and t.id != verdeckt:
			var k := kammer_rechteck(t.id)
			Stil.schein(_glut, k.get_center(), 40, Color(1, 0.36, 0.08, 0.30 * f))
			for i: int in raster.inhalt(t.id):
				Stil.schein(_glut, mitte(i), 14, Color(1, 0.42, 0.10, 0.35 * f))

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
			if Raster.art(t.art).has("macht"):
				var p := feld_ecke(t.id) + Ware.groesse(t.art) * Vector2(1, 0) + Vector2(-5, 5)
				uhr(_oben, p, t.uhr / float(Raster.art(t.art).macht[1]), Raster.art(t.art).macht[0], false, 5.5)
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
	c.draw_circle(m, r + 1.2, Color(0.06, 0.03, 0.03, 0.88), true, -1.0, true)
	c.draw_arc(m, r - 0.2, 0, TAU, 40, Color(0.35, 0.24, 0.18), 1.6, true)
	if u > 0.01:
		c.draw_arc(m, r - 0.2, -PI / 2, -PI / 2 + TAU * u, 40, Stil.ROT if stau else Stil.GOLD, 1.8, true)
	if a != "":
		Ware.klein(c, a, m, Vector2(r, r) * 1.35)

func _male_qualm() -> void:
	for p: Array in _puffs:
		var u: float = p[2] / 3.6
		var c := Color(0.62, 0.62, 0.72).lerp(Color(0.30, 0.33, 0.48), minf(1.0, u * 1.2))
		c.a = smoothstep(0.0, 0.05, u) * (1.0 - u) * (1.0 - u) * 0.62
		var r := 7.0 + 30.0 * sqrt(u)
		_qualm.draw_set_transform(p[0], p[4] + u * 0.7)
		_qualm.draw_texture_rect(Stil.bild("dampf_%d" % p[3]), Rect2(-r, -r, r * 2, r * 2), false, c)
	_qualm.draw_set_transform(Vector2.ZERO)
