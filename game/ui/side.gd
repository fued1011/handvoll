extends RefCounted
## Rechte Spalte und Werkstattleiste: Handlungen, Abendvorschau, Tag beenden.

const R = preload("res://core/rules.gd")
const P = preload("res://core/play.gd")
const T = preload("res://ui/theme.gd")
const Flow = preload("res://ui/flow.gd")
const PersonCard = preload("res://ui/person_card.gd")

static func build(table: Control) -> void:
	var s: Dictionary = table.s
	var side: Control = table.side
	T.clear(side)
	var hy: float = table.HAND_Y
	var al := T.label("HANDLUNGEN", 18, T.PAPER_DIM, 900)
	al.position = Vector2(1612, 640)
	side.add_child(al)
	var total: int = max(R.actions_per_day(s), int(s.actions))
	for i in range(total):
		var pip := T.panel(T.OCHRE if i < s.actions else T.TABLE_LIGHT, T.INK, 4, 8)
		pip.position = Vector2(1612 + i * 44, 668); pip.size = Vector2(36, 30)
		side.add_child(pip)
	var pv := Flow.preview_lines(s, table.fire_choice)
	var box := T.panel(T.TABLE_LIGHT, T.RUST if pv.bad else T.INK, 5, 12)
	box.position = Vector2(1600, hy + 6); box.size = Vector2(284, 236)
	side.add_child(box)
	var head := T.label("WENN DU JETZT BEENDEST", 16, T.PAPER_DIM, 900)
	head.position = Vector2(1616, hy + 18)
	side.add_child(head)
	side.add_child(T.text("\n".join(pv.lines), 19 if pv.lines.size() <= 6 else 16, T.PAPER, 600, Vector2(1616, hy + 44), Vector2(252, 190)))
	var eb := T.button("Tag beenden", 34)
	eb.name = "Ende"
	eb.position = Vector2(1600, hy + 254); eb.size = Vector2(284, 78)
	eb.disabled = table.busy
	eb.pressed.connect(table.end_day)
	side.add_child(eb)
	_workshops(table, side)

static func _workshops(table: Control, side: Control) -> void:
	var s: Dictionary = table.s
	var planned: int = R.K.werkstatt_bau.size()
	var wl := T.label("WERKSTATT %d von %d" % [s.masters.size(), planned], 16, T.PAPER_DIM, 900)
	wl.position = Vector2(40, 578)
	side.add_child(wl)
	if s.masters.is_empty() and int(s.werkstatt_offen) == 0:
		var none := T.label("Bau eine Werkstatt, dann zieht ein Meister ein.", 16, T.PAPER_DIM, 600)
		none.position = Vector2(40, 602)
		side.add_child(none)
		return
	var x := 40.0
	if int(s.werkstatt_offen) > 0:
		var fb := T.button("Leere Werkstatt besetzen", 17, T.OCHRE, T.INK)
		fb.position = Vector2(40.0 + 330.0 * s.masters.size(), 602); fb.size = Vector2(300, 62)
		fb.disabled = table.busy or P.master_candidates(s).is_empty()
		fb.pressed.connect(table.fill_workshop)
		side.add_child(fb)
	for mi in range(s.masters.size()):
		var k: String = s.people[s.masters[mi]].k
		var used: bool = mi in s.masters_used
		var on: bool = mi in table.masters_on
		var bg := T.OCHRE if on else (T.TABLE_LIGHT if used else T.STONE)
		var b := T.button("", 16, bg, T.INK)
		b.position = Vector2(x, 602); b.size = Vector2(318, 62)
		b.disabled = used or table.busy or not P.workshop_ready(s)
		b.tooltip_text = "Werkstatt von %s: Einmal am Tag bekommt ein Mensch, den du spielst, zusätzlich diese Handlung. Erst nachdem heute jemand auf ARBEIT oder Bau gespielt wurde.\n%s" % [R.M[k].name, "Auf einer GEFAHR senkt der Mensch 3 mehr und nimmt dafür 1 Wunde." if k == "yrsa" else R.M[k].text]
		b.pressed.connect(table.toggle_master.bind(mi))
		side.add_child(b)
		var h := PersonCard.head(k, 50, T.INK)
		h.position = Vector2(x + 6, 608)
		if used:
			h.modulate = Color(0.5, 0.48, 0.45)
		side.add_child(h)
		var ruht: bool = not P.workshop_ready(s)
		var state := "heute verbraucht" if used else ("ruht, bis heute jemand arbeitet" if ruht else ("gilt für den nächsten Zug" if on else "bereit: anklicken"))
		var l := T.label("Werkstatt %s" % R.M[k].name, 19, T.PAPER_DIM if used else T.INK, 900)
		l.position = Vector2(x + 64, 606)
		side.add_child(l)
		var l2 := T.label(state, 16, T.PAPER_DIM if used else T.INK, 600)
		l2.position = Vector2(x + 64, 632)
		side.add_child(l2)
		x += 330
