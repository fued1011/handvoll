extends RefCounted
## Kopfleiste: Jahreszeit und Tage, Vorrat, alle Leute, was kommt.

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")

static func build(box: Control, s: Dictionary) -> void:
	T.clear(box)
	var zi := R.season_index(s.day)
	var bg := T.panel(T.TABLE_LIGHT, T.INK, 0, 0)
	bg.size = Vector2(1920, 122)
	box.add_child(bg)
	var stripe := ColorRect.new()
	stripe.color = T.SEASON_LIGHT[zi]
	stripe.position = Vector2(0, 122); stripe.size = Vector2(1920, 6)
	box.add_child(stripe)
	_days(box, s, zi)
	_food(box, s)
	_roster(box, s)
	_coming(box, s)

static func _days(box: Control, s: Dictionary, zi: int) -> void:
	var t := T.label(str(R.K.zeiten[zi].name).to_upper(), 24, T.SEASON_LIGHT[zi], 900)
	t.position = Vector2(36, 6)
	box.add_child(t)
	for i in range(R.K.zeiten.size()):
		var pip := T.panel(T.SEASON_LIGHT[i] if i <= zi else T.TABLE, T.INK, 3, 4)
		pip.position = Vector2(250 + i * 30, 14); pip.size = Vector2(24, 18)
		pip.tooltip_text = R.K.zeiten[i].name
		pip.mouse_filter = Control.MOUSE_FILTER_PASS
		box.add_child(pip)
	var per := int(R.K.tage_je_zeit)
	var today := R.day_in(s)
	for d in range(1, per + 1):
		var now: bool = d == today
		var p := T.panel(T.SEASON_LIGHT[zi] if now else (T.TABLE if d < today else T.PAPER_DIM), T.INK, 4, 8)
		p.position = Vector2(36 + (d - 1) * 58, 42); p.size = Vector2(52, 50)
		box.add_child(p)
		var l := T.label(str(d), 28, T.INK if d >= today else T.STONE, 900)
		l.size = p.size
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
		var tag := ""
		if d % int(R.K.esstakt) == 0:
			tag = "Essen"
		if d == int(R.K.boss_ab_tag):
			tag = "Gegner"
		if d == per:
			tag = "Essen · Angriff"
		if tag != "":
			var tl := T.label(tag, 14, T.OCHRE if d >= today else T.STONE, 700)
			tl.position = Vector2(36 + (d - 1) * 58 - (50 if d == per else 0), 95)
			box.add_child(tl)

static func _food(box: Control, s: Dictionary) -> void:
	var need := R.living(s).size()
	var short: bool = s.food < need
	var b := T.badge(str(int(s.food)), T.OLIVE if not short else T.OCHRE, 78, T.INK)
	b.position = Vector2(430, 22)
	b.pivot_offset = Vector2(39, 39)
	b.name = "Vorrat"
	box.add_child(b)
	var l := T.label("Vorrat", 26, T.PAPER, 900)
	l.position = Vector2(520, 20)
	box.add_child(l)
	var dm := R.days_to_meal(s)
	var when := "heute Abend" if dm == 0 else ("morgen" if dm == 1 else "in %d Tagen" % dm)
	var urgent: bool = short and dm <= 1
	var sub := T.label("%d Esser · Essen %s" % [need, when], 18, T.RUST.lightened(0.25) if urgent else T.PAPER_DIM, 600)
	sub.position = Vector2(520, 56)
	box.add_child(sub)
	if short:
		var miss := T.label("es fehlen noch %d" % (need - s.food), 18, T.RUST.lightened(0.25) if urgent else T.OCHRE, 800)
		miss.position = Vector2(520, 80)
		box.add_child(miss)

static func _roster(box: Control, s: Dictionary) -> void:
	var shown := []
	for id in range(s.people.size()):
		if s.people[id].alive:
			shown.append(id)
	var px := 52 if shown.size() <= 10 else (44 if shown.size() <= 13 else 38)
	var x := 790.0
	for id in shown:
		var p: Dictionary = s.people[id]
		var col := T.INK
		var state := "im Stapel"
		if id in s.hand:
			col = T.PAPER; state = "auf der Hand"
		elif id in s.played:
			col = T.OCHRE; state = "heute gespielt"
		elif id in s.discard:
			state = "auf der Ablage"
		if R.is_master(s, id):
			col = T.OCHRE; state = "Meister einer Werkstatt"
		var h := PersonCard.head(p.k, px, col)
		h.position = Vector2(x, 14)
		if R.is_master(s, id):
			h.modulate = Color(1.0, 0.9, 0.6)
		if p.w > 0:
			var dot := T.panel(T.BLOOD, T.INK, 3, 9)
			dot.get_theme_stylebox("panel").corner_detail = 6
			dot.position = Vector2(px - 16, -6); dot.size = Vector2(20, 20)
			h.add_child(dot)
			state += ", verwundet"
		for a in p.aus:
			state += ", " + str(R.K.ausbildungen[a].name)
		h.mouse_filter = Control.MOUSE_FILTER_PASS
		h.tooltip_text = "%s (%s): %s" % [R.M[p.k].name, R.M[p.k].rolle, state]
		box.add_child(h)
		x += px + 4
	var n := R.playable_count(s)
	var low: bool = n <= int(R.K.min_spielbar) + 1
	var l := T.label("%d spielbar · unter %d ist die Siedlung verloren" % [n, int(R.K.min_spielbar)], 18, T.RUST.lightened(0.25) if low else T.PAPER_DIM, 700)
	l.position = Vector2(790, 80)
	box.add_child(l)
	var piles := T.label("Stapel %d · Ablage %d%s" % [s.deck.size(), s.discard.size(), (" · %d tot" % s.deaths) if s.deaths > 0 else ""], 18, T.PAPER_DIM, 600)
	piles.position = Vector2(790, 100)
	box.add_child(piles)

static func _coming(box: Control, s: Dictionary) -> void:
	var t := T.label("KOMMT", 20, T.PAPER_DIM, 900)
	t.position = Vector2(1500, 6)
	box.add_child(t)
	var list := R.coming(s)
	var y := 32.0
	for e in list.slice(0, 3):
		var pic := T.lage_art(e.k, Vector2(40, 26), 0.15)
		pic.position = Vector2(1500, y)
		box.add_child(pic)
		var fr := T.panel(Color(0, 0, 0, 0), T.RUST, 3, 4)
		fr.position = pic.position; fr.size = pic.size
		box.add_child(fr)
		var when := "Morgen" if e.ahead == 1 else "Übermorgen"
		var txt := "%s: %s %d" % [when, R.L[e.k].name, e.st]
		var l := T.label(txt, 16, T.RUST.lightened(0.35) if e.boss else T.PAPER, 800 if e.boss else 600)
		l.position = Vector2(1548, y + 2)
		box.add_child(l)
		y += 30
	if list.is_empty():
		var l2 := T.label("Danach ist das Jahr geschafft." if s.day >= R.days_total() else ("Morgen: entscheidest du am Abend." if int(s.get("weg", -1)) < 0 and s.get("wege", []).size() == 2 else "Morgen kommt keine neue Gefahr."), 17, T.PAPER, 600)
		l2.position = Vector2(1500, 36)
		box.add_child(l2)
