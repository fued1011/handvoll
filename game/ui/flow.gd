extends RefCounted
## Abläufe mit Rückfragen: Auswahl nach Lohn, Abend mit Wundenwahl, Bericht.

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")
const Overlay = preload("res://ui/overlay.gd")

static func preview_lines(s: Dictionary, fire: int) -> Dictionary:
	var pv := R.evening_preview(s)
	var lines := []
	var bad := false
	if pv.wounds > 0:
		lines.append("%d Wunde%s" % [pv.wounds, "" if pv.wounds == 1 else "n"])
		bad = true
		if s.yrsa_risk:
			lines.append("Yrsa stirbt daran")
	if pv.burn > 0:
		lines.append("Brand: −%d Essen" % pv.burn)
	if R.K.esstage.has(float(s.day)):
		var need := R.living(s).size()
		var have: int = s.food - pv.burn
		if have >= need:
			lines.append("Alle werden satt")
		else:
			lines.append("Hunger: %d weitere Wunde%s" % [need - have, "" if need - have == 1 else "n"])
			bad = true
	if fire >= 0:
		lines.append("%s am Feuer" % R.M[s.people[fire].k].name)
	if lines.is_empty():
		lines.append("Ruhiger Abend")
	return {"lines": lines, "bad": bad}

static func _pick(table: Control, o: Control, shot_name: String) -> int:
	if table.auto:
		await table.get_tree().create_timer(0.4).timeout
		await table.shot.call(shot_name)
		o.choose(0)
		return 0
	return await o.picked

static func resolve_pending(table: Control) -> void:
	var s: Dictionary = table.s
	if s.pending == "neu":
		var o := Overlay.open(table, "Ein Fremder schließt sich an", "Wähle einen. Er kommt auf die Ablage und isst ab jetzt mit.")
		for i in range(s.offer.size()):
			var k: String = s.offer[i]
			o.add_card(PersonCard.make(k, int(R.M[k].st), false), i)
		var i: int = await _pick(table, o, "wahl_neu")
		R.choose(s, i)
		table.sfx.play("erledigt")
	elif s.pending == "meister":
		var cands := R.master_candidates(s)
		var o := Overlay.open(table, "Die Schmiede steht", "Wer zieht als Meister ein? Er verlässt den Stapel für immer und isst weiter mit. Dafür senkt einmal am Tag ein Mensch doppelt.")
		var sc: float = Overlay.fit(cands.size())
		o.row.add_theme_constant_override("separation", 22 if sc == 1.0 else 12)
		for i in range(cands.size()):
			var c := PersonCard.make(s.people[cands[i]].k, R.strength(s, cands[i]), false)
			c.scale = Vector2(sc, sc)
			o.add_card(c, i)
		var i: int = await _pick(table, o, "wahl_meister")
		R.choose(s, cands[i])
		table.sfx.play("erledigt")

## Fragt nacheinander ab, wen die Wunden treffen, und führt dann den Abend aus.
static func evening(table: Control) -> void:
	var s: Dictionary = table.s
	var fire: int = table.fire_choice
	var choices: Array = []
	table.sfx.play("abend")
	while true:
		var sim: Dictionary = s.duplicate(true)
		var ask := {"need": false, "cands": [], "phase": "", "state": {}}
		var queue := choices.duplicate()
		R.evening(sim, fire, func(st: Dictionary, cands: Array) -> int:
			if not queue.is_empty():
				return queue.pop_front()
			if not ask.need:
				ask.need = true
				ask.cands = cands.duplicate()
				ask.phase = st.phase
				ask.state = st.duplicate(true)
			return cands[0], false)
		if not ask.need:
			break
		choices.append(await _ask_wound(table, ask, choices.size() + 1))
	var before: Dictionary = s.duplicate(true)
	var queue2 := choices.duplicate()
	R.evening(s, fire, func(_st: Dictionary, cands: Array) -> int:
		return queue2.pop_front() if not queue2.is_empty() else cands[0])
	await _report(table, before, s)

static func _ask_wound(table: Control, ask: Dictionary, number: int) -> int:
	var st: Dictionary = ask.state
	var title := "Die Gefahr schlägt zu" if ask.phase == "gefahr" else "Das Essen reicht nicht"
	var o := Overlay.open(table, title, "Wen trifft die nächste Wunde? Verwundete können nicht gespielt werden. Eine zweite Wunde tötet.", T.RUST.lightened(0.15))
	var cands: Array = ask.cands
	var sc: float = Overlay.fit(cands.size())
	o.row.add_theme_constant_override("separation", 22 if sc == 1.0 else 12)
	for i in range(cands.size()):
		var id: int = cands[i]
		var hurt: bool = st.people[id].w > 0
		var c := PersonCard.make(st.people[id].k, R.strength(st, id), hurt)
		c.scale = Vector2(sc, sc)
		o.add_card(c, i, "stirbt" if hurt else "", T.RUST.lightened(0.25))
	table.sfx.play("wunde")
	var i: int = await _pick(table, o, "wahl_wunde_%s" % ask.phase)
	return cands[i]

static func _report(table: Control, a: Dictionary, b: Dictionary) -> void:
	var lines := []
	var harm := false
	for id in range(a.people.size()):
		var pa: Dictionary = a.people[id]
		var pb: Dictionary = b.people[id]
		var nm: String = R.M[pa.k].name
		if pa.alive and not pb.alive:
			lines.append(["%s ist tot." % nm, T.RUST.lightened(0.2)])
			harm = true
		elif pb.w > pa.w:
			lines.append(["%s ist verwundet." % nm, T.RUST.lightened(0.3)])
			harm = true
		elif pb.w < pa.w:
			lines.append(["%s ist am Feuer geheilt." % nm, T.OLIVE.lightened(0.3)])
	if R.K.esstage.has(float(a.day)):
		lines.append(["Essenstag: Vorrat %d, danach %d." % [a.food, b.food], T.PAPER])
	elif b.food < a.food:
		lines.append(["Der Brand frisst %d Essen." % (a.food - b.food), T.RUST.lightened(0.3)])
	var open_dangers := []
	for lage in b.lagen:
		if lage.art == "gefahr" and int(lage.left) < int(R.L[lage.k].st) or (lage.art == "gefahr" and b.day > a.day and b.lagen.find(lage) < b.lagen.size() - 3):
			open_dangers.append(R.L[lage.k].name)
	if lines.is_empty():
		lines.append(["Niemand kommt zu Schaden.", T.PAPER])
	if b.lost:
		lines.append(["Zu wenige sind noch auf den Beinen.", T.RUST.lightened(0.2)])
	if harm:
		table.sfx.play("tod" if b.deaths > a.deaths else "wunde")
		var tw := table.create_tween()
		for i in range(6):
			tw.tween_property(table, "position", Vector2(randf_range(-14, 14), randf_range(-10, 10)), 0.04)
		tw.tween_property(table, "position", Vector2.ZERO, 0.04)
	var title := "Abend von Tag %d" % a.day
	var o := Overlay.open(table, title, "", T.OCHRE)
	for l in lines:
		o.add_line(l[0], l[1])
	o.add_button("Weiter" if not (b.won or b.lost) else "Zum Ergebnis", 0)
	await _pick(table, o, "abend_tag%d" % a.day)
