class_name Stil
extends RefCounted
## Farben, Schrift, Bilder. Gerechnet wird in Einheiten (480x270 oder 640x360), gezeichnet in voller Auflösung: Jede Einheit sind k Bildschirmpunkte.
const TINTE := Color("3b2620")
const FACH := Color("f3e2b6")
const TAFEL := Color("2a171b")
const PAPIER := Color("f7e7c0")
const BEIN := Color("fbf1da")
const MATT := Color("948fa0")
const BRAUN := Color("40221f")
const GOLD := Color("ffd468")
const MESSING := Color("c98a54")
const ROT := Color("cc3f1f")
const GRUEN := Color("96a854")
const BLAU := Color("86a9c9")
const HITZE := Color("ee6b1f")
const MEDAILLE := [Color("c98a54"), Color("bcd7e2"), Color("ffce5c")]
const FONT := {8: ["alegreya-sans-800", 5.8, 9], 19: ["alegreya-800", 8.6, 13], 17: ["alegreya-800", 7.3, 11], 27: ["alegreya-sans-900", 13.0, 20], 21: ["alegreya-800", 11.5, 18], 33: ["alegreya-800", 12.4, 19]}   # Rolle: Schrift, Höhe der Großbuchstaben, Größe
static var k := 4                 # so viele Bildschirmpunkte hat ein Pixel
static var b := 480
static var h := 270
static var _schrift := {}
static var _bild := {}
static var _flaeche := {}
static var _kasten := {}
static var _add: CanvasItemMaterial

static func setze(pixel: int) -> void:
	k = pixel
	b = 1920 / k
	h = 1080 / k
	for f: FontFile in _schrift.values():
		f.oversampling = k

static func schrift(groesse: int) -> Font:
	if not _schrift.has(groesse):
		var f: FontFile = (load("res://px/schrift/%s.ttf" % FONT[groesse][0]) as FontFile).duplicate()
		f.oversampling = k          # so viele Bildschirmpunkte je Einheit, sonst wird die Schrift weich
		f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER
		f.opentype_feature_overrides = {TextServerManager.get_primary_interface().name_to_tag("lnum"): 1}      # gerade Ziffern
		_schrift[groesse] = f
	return _schrift[groesse]

static func punkt(groesse: int) -> int:
	return FONT[groesse][2]

static func bild(name: String) -> Texture2D:
	if not _bild.has(name):
		var n: String = {"s_wasser": "z_naesse", "m_wasser": "z_naesse", "s_rauch": "z_rauch", "m_rauch": "z_rauch", "z_frost": "z_kaelte"}.get(name, name)
		var i: Image = (load("res://px/%s.png" % n) as Texture2D).get_image()
		var teil := 3 if n.begins_with("l_") else 2 if n.begins_with("k_") or n == "raeuber" or n.ends_with("_n") else 4
		var g := i.get_size() / teil
		if not n.begins_with("l_"):
			i.generate_mipmaps()
		var t := ImageTexture.create_from_image(i)
		t.set_size_override(g)
		_bild[name] = t
	return _bild[name]

static func hat(name: String) -> bool:
	return ResourceLoader.exists("res://px/%s.png" % name)

static func koerper(name: String) -> Texture2D:
	return bild(name)

static func licht(grund: float, hoechst := 1.15) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://ui/licht/licht.gdshader")
	m.set_shader_parameter("grund", grund)
	m.set_shader_parameter("hoechst", hoechst)
	return m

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
		f.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		f.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		_flaeche[s] = f
	return _flaeche[s]

static func breite(t: String, groesse: int) -> float:
	return schrift(groesse).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, punkt(groesse)).x

static func schreibe(c: CanvasItem, t: String, mitte: Vector2, groesse := 19, farbe := BEIN, rand := false) -> void:
	schreibe_links(c, t, Vector2(mitte.x - breite(t, groesse) / 2.0, mitte.y), groesse, farbe, rand)

static func schreibe_links(c: CanvasItem, t: String, p: Vector2, groesse := 19, farbe := BEIN, rand := false) -> void:
	var f := schrift(groesse)
	var q := Vector2(p.x, p.y + FONT[groesse][1] / 2.0)
	if rand:
		c.draw_string_outline(f, q + Vector2(0, 0.8), t, HORIZONTAL_ALIGNMENT_LEFT, -1, punkt(groesse), 3 if groesse != 27 else 4, Color(TINTE, 0.92 * farbe.a))
	c.draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, punkt(groesse), farbe)

## In Originalgröße, auf ganze Pixel gerundet.
static func zeichne(c: CanvasItem, name: String, mitte: Vector2, farbe := Color.WHITE) -> void:
	var t := bild(name)
	c.draw_texture(t, mitte - t.get_size() / 2.0, farbe)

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
			var y: float = p.y + i * zeile(groesse)
			if mittig:
				schreibe(c, zeilen[i], Vector2(p.x + weite / 2.0, y), groesse, farbe)
			else:
				schreibe_links(c, zeilen[i], Vector2(p.x, y), groesse, farbe)
	return zeilen.size()

static func zeile(groesse: int) -> float:
	return FONT[groesse][1] + 4.8

## Wie im Buch: Der erste Buchstabe steht groß auf Rautengrund, die ersten zwei Zeilen rücken ein. "sichtbar" lässt den Satz entstehen.
static func initiale(c: CanvasItem, t: String, p: Vector2, weite: float, sichtbar := 999, farbe := TINTE, nur_messen := false) -> int:
	var kopf := t.left(1)
	var x := 24.0
	var zeilen: Array = [""]
	for w in t.substr(1).split(" "):
		var neu: String = w if zeilen[-1] == "" else zeilen[-1] + " " + w
		if breite(neu, 19) > weite - (x if zeilen.size() < 3 else 0.0) and zeilen[-1] != "":
			zeilen.append(w)
		else:
			zeilen[-1] = neu
	if nur_messen:
		return zeilen.size()
	c.draw_texture_rect(bild("u_initiale"), Rect2(p + Vector2(0, -6.5), Vector2(22, 22)), false)
	var f := schrift(33)
	c.draw_string(f, p + Vector2(11 - f.get_string_size(kopf, HORIZONTAL_ALIGNMENT_LEFT, -1, punkt(33)).x / 2.0, 4.5 + FONT[33][1] / 2.0), kopf, HORIZONTAL_ALIGNMENT_LEFT, -1, punkt(33), BEIN)
	var rest := sichtbar
	for i in zeilen.size():
		schreibe_links(c, (zeilen[i] as String).left(maxi(0, rest)), p + Vector2(x if i < 2 else 0.0, i * zeile(19) * 0.92), 19, farbe)
		rest -= zeilen[i].length()
	return zeilen.size()

## Kasten mit runden Ecken, sauber geglättet.
static func kasten(c: CanvasItem, r: Rect2, farbe: Color, rand := Color.TRANSPARENT, dicke := 0.0, rund := 2.0) -> void:
	var s := "%s%s%s%s" % [farbe, rand, dicke, rund]
	if not _kasten.has(s):
		var f := StyleBoxFlat.new()
		f.bg_color = farbe
		f.border_color = rand
		f.set_corner_radius_all(roundi(rund * 4))
		f.set_border_width_all(roundi(dicke * 4))
		f.draw_center = farbe.a > 0.0
		_kasten[s] = f
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(0.25, 0.25))
	c.draw_style_box(_kasten[s], Rect2(r.position * 4.0, r.size * 4.0))
	c.draw_set_transform(Vector2.ZERO)

static func schein(c: CanvasItem, mitte: Vector2, radius: float, farbe: Color) -> void:
	c.draw_texture_rect(bild("schein"), Rect2(mitte - Vector2(radius, radius), Vector2(radius, radius) * 2), false, farbe)

static func knopf(t: String, haupt := false) -> Button:
	var q := Button.new()
	q.text = t
	q.focus_mode = Control.FOCUS_NONE
	q.add_theme_font_override("font", schrift(19))
	q.add_theme_font_size_override("font_size", punkt(19))
	for z: Array in [["normal", Color.WHITE], ["hover", Color(1.18, 1.14, 1.05)], ["pressed", Color(0.76, 0.72, 0.72)], ["disabled", Color(0.5, 0.46, 0.5)]]:
		var s: StyleBoxTexture = flaeche("u_knopf" if haupt else "u_knopf2", 6, z[1]).duplicate()
		s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		s.content_margin_top = 2 if z[0] == "pressed" else 0
		s.content_margin_bottom = 1 if z[0] == "pressed" else 3
		q.add_theme_stylebox_override(z[0], s)
	for f: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		q.add_theme_color_override(f, BEIN)
	q.add_theme_color_override("font_disabled_color", Color("d8c8a4"))
	return q

## Kreis, Bogen und Strich mit scharfer Kante: im Maßstab des Bildschirms gezeichnet, sonst wird der Rand vier Punkte weich.
static func kreis(c: CanvasItem, m: Vector2, r: float, f: Color) -> void:
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(0.25, 0.25))
	c.draw_circle(m * 4.0, r * 4.0, f, true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)

static func bogen(c: CanvasItem, m: Vector2, r: float, von: float, bis: float, f: Color, dick: float) -> void:
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(0.25, 0.25))
	c.draw_arc(m * 4.0, r * 4.0, von, bis, 48, f, dick * 4.0, true)
	c.draw_set_transform(Vector2.ZERO)

static func strich(c: CanvasItem, a: Vector2, z: Vector2, f: Color, dick: float) -> void:
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(0.25, 0.25))
	c.draw_line(a * 4.0, z * 4.0, f, dick * 4.0, true)
	c.draw_set_transform(Vector2.ZERO)

## Güte: kleine geschnittene Sterne nebeneinander.
static func sterne(c: CanvasItem, m: Vector2, n: int, r := 2.6) -> void:
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(0.25, 0.25))
	for i in n:
		var o := (m + Vector2((i - (n - 1) / 2.0) * r * 1.75, 0)) * 4.0
		for lage: Array in [[r + 1.3, TINTE], [r, Color("ffd050")]]:
			var p := PackedVector2Array()
			for k in 10:
				p.append(o + Vector2.from_angle(-PI / 2 + k * PI / 5) * (lage[0] if k % 2 == 0 else lage[0] * 0.48) * 4.0)
			c.draw_colored_polygon(p, lage[1])
	c.draw_set_transform(Vector2.ZERO)

## Text in beliebiger Größe (für Zahlen, die wachsen).
static func gross(c: CanvasItem, t: String, m: Vector2, mal: float, farbe := GOLD, dreh := 0.0) -> void:
	c.draw_set_transform(m, dreh, Vector2(mal, mal))
	schreibe(c, t, Vector2.ZERO, 27, farbe, true)
	c.draw_set_transform(Vector2.ZERO)
