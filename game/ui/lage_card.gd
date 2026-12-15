extends Control
## Karte einer Lage: gemaltes Bild, Art, Reststärke, Ansage.

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")
const W := 286.0
const H := 404.0

var index := -1
var key := ""
var frame: Panel
var mark: Panel
var art_color: Color
var edge: Color

static func make(lage: Dictionary, s: Dictionary) -> Control:
	var c: Control = load("res://ui/lage_card.gd").new()
	c._build(lage, s)
	return c

func _build(lage: Dictionary, s: Dictionary) -> void:
	var d: Dictionary = R.L[lage.k]
	var boss: bool = lage.boss
	key = lage.k
	art_color = T.ART[d.art]
	edge = T.RUST if boss else T.INK
	size = Vector2(W, H)
	pivot_offset = size / 2
	frame = T.panel(T.PAPER, edge, 8 if boss else 6, 14)
	frame.size = size
	add_child(frame)
	var pic := T.lage_art(lage.k, Vector2(W - 12, 206), 0.12)
	pic.position = Vector2(6, 6)
	add_child(pic)
	var band := ColorRect.new()
	band.color = T.INK if boss else art_color
	band.position = Vector2(6, 212); band.size = Vector2(W - 12, 34)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	for y in [209, 246]:
		var ln := ColorRect.new()
		ln.color = T.INK
		ln.position = Vector2(6, y); ln.size = Vector2(W - 12, 4)
		ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(ln)
	var fg := T.PAPER if boss else T.INK
	var al := T.label("GEGNER" if boss else T.ART_NAME[d.art].to_upper(), 19, T.RUST.lightened(0.25) if boss else fg, 900)
	al.position = Vector2(16, 215)
	add_child(al)
	if d.art == "gefahr":
		var danger := T.label(_danger_text(lage, s), 19, fg, 900)
		danger.position = Vector2(16, 215); danger.size = Vector2(W - 32, 28)
		danger.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(danger)
	if d.art == "gelegenheit" or d.art == "bau":
		# Sagt, welcher der zwei Werte hier zählt.
		var which := T.label("HÖHERER WERT" if d.art == "gelegenheit" else "ARBEIT ZÄHLT", 15, fg, 800)
		which.position = Vector2(16, 217); which.size = Vector2(W - 32, 28)
		which.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(which)
	var nm := T.label(d.name, 25 if d.name.length() <= 16 else 21, T.INK, 900)
	nm.position = Vector2(16, 254); nm.size = Vector2(W - 32, 34)
	nm.clip_text = true
	add_child(nm)
	add_child(T.text(_body(lage, s), 17, T.INK, 500, Vector2(16, 290), Vector2(W - 32, 50)))
	mark = T.badge(str(int(lage.left)), T.RUST if boss else art_color, 84, T.PAPER if boss else T.INK)
	mark.position = Vector2(W - 70, -16)
	mark.pivot_offset = Vector2(42, 42)
	add_child(mark)
	var notes := []
	if lage.alt >= 1 and not boss and lage.art != "bau":
		notes.append("liegt seit gestern")
	if lage.ansgar:
		notes.append("morgen früh −2")
	if d.art == "gefahr" and not boss and float(R.season(s).unruhe) > 0:
		notes.append("wächst über Nacht um %d" % int(R.season(s).unruhe))
	if not notes.is_empty():
		var nl := T.label(" · ".join(notes), 14, T.RUST, 800)
		nl.position = Vector2(16, 338); nl.size = Vector2(W - 32, 20)
		add_child(nl)
	var x := 14.0
	for pid in lage.get("who", []):
		if pid < s.people.size() and x < W - 50:
			var h := PersonCard.head(s.people[pid].k, 40)
			h.position = Vector2(x, H - 50)
			add_child(h)
			x += 43

func _body(lage: Dictionary, s: Dictionary) -> String:
	if lage.boss:
		var left: int = int(R.K.tage_je_zeit) - R.day_in(s)
		var when := "Schlägt heute Abend zu." if left == 0 else ("Schlägt morgen Abend zu." if left == 1 else "Schlägt in %d Tagen zu." % left)
		return when + (" Erledigt: Ausbildung." if lage.k != "winterheer" else " Erledigt: Es schlägt nicht zu.")
	return R.L[lage.k].text

func _danger_text(lage: Dictionary, s: Dictionary) -> String:
	if lage.k == "brand":
		if s.food >= int(R.K.brand_essen):
			return "−%d ESSEN" % int(R.K.brand_essen)
		return "1 WUNDE" if int(lage.absorb) == 0 else "ABGEFANGEN"
	var w: int = max(int(lage.wunden) - int(lage.absorb), 0)
	var t := "%d WUNDE%s" % [w, "" if w == 1 else "N"]
	if lage.k == "belagerung":
		t += ", −4"
	return t

## Zeigt, auf welchen Wert die Lage fallen würde.
func preview(to: int, from: int) -> void:
	var l: Label = mark.get_node("Zahl")
	if to < 0:
		l.text = str(from)
		l.label_settings.font_size = 47
		frame.add_theme_stylebox_override("panel", T.box(T.PAPER, edge, 8 if edge == T.RUST else 6, 14))
		scale = Vector2.ONE
	else:
		l.text = "%d›%d" % [from, to] if to > 0 else "%d›✕" % from
		l.label_settings.font_size = 28 if from < 10 else 22
		frame.add_theme_stylebox_override("panel", T.box(T.PAPER, T.PAPER, 8, 14))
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
	l.scale = Vector2(1.8, 1.8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	mark.visible = false
	l.create_tween().tween_property(l, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tw := create_tween()
	tw.tween_interval(0.34)
	tw.tween_property(self, "modulate:a", 0.0, 0.26)

## Zählt die Zahl der Lage vom alten Wert herunter.
func count_from(old: int, now: int) -> void:
	T.count(mark.get_node("Zahl"), old, now, 0.3)

func punch() -> void:
	T.hit(self)
	var tw := create_tween()
	tw.tween_property(mark, "scale", Vector2(1.4, 1.4), 0.07)
	tw.tween_property(mark, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
