class_name Ding
extends Node2D
## Ein Ding im Wagen oder in der Hand: Bild mit Körper, Eigenleuchten, Fortschritt, und was bei Ankunft daraus wird.
const GLUEHT := {"ofen": 1.0, "becken": 0.9, "brand": 0.85, "glut": 0.6}
var art := ""
var d := 0
var zelle := 100.0
var fortschritt: Array = []      # [[kraft, jetzt, noetig]]
var schicksal := ""              # Art bei Ankunft; "weg" = verloren; "" = nichts anzeigen
var blass := false
var gehalten := false
var _t := randf() * 9.0
var _glanz := Node2D.new()
var _marken := Node2D.new()

static func neu(art_: String, d_: int, zelle_: float) -> Ding:
	var n := Ding.new()
	n.art = art_
	n.d = d_
	n.zelle = zelle_
	return n

func _ready() -> void:
	light_mask = 2
	_glanz.material = Stil.additiv()
	_glanz.light_mask = 0
	_marken.light_mask = 0
	_marken.z_index = 1
	_glanz.draw.connect(_male_glanz)
	_marken.draw.connect(_male_marken)
	add_child(_glanz)
	add_child(_marken)

func groesse() -> Vector2:
	return Vector2(Ladung.form(art, d)) * zelle

func flackern() -> float:
	return 0.86 + 0.09 * sin(_t * 9.1) + 0.07 * sin(_t * 14.3 + 1.0) + 0.04 * sin(_t * 27.0)

func _process(dt: float) -> void:
	_t += dt
	if GLUEHT.has(art) or art == "eis" or art == "stahl":
		_glanz.queue_redraw()
	if art == "rauch" or art == "wasser":
		queue_redraw()

func _notification(was: int) -> void:
	if was == NOTIFICATION_DRAW:
		_marken.queue_redraw()
		_glanz.queue_redraw()

## Nur was länglich ist oder eine Richtung hat, wird gedreht gezeichnet. Ein Ofen steht immer aufrecht.
func _dreh() -> float:
	var f := Ladung.form(art, 0)
	return d * PI / 2.0 if f.x != f.y or art == "greifer" else 0.0

func _lage() -> Array:
	var f := Vector2(Ladung.form(art, 0)) * zelle
	var rand := zelle * (0.02 if art == "ofen" or art == "wasser" else 0.055)
	return [f, Rect2(-f / 2.0 + Vector2(rand, rand), f - Vector2(rand, rand) * 2)]

func _draw() -> void:
	var g := groesse()
	var m := g / 2.0
	var l := _lage()
	var farbe := Color(1, 1, 1, 0.35 if blass else 1.0)
	var wiege := sin(_t * 1.7) * 0.06 if art == "rauch" else 0.0
	var heb := sin(_t * 2.0) * 3.0 if art == "rauch" else 0.0
	if not blass and art != "rauch":       # Schlagschatten an der Rückwand
		var s := 1.9 if gehalten else 1.0
		draw_set_transform(m + Vector2(7, 9) * s, _dreh(), Vector2.ONE)
		draw_texture_rect(Stil.bild(art), l[1], false, Color(0, 0, 0, 0.42 / s))
	draw_set_transform(m + Vector2(0, heb), _dreh() + wiege, Vector2(1, 1 + (0.02 * sin(_t * 3.0) if art == "wasser" else 0.0)))
	draw_texture_rect(Stil.koerper(art), l[1], false, farbe * (Color(1.05, 1.05, 1.05) if gehalten else Color(0.80, 0.78, 0.86)))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _male_glanz() -> void:
	if blass:
		return
	var m := groesse() / 2.0
	if GLUEHT.has(art):
		var k: float = GLUEHT[art] * flackern()
		Stil.schein(_glanz, m, groesse().x * (1.15 if art == "ofen" else 1.0), Color(1.0, 0.42, 0.10, 0.55 * k))
		_glanz.draw_set_transform(m, _dreh(), Vector2.ONE)
		_glanz.draw_texture_rect(Stil.bild(art + "_e"), _lage()[1], false, Color(1, 0.9, 0.75, 0.75 * k))
		_glanz.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	elif art == "eis":
		Stil.schein(_glanz, m, zelle * 0.72, Color(0.25, 0.6, 1.0, 0.20 + 0.05 * sin(_t * 1.4)))
	elif art == "stahl" or art == "rauchfleisch":
		var w := fmod(_t * 0.5, 1.0)
		if w < 0.25:
			Stil.schein(_glanz, Vector2(zelle * 0.76, zelle * 0.26), zelle * 0.24 * sin(w * 4 * PI), Color(1, 1, 1, 0.9))

func _male_marken() -> void:
	if blass:
		return
	var g := groesse()
	var y := zelle * 0.13
	for q: Array in fortschritt:
		for i in int(q[2]):
			var c := Vector2(zelle * 0.13 + i * zelle * 0.16, y)
			_marken.draw_circle(c, zelle * 0.075, Stil.TINTE)
			_marken.draw_circle(c, zelle * 0.05, (Stil.HITZE if q[0] == "hitze" else Stil.BLAU if q[0] == "naesse" else Stil.MATT) if i < q[1] else Color("4d3c3c"))
		y += zelle * 0.17
	if schicksal == "" or gehalten:
		return
	var c := g - Vector2(zelle, zelle) * 0.19
	var r := zelle * 0.205
	var ring := Stil.ROT if schicksal == "weg" or (Ladung.wert(art) >= 4 and Ladung.wert(schicksal) < Ladung.wert(art)) else Stil.GRUEN if Ladung.wert(schicksal) > Ladung.wert(art) else Color("8d7a6c")
	_marken.draw_circle(c, r, Stil.TINTE)
	_marken.draw_circle(c, r * 0.88, ring)
	_marken.draw_circle(c, r * 0.72, Color("2a191d"))
	if schicksal == "weg":
		var k := zelle * 0.07
		_marken.draw_line(c - Vector2(k, k), c + Vector2(k, k), Stil.ROT, 6, true)
		_marken.draw_line(c + Vector2(-k, k), c + Vector2(k, -k), Stil.ROT, 6, true)
	else:
		Stil.zeichne(_marken, schicksal, c, zelle * 0.275)
