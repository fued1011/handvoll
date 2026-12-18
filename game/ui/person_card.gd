extends Control
## Karte eines Menschen: gemaltes Porträt, Kampf und Arbeit, Name, eine Zeile Fähigkeit.

const T = preload("res://ui/theme.gd")
const W := 212.0
const H := 322.0

var pid := -1
var platz := -1
var frame: Panel
var home := Vector2.ZERO
var tags := 0

static func make(m: Dictionary, wounded: bool = false) -> Control:
	var c: Control = load("res://ui/person_card.gd").new()
	c._build(m, wounded)
	return c

func _build(m: Dictionary, wounded: bool) -> void:
	size = Vector2(W, H)
	custom_minimum_size = size
	pivot_offset = size / 2
	frame = T.panel(T.PAPER, T.INK, 6, 14)
	frame.size = size
	add_child(frame)
	var hoch := 168.0 if m.text != "" else 250.0       # Einfache haben keinen Text: das Bild füllt die Karte
	var pic := T.crop(T.portrait(m.bild), Vector2(W - 12, hoch), 0.06)
	pic.position = Vector2(6, 6)
	add_child(pic)
	var line := ColorRect.new()
	line.color = T.INK
	line.position = Vector2(6, hoch + 6); line.size = Vector2(W - 12, 5)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	var nm := T.label(m.name, 25 if str(m.name).length() <= 10 else 21, T.INK, 900)
	nm.position = Vector2(14, hoch + 13)
	add_child(nm)
	var rl := T.label(m.rolle, 14, T.INK.lightened(0.25), 600)
	rl.position = Vector2(14, hoch + 16); rl.size = Vector2(W - 28, 26)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	add_child(rl)
	if m.text != "":
		add_child(T.text(m.text, 15, T.INK, 500, Vector2(14, 216), Vector2(W - 28, 96)))
	# Zwei Marken in den Farben der Ziele: rot Kampf (GEFAHR), grün Arbeit (VERSORGUNG, ARBEIT).
	var b := T.badge(str(int(m.kampf)), T.RUST if not wounded else T.STONE, 54)
	b.position = Vector2(-12, -12)
	b.tooltip_text = "Kampf: zählt gegen eine GEFAHR"
	add_child(b)
	var b2 := T.badge(str(int(m.arbeit)), T.OLIVE if not wounded else T.STONE, 54)
	b2.position = Vector2(-12, 40)
	b2.tooltip_text = "Arbeit: zählt bei VERSORGUNG und ARBEIT"
	add_child(b2)
	if wounded:
		var band := T.panel(T.BLOOD, T.INK, 4, 4)
		band.position = Vector2(6, hoch - 36); band.size = Vector2(W - 12, 42)
		add_child(band)
		var wl := T.label("VERWUNDET", 22, T.PAPER, 900)
		wl.size = band.size
		wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		band.add_child(wl)
		pic.modulate = Color(0.62, 0.55, 0.5)
	for c in get_children():
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE

## Merker oben rechts, zum Beispiel "×2" oder "gratis".
func add_tag(text: String, color: Color = T.OCHRE) -> void:
	var l := T.label(text, 17, T.INK, 900)
	var w: float = max(l.get_minimum_size().x + 20.0, 54.0)
	var p := T.panel(color, T.INK, 4, 6)
	p.size = Vector2(w, 32)
	p.position = Vector2(W - w + 8, -12 + tags * 36)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tags += 1
	l.size = p.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	add_child(p)

func set_dim(on: bool) -> void:
	modulate = Color(0.55, 0.52, 0.5) if on else Color.WHITE

func set_glow(color: Color, on: bool) -> void:
	frame.add_theme_stylebox_override("panel", T.box(T.PAPER, color if on else T.INK, 6, 14))

## Kleiner Kopf für Ziele und die Leiste aller Leute.
static func head(bild: String, px: int, border: Color = T.INK) -> Control:
	var c := Control.new()
	c.size = Vector2(px, px)
	c.custom_minimum_size = c.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := T.crop(T.portrait(bild), Vector2(px - 6, px - 6), 0.1)
	pic.position = Vector2(3, 3)
	c.add_child(pic)
	var fr := T.panel(Color(0, 0, 0, 0), border, 4, 6)
	fr.size = c.size
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(fr)
	return c
