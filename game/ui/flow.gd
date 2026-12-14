extends RefCounted
## Abläufe mit Rückfragen: Auswahl nach Lohn, Abend mit Wundenwahl, Bericht.

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")
const Overlay = preload("res://ui/overlay.gd")

static func source_name(q: String) -> String:
	return "Hunger" if q == "hunger" else str(R.L[q].name)

static func preview_lines(s: Dictionary, fire: int) -> Dictionary:
	var lines := []
	var bad := false
	var food: int = s.food
	var total := 0
	for lage in s.lagen:
		if lage.art != "gefahr":
			continue
		var w: int = max(int(R.L[lage.k].wunden) - int(lage.absorb), 0)
		if lage.k == "brand":
			if food >= int(R.K.brand_essen):
				food -= int(R.K.brand_essen)
				lines.append("Brand: −%d Essen" % int(R.K.brand_essen))
			elif int(lage.absorb) == 0:
				w = 1
		if w > 0:
			lines.append("%s: %d Wunde%s" % [R.L[lage.k].name, w, "" if w == 1 else "n"])
			total += w
			bad = true
	var dies := 0
	if s.yrsa_risk and total > 0:
		lines.append("Yrsa stirbt daran")
		dies = 1
	if R.K.esstage.has(float(s.day)):
		var need := R.living(s).size() - dies
		if food >= need:
			lines.append("Essen: alle satt")
		else:
			lines.append("Hunger: bis zu %d Wunde%s" % [need - food, "" if need - food == 1 else "n"])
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
		for i in range(cands.size()):
			var c := PersonCard.make(s.people[cands[i]].k, R.strength(s, cands[i]), false)
			c.scale = Vector2(sc, sc)
			o.add_card(c, i)
		var i: int = await _pick(table, o, "wahl_meister")
		R.choose(s, cands[i])
		table.sfx.play("erledigt")

## Fragt nacheinander ab, wen die Wunden treffen, und führt dann den Abend aus.
## Dazu wird der Abend auf einer Kopie gerechnet, bis eine Antwort fehlt.
static func evening(table: Control) -> void:
	var s: Dictionary = table.s
	var fire: int = table.fire_choice
	var choices: Array = []
	table.sfx.play("abend")
	while true:
		var sim: Dictionary = s.duplicate(true)
		var ask := {"need": false, "cands": [], "info": {}, "state": {}}
		var queue := choices.duplicate()
		R.evening(sim, fire, func(st: Dictionary, cands: Array) -> int:
			if not queue.is_empty():
				return queue.pop_front()
			if not ask.need:
				ask.need = true
				ask.cands = cands.duplicate()
				ask.info = st.ask.duplicate()
				ask.state = st.duplicate(true)
			return cands[0], false)
		if not ask.need:
			break
		choices.append(await _ask_wound(table, ask))
	var day: int = s.day
	var queue2 := choices.duplicate()
	R.evening(s, fire, func(_st: Dictionary, cands: Array) -> int:
		return queue2.pop_front() if not queue2.is_empty() else cands[0])
	await _report(table, day)

static func _ask_wound(table: Control, ask: Dictionary) -> int:
	var st: Dictionary = ask.state
	var q: String = ask.info.quelle
	var count := "Wunde %d von %d" % [ask.info.nr, ask.info.von]
	var title := ("Das Essen reicht nicht: %s" % count) if q == "hunger" else ("%s: %s" % [source_name(q), count])
	var lead := ""
	for e in st.log:
		if e.art == "tod" and e.quelle == q and st.people[e.id].k == "yrsa":
			lead = "Yrsa hat die erste Wunde getragen und ist tot. "
	var o := Overlay.open(table, title, lead + "Wen trifft die nächste? Verwundete können nicht gespielt werden. Eine zweite Wunde tötet.", T.RUST.lightened(0.15))
	var cands: Array = ask.cands
	var sc: float = Overlay.fit(cands.size())
	for i in range(cands.size()):
		var id: int = cands[i]
		var hurt: bool = st.people[id].w > 0
		var c := PersonCard.make(st.people[id].k, R.strength(st, id), hurt)
		c.scale = Vector2(sc, sc)
		o.add_card(c, i, "stirbt" if hurt else "", T.RUST.lightened(0.25))
	table.sfx.play("wunde")
	var i: int = await _pick(table, o, "wahl_wunde_%s_%d" % [q, ask.info.nr])
	return cands[i]

## Abendbericht aus dem Protokoll der Regelschicht: jede Folge mit ihrer Ursache.
static func _report(table: Control, day: int) -> void:
	var s: Dictionary = table.s
	var lines := []
	var harm := false
	var dead := false
	var stay := []
	for e in s.log:
		match e.art:
			"brand":
				lines.append(["Brand im Lager: %d Essen verbrennen." % e.n, T.RUST.lightened(0.3)])
			"wunde":
				lines.append(["%s: %s ist verwundet." % [source_name(e.quelle), R.M[s.people[e.id].k].name], T.RUST.lightened(0.3)])
				harm = true
			"tod":
				lines.append(["%s: %s stirbt." % [source_name(e.quelle), R.M[s.people[e.id].k].name], T.RUST.lightened(0.15)])
				harm = true; dead = true
			"heil":
				lines.append(["%s ist am Feuer geheilt." % R.M[s.people[e.id].k].name, T.OLIVE.lightened(0.35)])
			"essen":
				if e.fehlt > 0:
					lines.append(["Essenstag: %d Esser, Vorrat %d. Es fehlen %d." % [e.esser, e.vor, e.fehlt], T.RUST.lightened(0.3)])
				else:
					lines.append(["Essenstag: %d Esser, alle satt. Es bleiben %d." % [e.esser, e.vor - e.esser], T.PAPER])
			"bleibt":
				stay.append("%s (noch %d)" % [R.L[e.k].name, e.left])
	if not harm:
		lines.push_front(["Niemand kommt zu Schaden.", T.PAPER])
	if not stay.is_empty():
		lines.append(["Bleibt liegen: %s." % ", ".join(stay), T.OCHRE])
	if s.lost:
		lines.append(["Weniger als %d sind noch auf den Beinen." % int(R.K.min_spielbar), T.RUST.lightened(0.15)])
	if harm:
		table.sfx.play("tod" if dead else "wunde")
		var tw := table.create_tween()
		for i in range(6):
			tw.tween_property(table, "position", Vector2(randf_range(-14, 14), randf_range(-10, 10)), 0.04)
		tw.tween_property(table, "position", Vector2.ZERO, 0.04)
	var o := Overlay.open(table, "Abend von Tag %d" % day, "", T.OCHRE)
	for l in lines:
		o.add_line(l[0], l[1], 30 if lines.size() <= 6 else 25)
	o.add_button("Weiter" if not (s.won or s.lost) else "Zum Ergebnis", 0)
	await _pick(table, o, "abend_tag%d" % day)
