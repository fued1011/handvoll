extends RefCounted
## Farben, Schrift und kleine Bausteine für alle Bildschirme.

const INK := Color("14100c")
const PAPER := Color("f3e7cf")
const PAPER_DIM := Color("d9c9a8")
const TABLE := Color("17120e")
const TABLE_LIGHT := Color("2a2119")
const RUST := Color("c4471f")
const OCHRE := Color("e3a531")
const OLIVE := Color("7f8a3a")
const STONE := Color("8b8275")
const BLOOD := Color("a52416")
const ART := {"gefahr": Color("c4471f"), "arbeit": Color("7f8a3a"), "gelegenheit": Color("e3a531"), "bau": Color("8b8275")}
const ART_NAME := {"gefahr": "Gefahr", "arbeit": "Arbeit", "gelegenheit": "Gelegenheit", "bau": "Bau"}

static var _fonts := {}
static var _tex := {}

static func font(weight: int) -> Font:
	if not _fonts.has(weight):
		var fv := FontVariation.new()
		fv.base_font = load("res://fonts/Bitter.ttf")
		fv.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_fonts[weight] = fv
	return _fonts[weight]

static func tex(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = load(path)
	return _tex[path]

static func label(text: String, size: int, color: Color = PAPER, weight: int = 800) -> Label:
	var l := Label.new()
	l.text = text
	var ls := LabelSettings.new()
	ls.font = font(weight)
	ls.font_size = size
	ls.font_color = color
	l.label_settings = ls
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

## Mehrzeiliger Text in fester Breite.
static func text(t: String, size: int, color: Color, weight: int, pos: Vector2, area: Vector2) -> Label:
	var l := label(t, size, color, weight)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = false
	l.label_settings.line_spacing = -2
	l.custom_minimum_size = Vector2(area.x, 0)
	l.position = pos
	l.size = area
	return l

static func box(bg: Color, border: Color = INK, width: int = 5, cut: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(cut)
	sb.corner_detail = 1
	sb.anti_aliasing = true
	return sb

static func panel(bg: Color, border: Color = INK, width: int = 5, cut: int = 12) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", box(bg, border, width, cut))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

## Bildausschnitt, der eine Fläche ganz füllt. bias 0 = oberer Rand, 0.5 = Mitte.
static func crop(path: String, size: Vector2, bias: float = 0.5) -> TextureRect:
	var t := tex(path)
	var ts := t.get_size()
	var want := size.x / size.y
	var region := Rect2(Vector2.ZERO, ts)
	if ts.x / ts.y > want:
		region.size.x = ts.y * want
		region.position.x = (ts.x - region.size.x) * 0.5
	else:
		region.size.y = ts.x / want
		region.position.y = (ts.y - region.size.y) * bias
	var at := AtlasTexture.new()
	at.atlas = t
	at.region = region
	var r := TextureRect.new()
	r.texture = at
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.size = size
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func button(text: String, size: int = 30, bg: Color = RUST, fg: Color = PAPER) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", font(800))
	b.add_theme_font_size_override("font_size", size)
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(st, fg)
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.45))
	b.add_theme_stylebox_override("normal", box(bg, INK, 5, 12))
	b.add_theme_stylebox_override("hover", box(bg.lightened(0.15), PAPER, 5, 12))
	b.add_theme_stylebox_override("pressed", box(bg.darkened(0.2), PAPER, 5, 12))
	b.add_theme_stylebox_override("disabled", box(bg.darkened(0.5), INK, 5, 12))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

## Runde Marke mit Zahl, für Stärke und Reststärke.
static func badge(text: String, bg: Color, size: int = 64, fg: Color = PAPER) -> Panel:
	var p := panel(bg, INK, 5, int(size / 2.0))
	p.get_theme_stylebox("panel").corner_detail = 8
	p.size = Vector2(size, size)
	var l := label(text, int(size * 0.56), fg, 900)
	l.name = "Zahl"
	l.size = Vector2(size, size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p

static func floating(parent: Node, text: String, pos: Vector2, color: Color, size: int = 40, rise: float = 90.0) -> void:
	var l := label(text, size, color, 900)
	l.label_settings.outline_size = 10
	l.label_settings.outline_color = INK
	l.position = pos
	l.z_index = 50
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", pos.y - rise, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.35)
	tw.tween_callback(l.queue_free)
