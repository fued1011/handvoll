class_name Stil
extends RefCounted
## Farben, Schrift, Bilder. Gezeichnet wird in echten kleinen Pixeln; vergrößert wird erst ganz am Ende (siehe haupt.gd).
const TINTE := Color("0b0a14")
const TAFEL := Color("2a171b")
const PAPIER := Color("f6dfae")
const BEIN := Color("f6dfae")
const MATT := Color("948fa0")
const BRAUN := Color("40221f")
const GOLD := Color("ffce5c")
const MESSING := Color("c98a54")
const ROT := Color("cc3f1f")
const GRUEN := Color("96a854")
const BLAU := Color("86a9c9")
const HITZE := Color("ee6b1f")
const MEDAILLE := [Color("c98a54"), Color("bcd7e2"), Color("ffce5c")]
const FONT := {8: ["tiny5", 5], 19: ["jersey-10", 10], 27: ["jersey-15", 15], 21: ["jacquard-12", 11], 43: ["jacquard-24", 21]}
static var k := 4                 # so viele Bildschirmpunkte hat ein Pixel
static var b := 480
static var h := 270
static var _schrift := {}
static var _bild := {}
static var _flaeche := {}
static var _add: CanvasItemMaterial

static func setze(pixel: int) -> void:
	k = pixel
	b = 1920 / k
	h = 1080 / k

static func schrift(groesse: int) -> Font:
	if not _schrift.has(groesse):
		var f: FontFile = (load("res://px/schrift/%s.ttf" % FONT[groesse][0]) as FontFile).duplicate()
		f.oversampling = 1.0        # sonst rastert Godot die Schrift nach der Fenstergröße neu, und kleine Bildschirme zeigen Brei
		f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		f.generate_mipmaps = false
		_schrift[groesse] = f
	return _schrift[groesse]

static func bild(name: String) -> Texture2D:
	if not _bild.has(name):
		var n: String = {"s_wasser": "z_naesse", "m_wasser": "z_naesse", "s_rauch": "z_rauch", "m_rauch": "z_rauch", "z_frost": "z_kaelte"}.get(name, name)
		_bild[name] = load("res://px/%s.png" % n)
	return _bild[name]

static func hat(name: String) -> bool:
	return ResourceLoader.exists("res://px/%s.png" % name)

## Bild samt Normalen, damit Ofen und Glut es von der Seite beleuchten.
static func koerper(name: String) -> Texture2D:
	var s := name + "#"
	if not _bild.has(s):
		var c := CanvasTexture.new()
		c.diffuse_texture = bild(name)
		c.normal_texture = bild(name + "_n")
		_bild[s] = c
	return _bild[s]

static func additiv() -> CanvasItemMaterial:
	if _add == null:
		_add = CanvasItemMaterial.new()
		_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _add

static func flaeche(name: String, rand: float, farbe := Color.WHITE) -> StyleBoxTexture:
	var s := "%s%s" % [name, farbe]
	if not _flaeche.has(s):
		var f := StyleBoxTexture.new()
		f.texture = bild(name)
		f.set_texture_margin_all(rand)
		f.modulate_color = farbe
		f.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		f.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		_flaeche[s] = f
	return _flaeche[s]

static func breite(t: String, groesse: int) -> float:
	return schrift(groesse).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x

static func schreibe(c: CanvasItem, t: String, mitte: Vector2, groesse := 19, farbe := BEIN, rand := false) -> void:
	schreibe_links(c, t, Vector2(floorf(mitte.x - breite(t, groesse) / 2.0), mitte.y), groesse, farbe, rand)

static func schreibe_links(c: CanvasItem, t: String, p: Vector2, groesse := 19, farbe := BEIN, rand := false) -> void:
	var f := schrift(groesse)
	var q := Vector2(floorf(p.x), floorf(p.y + FONT[groesse][1] / 2.0))
	if rand:
		for o: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(0, 2), Vector2(1, 2), Vector2(-1, 2)]:
			c.draw_string(f, q + o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, TINTE)
	c.draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe)

## In Originalgröße, auf ganze Pixel gerundet.
static func zeichne(c: CanvasItem, name: String, mitte: Vector2, farbe := Color.WHITE) -> void:
	var t := bild(name)
	c.draw_texture(t, (mitte - t.get_size() / 2.0).floor(), farbe)

## Text mit Umbruch. Gibt die Zahl der Zeilen zurück; "nur_messen" zeichnet nichts.
static func absatz(c: CanvasItem, t: String, p: Vector2, weite: float, groesse := 19, farbe := BEIN, mittig := false, nur_messen := false) -> int:
	var zeilen: Array = [""]
	for w in t.split(" "):
		var neu: String = (zeilen[-1] + " " + w).strip_edges()
		if breite(neu, groesse) > weite and zeilen[-1] != "":
			zeilen.append(w)
		else:
			zeilen[-1] = neu
	if not nur_messen:
		for i in zeilen.size():
			var y: float = p.y + i * (FONT[groesse][1] + 4)
			if mittig:
				schreibe(c, zeilen[i], Vector2(p.x + weite / 2.0, y), groesse, farbe)
			else:
				schreibe_links(c, zeilen[i], Vector2(p.x, y), groesse, farbe)
	return zeilen.size()

static func schein(c: CanvasItem, mitte: Vector2, radius: float, farbe: Color) -> void:
	c.draw_texture_rect(bild("schein"), Rect2(mitte - Vector2(radius, radius), Vector2(radius, radius) * 2), false, farbe)

static func knopf(t: String, haupt := false) -> Button:
	var q := Button.new()
	q.text = t
	q.focus_mode = Control.FOCUS_NONE
	q.add_theme_font_override("font", schrift(19))
	q.add_theme_font_size_override("font_size", 19)
	for z: Array in [["normal", Color.WHITE], ["hover", Color(1.18, 1.14, 1.05)], ["pressed", Color(0.76, 0.72, 0.72)], ["disabled", Color(0.5, 0.46, 0.5)]]:
		var s: StyleBoxTexture = flaeche("u_knopf" if haupt else "u_knopf2", 6, z[1]).duplicate()
		s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		s.content_margin_top = 2 if z[0] == "pressed" else 0
		s.content_margin_bottom = 1 if z[0] == "pressed" else 3
		q.add_theme_stylebox_override(z[0], s)
	for f: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		q.add_theme_color_override(f, Color("34101a") if haupt else BEIN)
	q.add_theme_color_override("font_disabled_color", Color("d6a574"))
	return q
