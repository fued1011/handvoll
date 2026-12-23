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
var lehre: Lehre
var weg_zu: Array = []          # Rohstoffe für die Ware unter der Maus: leuchten auf der Theke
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
	if lauf and not unterwegs and not lauf.zahltag() and lehre.zeigt("ziele"):
		for i in lauf.ziele.size():
			if ziel_knopf(i).has_point(p):
				return i
	return -1

## Gesuchte Ware oder Auftrag unter der Maus.
func will_bei(p: Vector2) -> String:
	if lauf == null or lauf.zahltag():
		return ""
	var z := lauf.ziel()
	if p.y > 81 and p.y < 108 and p.x > 7 and p.x < 93:
		var n: int = maxi(1, z.will.size() - 1)
		return z.will.keys()[clampi(roundi((p.x - 18.0) / (64.0 / n)), 0, z.will.size() - 1)]
	if z.has("auftrag") and Rect2(8, 113, 38, 38).has_point(p):
		return z.auftrag[0]
	return ""

func erklaere(p: Vector2) -> Array:
	if lauf == null:
		return []
	var x0 := Stil.b - 88.0
	if p.x > x0 and p.y < 103:
		if p.y < 35:
			return ["Dein Gold", "Damit kaufst du ein, und am Zahltag geht die Rate davon ab."]
		if p.y < 70 and not lauf.zahltag() and lehre.zeigt("erloes"):
			return ["Erlös", "So viel bringt diese Ladung am Ziel, wenn du jetzt losfährst." + (" Zwei Zahlen: Es hängt davon ab, was unterwegs passiert." if erloes.size() == 2 and erloes[0] != erloes[1] else "")]
		if lehre.zeigt("weg"):
			return ["Zahltag", "Nach vier Fahrten will der Eintreiber %d Gold. Hast du es nicht, ist der Wagen weg." % lauf.schuld()]
	if unterwegs and p.x > x0 and p.y < 134:
		return ["Handgriffe", "So oft darfst du auf dieser Fahrt noch etwas umlegen."]
	if lauf.zahltag() or not lehre.zeigt("links"):
		return []
	var z := lauf.ziel()
	if Rect2(46, 111, 48, 42).has_point(p):
		if z.has("auftrag"):
			return ["Auftrag", "Bring %d Stück mit, dann gibt es %d Gold obendrauf." % [int(z.auftrag[1]), int(z.auftrag[2])]]
		return ["Sonderfracht", "Kommt sie heil an, bekommst du %d Gold." % int(z.get("lohn", 0))]
	if Rect2(5, 40, 90, 40).has_point(p):
		return [z.name, "Hier fährst du hin. Darunter steht, was der Ort sucht und was er dafür zahlt."]
	if Rect2(5, 154, 90, 12).has_point(p):
		return ["Fahrzeit", "So viele Stunden arbeitet deine Ladung unterwegs."]
	return []

func _unten() -> float:
	return 169.0

func _draw() -> void:
	if lauf == null:
		return
	if lauf.zahltag():
		_eintreiber()
	elif lehre.zeigt("links"):
		_links()
	_rechts()
	if _weg < 1.0:
		_theke()

func _portraet(kunde: String, name: String) -> void:
	draw_style_box(Stil.flaeche("u_papier", 10), Rect2(3, 40, 94, _unten() - 40))
	draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(19, 3, 62, 62))
	draw_texture(Stil.bild("p_" + kunde), Vector2(22, 6))
	Stil.schreibe(self, name, Vector2(50, 72), 21, Color("34101a"))

func _strich(y: float) -> void:
	draw_rect(Rect2(12, y, 76, 0.5), Color("a4703c"))
	draw_circle(Vector2(50, y + 0.25), 1.2, Color("a4703c"), true, -1.0, true)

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
	_strich(109)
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
	_strich(154)
	Stil.schreibe(self, "%d Stunden" % int(z.std), Vector2(50, 158), 8, Color("7d4632"))
	if unterwegs or lauf.ziele.size() < 2 or not lehre.zeigt("ziele"):
		return
	for k in lauf.ziele.size():
		var r := ziel_knopf(k)
		var an := k == lauf.wahl
		draw_texture(Stil.bild("q_" + lauf.ziele[k].kunde), r.position + Vector2(2.5, 2.5), Color.WHITE if an else Color(0.58, 0.52, 0.56))
		Stil.kasten(self, r, Color.TRANSPARENT, Color("1a0d0b"), 2.5, 3)
		Stil.kasten(self, r.grow(-0.75), Color.TRANSPARENT, Stil.GOLD if an else Color("7d5230"), 1.25, 2.5)

func _rechts() -> void:
	var x0 := Stil.b - 88.0
	draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(x0, 3, 85, 100))
	Stil.zeichne(self, "z_muenze", Vector2(x0 + 16, 20))
	Stil.schreibe(self, str(roundi(gold_gezeigt)), Vector2(x0 + 50 + (sin(_t * 30.0) * 1.5 if _nein > 0.0 else 0.0), 20 - (_zuck * 2.0)), 27, Color("cc3f1f") if _nein > 0.0 else Stil.GOLD, true)
	draw_rect(Rect2(x0 + 9, 35, 67, 0.5), Color("8a5a30"))
	if not lauf.zahltag() and not erloes.is_empty() and lehre.zeigt("erloes"):
		var z := lauf.ziel()
		if erloes.size() == 2 and erloes[0] != erloes[1] and z.has("ereignis"):
			for i in 2:
				Stil.zeichne(self, "z_" + z.ereignis[["a", "b"][i]], Vector2(x0 + 13 + i * 38, 47))
				Stil.schreibe(self, "+%d" % erloes[i], Vector2(x0 + 24 + i * 38, 61), 19, Stil.GRUEN)
		else:
			Stil.schreibe(self, "+%d" % int(erloes.min()), Vector2(x0 + 42, 51), 27, Stil.GRUEN, true)
	draw_rect(Rect2(x0 + 9, 70, 67, 0.5), Color("8a5a30"))
	# Weg bis zum Zahltag
	for i in Lauf.FAHRTEN if lehre.zeigt("weg") else 0:
		var p := Vector2(x0 + 14 + i * 14, 79)
		var fertig := i < lauf.fahrt
		if i > 0:
			draw_rect(Rect2(p.x - 12, p.y - 0.4, 10, 0.8), Color("8a5a30"))
		draw_circle(p, 4.2, Color("120a08"), true, -1.0, true)
		draw_circle(p, 3.3, Stil.GOLD if fertig else Color("c43c1c") if i == Lauf.FAHRTEN - 1 else Color("54301f"), true, -1.0, true)
		if i == lauf.fahrt:
			draw_arc(p, 4.6, 0, TAU, 32, Color(1, 0.9, 0.6, 0.65 + 0.3 * sin(_t * 2.2)), 0.9, true)
	if lehre.zeigt("weg"):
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
	var v := (66.0 * ease(_weg, 2.4))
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
		draw_texture(Stil.bild("u_fach_an" if (h > 0.5 and n > 0 and kann) or weg_zu.has(a) else "u_fach"), p)
		if a == "ausbau":
			_ausbau_bild(p + Vector2(19, 15 - (h * 2.0)), kann)
		else:
			if n > 0:
				Stil.zeichne(self, "m_" + a, p + Vector2(20, 19), Color(0, 0, 0, 0.5))
			Stil.zeichne(self, "m_" + a, p + Vector2(19, 17 - (h * 3.0)), Color.WHITE if n > 0 and kann else Color(0.55, 0.45, 0.55) if n > 0 else Color(0.20, 0.15, 0.20, 0.55))
			if n > 1:
				Stil.kasten(self, Rect2(p + Vector2(0.5, 0.5), Vector2(10, 9.5)), Color("1a0d0b"), Color("8a5a30"), 0.5, 2)
				Stil.schreibe(self, str(n), p + Vector2(5.5, 5.2), 8, Stil.BEIN)
		if n > 0 and int(waren[i][2]) > 0:       # Preisschild
			var t := str(int(waren[i][2]))
			var w := Stil.breite(t, 8) + 6
			Stil.kasten(self, Rect2(p + Vector2(37.5 - w, 28), Vector2(w, 9.5)), Color("ecd3a0") if kann else Color("5e1822"), Color("2a140c"), 0.5, 1.5)
			Stil.schreibe(self, t, p + Vector2(37.5 - w / 2.0, 32.8), 8, Color("34101a") if kann else Color("e79a94"))

## Größerer Wagen: kleines Raster, neue Felder blinken.
func _ausbau_bild(m: Vector2, kann: bool) -> void:
	var a := lauf.naechster_ausbau()
	var g := 4
	var o := m - Vector2(int(a[0]) * g, int(a[1]) * g) / 2.0
	for y in int(a[1]):
		for x in int(a[0]):
			var alt: bool = x < lauf.ladung.b and y >= int(a[1]) - lauf.ladung.h
			Stil.kasten(self, Rect2(o + Vector2(x, y) * g, Vector2(g - 0.7, g - 0.7)), Color("8a5432") if alt else Stil.GOLD if kann else Color("948fa0"), Color.TRANSPARENT, 0, 0.7)
