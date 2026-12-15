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
const NIGHT := Color("0d1320")
const SEASON := [Color(0.24, 0.27, 0.16), Color(0.36, 0.27, 0.12), Color(0.34, 0.15, 0.1), Color(0.1, 0.19, 0.34)]
const SEASON_LIGHT := [Color("a9b85a"), Color("e9b44a"), Color("d9743a"), Color("9ec1dc")]
const TINT := {"seuche": Color(0.72, 1.0, 0.62), "frost": Color(0.62, 0.82, 1.2), "winterheer": Color(0.7, 0.88, 1.25),
	"raubritter": Color(1.15, 0.8, 0.72), "jagd": Color(0.95, 1.05, 0.9), "wanderhaendler": Color(1.08, 1.0, 0.85)}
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


## Bild einer Lage. Fehlt ein eigenes Bild, wird ein vorhandenes eingefärbt.
static func lage_art(k: String, size: Vector2, bias: float = 0.12) -> TextureRect:
	var own := "res://art/lagen/%s.jpg" % k
	if ResourceLoader.exists(own):
		return crop(own, size, bias)
	var R = load("res://core/rules.gd")
	var r := crop("res://art/lagen/%s.jpg" % R.L[k].get("bild", "acker"), size, bias)
	r.modulate = TINT.get(k, Color.WHITE)
	return r

static func portrait(k: String) -> String:
	var R = load("res://core/rules.gd")
	return "res://art/menschen/%s.jpg" % R.M[k].get("bild", k)

static func has_portrait(k: String) -> bool:
	return ResourceLoader.exists(portrait(k))

## Kleine Splitter, die von einem Punkt wegfliegen.
static func burst(parent: Node, pos: Vector2, color: Color, n: int = 10) -> void:
	for i in range(n):
		var c := ColorRect.new()
		c.color = color.lightened(randf_range(0.0, 0.3))
		c.size = Vector2(randf_range(8, 18), randf_range(8, 18))
		c.position = pos
		c.rotation = randf_range(0, TAU)
		c.z_index = 115
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(c)
		var dir := Vector2.from_angle(randf_range(0, TAU)) * randf_range(70, 190)
		var tw := c.create_tween().set_parallel(true)
		tw.tween_property(c, "position", pos + dir + Vector2(0, 60), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(c, "modulate:a", 0.0, 0.55).set_delay(0.15)
		tw.tween_property(c, "rotation", c.rotation + randf_range(-3, 3), 0.55)
		tw.chain().tween_callback(c.queue_free)

## Kurzes Aufblitzen und Wackeln, wenn etwas getroffen wird.
static func hit(c: Control) -> void:
	var base := c.position
	var tw := c.create_tween()
	c.modulate = Color(1.6, 1.5, 1.4)
	tw.tween_property(c, "modulate", Color.WHITE, 0.22)
	var sh := c.create_tween()
	for i in range(4):
		sh.tween_property(c, "position", base + Vector2(randf_range(-7, 7), randf_range(-5, 5)), 0.035)
	sh.tween_property(c, "position", base, 0.035)

## Breites Band quer über den Bildschirm, das kurz stehen bleibt.
static func banner(parent: Control, title: String, sub: String, color: Color, hold: float = 0.9) -> void:
	var band := ColorRect.new()
	band.color = Color(INK, 0.92)
	band.size = Vector2(1920, 190)
	band.position = Vector2(-1920, 420)
	band.z_index = 90
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(band)
	var edge := ColorRect.new()
	edge.color = color
	edge.size = Vector2(1920, 8)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(edge)
	var edge2 := ColorRect.new()
	edge2.color = color
	edge2.size = Vector2(1920, 8); edge2.position = Vector2(0, 182)
	edge2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(edge2)
	var t := label(title, 78, color, 900)
	t.size = Vector2(1920, 110); t.position = Vector2(0, 22)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	band.add_child(t)
	var st := label(sub, 26, PAPER, 600)
	st.size = Vector2(1920, 40); st.position = Vector2(0, 128)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	band.add_child(st)
	var tw := band.create_tween()
	tw.tween_property(band, "position:x", 0.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_interval(hold)
	tw.tween_property(band, "position:x", 1920.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(band.queue_free)


## Entfernt alle Kinder sofort aus dem Baum, damit neue denselben Namen tragen können.
static func clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()

## Wackelt einen Knoten um seine Ruhelage. Stärke in Bildpunkten.
static func shake(c: Control, strength: float, steps: int = 6) -> void:
	if not c.has_meta("ruhe"):
		c.set_meta("ruhe", c.position)
	var base: Vector2 = c.get_meta("ruhe")
	var tw := c.create_tween()
	for i in range(steps):
		var f := 1.0 - float(i) / steps
		tw.tween_property(c, "position", base + Vector2(randf_range(-1, 1), randf_range(-0.7, 0.7)) * strength * f, 0.035)
	tw.tween_property(c, "position", base, 0.035)

## Großes Wort, das aufspringt, kurz steht und verschwindet.
static func callout(parent: Node, text: String, center: Vector2, color: Color, size: int = 64, hold: float = 0.5) -> void:
	var l := label(text, size, color, 900)
	l.label_settings.outline_size = 16
	l.label_settings.outline_color = INK
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(900, size * 1.5)
	l.position = center - l.size / 2
	l.pivot_offset = l.size / 2
	l.rotation = randf_range(-0.07, 0.07)
	l.scale = Vector2(0.2, 0.2)
	l.z_index = 120
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(1.15, 1.15), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector2.ONE, 0.08)
	tw.tween_interval(hold)
	tw.tween_property(l, "modulate:a", 0.0, 0.25)
	tw.parallel().tween_property(l, "position:y", l.position.y - 40, 0.25)
	tw.tween_callback(l.queue_free)

## Farbiger Blitz über den ganzen Bildschirm.
static func flash(parent: Control, color: Color, alpha: float = 0.35, dur: float = 0.3) -> void:
	var r := ColorRect.new()
	r.color = Color(color.r, color.g, color.b, alpha)
	r.size = Vector2(1920, 1080)
	r.z_index = 112
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 0.0, dur)
	tw.tween_callback(r.queue_free)

## Lässt eine Zahl in einem Label von einem Wert zum anderen zählen.
static func count(l: Label, from: int, to: int, dur: float = 0.35) -> void:
	if from == to or not is_instance_valid(l):
		return
	l.text = str(from)
	var tw := l.create_tween()
	tw.tween_method(func(v: float) -> void: l.text = str(int(round(v))), float(from), float(to), dur)

## Erstes Label unterhalb eines Knotens.
static func first_label(n: Node) -> Label:
	for c in n.get_children():
		if c is Label:
			return c
		var deep := first_label(c)
		if deep != null:
			return deep
	return null
