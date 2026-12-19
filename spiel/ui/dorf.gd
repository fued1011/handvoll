extends Control
## Das Dorf am linken Rand des Schlachtfelds: Bild, Lebenspunkte groß, Leiste, drohender Schaden.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

const MASS := Vector2(236, 584)

var leben := 30
var leben_max := 30
var geist := 30.0                 # nachlaufende Leiste: zeigt kurz, was gerade verloren ging
var drohung := 0                  # Schaden, der bei "Runde beenden" käme
var zermuerbung := 0               # ab Runde 12: so viel Leben kostet das Rundenende zusätzlich
var vorschau := -1                # >= 0: Leben nach der Handlung unter der Maus
var blitz := 0.0: set = _setze_blitz
var ziel_glanz := 0.0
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
	if drohung > 0 or zermuerbung > 0 or geist > leben or ziel_glanz > 0.0:
		queue_redraw()

func _draw() -> void:
	var voll := Rect2(Vector2.ZERO, MASS)
	var puls := 0.5 + 0.5 * sin(_zeit * 6.0)
	var schatten := Stil.kasten(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 16)
	schatten.shadow_color = Color(0, 0, 0, 0.6)
	schatten.shadow_size = 22
	draw_style_box(schatten, voll.grow(-6))
	var b := Rect2(6, 6, MASS.x - 12, MASS.y - 12)
	Stil.male_ausschnitt(self, Stil.bild("res://art/lagen/wache.jpg"), b, 0.5, Color(0.95, 0.93, 0.9), 0.16)
	for i in 12:                                             # Verlauf nach unten ins Dunkle
		var y := b.end.y - 260.0 + i * 21.7
		draw_rect(Rect2(b.position.x, y, b.size.x, 22.0), Color(0.04, 0.05, 0.07, 0.085 * (i + 1)))
	if blitz > 0.0:
		draw_rect(b, Color(Stil.ROT, 0.7 * blitz))
	var kritisch := leben * 3 <= leben_max
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Stil.TINTE, 7, 16), voll)
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Stil.ROT if kritisch else Stil.BEIN.darkened(0.25), 3, 13), voll.grow(-2))
	if ziel_glanz > 0.0:
		draw_style_box(Stil.kasten(Color(Stil.GOLD, 0.06), Color(Stil.GOLD, 0.5 + 0.4 * puls), 5, 20), voll.grow(8))
	# Leben
	var m := Vector2(MASS.x / 2.0, MASS.y - 104)
	Zeichen.male(self, "herz", m + Vector2(-62, 2), 50, Stil.TINTE)
	Zeichen.male(self, "herz", m + Vector2(-62, 0), 42, Stil.ROT)
	var zeige := leben if vorschau < 0 else vorschau
	Zeichen.schreibe(self, m + Vector2(18, -2), str(zeige), 64, Stil.GOLD if vorschau >= 0 and vorschau != leben else (Stil.ROT.lightened(0.3) if kritisch else Stil.BEIN))
	var leiste := Rect2(24, MASS.y - 56, MASS.x - 48, 20)
	draw_style_box(Stil.kasten(Stil.TINTE, Stil.TINTE, 3, 8), leiste.grow(3))
	var anteil := clampf(float(leben) / maxf(1.0, leben_max), 0.0, 1.0)
	var geist_anteil := clampf(geist / maxf(1.0, leben_max), 0.0, 1.0)
	if geist_anteil > anteil:
		draw_rect(Rect2(leiste.position, Vector2(leiste.size.x * geist_anteil, leiste.size.y)), Stil.BEIN)
	draw_rect(Rect2(leiste.position, Vector2(leiste.size.x * anteil, leiste.size.y)), Stil.ROT)
	draw_rect(Rect2(leiste.position, Vector2(leiste.size.x * anteil, 6)), Stil.ROT.lightened(0.25))
	if zermuerbung > 0:
		var z := Vector2(46, 34)
		draw_style_box(Stil.kasten(Stil.TINTE, Stil.GLUT.lerp(Stil.BEIN, puls * 0.5), 3, 22), Rect2(z + Vector2(-34, -24), Vector2(96, 48)))
		Zeichen.male(self, "uhr", z + Vector2(-12, 0), 26, Stil.GLUT)
		Zeichen.schreibe(self, z + Vector2(30, -1), "−%d" % zermuerbung, 28, Stil.BEIN, 0)
	if drohung > 0:                                           # was bei Rundenende käme: der Teil der Leiste blinkt
		var d := clampf(float(drohung) / maxf(1.0, leben_max), 0.0, anteil)
		draw_rect(Rect2(leiste.position + Vector2(leiste.size.x * (anteil - d), 0), Vector2(leiste.size.x * d, leiste.size.y)), Color(Stil.TINTE, 0.35 + 0.5 * puls))
		var c := Vector2(MASS.x - 30, 34 if zermuerbung == 0 else 90)
		draw_style_box(Stil.kasten(Stil.ROT_TIEF, Stil.ROT.lerp(Stil.BEIN, puls * 0.6), 3, 22), Rect2(c + Vector2(-64, -24), Vector2(104, 48)))
		Zeichen.male(self, "schwert", c + Vector2(-40, 0), 28, Stil.BEIN)
		Zeichen.schreibe(self, c + Vector2(4, -1), "−%d" % drohung, 30, Stil.BEIN, 0)
