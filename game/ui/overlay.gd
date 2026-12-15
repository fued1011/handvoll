extends Control
## Auswahl oder Mitteilung über dem Tisch. Meldet die gewählte Nummer.

signal picked(index: int)

const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")

var row: HFlowContainer
var lines_box: VBoxContainer
var buttons: HBoxContainer

static func open(parent: Control, title: String, sub: String, accent: Color = T.OCHRE) -> Control:
	var o: Control = load("res://ui/overlay.gd").new()
	o._build(title, sub, accent)
	parent.add_child(o)
	o.modulate.a = 0.0
	o.create_tween().tween_property(o, "modulate:a", 1.0, 0.18)
	return o

func _build(title: String, sub: String, accent: Color) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2(1920, 1080)
	z_index = 100
	var scrim := ColorRect.new()
	scrim.color = Color(0.05, 0.04, 0.03, 0.97)
	scrim.size = size
	add_child(scrim)
	var tl := T.label(title, 60, accent, 900)
	tl.position = Vector2(0, 110); tl.size = Vector2(1920, 80)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(tl)
	var sl := T.text(sub, 26, T.PAPER, 500, Vector2(260, 196), Vector2(1400, 80))
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(sl)
	row = HFlowContainer.new()
	row.position = Vector2(160, 296); row.size = Vector2(1600, 700)
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 24)
	row.add_theme_constant_override("v_separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	lines_box = VBoxContainer.new()
	lines_box.position = Vector2(460, 290); lines_box.size = Vector2(1000, 340)
	lines_box.alignment = BoxContainer.ALIGNMENT_CENTER
	lines_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines_box.add_theme_constant_override("separation", 10)
	add_child(lines_box)
	buttons = HBoxContainer.new()
	buttons.position = Vector2(0, 880); buttons.size = Vector2(1920, 90)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 30)
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(buttons)

func add_card(card: Control, index: int, caption: String = "", caption_color: Color = T.PAPER) -> void:
	var slot := Control.new()
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shown: Vector2 = card.size * card.scale
	card.pivot_offset = Vector2.ZERO
	slot.custom_minimum_size = shown + Vector2(0, 50)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slot.add_child(card)
	if caption != "":
		var c := T.label(caption, 20, caption_color, 800)
		c.position = Vector2(-20, shown.y + 12); c.size = Vector2(shown.x + 40, 30)
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.add_child(c)
	var base: Vector2 = card.scale
	card.mouse_entered.connect(func(): card.create_tween().tween_property(card, "position:y", -14.0, 0.08))
	card.mouse_exited.connect(func(): card.create_tween().tween_property(card, "position:y", 0.0, 0.08))
	card.scale = base
	card.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			choose(index))
	row.add_child(slot)

## Maßstab, bei dem n Karten nebeneinander passen.
static func fit(n: int) -> float:
	return 1.0 if n <= 6 else 0.86

var _plate: Panel = null
var _text_h := 0.0

## Die Tafel wächst mit ihrem Inhalt, damit nichts unten herausragt.
func _grow(extra: float) -> void:
	_text_h += extra
	if _plate != null:
		_plate.size.y = max(380.0, _text_h + 70.0)
		buttons.position.y = max(700.0, _plate.position.y + _plate.size.y + 36.0)

func add_line(text: String, color: Color = T.PAPER, size_px: int = 30) -> void:
	if lines_box.get_child_count() == 0:
		_plate = T.panel(T.TABLE_LIGHT, T.INK, 6, 16)
		_plate.position = Vector2(400, 270); _plate.size = Vector2(1120, 380)
		buttons.position.y = 700
		add_child(_plate)
		move_child(_plate, 1)
	var rows: int = int(ceil(text.length() * size_px * 0.54 / 1000.0))
	_grow(max(rows, 1) * size_px * 1.32 + 6.0)
	var l := T.text(text, size_px, color, 700, Vector2.ZERO, Vector2(1000, 0))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lines_box.add_child(l)

func add_heads(s: Dictionary) -> void:
	var box := HBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for alive in [true, false]:
		for p in s.people:
			if p.alive != alive:
				continue
			if p.get("fort", false):
				continue
			var slot := Control.new()
			slot.custom_minimum_size = Vector2(58, 58)
			slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var h := PersonCard.head(p.k, 58, T.OLIVE if alive else T.BLOOD)
			if not alive:
				h.modulate = Color(0.45, 0.4, 0.4)
			slot.add_child(h)
			slot.scale = Vector2.ZERO
			slot.pivot_offset = Vector2(29, 29)
			box.add_child(slot)
			var tw := slot.create_tween()
			tw.tween_interval(0.25 + 0.07 * box.get_child_count())
			tw.tween_property(slot, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lines_box.add_child(box)
	_grow(70.0)

func add_button(text: String, index: int, color: Color = T.RUST) -> void:
	var b := T.button(text, 32, color)
	b.custom_minimum_size = Vector2(360, 84)
	b.pressed.connect(func(): choose(index))
	buttons.add_child(b)

func choose(index: int) -> void:
	if is_queued_for_deletion():
		return
	picked.emit(index)
	queue_free()
