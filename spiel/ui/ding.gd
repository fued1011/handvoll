class_name Ding
extends Node2D
## Ein Ding im Wagen oder in der Hand: Bild, Fortschritt, und was bei Ankunft daraus wird.
var art := ""
var d := 0
var zelle := 100.0
var fortschritt: Array = []      # [[kraft, jetzt, noetig]]
var schicksal := ""              # Art bei Ankunft; "weg" = verloren; "" = nichts anzeigen
var blass := false
var gehalten := false
var _t := randf() * 9.0

static func neu(art_: String, d_: int, zelle_: float) -> Ding:
	var n := Ding.new()
	n.art = art_
	n.d = d_
	n.zelle = zelle_
	return n

func groesse() -> Vector2:
	return Vector2(Ladung.form(art, d)) * zelle

func _process(dt: float) -> void:
	_t += dt
	if ["glut", "brand", "becken", "ofen", "rauch", "wasser"].has(art):
		queue_redraw()

func _draw() -> void:
	var g := groesse()
	var m := g / 2.0
	var f := Vector2(Ladung.form(art, 0)) * zelle
	var farbe := Color(1, 1, 1, 0.45 if blass else 1.0)
	if art == "ofen" or art == "becken" or art == "brand" or art == "glut":
		var p := 0.10 + 0.05 * sin(_t * 7.0)
		draw_circle(m, g.x * 0.62, Color(1, 0.5, 0.1, p * farbe.a))
	var rand := zelle * (0.03 if art == "ofen" or art == "wasser" else 0.07)
	var wiege := 0.0
	if art == "rauch":
		wiege = sin(_t * 1.7) * 0.06
	draw_set_transform(m + Vector2(0, sin(_t * 2.0) * 3.0 if art == "rauch" else 0.0), d * PI / 2.0 + wiege, Vector2.ONE)
	if gehalten:
		draw_texture_rect(Stil.bild(art), Rect2(-f / 2.0 + Vector2(rand, rand) + Vector2(8, 14), f - Vector2(rand, rand) * 2), false, Color(0, 0, 0, 0.3))
	draw_texture_rect(Stil.bild(art), Rect2(-f / 2.0 + Vector2(rand, rand), f - Vector2(rand, rand) * 2), false, farbe)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	var y := zelle * 0.13
	for q: Array in fortschritt:
		for i in int(q[2]):
			var c := Vector2(zelle * 0.13 + i * zelle * 0.17, y)
			draw_circle(c, zelle * 0.085, Stil.TINTE)
			draw_circle(c, zelle * 0.055, (Stil.HITZE if q[0] == "hitze" else Stil.BLAU if q[0] == "naesse" else Stil.MATT) if i < q[1] else Color("5a5048"))
		y += zelle * 0.18
	if schicksal != "" and not gehalten:
		var c := g - Vector2(zelle, zelle) * 0.2
		draw_circle(c, zelle * 0.215, Stil.TINTE)
		draw_circle(c, zelle * 0.18, Color("e79a86") if schicksal == "weg" or (Ladung.wert(art) >= 4 and Ladung.wert(schicksal) < Ladung.wert(art)) else Color("d9efb8") if Ladung.wert(schicksal) > Ladung.wert(art) else Color("b9ad98"))
		if schicksal == "weg":
			var k := zelle * 0.08
			draw_line(c - Vector2(k, k), c + Vector2(k, k), Stil.ROT, 6)
			draw_line(c + Vector2(-k, k), c + Vector2(k, -k), Stil.ROT, 6)
		else:
			Stil.zeichne(self, schicksal, c, zelle * 0.3)
