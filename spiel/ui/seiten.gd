class_name Seiten
extends Node2D
## Links der Auftrag, rechts der erwartete Erlös, unten die Rampe mit der Ware.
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

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func arten() -> Array:
	return f.get("rampe", {}).keys()

func platz(i: int) -> Rect2:
	var n := arten().size()
	var w := minf(166.0, 1500.0 / maxi(1, n))
	return Rect2(960 - n * w / 2.0 + i * w, 880, w, 180)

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
	if rampe_an:
		_rampe()

func _links() -> void:
	var hoch := 320.0 + 92.0 * auftrag.size()
	draw_style_box(Stil.kasten(Stil.PAPIER, Stil.TINTE, 6, 16, 5), Rect2(30, 30, 296, hoch))
	var r := Rect2(48, 48, 260, 216)
	var t := Stil.bild(f.kunde)
	var g := t.get_size()
	var aus := Rect2(0, g.y * 0.04, g.x, g.x * r.size.y / r.size.x)
	draw_texture_rect_region(t, r, aus)
	draw_rect(r, Stil.TINTE, false, 5)
	Stil.schreibe(self, f.name, Vector2(178, 296), 33, Stil.TINTE, 850)
	var y := 332.0
	for a: Array in auftrag:
		var n: int = a[1]
		var ok_a: bool = a[2] >= n
		var ok_b: bool = a[3] >= n
		var farbe := Stil.GRUEN if ok_a and ok_b else Stil.GOLD if ok_a or ok_b else Stil.PAPIER_DUNKEL
		draw_style_box(Stil.kasten(farbe, Stil.TINTE, 4, 12), Rect2(48, y, 260, 80))
		Stil.zeichne(self, a[0], Vector2(98, y + 40), 72)
		Stil.schreibe(self, "%d / %d" % [mini(a[2], a[3]), n], Vector2(204, y + 40), 34, Stil.TINTE, 850)
		y += 92

func _rechts() -> void:
	draw_style_box(Stil.kasten(Stil.PAPIER, Stil.TINTE, 6, 16, 5), Rect2(1600, 30, 290, 330))
	Stil.zeichne(self, "z_muenze", Vector2(1745, 76), 62)
	var mini_ := 0 if erloes.is_empty() else int(erloes.min())
	if erloes.size() == 2 and erloes[0] != erloes[1] and f.has("ereignis"):
		for i in 2:
			var x := 1680.0 + i * 130
			Stil.zeichne(self, "z_" + f.ereignis[["a", "b"][i]], Vector2(x, 130), 42)
			Stil.schreibe(self, str(erloes[i]), Vector2(x, 184), 50, Stil.TINTE, 900)
	else:
		Stil.schreibe(self, str(mini_), Vector2(1745, 160), 76, Stil.TINTE, 900)
	var fertig := auftrag.all(func(a: Array) -> bool: return mini(a[2], a[3]) >= a[1])
	for i in 3:
		var x := 1660.0 + i * 85
		var grenze: int = 0 if i == 0 else int(f.medaillen[i - 1])
		var hat: bool = fertig and mini_ >= grenze
		Stil.zeichne(self, "z_medaille", Vector2(x, 262), 78 if hat else 66, Stil.MEDAILLE[i] if hat else Color(0.45, 0.4, 0.34, 0.45))
		if i == 0:
			Stil.zeichne(self, f.auftrag.keys()[0], Vector2(x, 322), 36, Color(1, 1, 1, 1.0 if hat else 0.6))
		else:
			Stil.schreibe(self, str(grenze), Vector2(x, 322), 25, Stil.TINTE if hat else Color("7a6c56"), 800)
	if haende_sichtbar:
		draw_style_box(Stil.kasten(Stil.TAFEL, Stil.TINTE, 5, 16, 4), Rect2(1600, 384, 290, 104))
		for i in 3:
			Stil.zeichne(self, "z_hand", Vector2(1660 + i * 85, 434), 72, Color.WHITE if i < haende else Color(0.3, 0.27, 0.24, 0.7))
	if titel != "":
		Stil.schreibe(self, titel, Vector2(960, 46), 32, Stil.BEIN, 850, 10)

func _rampe() -> void:
	draw_rect(Rect2(0, 868, 1920, 230), Color("3a2a1c"))
	draw_rect(Rect2(0, 868, 1920, 14), Color("7a5230"))
	draw_line(Vector2(0, 868), Vector2(1920, 868), Stil.TINTE, 7)
	draw_line(Vector2(0, 884), Vector2(1920, 884), Stil.TINTE, 4)
	for i in 12:
		draw_line(Vector2(i * 170 + 40, 888), Vector2(i * 170 + 40, 1080), Color(0, 0, 0, 0.25), 4)
	for i in arten().size():
		var a: String = arten()[i]
		var r := platz(i)
		var n: int = rampe.get(a, 0)
		var an := a == drueber and n > 0
		draw_style_box(Stil.kasten(Color("6e4b2c") if an else Color("553a24"), Stil.GOLD if an else Stil.TINTE, 5, 14, 4), Rect2(r.position + Vector2(7, 20), r.size - Vector2(14, 30)))
		var gr := 112.0 if Ladung.form(a, 0) != Vector2i.ONE or a == "ofen" else 98.0
		Stil.zeichne(self, a, r.position + Vector2(r.size.x / 2.0, 96 - (6 if an else 0)), minf(gr, r.size.x - 26), Color.WHITE if n > 0 else Color(0.35, 0.3, 0.26, 0.55))
		if n > 0:
			var c := r.position + Vector2(r.size.x - 30, 150)
			draw_circle(c, 23, Stil.TINTE)
			draw_circle(c, 18, Stil.GOLD)
			Stil.schreibe(self, str(n), c, 25, Stil.TINTE, 900)
