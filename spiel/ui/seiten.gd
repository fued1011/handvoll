class_name Seiten
extends Node2D
## Links das gewählte Ziel, rechts Geld und Schuld, unten die Theke mit dem, was der Ort verkauft.
var lauf: Lauf
var enden: Array = []          # Ladung bei Ankunft je Fall
var erloes: Array = []
var haende := 3
var unterwegs := false
var waren: Array = []          # [[Art, Bestand, Preis]]
var drueber := ""
var gold_gezeigt := -1.0
var _t := 0.0
var _weg := 0.0
var _heb := {}
var _zuck := 0.0
var _nein := 0.0

func _process(dt: float) -> void:
	_t += dt
	_weg = move_toward(_weg, 1.0 if unterwegs else 0.0, dt * 2.2)
	for w: Array in waren:
		_heb[w[0]] = move_toward(_heb.get(w[0], 0.0), 1.0 if w[0] == drueber else 0.0, dt * 9.0)
	if lauf:
		if gold_gezeigt < 0.0:
			gold_gezeigt = lauf.gold
		if absf(lauf.gold - gold_gezeigt) > 0.6 and _zuck <= 0.0:
			_zuck = 1.0
		gold_gezeigt = lerpf(gold_gezeigt, lauf.gold, 1.0 - exp(-dt * 10.0))
	_zuck = move_toward(_zuck, 0.0, dt * 5.0)
	_nein = move_toward(_nein, 0.0, dt * 3.0)
	queue_redraw()

func zu_teuer() -> void:
	_nein = 1.0

func platz(i: int) -> Rect2:
	var n := waren.size()
	var frei := Stil.b - 98.0
	var w := floorf(minf(44.0, (frei - 6.0) / maxi(1, n)))
	return Rect2(floorf((frei - n * w) / 2.0) + 4 + i * w, Stil.h - 40, w, 38)

func art_bei(p: Vector2) -> String:
	if not unterwegs:
		for i in waren.size():
			if platz(i).has_point(p):
				return waren[i][0]
	return ""

func platz_von(art: String) -> Rect2:
	for i in waren.size():
		if waren[i][0] == art:
			return platz(i)
	return Rect2()

func ziel_knopf(i: int) -> Rect2:
	return Rect2(5 + i * 31, _unten() + 3, 29, 29)

func ziel_bei(p: Vector2) -> int:
	if lauf and not unterwegs and not lauf.zahltag():
		for i in lauf.ziele.size():
			if ziel_knopf(i).has_point(p):
				return i
	return -1

func _unten() -> float:
	return 169.0

func _draw() -> void:
	if lauf == null:
		return
	if lauf.zahltag():
		_eintreiber()
	else:
		_links()
	_rechts()
	if _weg < 1.0:
		_theke()

func _portraet(kunde: String, name: String) -> void:
	draw_style_box(Stil.flaeche("u_papier", 10), Rect2(3, 40, 94, _unten() - 40))
	draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(19, 3, 62, 62))
	draw_texture(Stil.bild("p_" + kunde), Vector2(22, 6))
	Stil.schreibe(self, name, Vector2(50, 72), 21, Color("34101a"))

func _eintreiber() -> void:
	_portraet("ansgar", "Eintreiber")
	Stil.schreibe(self, "Er will", Vector2(50, 96), 19, Color("7d4632"))
	Stil.schreibe(self, str(lauf.schuld()), Vector2(42, 116), 27, Color("942a24"))
	Stil.zeichne(self, "z_muenze", Vector2(74, 116))
	Stil.absatz(self, "Verkauf, was du hast.", Vector2(10, 140), 80, 8, Color("7d4632"), true)

func _links() -> void:
	var z := lauf.ziel()
	var braun := Color("34101a")
	_portraet(z.kunde, z.name)
	# Was der Ort bezahlt
	var i := 0
	for a: String in z.will:
		var x := 18.0 + i * (64.0 / maxi(1, z.will.size() - 1))
		Stil.zeichne(self, "s_" + a, Vector2(x, 91))
		Stil.schreibe(self, str(lauf.preis(a, z)), Vector2(x, 103), 8, Color("37502f") if lauf.preis(a, z) >= Ladung.wert(a) else Color("942a24"))
		i += 1
	for x in range(10, 90, 3):
		draw_rect(Rect2(x, 109, 2, 1), Color("c98a54"))
	# Auftrag oder Sonderfracht
	if z.has("auftrag") or z.has("boss"):
		var art: String = z.auftrag[0] if z.has("auftrag") else z.boss
		var n: int = int(z.auftrag[1]) if z.has("auftrag") else 1
		var da := 0
		var gut := 0
		if not enden.is_empty():
			var m: Array = enden.map(func(l: Ladung) -> int: return l.zaehle(art))
			da = m.min()
			gut = m.filter(func(q: int) -> bool: return q >= n).size()
		draw_texture(Stil.bild("u_fach"), Vector2(8, 113))
		Stil.zeichne(self, "m_" + art, Vector2(27, 131))
		if z.has("auftrag"):
			Stil.schreibe(self, "%d/%d" % [da, n], Vector2(58, 122), 19, braun)
		if gut > 0:
			Stil.zeichne(self, "u_siegel", Vector2(82, 122), Color.WHITE if gut == enden.size() else Color(1, 1, 1, 0.45))
		Stil.schreibe(self, "+%d" % int(z.auftrag[2] if z.has("auftrag") else z.lohn), Vector2(58, 141), 19, Color("37502f"))
		Stil.zeichne(self, "z_muenze", Vector2(82, 141))
	for x in range(10, 90, 3):
		draw_rect(Rect2(x, 154, 2, 1), Color("c98a54"))
	Stil.schreibe(self, "%d Stunden" % int(z.std), Vector2(50, 158), 8, Color("7d4632"))
	if unterwegs or lauf.ziele.size() < 2:
		return
	for k in lauf.ziele.size():
		var r := ziel_knopf(k)
		var an := k == lauf.wahl
		draw_rect(r, Stil.TINTE)
		draw_rect(r.grow(-1), Stil.GOLD if an else Color("5c3228"))
		draw_texture(Stil.bild("q_" + lauf.ziele[k].kunde), r.position + Vector2(2, 2) + Vector2(1, 1) * 0.5, Color.WHITE if an else Color(0.55, 0.48, 0.55))

func _rechts() -> void:
	var x0 := Stil.b - 88.0
	draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(x0, 3, 85, 100))
	Stil.zeichne(self, "z_muenze", Vector2(x0 + 16, 20))
	Stil.schreibe(self, str(roundi(gold_gezeigt)), Vector2(x0 + 50 + (sin(_t * 50.0) * 2.0 if _nein > 0.0 else 0.0), 20 - roundf(_zuck * 2.0)), 27, Color("cc3f1f") if _nein > 0.0 else Stil.GOLD, true)
	draw_rect(Rect2(x0 + 8, 35, 69, 1), Color("7d4632"))
	if not lauf.zahltag() and not erloes.is_empty():
		var z := lauf.ziel()
		if erloes.size() == 2 and erloes[0] != erloes[1] and z.has("ereignis"):
			for i in 2:
				Stil.zeichne(self, "z_" + z.ereignis[["a", "b"][i]], Vector2(x0 + 13 + i * 38, 47))
				Stil.schreibe(self, "+%d" % erloes[i], Vector2(x0 + 24 + i * 38, 61), 19, Stil.GRUEN)
		else:
			Stil.schreibe(self, "+%d" % int(erloes.min()), Vector2(x0 + 42, 51), 27, Stil.GRUEN, true)
	draw_rect(Rect2(x0 + 8, 70, 69, 1), Color("7d4632"))
	# Weg bis zum Zahltag
	for i in Lauf.FAHRTEN:
		var p := Vector2(x0 + 14 + i * 14, 79)
		var fertig := i < lauf.fahrt
		draw_rect(Rect2(p - Vector2(4, 4), Vector2(9, 9)), Stil.TINTE)
		draw_rect(Rect2(p - Vector2(3, 3), Vector2(7, 7)), Stil.GOLD if fertig else Color("cc3f1f") if i == Lauf.FAHRTEN - 1 else Color("5c3228"))
		if i == lauf.fahrt and sin(_t * 5.0) > 0.0:
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Color("fff2b4"))
	Stil.schreibe(self, str(lauf.schuld()), Vector2(x0 + 71, 79), 8, Color("d98a7c"))
	Stil.schreibe(self, lauf.reg().name, Vector2(x0 + 42, 93), 8, Stil.MATT)
	var y := 106.0
	if unterwegs:
		draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(x0, y, 85, 26))
		var n := maxi(3, haende)
		for i in n:
			Stil.zeichne(self, "z_hand", Vector2(x0 + 42 + (i - (n - 1) / 2.0) * minf(24.0, 66.0 / n), y + 13), Color.WHITE if i < haende else Color(0.28, 0.22, 0.28))
		y += 29
	var i := 0
	for u: String in lauf.umbauten:
		Stil.zeichne(self, "s_" + UMBILD[u], umbau_platz(i))
		i += 1

const UMBILD := {"kupferboden": "roheisen", "glasdach": "glas", "eiskeller": "eiskiste", "rauchfang": "rauch", "sprengmeister": "pulver", "geheimfach": "ofen", "gussform": "stahl", "zunge": "festmahl", "hand": "greifer", "mist": "pilz"}

func umbau_platz(i: int) -> Vector2:
	return Vector2(Stil.b - 14 - i * 18, (106.0 if not unterwegs else 135.0) + 9)

func umbau_bei(p: Vector2) -> String:
	if lauf:
		for i in lauf.umbauten.size():
			if p.distance_to(umbau_platz(i)) < 9:
				return lauf.umbauten.keys()[i]
	return ""

func _theke() -> void:
	var v := roundf(66.0 * ease(_weg, 2.4))
	var y := Stil.h - 60.0 + v
	for x in range(0, Stil.b, 64):
		draw_texture(Stil.bild("u_theke"), Vector2(x, y))
	for i in waren.size():
		var a: String = waren[i][0]
		var r := platz(i)
		var n: int = waren[i][1]
		var h: float = _heb.get(a, 0.0)
		var p := Vector2(r.position.x + floorf((r.size.x - 38) / 2.0), r.position.y + v)
		var kann: bool = lauf.gold >= int(waren[i][2])
		draw_texture(Stil.bild("u_fach_an" if h > 0.5 and n > 0 and kann else "u_fach"), p)
		if a == "ausbau":
			_ausbau_bild(p + Vector2(19, 15 - roundf(h * 2.0)), kann)
		else:
			if n > 0:
				Stil.zeichne(self, "m_" + a, p + Vector2(20, 19), Color(0, 0, 0, 0.5))
			Stil.zeichne(self, "m_" + a, p + Vector2(19, 17 - roundf(h * 3.0)), Color.WHITE if n > 0 and kann else Color(0.55, 0.45, 0.55) if n > 0 else Color(0.20, 0.15, 0.20, 0.55))
			if n > 1:
				draw_rect(Rect2(p + Vector2(1, 1), Vector2(9, 9)), Stil.TINTE)
				Stil.schreibe(self, str(n), p + Vector2(6, 5), 8, Stil.BEIN)
		if n > 0 and int(waren[i][2]) > 0:       # Preisschild
			var t := str(int(waren[i][2]))
			var w := Stil.breite(t, 8) + 6
			draw_rect(Rect2(p + Vector2(37 - w, 28), Vector2(w, 9)), Stil.TINTE)
			draw_rect(Rect2(p + Vector2(38 - w, 29), Vector2(w - 2, 7)), Color("f6dfae") if kann else Color("5e1822"))
			Stil.schreibe(self, t, p + Vector2(38 - w / 2.0, 32), 8, Color("34101a") if kann else Color("e79a94"))

## Größerer Wagen: kleines Raster, neue Felder blinken.
func _ausbau_bild(m: Vector2, kann: bool) -> void:
	var a := lauf.naechster_ausbau()
	var g := 4
	var o := m - Vector2(int(a[0]) * g, int(a[1]) * g) / 2.0
	for y in int(a[1]):
		for x in int(a[0]):
			var alt: bool = x < lauf.ladung.b and y >= int(a[1]) - lauf.ladung.h
			draw_rect(Rect2((o + Vector2(x, y) * g).floor(), Vector2(g - 1, g - 1)), Color("7d4632") if alt else Stil.GOLD if kann and sin(_t * 4.0) > -0.3 else Color("948fa0"))
