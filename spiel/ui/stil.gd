class_name Stil
extends RefCounted
## Farben, Schrift, Tafeln. Alles Sichtbare holt sich sein Aussehen hier.

const TINTE := Color("17120e")
const NACHT := Color("1b1a1f")
const TAFEL := Color("2a231d")
const TAFEL_HELL := Color("3b3027")
const PAPIER := Color("efe2c4")
const PAPIER_DUNKEL := Color("d8c49a")
const BEIN := Color("f3ead6")
const MATT := Color("b7a88c")
const GOLD := Color("f0b545")
const ROT := Color("d8482f")
const GRUEN := Color("7fb85a")
const BLAU := Color("4f9fd6")
const HITZE := Color("ff7a1f")
const HIMMEL := {"wiese": [Color("8fc1d4"), Color("f0e2b6")], "wald": [Color("6f9aa3"), Color("d6d9b0")], "pass": [Color("8a9fbd"), Color("e6dcd6")], "wueste": [Color("e0955a"), Color("fbe0a0")]}
const MEDAILLE := [Color("c8834a"), Color("cfd6dc"), Color("f6c445")]
static var _schrift := {}
static var _bild := {}

static func schrift(gewicht := 700) -> Font:
	if not _schrift.has(gewicht):
		var fv := FontVariation.new()
		fv.base_font = load("res://fonts/Bitter.ttf")
		fv.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): gewicht}
		_schrift[gewicht] = fv
	return _schrift[gewicht]

static func bild(name: String) -> Texture2D:
	if not _bild.has(name):
		var pfad := "res://bilder/%s.png" % name
		_bild[name] = load(pfad) if ResourceLoader.exists(pfad) else load("res://bilder/%s.jpg" % name)
	return _bild[name]

static func kasten(farbe: Color, rand := TINTE, breite := 5, ecke := 14, fuss := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = farbe
	s.border_color = rand
	s.set_border_width_all(breite)
	s.border_width_bottom = breite + fuss
	s.set_corner_radius_all(ecke)
	s.anti_aliasing_size = 1.5
	return s

static func schreibe(c: CanvasItem, t: String, mitte: Vector2, groesse: int, farbe := BEIN, gewicht := 700, rand := 0) -> void:
	var f := schrift(gewicht)
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
	var p := mitte + Vector2(-w / 2.0, groesse * 0.35)
	if rand > 0:
		c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, rand, TINTE)
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe)

static func zeichne(c: CanvasItem, name: String, mitte: Vector2, groesse: float, farbe := Color.WHITE) -> void:
	var t := bild(name)
	var g := t.get_size()
	g *= groesse / maxf(g.x, g.y)
	c.draw_texture_rect(t, Rect2(mitte - g / 2.0, g), false, farbe)

static func knopf(t: String, haupt := false) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", schrift(800))
	b.add_theme_font_size_override("font_size", 34 if haupt else 26)
	var g := GOLD if haupt else PAPIER_DUNKEL
	for z: Array in [["normal", g, 7], ["hover", g.lightened(0.18), 7], ["pressed", g.darkened(0.12), 1], ["disabled", Color("6a5f50"), 1]]:
		var s := kasten(z[1], TINTE, 5, 14, z[2])
		s.content_margin_left = 26
		s.content_margin_right = 26
		s.content_margin_top = 10 + (6 if z[2] == 1 else 0)
		s.content_margin_bottom = 12
		b.add_theme_stylebox_override(z[0], s)
	for f: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(f, TINTE)
	b.add_theme_color_override("font_disabled_color", Color("2a231d"))
	return b
