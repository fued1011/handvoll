class_name Ware
## Zeichnet Waren und Geräte in ihrem wahren Umriss. Ein Feld sind 32/3 Einheiten.
const Z := 32.0 / 3.0

static func groesse(a: String, d := 0) -> Vector2:
	return Vector2(Raster.mass(a, d)) * Z

static func male(c: CanvasItem, a: String, ecke: Vector2, d := 0, farbe := Color.WHITE, schatten := true, mal := 1.0, flach := false) -> void:
	var g := Vector2(Raster.mass(a)) * Z
	var m := ecke + groesse(a, d) / 2.0
	var w := d * PI / 2.0 if Raster.dreht(a) else 0.0
	var t := Stil.bild("d_" + a) if flach else Stil.koerper("i_" + a)
	c.draw_set_transform(m, w, Vector2.ONE * mal)
	c.draw_texture_rect(t, Rect2(-g / 2.0, g), false, farbe)
	c.draw_set_transform(Vector2.ZERO)

## In einen Kasten eingepasst, Langes liegt schräg.
static func klein(c: CanvasItem, a: String, m: Vector2, platz: Vector2, farbe := Color.WHITE) -> void:
	var g := Vector2(Raster.mass(a))
	var w := 0.0
	if g.y > g.x * 2.0 and platz.x > platz.y * 0.6:
		w = 0.72
	var q := Vector2(absf(cos(w)) * g.x + absf(sin(w)) * g.y, absf(sin(w)) * g.x + absf(cos(w)) * g.y)
	var f := minf(platz.x / q.x, platz.y / q.y)
	f = minf(f, Z * 1.6)
	c.draw_set_transform(m, w)
	c.draw_texture_rect(Stil.bild(("j_" if a in ["ofen", "kessel", "werkbank"] else "d_") + a), Rect2(-g * f / 2.0, g * f), false, farbe)
	c.draw_set_transform(Vector2.ZERO)

static func pfeil(c: CanvasItem, p: Vector2, farbe: Color) -> void:
	Stil.strich(c, p, p + Vector2(5, 0), farbe, 1.2)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(4, -2.4), p + Vector2(8, 0), p + Vector2(4, 2.4)]), farbe)

## Zutaten, Gerät, Ergebnis als Bilderzeile. "hat" färbt fehlende Zutaten blass. Gibt die Breite zurück.
static func rezept(c: CanvasItem, r: Array, p: Vector2, k := 13.0, ergebnis := true, geraete: Array = [], farbe := Color("3a2018")) -> float:
	var x := p.x
	for i in r[1].size():
		if i > 0:
			Stil.schreibe(c, "+", Vector2(x + 1.5, p.y), 8, farbe)
			x += 4
		klein(c, r[1][i], Vector2(x + k / 2.0, p.y), Vector2(k, k))
		x += k + 1
	pfeil(c, Vector2(x + 1, p.y), farbe)
	x += 11
	var fehlt := not geraete.is_empty() and not geraete.has(r[0])
	klein(c, r[0], Vector2(x + k * 0.55, p.y), Vector2(k, k) * 1.1, Color(1, 0.45, 0.4) if fehlt else Color.WHITE)
	x += k * 1.1 + 2
	if ergebnis:
		pfeil(c, Vector2(x, p.y), farbe)
		x += 10
		klein(c, Raster.ergebnis(r)[0], Vector2(x + k * 0.6, p.y), Vector2(k, k) * 1.2)
		x += k * 1.2
	return x - p.x

const WUNSCH := {"essen": ["brot", "braten", "suppe", "festmahl"], "eisen": ["axt", "schild", "schwert", "laterne"], "trank": ["met", "heiltrank", "brandflasche", "zaubertrank"], "egal": ["festmahl", "schild", "zaubertrank", "laterne"]}

## Was jemand will: ein bestimmtes Ding, oder reihum Beispiele aus dem, was passt.
static func wunsch(c: CanvasItem, q: Dictionary, m: Vector2, platz: Vector2) -> void:
	if q.art != "":
		klein(c, q.art, m, platz)
		return
	var t := Time.get_ticks_msec() / 1500.0
	var l: Array = WUNSCH[q.klasse]
	var u := fposmod(t, 1.0)
	klein(c, l[int(t) % l.size()], m, platz * (1.0 - 0.25 * smoothstep(0.85, 1.0, u) - 0.25 * smoothstep(0.12, 0.0, u)))

static func wunsch_name(q: Dictionary) -> String:
	return Raster.art(q.art).name if q.art != "" else Raster.spiel().klassen[q.klasse].name
