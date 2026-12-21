extends Control
## Das Dorf am linken Rand des Schlachtfelds: Bild, Lebenspunkte groß, Leiste, drohender Schaden.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

const MASS := Vector2(284, 654)
const BILD := Rect2(0, 0, 262, 463)
const TAFEL := Rect2(14, 478, 226, 150)

var leben := 30
var leben_max := 30
var geist := 30.0                 # nachlaufende Leiste: zeigt kurz, was gerade verloren ging
var drohung := 0                  # Schaden, der bei "Runde beenden" käme
var niederlage := false            # "Runde beenden" würde das Dorf jetzt fallen lassen
var zermuerbung := 0               # ab Runde 12: so viel Leben kostet das Rundenende zusätzlich
var vorschau := -1                # >= 0: Leben nach der Handlung unter der Maus
var blitz := 0.0: set = _setze_blitz
var ziel_glanz := 0.0
var ton := Color.WHITE              # Licht der Szene auf dem Dorfbild (Nacht, Schnee, Feuer)
var _zeit := 0.0

func _init() -> void:
	custom_minimum_size = MASS
	size = MASS
	pivot_offset = MASS / 2.0
	tooltip_text = "Dorf|Fällt es auf 0, ist der Lauf verloren."

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func setze(l: int, lmax: int) -> void:
	leben = l
	leben_max = lmax
	geist = float(l)
	queue_redraw()

## Dorf verliert Leben: Leiste fällt sofort, der rote Rest läuft sichtbar nach.
func treffer(neu: int) -> void:
	geist = maxf(geist, float(leben))
	leben = neu
	var t := create_tween()
	t.tween_interval(0.25)
	t.tween_property(self, "geist", float(neu), 0.45)
	queue_redraw()

func heile(neu: int) -> void:
	leben = neu
	geist = float(neu)
	queue_redraw()

func _setze_blitz(v: float) -> void:
	blitz = v
	queue_redraw()

func _process(delta: float) -> void:
	_zeit += delta
	queue_redraw()                                           # die Fackeln flackern immer

func _draw() -> void:
	var puls := 0.5 + 0.5 * sin(_zeit * 6.0)
	var tusche := Stil.TINTE
	# Wachturm und Palisade als Teil der Szene, darunter dunkler Grund
	var tor := Stil.bild("res://art/lagen/tor.jpg")
	var hoehe := tor.get_width() * BILD.size.y / BILD.size.x
	draw_texture_rect_region(tor, BILD, Rect2(0, (tor.get_height() - hoehe) * 0.5, tor.get_width(), hoehe), ton)
	draw_polygon(PackedVector2Array([Vector2(0, BILD.end.y - 60), Vector2(BILD.end.x, BILD.end.y - 60), Vector2(BILD.end.x, MASS.y), Vector2(0, MASS.y)]),
		PackedColorArray([Color(0.05, 0.04, 0.04, 0.0), Color(0.05, 0.04, 0.04, 0.0), Color(0.04, 0.04, 0.05, 0.0), Color(0.04, 0.04, 0.05, 0.0)]))
	var erde := Color("4a2812") * ton
	erde.a = 1.0
	draw_polygon(PackedVector2Array([Vector2(0, BILD.end.y), Vector2(BILD.end.x, BILD.end.y), Vector2(BILD.end.x, MASS.y + 40), Vector2(0, MASS.y + 40)]), PackedColorArray([erde, erde, Color(0.05, 0.045, 0.05), Color(0.05, 0.045, 0.05)]))
	if blitz > 0.0:
		draw_rect(Rect2(0, 0, BILD.end.x, MASS.y), Color(Stil.ROT, 0.6 * blitz))
	# Palisade: eine Reihe angespitzter Pfähle zwischen Dorf und Feld
	var n := int(MASS.y / 44.0) + 1
	for i in n:
		var y := 4.0 + i * 44.0
		var x := 240.0 + 5.0 * sin(i * 1.9)
		var holz := Color("a8621f").lerp(Color("7a4416"), 0.5 + 0.5 * sin(i * 2.7)) * ton
		holz.a = 1.0
		var pfahl := PackedVector2Array([Vector2(x, y + 18), Vector2(x + 20, y - 14), Vector2(x + 40, y + 18), Vector2(x + 40, y + 78), Vector2(x, y + 78)])
		draw_colored_polygon(pfahl, holz)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 26, y - 4), Vector2(x + 40, y + 18), Vector2(x + 40, y + 78), Vector2(x + 26, y + 78)]), Color(tusche, 0.28))
		draw_polyline(PackedVector2Array([Vector2(x, y + 78), Vector2(x, y + 18), Vector2(x + 20, y - 14), Vector2(x + 40, y + 18), Vector2(x + 40, y + 78)]), tusche, 4.0, true)
		draw_line(Vector2(x + 12, y + 24), Vector2(x + 12, y + 40), Color(tusche, 0.45), 2.0)
	for fy: float in [150.0, 400.0]:                          # Fackeln an der Palisade
		var fp := Vector2(286, fy)
		var z := 5.0 * sin(_zeit * 11.0 + fy)
		draw_line(fp + Vector2(-14, 26), fp, tusche, 7.0)
		draw_line(fp + Vector2(-14, 26), fp, Color("7a4416"), 3.0)
		draw_circle(fp + Vector2(0, -14), 46.0 + 5.0 * sin(_zeit * 7.0 + fy), Color(1.0, 0.6, 0.2, 0.09))
		draw_colored_polygon(PackedVector2Array([fp + Vector2(-11, 2), fp + Vector2(-6 + z * 0.4, -16), fp + Vector2(z, -34 - 4.0 * sin(_zeit * 9.0 + fy)), fp + Vector2(7 + z * 0.4, -14), fp + Vector2(11, 2)]), Stil.GLUT)
		draw_colored_polygon(PackedVector2Array([fp + Vector2(-5, 2), fp + Vector2(z * 0.6, -18), fp + Vector2(6, 2)]), Color("ffe27a"))
	if ziel_glanz > 0.0:
		draw_rect(Rect2(240, 0, 44, MASS.y), Color(Stil.GOLD, 0.25 + 0.2 * puls))
	if niederlage:                                            # das Dorf fällt: Turm glüht rot, Schädel groß davor
		draw_rect(Rect2(0, 0, BILD.end.x, BILD.end.y), Color(Stil.ROT, 0.3 + 0.3 * puls))
		draw_circle(Vector2(124, 250), 88.0 + 6.0 * puls, tusche)
		draw_arc(Vector2(124, 250), 88.0 + 6.0 * puls, 0, TAU, 40, Stil.ROT, 6.0, true)
		Zeichen.male(self, "schaedel", Vector2(124, 246), 130, Stil.BEIN.lerp(Stil.ROT, puls * 0.4))
	# Tafel mit den Lebenspunkten
	var kritisch := leben * 3 <= leben_max or niederlage
	var schatten := Stil.kasten(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 14)
	schatten.shadow_color = Color(0, 0, 0, 0.6)
	schatten.shadow_size = 14
	draw_style_box(schatten, TAFEL)
	draw_style_box(Stil.kasten(Color("2a1c12") if not niederlage else Stil.ROT_TIEF.lerp(Color("2a1c12"), puls), tusche, 5, 14), TAFEL)
	if niederlage:
		draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Stil.ROT, 6, 16), TAFEL.grow(4.0 + 4.0 * puls))
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Stil.ROT if kritisch else Color("a8621f"), 2, 10), TAFEL.grow(-5))
	var m := TAFEL.position + Vector2(TAFEL.size.x / 2.0, 56)
	Zeichen.male(self, "herz", m + Vector2(-62, 2), 50, tusche)
	Zeichen.male(self, "herz", m + Vector2(-62, 0), 42, Stil.ROT)
	var zeige := (leben if vorschau < 0 else vorschau) if not niederlage else 0
	Zeichen.schreibe(self, m + Vector2(22, -2), str(zeige), 66, Stil.GOLD if vorschau >= 0 and vorschau != leben else (Stil.ROT.lightened(0.3) if kritisch else Stil.BEIN))
	var leiste := Rect2(TAFEL.position.x + 22, TAFEL.end.y - 42, TAFEL.size.x - 44, 18)
	draw_style_box(Stil.kasten(tusche, tusche, 3, 8), leiste.grow(3))
	var anteil := clampf(float(leben) / maxf(1.0, leben_max), 0.0, 1.0)
	var geist_anteil := clampf(geist / maxf(1.0, leben_max), 0.0, 1.0)
	if geist_anteil > anteil:
		draw_rect(Rect2(leiste.position, Vector2(leiste.size.x * geist_anteil, leiste.size.y)), Stil.BEIN)
	draw_rect(Rect2(leiste.position, Vector2(leiste.size.x * anteil, leiste.size.y)), Stil.ROT)
	draw_rect(Rect2(leiste.position, Vector2(leiste.size.x * anteil, 6)), Stil.ROT.lightened(0.25))
	var marken_y := TAFEL.position.y - 34.0
	if drohung > 0:                                           # was bei Rundenende käme: der Teil der Leiste blinkt
		var d := clampf(float(drohung) / maxf(1.0, leben_max), 0.0, anteil)
		draw_rect(Rect2(leiste.position + Vector2(leiste.size.x * (anteil - d), 0), Vector2(leiste.size.x * d, leiste.size.y)), Color(tusche, 0.35 + 0.5 * puls))
		var c := Vector2(TAFEL.end.x - 46, marken_y)
		draw_style_box(Stil.kasten(Stil.ROT_TIEF, Stil.ROT.lerp(Stil.BEIN, puls * 0.6), 3, 22), Rect2(c + Vector2(-64, -24), Vector2(110, 48)))
		Zeichen.male(self, "schwert", c + Vector2(-40, 0), 28, Stil.BEIN)
		Zeichen.schreibe(self, c + Vector2(8, -1), "−%d" % drohung, 30, Stil.BEIN, 0)
	if zermuerbung > 0:
		var z := Vector2(TAFEL.position.x + 50, marken_y)
		draw_style_box(Stil.kasten(tusche, Stil.GLUT.lerp(Stil.BEIN, puls * 0.5), 3, 22), Rect2(z + Vector2(-36, -24), Vector2(96, 48)))
		Zeichen.male(self, "uhr", z + Vector2(-14, 0), 26, Stil.GLUT)
		Zeichen.schreibe(self, z + Vector2(28, -1), "−%d" % zermuerbung, 28, Stil.BEIN, 0)
