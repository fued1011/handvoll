extends Control
## Karte eines Menschen: gemaltes Porträt, Stärke, Name, eine Zeile Handlung.

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const W := 212.0
const H := 322.0

var pid := -1
var key := ""
var frame: Panel
var home := Vector2.ZERO
var tags := 0

static func make(key_: String, strength: int, wounded: bool, note: String = "", aus: Array = [], plus: Array = [0, 0], kerben: int = 0) -> Control:
	var c: Control = load("res://ui/person_card.gd").new()
	c._build(key_, wounded, note, aus, plus, kerben)
	c._training(aus)
	return c

## Karte aus dem Spielzustand.
static func of(s: Dictionary, id: int) -> Control:
	var p: Dictionary = s.people[id]
	var c := make(p.k, R.strength(s, id), p.w > 0, "", p.aus, p.get("plus", [0, 0]), int(p.get("kerben", 0)))
	c.pid = id
	return c

## Ausbildungen als Bänder am unteren Rand des Porträts.
func _training(aus: Array) -> void:
	var y := 144.0 - (42.0 if has_node("Wunde") else 0.0)
	for a in aus:
		var l := T.label(str(R.K.ausbildungen[a].name).to_upper(), 15, T.INK, 900)
		var w: float = l.get_minimum_size().x + 18.0
		var p := T.panel(T.OCHRE, T.INK, 3, 4)
		p.position = Vector2(6, y); p.size = Vector2(w, 26)
		l.size = p.size
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
		add_child(p)
		y -= 28.0

func _build(key_: String, wounded: bool, note: String, aus: Array, plus: Array = [0, 0], kerben: int = 0) -> void:
	key = key_
	var m: Dictionary = R.M[key]
	size = Vector2(W, H)
	custom_minimum_size = size
	pivot_offset = size / 2
	frame = T.panel(T.PAPER, T.INK, 6, 14)
	frame.size = size
	add_child(frame)
	var pic := T.crop(T.portrait(key), Vector2(W - 12, 168), 0.06)
	pic.position = Vector2(6, 6)
	add_child(pic)
	var line := ColorRect.new()
	line.color = T.INK
	line.position = Vector2(6, 174); line.size = Vector2(W - 12, 5)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	var nm := T.label(m.name, 25 if str(m.name).length() <= 10 else 21, T.INK, 900)
	nm.position = Vector2(14, 181)
	add_child(nm)
	var rl := T.label(m.rolle, 14, T.INK.lightened(0.25), 600)
	rl.position = Vector2(14, 184); rl.size = Vector2(W - 28, 26)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	add_child(rl)
	add_child(T.text(note if note != "" else m.text, 15, T.INK, 500, Vector2(14, 216), Vector2(W - 28, 96)))
	# Zwei Marken in den Farben der Lagen: rot Kampf (GEFAHR), grün Arbeit (ARBEIT, Bau).
	var vals: Array = R.values_of(key, aus, wounded, plus)
	var out: bool = wounded and key != "yrsa"
	var b := T.badge(str(vals[0]), T.RUST if not out else T.STONE, 54)
	b.position = Vector2(-12, -12)
	b.name = "Marke"
	b.tooltip_text = "Kampf: zählt gegen GEFAHR und Gegner"
	add_child(b)
	var b2 := T.badge(str(vals[1]), T.OLIVE if not out else T.STONE, 54)
	b2.position = Vector2(-12, 40)
	b2.name = "Arbeit"
	b2.tooltip_text = "Arbeit: zählt bei ARBEIT und am Bau"
	add_child(b2)
	# Kerben: eine je erledigter Lage, volle Reihe gibt +1 auf einen Wert.
	var need: int = int(R.K.get("kerben", 3))
	if need <= 6:
		for i in range(need):
			var kb := T.panel(T.OCHRE if i < kerben else Color(0.16, 0.13, 0.11, 0.55), T.INK, 3, 2)
			kb.position = Vector2(-8 + 18 * i, 98); kb.size = Vector2(16, 16)
			kb.tooltip_text = "Kerben: Wer eine Lage erledigt, bekommt eine. %d Kerben sind +1 Kampf oder +1 Arbeit." % need
			add_child(kb)
	if wounded:
		var band := T.panel(T.BLOOD, T.INK, 4, 4)
		band.name = "Wunde"
		band.position = Vector2(6, 132); band.size = Vector2(W - 12, 42)
		add_child(band)
		var wl := T.label("VERWUNDET", 22, T.PAPER, 900)
		wl.size = band.size
		wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		band.add_child(wl)
		if key != "yrsa":
			pic.modulate = Color(0.62, 0.55, 0.5)

## Merker oben rechts, zum Beispiel "×2" oder "gratis".
func add_tag(text: String, color: Color = T.OCHRE) -> void:
	var l := T.label(text, 17, T.INK, 900)
	var w: float = max(l.get_minimum_size().x + 20.0, 54.0)
	var p := T.panel(color, T.INK, 4, 6)
	p.size = Vector2(w, 32)
	p.position = Vector2(W - w + 8, -12 + tags * 36)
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

## Kleiner Kopf für Lagen und die Leiste aller Leute.
static func head(key_: String, px: int, border: Color = T.INK) -> Control:
	var c := Control.new()
	c.size = Vector2(px, px)
	c.custom_minimum_size = c.size
	var pic := T.crop(T.portrait(key_), Vector2(px - 6, px - 6), 0.1)
	pic.position = Vector2(3, 3)
	c.add_child(pic)
	var fr := T.panel(Color(0, 0, 0, 0), border, 4, 6)
	fr.size = c.size
	c.add_child(fr)
	return c
