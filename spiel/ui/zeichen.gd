extends Control
## Selbst gezeichnete Zeichen. Als Knoten (Zeichen.neu) oder direkt in ein fremdes _draw (Zeichen.male).

const Stil := preload("res://ui/stil.gd")

var zeichen := ""
var farbe := Stil.BEIN

static func neu(z: String, groesse: float, f: Color = Stil.BEIN) -> Control:
	var k: Control = load("res://ui/zeichen.gd").new()
	k.zeichen = z
	k.farbe = f
	k.custom_minimum_size = Vector2(groesse, groesse)
	k.size = Vector2(groesse, groesse)
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return k

func _draw() -> void:
	male(self, zeichen, size / 2.0, minf(size.x, size.y), farbe)

static func _v(c: CanvasItem, p: Array, f: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(0, p.size(), 2):
		pts.append(Vector2(p[i], p[i + 1]))
	c.draw_colored_polygon(pts, f)

static func _r(c: CanvasItem, x: float, y: float, w: float, h: float, f: Color) -> void:
	c.draw_rect(Rect2(x, y, w, h), f)

## Zeichnet das Zeichen z mit Mittelpunkt m und Kantenlänge g. Unbekannte Namen ergeben einen Punkt.
static func male(c: CanvasItem, z: String, m: Vector2, g: float, f: Color = Stil.BEIN, drehung: float = 0.0) -> void:
	var d := Stil.TINTE
	c.draw_set_transform(m, drehung, Vector2(g * 0.5, g * 0.5))
	match z:
		"schwert", "angriff", "kampf":
			c.draw_set_transform(m, drehung + 0.6, Vector2(g * 0.5, g * 0.5))
			_v(c, [0, -1.05, 0.17, -0.78, 0.17, 0.3, -0.17, 0.3, -0.17, -0.78], f)
			_r(c, -0.5, 0.28, 1.0, 0.18, f)
			_r(c, -0.1, 0.46, 0.2, 0.4, f)
			c.draw_circle(Vector2(0, 0.92), 0.15, f)
		"schild":
			_v(c, [-0.78, -0.82, 0.78, -0.82, 0.78, 0.05, 0.45, 0.65, 0, 0.98, -0.45, 0.65, -0.78, 0.05], f)
		"herz", "leben":
			c.draw_circle(Vector2(-0.43, -0.3), 0.5, f)
			c.draw_circle(Vector2(0.43, -0.3), 0.5, f)
			_v(c, [-0.9, -0.08, 0, -0.3, 0.9, -0.08, 0, 0.98], f)
		"pfeil", "dorf":
			c.draw_set_transform(m, drehung + (PI if z == "dorf" else -0.6), Vector2(g * 0.5, g * 0.5))
			_r(c, -0.75, -0.07, 1.3, 0.14, f)
			_v(c, [0.45, -0.36, 1.0, 0, 0.45, 0.36], f)
			_v(c, [-0.95, -0.3, -0.6, -0.3, -0.45, 0, -0.6, 0.3, -0.95, 0.3, -0.8, 0], f)
		"horn", "rufen":
			_v(c, [-0.95, -0.28, -0.72, -0.5, 0.05, -0.3, 0.5, -0.5, 0.72, -0.95, 1.0, -0.2, 0.9, 0.35, 0.3, 0.62, -0.5, 0.42], f)
			_v(c, [0.55, -0.55, 0.7, -0.7, 0.86, -0.2, 0.8, 0.2, 0.62, 0.3], d)
		"brot", "essen":
			c.draw_set_transform(m, drehung - 0.25, Vector2(g * 0.5, g * 0.33))
			c.draw_circle(Vector2.ZERO, 1.0, f)
			for x: float in [-0.45, 0.0, 0.45]:
				c.draw_line(Vector2(x - 0.12, -0.5), Vector2(x + 0.12, 0.3), d, 0.13)
		"feuer", "brand":
			_v(c, [-0.05, -1, 0.28, -0.5, 0.5, -0.68, 0.78, 0.2, 0.45, 0.88, -0.45, 0.88, -0.78, 0.25, -0.5, -0.32, -0.3, -0.02], f)
			_v(c, [0.02, -0.1, 0.3, 0.4, 0.15, 0.78, -0.2, 0.78, -0.32, 0.4], d)
		"tausch":
			_r(c, -0.6, -0.5, 1.0, 0.16, f)
			_v(c, [0.3, -0.8, 0.9, -0.42, 0.3, -0.04], f)
			_r(c, -0.4, 0.34, 1.0, 0.16, f)
			_v(c, [-0.3, 0.04, -0.9, 0.42, -0.3, 0.8], f)
		"hand", "zurueck":
			_v(c, [-0.5, -0.1, 0.5, -0.1, 0.5, 0.6, 0.2, 0.95, -0.3, 0.95, -0.5, 0.6], f)
			for i in 4:
				_r(c, -0.5 + i * 0.27, -0.9 + absf(i - 1.5) * 0.14, 0.2, 0.9, f)
			_v(c, [-0.5, 0.2, -0.92, -0.15, -0.78, -0.3, -0.5, -0.05], f)
		"blitz", "kraft":
			_v(c, [0.25, -1, -0.6, 0.12, -0.08, 0.12, -0.3, 1, 0.6, -0.22, 0.08, -0.22], f)
		"schaedel", "hart", "tod":
			c.draw_circle(Vector2(0, -0.2), 0.72, f)
			_r(c, -0.42, 0.25, 0.84, 0.6, f)
			c.draw_circle(Vector2(-0.3, -0.15), 0.21, d)
			c.draw_circle(Vector2(0.3, -0.15), 0.21, d)
			_v(c, [0, 0.12, 0.11, 0.36, -0.11, 0.36], d)
			for x: float in [-0.2, 0.0, 0.2]:
				c.draw_line(Vector2(x, 0.56), Vector2(x, 0.86), d, 0.07)
		"hammer", "schmiede":
			c.draw_set_transform(m, drehung + 0.7, Vector2(g * 0.5, g * 0.5))
			_r(c, -0.6, -0.9, 1.2, 0.52, f)
			_r(c, -0.1, -0.4, 0.2, 1.35, f)
		"auge":
			_v(c, [-1, 0, -0.5, -0.5, 0, -0.62, 0.5, -0.5, 1, 0, 0.5, 0.5, 0, 0.62, -0.5, 0.5], f)
			c.draw_circle(Vector2.ZERO, 0.32, d)
		"karte", "stapel", "ziehen":
			c.draw_set_transform(m, drehung - 0.18, Vector2(g * 0.5, g * 0.5))
			_r(c, -0.3, -0.8, 1.0, 1.4, f.darkened(0.4))
			_r(c, -0.6, -0.7, 1.0, 1.4, f)
		"krone", "haupt":
			_v(c, [-0.9, 0.6, -0.9, -0.5, -0.45, 0, 0, -0.8, 0.45, 0, 0.9, -0.5, 0.9, 0.6], f)
			_r(c, -0.9, 0.42, 1.8, 0.14, d)
			_r(c, -0.9, 0.56, 1.8, 0.22, f)
		"rast":
			_v(c, [0, -0.95, 0.9, 0.7, -0.9, 0.7], f)
			_v(c, [0, -0.1, 0.32, 0.7, -0.32, 0.7], d)
		"zuzug", "mensch":
			c.draw_circle(Vector2(0, -0.45), 0.42, f)
			_v(c, [-0.8, 0.9, -0.7, 0.3, -0.3, 0.05, 0.3, 0.05, 0.7, 0.3, 0.8, 0.9], f)
		"haendler", "sack":
			_v(c, [-0.3, -0.9, 0.3, -0.9, 0.18, -0.5, 0.75, 0.2, 0.6, 0.85, -0.6, 0.85, -0.75, 0.2, -0.18, -0.5], f)
			_r(c, -0.3, -0.56, 0.6, 0.12, d)
		"ereignis":
			c.draw_arc(Vector2(0, -0.38), 0.42, -PI * 1.05, PI * 0.42, 14, f, 0.26)
			_r(c, -0.13, 0.0, 0.26, 0.36, f)
			c.draw_circle(Vector2(0, 0.74), 0.19, f)
		"trommel", "trommeln":
			_r(c, -0.7, -0.25, 1.4, 1.0, f)
			c.draw_set_transform(m, drehung, Vector2(g * 0.5, g * 0.16))
			c.draw_circle(Vector2(0, -0.8), 0.7, f.lightened(0.3))
			c.draw_set_transform(m, drehung, Vector2(g * 0.5, g * 0.5))
			c.draw_line(Vector2(-0.9, -0.95), Vector2(-0.2, -0.3), f, 0.12)
			c.draw_line(Vector2(0.9, -0.95), Vector2(0.2, -0.3), f, 0.12)
		"staerken", "hoch":
			_v(c, [0, -0.95, 0.75, -0.1, 0.3, -0.1, 0.3, 0.9, -0.3, 0.9, -0.3, -0.1, -0.75, -0.1], f)
		"heilen", "kreuz":
			_r(c, -0.25, -0.85, 0.5, 1.7, f)
			_r(c, -0.85, -0.25, 1.7, 0.5, f)
		"flaeche", "klauen":
			for x: float in [-0.55, 0.0, 0.55]:
				_v(c, [x + 0.3, -0.95, x + 0.42, -0.85, x - 0.2, 0.95, x - 0.36, 0.8], f)
		"stehlen":
			_v(c, [-0.3, -0.9, 0.3, -0.9, 0.18, -0.5, 0.75, 0.2, 0.6, 0.85, -0.6, 0.85, -0.75, 0.2, -0.18, -0.5], f)
			c.draw_line(Vector2(-0.35, 0.05), Vector2(0.35, 0.6), d, 0.14)
			c.draw_line(Vector2(0.35, 0.05), Vector2(-0.35, 0.6), d, 0.14)
		"haus":
			_v(c, [0, -0.95, 0.95, -0.1, 0.7, -0.1, 0.7, 0.85, -0.7, 0.85, -0.7, -0.1, -0.95, -0.1], f)
			_r(c, -0.18, 0.25, 0.36, 0.6, d)
		"wunde", "tropfen":
			_v(c, [0, -0.95, 0.55, 0.1, 0.4, 0.62, 0, 0.9, -0.4, 0.62, -0.55, 0.1], f)
		"gift":
			_v(c, [0, -0.95, 0.55, 0.1, 0.4, 0.62, 0, 0.9, -0.4, 0.62, -0.55, 0.1], f)
			c.draw_circle(Vector2(0, 0.3), 0.2, d)
		"betaeubt", "uhr":
			_v(c, [-0.6, -0.9, 0.6, -0.9, 0.08, 0, 0.6, 0.9, -0.6, 0.9, -0.08, 0], f)
		"wut":
			_v(c, [-0.9, -0.5, -0.1, -0.1, -0.1, 0.25, -0.9, -0.1], f)
			_v(c, [0.9, -0.5, 0.1, -0.1, 0.1, 0.25, 0.9, -0.1], f)
			_r(c, -0.5, 0.55, 1.0, 0.18, f)
		"wolf":
			_v(c, [-0.8, -0.95, -0.42, -0.4, 0, -0.52, 0.42, -0.4, 0.8, -0.95, 0.88, 0.0, 0.42, 0.55, 0.2, 0.95, -0.2, 0.95, -0.42, 0.55, -0.88, 0.0], f)
			_v(c, [-0.55, -0.12, -0.18, 0.05, -0.5, 0.1], d)
			_v(c, [0.55, -0.12, 0.18, 0.05, 0.5, 0.1], d)
			_v(c, [-0.14, 0.62, 0.14, 0.62, 0, 0.86], d)
		"fackel":
			c.draw_set_transform(m + Vector2(0, -g * 0.2), drehung, Vector2(g * 0.3, g * 0.3))
			_v(c, [-0.05, -1, 0.28, -0.5, 0.5, -0.68, 0.78, 0.2, 0.45, 0.88, -0.45, 0.88, -0.78, 0.25, -0.5, -0.32, -0.3, -0.02], f)
			c.draw_set_transform(m, drehung, Vector2(g * 0.5, g * 0.5))
			_v(c, [-0.3, 0.05, 0.3, 0.05, 0.14, 0.98, -0.14, 0.98], f)
			_r(c, -0.34, 0.05, 0.68, 0.14, d)
		"bogen", "fernschuss":
			c.draw_arc(Vector2(0.45, 0), 0.95, PI * 0.62, PI * 1.38, 16, f, 0.2)
			c.draw_line(Vector2(0.45 + 0.95 * cos(PI * 0.62), 0.95 * sin(PI * 0.62)), Vector2(0.45 + 0.95 * cos(PI * 1.38), 0.95 * sin(PI * 1.38)), f, 0.07)
			_r(c, -0.6, -0.06, 1.5, 0.12, f)
			_v(c, [-0.98, 0, -0.55, -0.26, -0.55, 0.26], f)
		"helm":
			_v(c, [-0.78, 0.25, -0.78, -0.2, -0.52, -0.72, 0, -0.95, 0.52, -0.72, 0.78, -0.2, 0.78, 0.25, 0.5, 0.25, 0.5, 0.92, 0.2, 0.92, 0.1, 0.25, -0.1, 0.25, -0.2, 0.92, -0.5, 0.92, -0.5, 0.25], f)
			_r(c, -0.55, -0.16, 1.1, 0.16, d)
		"panzer":
			_v(c, [-0.82, -0.7, -0.3, -0.92, 0, -0.6, 0.3, -0.92, 0.82, -0.7, 0.62, 0.6, 0, 0.96, -0.62, 0.6], f)
			c.draw_line(Vector2(0, -0.5), Vector2(0, 0.8), d, 0.1)
		"wucht":
			_v(c, [-0.98, 0, -0.2, -0.72, -0.2, -0.3, 0.9, -0.3, 0.9, 0.3, -0.2, 0.3, -0.2, 0.72], f)
		"wacht":
			_v(c, [-0.6, 0.92, -0.6, -0.48, -0.86, -0.48, -0.86, -0.92, -0.5, -0.92, -0.5, -0.66, -0.17, -0.66, -0.17, -0.92, 0.17, -0.92, 0.17, -0.66, 0.5, -0.66, 0.5, -0.92, 0.86, -0.92, 0.86, -0.48, 0.6, -0.48, 0.6, 0.92], f)
			_r(c, -0.18, 0.3, 0.36, 0.62, d)
		"dornen":
			for x: float in [-0.6, 0.0, 0.6]:
				_v(c, [x - 0.3, 0.85, x, -0.9 + absf(x) * 0.5, x + 0.3, 0.85], f)
		"doppelschlag":
			for x: float in [-0.35, 0.35]:
				_v(c, [x + 0.42, -0.98, x + 0.52, -0.7, x - 0.28, 0.75, x - 0.5, 0.95, x - 0.44, 0.6], f)
		"standhaft":
			_v(c, [-0.95, 0.82, -0.38, -0.75, 0.05, -0.1, 0.36, -0.52, 0.95, 0.82], f)
		"gehemmt":
			c.draw_arc(Vector2(-0.34, 0), 0.42, 0, TAU, 20, f, 0.22)
			c.draw_arc(Vector2(0.34, 0), 0.42, 0, TAU, 20, f, 0.22)
		"note":
			c.draw_circle(Vector2(-0.3, 0.6), 0.33, f)
			_r(c, -0.05, -0.85, 0.16, 1.5, f)
			_v(c, [0.1, -0.85, 0.75, -0.55, 0.75, -0.1, 0.1, -0.4], f)
		"laut":
			_v(c, [-0.9, -0.3, -0.45, -0.3, 0.05, -0.8, 0.05, 0.8, -0.45, 0.3, -0.9, 0.3], f)
			c.draw_arc(Vector2(0.1, 0), 0.5, -0.9, 0.9, 10, f, 0.16)
			c.draw_arc(Vector2(0.1, 0), 0.85, -0.8, 0.8, 12, f, 0.16)
		"markiert", "jagd":
			c.draw_arc(Vector2.ZERO, 0.7, 0, TAU, 28, f, 0.18)
			for w: float in [0.0, PI * 0.5, PI, PI * 1.5]:
				c.draw_line(Vector2(cos(w), sin(w)) * 0.45, Vector2(cos(w), sin(w)) * 1.0, f, 0.18)
			c.draw_circle(Vector2.ZERO, 0.16, f)
		"geschuetzt", "schuetzt":
			_v(c, [-0.78, -0.82, 0.78, -0.82, 0.78, 0.05, 0.45, 0.65, 0, 0.98, -0.45, 0.65, -0.78, 0.05], f)
			_r(c, -0.12, -0.5, 0.24, 0.9, d)
			_r(c, -0.45, -0.17, 0.9, 0.24, d)
		"brecher":
			_v(c, [-0.98, 0, -0.35, -0.6, -0.35, -0.25, 0.3, -0.25, 0.3, 0.25, -0.35, 0.25, -0.35, 0.6], f)
			_r(c, 0.45, -0.8, 0.2, 1.6, f)
			_r(c, 0.75, -0.8, 0.2, 1.6, f)
		"abtritt":
			_v(c, [-0.95, 0, -0.3, -0.6, -0.3, -0.22, 0.4, -0.22, 0.4, 0.22, -0.3, 0.22, -0.3, 0.6], f)
			_r(c, 0.6, -0.85, 0.22, 1.7, f)
		"haken":
			c.draw_polyline(PackedVector2Array([Vector2(-0.7, 0.05), Vector2(-0.2, 0.6), Vector2(0.75, -0.6)]), f, 0.28)
		"kreuzchen":
			c.draw_line(Vector2(-0.6, -0.6), Vector2(0.6, 0.6), f, 0.26)
			c.draw_line(Vector2(0.6, -0.6), Vector2(-0.6, 0.6), f, 0.26)
		"weiter":
			_v(c, [-0.5, -0.8, 0.6, 0, -0.5, 0.8], f)
		_:
			c.draw_circle(Vector2.ZERO, 0.5, f)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Runde Marke mit Zahl (Angriff, Leben, Kosten, Zähler). Zeichnet in ein fremdes _draw.
static func marke(c: CanvasItem, m: Vector2, radius: float, grund: Color, wert: String, schriftfarbe: Color = Stil.BEIN, rand: Color = Stil.TINTE) -> void:
	c.draw_circle(m + Vector2(0, radius * 0.12), radius + 3.0, Color(0, 0, 0, 0.45))
	c.draw_circle(m, radius + 3.0, rand)
	c.draw_circle(m, radius, grund)
	c.draw_arc(m, radius - 2.5, -PI * 0.95, -PI * 0.25, 12, grund.lightened(0.35), 2.0, true)
	schreibe(c, m, wert, int(radius * 1.25), schriftfarbe)

## Mittig gesetzte Zahl oder kurzes Wort mit dunklem Umriss.
static func schreibe(c: CanvasItem, m: Vector2, t: String, groesse: int, f: Color = Stil.BEIN, umriss: int = -1) -> void:
	var s := Stil.schrift(900)
	var w := s.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse)
	var p := Vector2(m.x - w.x / 2.0, m.y + s.get_ascent(groesse) / 2.0 - s.get_descent(groesse) / 2.0)
	var u := umriss if umriss >= 0 else maxi(3, groesse / 5)
	if u > 0:
		c.draw_string_outline(s, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, u, Stil.TINTE)
	c.draw_string(s, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, f)
