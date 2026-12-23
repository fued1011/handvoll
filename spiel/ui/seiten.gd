class_name Seiten
extends Node2D
## Links der Auftrag, rechts der erwartete Erlös, unten die Theke mit der Ware.
var f: Dictionary = {}
var auftrag: Array = []       # [[art, noetig, stand_a, stand_b]]
var erloes: Array = []
var haende := 3
var haende_sichtbar := false
var rampe := {}
var rampe_an := true
var titel := ""
var drueber := ""
var _t := 0.0
var _weg := 0.0               # Theke: 0 = da, 1 = unter dem Bildrand
var _heb := {}
var _zahl := 0.0
var _zuck := 0.0

func _process(dt: float) -> void:
	_t += dt
	_weg = move_toward(_weg, 0.0 if rampe_an else 1.0, dt * 2.2)
	for a: String in arten():
		_heb[a] = move_toward(_heb.get(a, 0.0), 1.0 if a == drueber and rampe.get(a, 0) > 0 else 0.0, dt * 9.0)
	var ziel := 0.0 if erloes.is_empty() else float(erloes.min())
	if absf(ziel - _zahl) > 0.5 and _zuck <= 0.0:
		_zuck = 1.0
	_zahl = lerpf(_zahl, ziel, 1.0 - exp(-dt * 14.0))
	_zuck = move_toward(_zuck, 0.0, dt * 5.0)
	queue_redraw()

func arten() -> Array:
	return f.get("rampe", {}).keys()

func platz(i: int) -> Rect2:
	var n := arten().size()
	var frei := Stil.b - 98.0
	var w := floorf(minf(44.0, (frei - 6.0) / maxi(1, n)))
	return Rect2(floorf((frei - n * w) / 2.0) + 4 + i * w, Stil.h - 40, w, 38)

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
	draw_style_box(Stil.flaeche("u_papier", 10), Rect2(3, 40, 94, 46.0 + 41.0 * auftrag.size()))
	draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(19, 3, 62, 62))
	draw_texture(Stil.bild("p_" + f.kunde), Vector2(22, 6))
	Stil.schreibe(self, f.name, Vector2(50, 72), 21, Color("34101a"))
	var y := 82.0
	for a: Array in auftrag:
		var n: int = a[1]
		var ok_a: bool = a[2] >= n
		var ok_b: bool = a[3] >= n
		draw_texture(Stil.bild("u_fach"), Vector2(9, y))
		Stil.zeichne(self, "m_" + a[0], Vector2(28, y + 18))
		Stil.schreibe(self, "%d/%d" % [mini(a[2], a[3]), n], Vector2(60, y + 11), 19, Color("34101a"))
		if ok_a or ok_b:
			Stil.zeichne(self, "u_siegel", Vector2(60, y + 27), Color.WHITE if ok_a and ok_b else Color(1, 1, 1, 0.4))
		else:
			for i in 12:
				draw_rect(Rect2((Vector2(60, y + 27) + Vector2.from_angle(i * TAU / 12.0) * 8.0).floor(), Vector2(1, 1)), Color("a4623f"))
		y += 41

func _rechts() -> void:
	var x0 := Stil.b - 88.0
	draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(x0, 3, 85, 82))
	var mini_ := 0 if erloes.is_empty() else int(erloes.min())
	if erloes.size() == 2 and erloes[0] != erloes[1] and f.has("ereignis"):
		for i in 2:
			var x := x0 + 23 + i * 39
			Stil.zeichne(self, "z_" + f.ereignis[["a", "b"][i]], Vector2(x, 14))
			Stil.schreibe(self, str(erloes[i]), Vector2(x + 1, 33), 27, Stil.BEIN if erloes[i] < erloes[1 - i] else Stil.GOLD, true)
	else:
		Stil.zeichne(self, "z_muenze", Vector2(x0 + 19, 24))
		Stil.schreibe(self, str(roundi(_zahl)), Vector2(x0 + 52, 24 - roundf(_zuck * 2.0)), 27, Stil.GOLD, true)
	var fertig := auftrag.all(func(a: Array) -> bool: return mini(a[2], a[3]) >= a[1])
	draw_rect(Rect2(x0 + 8, 44, 69, 1), Color("7d4632"))
	for i in 3:
		var x := x0 + 18 + i * 25
		var grenze: int = 0 if i == 0 else int(f.medaillen[i - 1])
		var hat: bool = fertig and mini_ >= grenze
		Stil.zeichne(self, "z_medaille", Vector2(x, 56), Stil.MEDAILLE[i] if hat else Color(0.30, 0.24, 0.30))
		if i == 0:
			Stil.zeichne(self, "s_" + f.auftrag.keys()[0], Vector2(x, 74), Color(1, 1, 1, 1.0 if hat else 0.5))
		else:
			Stil.schreibe(self, str(grenze), Vector2(x, 74), 8, Stil.GOLD if hat else Stil.MATT)
	if haende_sichtbar:
		draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(x0, 88, 85, 26))
		for i in 3:
			Stil.zeichne(self, "z_hand", Vector2(x0 + 18 + i * 25, 101), Color.WHITE if i < haende else Color(0.28, 0.22, 0.28))
	if titel != "":
		Stil.schreibe(self, titel, Vector2(x0 + 42, 96 if not haende_sichtbar else 124), 21, Stil.BEIN, true)

func _rampe() -> void:
	var v := roundf(66.0 * ease(_weg, 2.4))
	var y := Stil.h - 60.0 + v
	var t := Stil.bild("u_theke")
	for x in range(0, Stil.b, 64):
		draw_texture(t, Vector2(x, y))
	for i in arten().size():
		var a: String = arten()[i]
		var r := platz(i)
		var n: int = rampe.get(a, 0)
		var h: float = _heb.get(a, 0.0)
		var p := Vector2(r.position.x + floorf((r.size.x - 38) / 2.0), r.position.y + v)
		draw_texture(Stil.bild("u_fach_an" if h > 0.5 else "u_fach"), p)
		if n > 0:
			Stil.zeichne(self, "m_" + a, p + Vector2(20, 20), Color(0, 0, 0, 0.5))
		Stil.zeichne(self, "m_" + a, p + Vector2(19, 18 - roundf(h * 3.0)), Color.WHITE if n > 0 else Color(0.20, 0.15, 0.20, 0.55))
		if n > 0:
			var c := p + Vector2(31, 31)
			draw_rect(Rect2(c - Vector2(6, 6), Vector2(12, 12)), Stil.TINTE)
			draw_rect(Rect2(c - Vector2(5, 5), Vector2(10, 10)), Color("7d4632"))
			Stil.schreibe(self, str(n), c + Vector2(1, 0), 8, Color("fff2b4"))
