class_name Seiten
extends Node2D
## Links der Auftrag, rechts der erwartete Erlös, unten die Theke mit der Ware.
var f: Dictionary = {}
var auftrag: Array = []       # [[art, noetig, stand_a, stand_b]]
var erloes: Array = []        # erwartete Werte je Fall
var haende := 3
var haende_sichtbar := false
var rampe := {}
var rampe_an := true
var titel := ""
var drueber := ""             # Art unter der Maus
var bestwert := 0
var _t := 0.0
var _weg := 0.0               # Theke: 0 = da, 1 = unter dem Bildrand
var _heb := {}                # Art -> 0..1, wie weit das Ding unter der Maus angehoben ist
var _zahl := 0.0
var _zuck := 0.0
var _glanz := Node2D.new()

func _ready() -> void:
	_glanz.material = Stil.additiv()
	_glanz.draw.connect(_male_glanz)
	add_child(_glanz)

func _process(dt: float) -> void:
	_t += dt
	_weg = move_toward(_weg, 0.0 if rampe_an else 1.0, dt * 2.2)
	for a: String in arten():
		_heb[a] = move_toward(_heb.get(a, 0.0), 1.0 if a == drueber and rampe.get(a, 0) > 0 else 0.0, dt * 7.0)
	var ziel := 0.0 if erloes.is_empty() else float(erloes.min())
	if absf(ziel - _zahl) > 0.5 and _zuck <= 0.0:
		_zuck = 1.0
	_zahl = lerpf(_zahl, ziel, 1.0 - exp(-dt * 14.0))
	_zuck = move_toward(_zuck, 0.0, dt * 4.0)
	queue_redraw()
	_glanz.queue_redraw()

func arten() -> Array:
	return f.get("rampe", {}).keys()

func platz(i: int) -> Rect2:
	var n := arten().size()
	var w := minf(172.0, 1560.0 / maxi(1, n))
	return Rect2(960 - n * w / 2.0 + i * w, 896, w, 176)

func art_bei(p: Vector2) -> String:
	if rampe_an:
		for i in arten().size():
			if platz(i).has_point(p):
				return arten()[i]
	return ""

func _draw() -> void:
	if f.is_empty():
		return
	_links()
	_rechts()
	if _weg < 1.0:
		_rampe()

func _links() -> void:
	draw_style_box(Stil.flaeche("f_pergament", 90), Rect2(14, 100, 330, 262.0 + 90.0 * auftrag.size()))
	# Porträt im Bogenrahmen
	var o := Vector2(58, 22)
	var form := PackedVector2Array([Vector2(16, 236), Vector2(16, 98)])
	for i in 17:
		var w := PI + PI * i / 16.0
		form.append(Vector2(130 + cos(w) * 114, 98 + sin(w) * 84))
	form.append(Vector2(244, 236))
	var t := Stil.bild(f.kunde)
	var g := t.get_size()
	var uv := PackedVector2Array()
	var welt := PackedVector2Array()
	for p in form:
		var q := p * 0.92 + o
		welt.append(q)
		uv.append(Vector2((p.x - 16) / 228.0, 0.05 + (p.y - 14) / 228.0 * g.x / g.y))
	draw_colored_polygon(welt, Color(0.96, 0.9, 0.88), uv, t)
	draw_texture_rect(Stil.bild("f_rahmen"), Rect2(o, Vector2(260, 250) * 0.92), false)
	Stil.schreibe(self, f.name, Vector2(178, 288), 40, Color("4a1c14"), 1)
	var y := 318.0
	for a: Array in auftrag:
		var n: int = a[1]
		var ok_a: bool = a[2] >= n
		var ok_b: bool = a[3] >= n
		var ganz := ok_a and ok_b
		draw_texture_rect(Stil.bild("f_fach"), Rect2(58, y, 84, 84), false)
		Stil.zeichne(self, a[0], Vector2(100, y + 42), 70)
		Stil.schreibe(self, "%d/%d" % [mini(a[2], a[3]), n], Vector2(192, y + 42), 44, Color("2f1510"), 900)
		var s := Vector2(266, y + 42)
		if ganz:
			Stil.zeichne(self, "f_siegel", s, 74)
		else:
			draw_arc(s, 28, 0, TAU, 32, Color(0.35, 0.18, 0.12, 0.45), 3, true)
			if ok_a or ok_b:
				Stil.zeichne(self, "f_siegel", s, 66, Color(1, 0.85, 0.7, 0.45))
		y += 90

func _rechts() -> void:
	draw_style_box(Stil.flaeche("f_tafel", 58), Rect2(1586, 28, 310, 336))
	var mini_ := 0 if erloes.is_empty() else int(erloes.min())
	if erloes.size() == 2 and erloes[0] != erloes[1] and f.has("ereignis"):
		for i in 2:
			var x := 1674.0 + i * 134
			Stil.zeichne(self, "f_marke", Vector2(x, 88), 72)
			draw_circle(Vector2(x, 88), 26, Stil.PAPIER, true, -1, true)
			Stil.zeichne(self, "z_" + f.ereignis[["a", "b"][i]], Vector2(x, 88), 40)
			Stil.schreibe(self, str(erloes[i]), Vector2(x, 160), 62, Stil.BEIN if erloes[i] < erloes[1 - i] else Stil.GOLD, 900, 10)
	else:
		Stil.zeichne(self, "z_muenze", Vector2(1662, 122), 76)
		Stil.schreibe(self, str(roundi(_zahl)), Vector2(1780, 122), int(92 + 14 * _zuck), Stil.GOLD, 900, 14)
	var fertig := auftrag.all(func(a: Array) -> bool: return mini(a[2], a[3]) >= a[1])
	draw_line(Vector2(1622, 204), Vector2(1860, 204), Color(Stil.MESSING, 0.45), 2, true)
	for i in 3:
		var x := 1656.0 + i * 85
		var grenze: int = 0 if i == 0 else int(f.medaillen[i - 1])
		var hat: bool = fertig and mini_ >= grenze
		Stil.zeichne(self, "z_medaille", Vector2(x, 256), 84 if hat else 68, Stil.MEDAILLE[i] if hat else Color(0.42, 0.32, 0.34, 0.8))
		if i == 0:
			Stil.zeichne(self, f.auftrag.keys()[0], Vector2(x, 322), 40, Color(1, 1, 1, 1.0 if hat else 0.6))
		else:
			Stil.schreibe(self, str(grenze), Vector2(x, 322), 32, Stil.GOLD if hat else Stil.MATT, 900)
	if haende_sichtbar:
		draw_style_box(Stil.flaeche("f_tafel", 52), Rect2(1586, 380, 310, 116))
		for i in 3:
			Stil.zeichne(self, "z_hand", Vector2(1656 + i * 85, 438), 74, Color.WHITE if i < haende else Color(0.32, 0.24, 0.26, 0.7))
	if titel != "":
		Stil.schreibe(self, titel, Vector2(1741, 396 if not haende_sichtbar else 526), 40, Stil.BEIN, 1, 10)

func _rampe() -> void:
	var v := Vector2(0, 260.0 * ease(_weg, 2.4))
	draw_texture_rect(Stil.bild("f_theke"), Rect2(v + Vector2(0, 852), Vector2(1920, 240)), false, Color(0.92, 0.86, 0.94))
	for i in arten().size():
		var a: String = arten()[i]
		var r := platz(i)
		r.position += v
		var n: int = rampe.get(a, 0)
		var h: float = _heb.get(a, 0.0)
		var s := minf(158.0, r.size.x - 10)
		var m := r.position + Vector2(r.size.x / 2.0, 86)
		draw_texture_rect(Stil.bild("f_fach"), Rect2(m - Vector2(s, s) / 2.0, Vector2(s, s)), false, Color(1, 1, 1).lerp(Color(1.7, 1.45, 1.25), h))
		var gr := minf(134.0 if Ladung.form(a, 0) != Vector2i.ONE or a == "ofen" else 108.0, s - 18)
		if n > 0:
			Stil.zeichne(self, a, m + Vector2(6, 9 + h * 10), gr, Color(0, 0, 0, 0.45))
		Stil.zeichne(self, a, m - Vector2(0, h * 14), gr * (1.0 + h * 0.08), Color.WHITE if n > 0 else Color(0.30, 0.24, 0.28, 0.5))
		if n > 0:
			var c := m + Vector2(s, s) * 0.38
			Stil.zeichne(self, "f_marke", c, 58)
			Stil.schreibe(self, str(n), c, 34, Stil.BEIN, 900)

func _male_glanz() -> void:
	if f.is_empty() or _weg >= 1.0:
		return
	var v := 260.0 * ease(_weg, 2.4)
	var fl := 0.92 + 0.05 * sin(_t * 7.0) + 0.03 * sin(_t * 17.0)
	for x: float in [330.0, 960.0, 1590.0]:   # Laternenlicht auf der Theke
		_glanz.draw_set_transform(Vector2(x, 900 + v), 0, Vector2(1, 0.34))
		Stil.schein(_glanz, Vector2.ZERO, 430, Color(1, 0.55, 0.2, 0.20 * fl))
	_glanz.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for i in arten().size():
		var a: String = arten()[i]
		if Ding.GLUEHT.has(a) and rampe.get(a, 0) > 0:
			Stil.schein(_glanz, platz(i).position + Vector2(platz(i).size.x / 2.0, 86 + v), 96, Color(1, 0.42, 0.1, 0.45 * fl))
