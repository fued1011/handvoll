extends Control
## Karte einer Lage: gemaltes Bild, Art, Reststärke, Ansage.

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")
const W := 286.0
const H := 404.0

var index := -1
var frame: Panel
var mark: Panel
var art_color: Color

static func make(lage: Dictionary, s: Dictionary) -> Control:
	var c: Control = load("res://ui/lage_card.gd").new()
	c._build(lage, s)
	return c

func _build(lage: Dictionary, s: Dictionary) -> void:
	var d: Dictionary = R.L[lage.k]
	art_color = T.ART[d.art]
	size = Vector2(W, H)
	pivot_offset = size / 2
	frame = T.panel(T.PAPER, T.INK, 6, 14)
	frame.size = size
	add_child(frame)
	var pic := T.crop("res://art/lagen/%s.jpg" % lage.k, Vector2(W - 12, 206), 0.12)
	pic.position = Vector2(6, 6)
	add_child(pic)
	var band := ColorRect.new()
	band.color = art_color
	band.position = Vector2(6, 212); band.size = Vector2(W - 12, 34)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	for y in [209, 246]:
		var ln := ColorRect.new()
		ln.color = T.INK
		ln.position = Vector2(6, y); ln.size = Vector2(W - 12, 4)
		ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(ln)
	var al := T.label(T.ART_NAME[d.art].to_upper(), 19, T.INK, 900)
	al.position = Vector2(16, 215)
	add_child(al)
	if d.art == "gefahr":
		var danger := T.label(_danger_text(lage, s), 19, T.INK, 900)
		danger.position = Vector2(16, 215); danger.size = Vector2(W - 32, 28)
		danger.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(danger)
	var nm := T.label(d.name, 25 if d.name.length() <= 16 else 21, T.INK, 900)
	nm.position = Vector2(16, 254); nm.size = Vector2(W - 32, 34)
	nm.clip_text = true
	add_child(nm)
	add_child(T.text(d.text, 17, T.INK, 500, Vector2(16, 290), Vector2(W - 32, 50)))
	mark = T.badge(str(int(lage.left)), art_color, 84, T.INK)
	mark.position = Vector2(W - 70, -16)
	add_child(mark)
	var x := 14.0
	for pid in lage.get("who", []):
		if pid < s.people.size():
			var h := PersonCard.head(s.people[pid].k, 50)
			h.position = Vector2(x, H - 62)
			add_child(h)
			x += 54

func _danger_text(lage: Dictionary, s: Dictionary) -> String:
	if lage.k == "brand":
		if s.food >= int(R.K.brand_essen):
			return "−%d ESSEN" % int(R.K.brand_essen)
		return "1 WUNDE" if int(lage.absorb) == 0 else "ABGEFANGEN"
	var w: int = max(int(R.L[lage.k].wunden) - int(lage.absorb), 0)
	return "%d WUNDE%s" % [w, "" if w == 1 else "N"]

## Zeigt, auf welchen Wert die Lage fallen würde.
func preview(to: int, from: int) -> void:
	var l: Label = mark.get_node("Zahl")
	if to < 0:
		l.text = str(from)
		l.label_settings.font_size = 47
		frame.add_theme_stylebox_override("panel", T.box(T.PAPER, T.INK, 6, 14))
		scale = Vector2.ONE
	else:
		l.text = "%d›%d" % [from, to] if to > 0 else "%d›✕" % from
		l.label_settings.font_size = 28 if from < 10 else 23
		frame.add_theme_stylebox_override("panel", T.box(T.PAPER, T.PAPER, 6, 14))
		scale = Vector2(1.04, 1.04)

## Zeigt die Lage als erledigt und blendet sie aus.
func stamp() -> void:
	preview(-1, 0)
	var l := T.label("ERLEDIGT", 46, T.PAPER, 900)
	l.label_settings.outline_size = 14
	l.label_settings.outline_color = T.INK
	l.size = Vector2(W, 80)
	l.position = Vector2(0, 70)
	l.pivot_offset = l.size / 2
	l.rotation = -0.12
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	mark.visible = false
	var tw := create_tween()
	tw.tween_interval(0.3)
	tw.tween_property(self, "modulate:a", 0.0, 0.28)

func punch() -> void:
	var tw := create_tween()
	tw.tween_property(mark, "scale", Vector2(1.35, 1.35), 0.08)
	tw.tween_property(mark, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
