extends RefCounted
## Kopfleiste: Tage, Vorrat, alle Leute, kommende Gefahren.

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")

static func days_to_meal(s: Dictionary) -> int:
	for d in R.K.esstage:
		if int(d) >= s.day:
			return int(d) - s.day
	return -1

static func build(box: Control, s: Dictionary) -> void:
	for c in box.get_children():
		c.queue_free()
	var bg := T.panel(T.TABLE_LIGHT, T.INK, 0, 0)
	bg.size = Vector2(1920, 122)
	box.add_child(bg)
	var edge := ColorRect.new()
	edge.color = T.INK
	edge.position = Vector2(0, 122); edge.size = Vector2(1920, 6)
	box.add_child(edge)
	_days(box, s)
	_food(box, s)
	_roster(box, s)
	_coming(box, s)

static func _days(box: Control, s: Dictionary) -> void:
	var t := T.label("FRÜHLING", 20, T.PAPER_DIM, 900)
	t.position = Vector2(36, 10)
	box.add_child(t)
	for d in range(1, int(R.K.tage) + 1):
		var now: bool = d == s.day
		var p := T.panel(T.OCHRE if now else (T.TABLE if d < s.day else T.PAPER_DIM), T.INK, 4, 8)
		p.position = Vector2(36 + (d - 1) * 58, 40); p.size = Vector2(52, 52)
		box.add_child(p)
		var l := T.label(str(d), 28, T.INK if d >= s.day else T.STONE, 900)
		l.size = p.size
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
		var tag := ""
		if R.K.esstage.has(float(d)):
			tag = "Essen"
		if d == int(R.K.tage):
			tag = "Essen · Hauptmann"
		if tag != "":
			var tl := T.label(tag, 14, T.OCHRE if d >= s.day else T.STONE, 700)
			tl.position = Vector2(36 + (d - 1) * 58 - (62 if d == int(R.K.tage) else 0), 95)
			box.add_child(tl)

static func _food(box: Control, s: Dictionary) -> void:
	var need := R.living(s).size()
	var short: bool = s.food < need
	var b := T.badge(str(int(s.food)), T.OLIVE if not short else T.OCHRE, 78, T.INK)
	b.position = Vector2(430, 22)
	b.name = "Vorrat"
	box.add_child(b)
	var l := T.label("Vorrat", 26, T.PAPER, 900)
	l.position = Vector2(520, 22)
	box.add_child(l)
	var dm := days_to_meal(s)
	var when := "heute Abend" if dm == 0 else ("morgen" if dm == 1 else "in %d Tagen" % dm)
	var urgent: bool = short and dm <= 1
	var sub := T.label("%d Esser · Essen %s" % [need, when], 18, T.RUST.lightened(0.25) if urgent else T.PAPER_DIM, 600)
	sub.position = Vector2(520, 58)
	box.add_child(sub)
	if short:
		var miss := T.label("es fehlen noch %d" % (need - s.food), 18, T.RUST.lightened(0.25) if urgent else T.OCHRE, 800)
		miss.position = Vector2(520, 82)
		box.add_child(miss)

static func _roster(box: Control, s: Dictionary) -> void:
	var x := 800.0
	for id in range(s.people.size()):
		var p: Dictionary = s.people[id]
		var col := T.INK
		var state := "im Stapel"
		if id in s.hand:
			col = T.PAPER; state = "auf der Hand"
		elif id in s.played:
			col = T.OCHRE; state = "heute gespielt"
		elif id == s.master:
			col = T.OCHRE; state = "Meister in der Schmiede"
		var h := PersonCard.head(p.k, 52, col)
		h.position = Vector2(x, 16)
		if not p.alive:
			h.modulate = Color(0.25, 0.22, 0.2)
			state = "tot"
		elif p.w > 0:
			var dot := T.panel(T.BLOOD, T.INK, 3, 9)
			dot.get_theme_stylebox("panel").corner_detail = 6
			dot.position = Vector2(36, -6); dot.size = Vector2(20, 20)
			h.add_child(dot)
			state += ", verwundet"
		h.mouse_filter = Control.MOUSE_FILTER_PASS
		h.tooltip_text = "%s (%s): %s" % [R.M[p.k].name, R.M[p.k].rolle, state]
		box.add_child(h)
		x += 56
	var n := R.playable_count(s)
	var low: bool = n <= int(R.K.min_spielbar)
	var l := T.label("%d spielbar · unter %d ist die Siedlung verloren" % [n, int(R.K.min_spielbar)], 18, T.RUST.lightened(0.25) if low else T.PAPER_DIM, 700)
	l.position = Vector2(800, 82)
	box.add_child(l)
	var piles := T.label("Stapel %d · Ablage %d" % [s.deck.size(), s.discard.size()], 18, T.PAPER_DIM, 600)
	piles.position = Vector2(1240, 82)
	box.add_child(piles)

static func _coming(box: Control, s: Dictionary) -> void:
	var t := T.label("KOMMT", 20, T.PAPER_DIM, 900)
	t.position = Vector2(1440, 10)
	box.add_child(t)
	var x := 1440.0
	var any := false
	for ahead in [1, 2]:
		var d: int = s.day + ahead
		if d > int(R.K.tage):
			break
		any = true
		var k: String = s.plan[d - 1].gefahr
		var pic := T.crop("res://art/lagen/%s.jpg" % k, Vector2(60, 60), 0.15)
		pic.position = Vector2(x, 42)
		box.add_child(pic)
		var fr := T.panel(Color(0, 0, 0, 0), T.RUST, 4, 6)
		fr.position = pic.position; fr.size = pic.size
		box.add_child(fr)
		var when := T.label("Morgen" if ahead == 1 else "Übermorgen", 15, T.PAPER_DIM, 700)
		when.position = Vector2(x + 68, 42)
		box.add_child(when)
		var nm: String = R.L[k].name
		if nm.length() > 12:
			nm = nm.split(" ")[0]
		var l := T.label(nm, 17, T.PAPER, 800)
		l.position = Vector2(x + 68, 60)
		box.add_child(l)
		var st := T.label("Stärke %d" % int(R.L[k].st), 15, T.RUST.lightened(0.3), 800)
		st.position = Vector2(x + 68, 82)
		box.add_child(st)
		x += 216
	if not any:
		var l2 := T.label("Danach ist der\nFrühling geschafft.", 18, T.PAPER, 700)
		l2.position = Vector2(1440, 44)
		box.add_child(l2)
