class_name Stil
extends RefCounted
## Farben, Schrift, Flächen. Alles Sichtbare holt sich sein Aussehen hier.

const TINTE := Color("130b0f")
const TAFEL := Color("241519")
const PAPIER := Color("f2dcae")
const PAPIER_DUNKEL := Color("caa873")
const BEIN := Color("fbeccb")
const MATT := Color("b79a78")
const GOLD := Color("f3bb52")
const MESSING := Color("e2b25a")
const ROT := Color("e2492f")
const GRUEN := Color("9ccf62")
const BLAU := Color("62b8ee")
const HITZE := Color("ff8126")
const MEDAILLE := [Color("d08a54"), Color("dbe6ee"), Color("ffd257")]
static var _schrift := {}
static var _bild := {}
static var _flaeche := {}
static var _add: CanvasItemMaterial

static func schrift(gewicht := 700) -> Font:
	var n := "titel" if gewicht == 1 else "zahl" if gewicht >= 850 else "text"
	if not _schrift.has(n):
		_schrift[n] = load("res://fonts/%s.woff2" % n)
	return _schrift[n]

static func bild(name: String) -> Texture2D:
	if not _bild.has(name):
		var pfad := "res://bilder/%s.png" % name
		_bild[name] = load(pfad) if ResourceLoader.exists(pfad) else load("res://bilder/%s.jpg" % name)
	return _bild[name]

static func hat(name: String) -> bool:
	return ResourceLoader.exists("res://bilder/%s.png" % name)

## Bild samt Normalen, damit Ofen und Glut es von der Seite beleuchten.
static func koerper(name: String) -> Texture2D:
	var k := name + "#"
	if not _bild.has(k):
		var c := CanvasTexture.new()
		c.diffuse_texture = bild(name + "_k")
		c.normal_texture = bild(name + "_k_n")
		_bild[k] = c
	return _bild[k]

static func additiv() -> CanvasItemMaterial:
	if _add == null:
		_add = CanvasItemMaterial.new()
		_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _add

static func flaeche(name: String, rand: float, farbe := Color.WHITE) -> StyleBoxTexture:
	var k := "%s%s" % [name, farbe]
	if not _flaeche.has(k):
		var s := StyleBoxTexture.new()
		s.texture = bild(name)
		s.set_texture_margin_all(rand)
		s.modulate_color = farbe
		_flaeche[k] = s
	return _flaeche[k]

static func kasten(farbe: Color, rand := TINTE, breite := 4, ecke := 10, _fuss := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = farbe
	s.border_color = rand
	s.set_border_width_all(breite)
	s.set_corner_radius_all(ecke)
	s.anti_aliasing_size = 1.2
	return s

static func breite(t: String, groesse: int, gewicht := 700) -> float:
	return schrift(gewicht).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x

static func schreibe(c: CanvasItem, t: String, mitte: Vector2, groesse: int, farbe := BEIN, gewicht := 700, rand := 0) -> void:
	var f := schrift(gewicht)
	var p := mitte + Vector2(-breite(t, groesse, gewicht) / 2.0, groesse * 0.32)
	if rand > 0:
		c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, rand, TINTE)
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe)

static func zeichne(c: CanvasItem, name: String, mitte: Vector2, groesse: float, farbe := Color.WHITE) -> void:
	var t := bild(name)
	var g := t.get_size()
	g *= groesse / maxf(g.x, g.y)
	c.draw_texture_rect(t, Rect2(mitte - g / 2.0, g), false, farbe)

static func schein(c: CanvasItem, mitte: Vector2, radius: float, farbe: Color) -> void:
	c.draw_texture_rect(bild("f_schein"), Rect2(mitte - Vector2(radius, radius), Vector2(radius, radius) * 2), false, farbe)

static func knopf(t: String, haupt := false) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", schrift(900))
	b.add_theme_font_size_override("font_size", 42 if haupt else 32)
	for z: Array in [["normal", Color.WHITE], ["hover", Color(1.22, 1.18, 1.1)], ["pressed", Color(0.78, 0.74, 0.72)], ["disabled", Color(0.5, 0.46, 0.46)]]:
		var s := StyleBoxTexture.new()
		s.texture = bild("f_knopf" if haupt else "f_knopf2")
		s.texture_margin_left = 40
		s.texture_margin_right = 40
		s.texture_margin_top = 30
		s.texture_margin_bottom = 40
		s.modulate_color = z[1]
		s.content_margin_top = 6 if z[0] == "pressed" else 0
		s.content_margin_bottom = 8 if z[0] != "pressed" else 2
		b.add_theme_stylebox_override(z[0], s)
	for f: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(f, Color("331608") if haupt else BEIN)
	b.add_theme_color_override("font_disabled_color", Color("7d6a5c"))
	return b
