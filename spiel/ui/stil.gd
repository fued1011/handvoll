extends RefCounted
## Farben, Schrift, Rahmen und der Hinweis beim Darüberfahren. Alle Bildschirme nehmen ihr Aussehen von hier.

const NACHT := Color("0c1016")
const GRUND := Color("141a22")
const TAFEL := Color("1c232d")
const TAFEL_HELL := Color("2a3441")
const KANTE := Color("3b4757")
const BEIN := Color("efe6d2")
const BEIN_MATT := Color("a9a493")
const GOLD := Color("f0b545")
const GOLD_TIEF := Color("9a6a1c")
const ROT := Color("e2492f")
const ROT_TIEF := Color("7a1f14")
const GRUEN := Color("7cc46a")
const STAHL := Color("7fb6e0")
const GIFT := Color("a3d04a")
const GLUT := Color("ff8a2a")
const TINTE := Color("0a0c10")
const FAMILIE := {"jaeger": Color("6fae58"), "schmiede": Color("d98a3a"), "bauern": Color("d9b84a"), "raufbolde": Color("d0503c")}
const SELTEN := {"start": Color("6b7684"), "gewoehnlich": Color("b9b29c"), "selten": Color("5fa8e6"), "anfuehrer": Color("f0b545")}

static var _schrift := {}
static var _bild := {}
static var _weich := {}
static var _thema: Theme = null

static func schrift(gewicht: int = 700) -> Font:
	if not _schrift.has(gewicht):
		var fv := FontVariation.new()
		fv.base_font = load("res://fonts/Bitter.ttf")
		fv.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): gewicht}
		_schrift[gewicht] = fv
	return _schrift[gewicht]

static func bild(pfad: String) -> Texture2D:
	if pfad == "" or not ResourceLoader.exists(pfad):
		return null
	if not _bild.has(pfad):
		_bild[pfad] = load(pfad)
	return _bild[pfad]

## Stark verkleinerte Fassung eines Bildes: gestreckt gezeichnet wirkt sie wie ein weicher, unscharfer Hintergrund.
static func weich(pfad: String) -> Texture2D:
	if not _weich.has(pfad):
		var t := bild(pfad)
		if t == null:
			return null
		var im := t.get_image()
		if im.is_compressed():
			im.decompress()
		var h := im.get_height() / float(im.get_width())
		im.resize(40, int(40.0 * h), Image.INTERPOLATE_LANCZOS)
		im.resize(160, int(160.0 * h), Image.INTERPOLATE_CUBIC)
		im.resize(960, int(960.0 * h), Image.INTERPOLATE_CUBIC)
		_weich[pfad] = ImageTexture.create_from_image(im)
	return _weich[pfad]

static func text(t: String, groesse: int, farbe: Color = BEIN, gewicht: int = 700) -> Label:
	var l := Label.new()
	l.text = t
	var ls := LabelSettings.new()
	ls.font = schrift(gewicht)
	ls.font_size = groesse
	ls.font_color = farbe
	l.label_settings = ls
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

## Text mit Umriss, für Zahlen über Bildern.
static func zahl(t: String, groesse: int, farbe: Color = BEIN) -> Label:
	var l := text(t, groesse, farbe, 900)
	l.label_settings.outline_size = maxi(4, groesse / 5)
	l.label_settings.outline_color = TINTE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

static func kasten(grund: Color, rand: Color = KANTE, breite: int = 2, rund: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = grund
	sb.border_color = rand
	sb.set_border_width_all(breite)
	sb.set_corner_radius_all(rund)
	sb.anti_aliasing = true
	return sb

static func tafel(grund: Color = TAFEL, rand: Color = KANTE, breite: int = 2, rund: int = 10) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", kasten(grund, rand, breite, rund))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

## Knopf im Stil der Karten: flache Farbe, dicke Tuschekontur, unten eine dunkle Kante wie ein Holzklotz, der sich beim Drücken senkt.
## stark = die eine Haupthandlung des Bildschirms.
static func knopf(t: String, stark: bool = false, groesse: int = 26) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", schrift(900))
	b.add_theme_font_size_override("font_size", groesse)
	var grund := GOLD if stark else Color("3a4656")
	var schriftfarbe := TINTE if stark else BEIN
	for z in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = grund
		sb.border_color = TINTE
		sb.set_border_width_all(4)
		sb.border_width_bottom = 10
		sb.set_corner_radius_all(9)
		sb.anti_aliasing = true
		sb.content_margin_left = 28
		sb.content_margin_right = 28
		sb.content_margin_top = 10
		sb.content_margin_bottom = 18
		sb.shadow_color = Color(0, 0, 0, 0.45)
		sb.shadow_size = 8
		sb.shadow_offset = Vector2(0, 4)
		if z == "hover":
			sb.bg_color = grund.lightened(0.22)
		elif z == "pressed":
			sb.bg_color = grund.darkened(0.15)
			sb.border_width_bottom = 4
			sb.border_width_top = 10
			sb.content_margin_top = 16
			sb.content_margin_bottom = 12
			sb.shadow_size = 2
		elif z == "disabled":
			sb.bg_color = Color("232b36")
			sb.border_color = Color("10141a")
			sb.shadow_size = 0
		b.add_theme_stylebox_override(z, sb)
	b.add_theme_color_override("font_color", schriftfarbe)
	b.add_theme_color_override("font_hover_color", schriftfarbe)
	b.add_theme_color_override("font_pressed_color", schriftfarbe)
	b.add_theme_color_override("font_disabled_color", KANTE)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			load("res://ui/ton.gd").spiel("pip", 1.4, -18.0))
	return b

## Thema für die ganze Oberfläche: Schrift und der Hinweis beim Darüberfahren.
static func thema() -> Theme:
	if _thema == null:
		_thema = Theme.new()
		_thema.default_font = schrift(600)
		_thema.default_font_size = 20
		var sb := kasten(Color("141a22f8"), TINTE, 4, 10)
		sb.content_margin_left = 16
		sb.content_margin_right = 16
		sb.content_margin_top = 10
		sb.content_margin_bottom = 12
		sb.shadow_color = Color(0, 0, 0, 0.6)
		sb.shadow_size = 10
		sb.border_width_bottom = 7
		_thema.set_stylebox("panel", "TooltipPanel", sb)
		_thema.set_color("font_color", "TooltipLabel", BEIN)
		_thema.set_font("font", "TooltipLabel", schrift(600))
		_thema.set_font_size("font_size", "TooltipLabel", 19)
		for art in ["VScrollBar", "HScrollBar"]:
			var bahn := kasten(Color(0, 0, 0, 0.45), Color(0, 0, 0, 0), 0, 7)
			bahn.content_margin_left = 7
			bahn.content_margin_right = 7
			bahn.content_margin_top = 7
			bahn.content_margin_bottom = 7
			_thema.set_stylebox("scroll", art, bahn)
			_thema.set_stylebox("grabber", art, kasten(BEIN_MATT, Color(0, 0, 0, 0), 0, 7))
			_thema.set_stylebox("grabber_highlight", art, kasten(BEIN, Color(0, 0, 0, 0), 0, 6))
			_thema.set_stylebox("grabber_pressed", art, kasten(GOLD, Color(0, 0, 0, 0), 0, 6))
	return _thema

## Inhalt eines Hinweises: Zeilen der Form "Schlagwort|Erklärung" (Schlagwort golden) oder einfacher Text.
static func hinweis(t: String) -> Control:
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var breit := 0.0
	for zeile in t.split("\n", false):
		breit = maxf(breit, schrift(900).get_string_size(zeile.replace("|", "  "), HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x)
	rt.custom_minimum_size = Vector2(minf(400.0, breit + 12.0), 0)
	rt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rt.add_theme_font_override("normal_font", schrift(600))
	rt.add_theme_font_override("bold_font", schrift(900))
	rt.add_theme_font_size_override("normal_font_size", 19)
	rt.add_theme_font_size_override("bold_font_size", 19)
	rt.add_theme_color_override("default_color", BEIN)
	var teile: PackedStringArray = []
	for zeile in t.split("\n", false):
		var p := zeile.split("|")
		if p.size() == 2:
			teile.append("[b][color=#f0b545]%s[/color][/b]  %s" % [p[0], p[1]])
		else:
			teile.append(zeile)
	rt.text = "\n".join(teile)
	return rt

## Füllt ein Rechteck mit einem Bildausschnitt (Seitenverhältnis bleibt, Überstand wird abgeschnitten).
static func male_ausschnitt(c: CanvasItem, t: Texture2D, r: Rect2, oben: float = 0.5, ton: Color = Color.WHITE, seite: float = 0.5) -> void:
	if t == null:
		return
	var ts := t.get_size()
	var k := maxf(r.size.x / ts.x, r.size.y / ts.y)
	var q := r.size / k
	var src := Rect2(Vector2((ts.x - q.x) * seite, (ts.y - q.y) * oben), q)
	c.draw_texture_rect_region(t, r, src, ton)

## Rundes Bild (Porträt im Kreis) ohne überstehende Ecken.
static func male_rund(c: CanvasItem, t: Texture2D, m: Vector2, r: float, oben: float = 0.1, ton: Color = Color.WHITE) -> void:
	if t == null:
		return
	var ts := t.get_size()
	var seite := minf(ts.x, ts.y)
	var ecke := Vector2((ts.x - seite) * 0.5, (ts.y - seite) * oben)
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 40:
		var w := TAU * i / 40.0
		var e := Vector2(cos(w), sin(w))
		pts.append(m + e * r)
		uvs.append((ecke + (e * 0.5 + Vector2(0.5, 0.5)) * seite) / ts)
	c.draw_colored_polygon(pts, ton, uvs, t)

## Holzbrett mit Tuschekontur (Regal, Tisch).
static func male_brett(c: CanvasItem, r: Rect2) -> void:
	c.draw_rect(Rect2(r.position + Vector2(0, 10), r.size), Color(0, 0, 0, 0.45))
	c.draw_rect(r, Color("7a4a1e"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.35)), Color("9a6226"))
	var x := r.position.x + 70.0
	while x < r.end.x - 40.0:
		c.draw_line(Vector2(x, r.position.y + r.size.y * 0.55), Vector2(x + 90.0, r.position.y + r.size.y * 0.55), Color(TINTE, 0.35), 2.0)
		x += 210.0
	c.draw_rect(r, TINTE, false, 4.0)
