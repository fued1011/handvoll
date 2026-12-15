extends RefCounted
## Abläufe mit Rückfragen: Morgen, Auswahl nach Lohn, Abend mit Wundenwahl, Bericht.

const R = preload("res://core/rules.gd")
const P = preload("res://core/play.gd")
const E = preload("res://core/evening.gd")
const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")
const Probe = preload("res://ui/probe.gd")
const Overlay = preload("res://ui/overlay.gd")

static func source_name(q: String) -> String:
	return "Hunger" if q == "hunger" else str(R.L[q].name)

static func person_name(s: Dictionary, id: int) -> String:
	return str(R.M[s.people[id].k].name)

static func preview_lines(s: Dictionary, fire: int) -> Dictionary:
	var lines := []
	var bad := false
	var total := 0
	var burn := 0
	for e in E.preview(s):
		if e.essen > 0:
			lines.append("%s: −%d Essen" % [R.L[e.k].name, e.essen])
			burn += e.essen
		if e.wunden > 0:
			total += e.wunden
			bad = true
	var dies := 0
	if total > 0:
		var sim: Dictionary = s.duplicate(true)
		E.run(sim, fire, func(_st: Dictionary, c: Array) -> int: return c[0], false)
		var je := {}
		for e in sim.log:
			if e.art in ["wunde", "tod"] and e.quelle != "hunger":
				if not je.has(e.quelle):
					je[e.quelle] = []
				je[e.quelle].append("%s%s" % [person_name(sim, e.id), " (stirbt)" if e.art == "tod" else ""])
				if e.art == "tod":
					dies += 1
		for q in je:
			lines.append("%s trifft: %s" % [source_name(q), ", ".join(je[q])])
		for e in sim.log:
			if e.art == "zaeh":
				lines.append("%s: %s ist zäh, die Wunde prallt ab" % [source_name(e.quelle), person_name(sim, e.id)])
	if R.is_meal_day(s.day):
		var need := R.living(s).size() - dies
		var food: int = s.food - burn
		if food >= need:
			lines.append("Essen: alle satt")
		else:
			lines.append("Hunger: bis zu %d Wunde%s" % [need - food, "" if need - food == 1 else "n"])
			bad = true
	if fire >= 0:
		lines.append("%s am Feuer" % person_name(s, fire))
	if lines.is_empty():
		lines.append("Ruhiger Abend")
	return {"lines": lines, "bad": bad}

static func _pick(table: Control, o: Control, shot_name: String) -> int:
	if table.auto:
		await table.get_tree().create_timer(0.35).timeout
		await table.shot.call(shot_name)
		o.choose(0)
		return 0
	return await o.picked

static func _wait(table: Control, sec: float) -> void:
	await table.get_tree().create_timer(sec if not table.auto else min(sec, 0.25)).timeout

## Morgen: Nacht hellt auf, Neuigkeiten des Tages, Zuzug.
static func morning(table: Control, first: bool) -> void:
	var s: Dictionary = table.s
	var z := R.season(s)
	var zi := R.season_index(s.day)
	table.create_tween().tween_property(table.night, "color:a", 0.0, 0.5)
	if R.day_in(s) == 1:
		table.sfx.play("jahreszeit")
		if first:
			T.banner(table, str(z.name), "Tag 1 von %d. Am sechsten Tag greift der Räuberhauptmann an." % R.days_total(), T.SEASON_LIGHT[zi], 1.6)
			await _wait(table, 2.0)
		else:
			var o := Overlay.open(table, str(z.name), "Tag %d von %d" % [s.day, R.days_total()], T.SEASON_LIGHT[zi])
			o.add_line(str(z.regel), T.PAPER, 30)
			o.add_line("Gegner dieser Jahreszeit: %s, Stärke %d. Er liegt ab Tag 4 auf dem Tisch." % [R.L[z.boss].name, int(R.L[z.boss].st)], T.RUST.lightened(0.3), 26)
			o.add_button("Weiter", 0, T.OLIVE)
			await _pick(table, o, "jahreszeit_%s" % str(z.name).to_lower())
	else:
		table.sfx.play("morgen")
	for e in s.news:
		match e.art:
			"boss":
				table.sfx.play("gegner")
				T.banner(table, str(R.L[e.k].name), "liegt jetzt auf dem Tisch. Schlägt am Abend von Tag 6 zu.", T.RUST.lightened(0.2), 1.5)
				await _wait(table, 1.9)
			"unruhe":
				_note_on(table, e.k, "+%d über Nacht" % e.n, T.RUST.lightened(0.25))
			"ansgar":
				_note_on(table, e.k, "Ansgar: −%d" % e.n, T.OLIVE.lightened(0.35))
			"kein_platz":
				T.callout(table, "Kein Platz mehr: %s fällt aus" % R.L[e.k].name, Vector2(960, 470), T.PAPER, 34, 1.6)
	await resolve_pending(table)
	Probe.note("morgen", {"stapel": s.deck.size(), "ablage": s.discard.size(), "werkstaetten": Probe.names(s, s.masters)}, s)

static func _note_on(table: Control, k: String, text: String, color: Color) -> void:
	for i in range(table.s.lagen.size()):
		if table.s.lagen[i].k == k and i < table.lage_cards.size():
			var c: Control = table.lage_cards[i]
			T.floating(table, text, c.global_position + Vector2(20, 40), color, 30)
			return

static func resolve_pending(table: Control) -> void:
	var s: Dictionary = table.s
	var guard := 0
	while s.pending != "" and guard < 6:
		guard += 1
		match s.pending:
			"neu":
				var erster: bool = s.day == 1
				var zweite: bool = erster and int(s.startwahl) < int(R.K.get("start_wahlen", 1))
				var o := Overlay.open(table, ("Und wer kommt noch mit?" if zweite else "Wer führt euch an?") if erster else "Jemand will sich anschließen", "Sechs einfache Leute und zwei, die etwas können. Wähle." if erster else "Wähle einen oder schick sie weiter. Danach entscheidest du, ob er dazukommt oder den Platz eines Einfachen übernimmt.")
				for i in range(s.offer.size()):
					var k: String = s.offer[i]
					o.add_card(PersonCard.make(k, int(R.M[k].st), false), i)
				if not erster:
					o.add_button("Weiterschicken", -1, T.STONE)
				var i: int = await _pick(table, o, "wahl_neu")
				Probe.note("wahl_zuzug", {"angebot": s.offer.duplicate(), "genommen": s.offer[i] if i >= 0 else ("" if i == -1 else "fortschicken")}, s)
				P.choose(s, i)
				table.sfx.play("erledigt" if i >= 0 else "klick")
			"tausch":
				var basis := P.swap_candidates(s)
				var neu_k: String = s.people[s.neu_id].k
				var o := Overlay.open(table, "%s kommt zu euch" % R.M[neu_k].name, "Übernimmt %s den Platz eines Einfachen? Der geht dann, und die Siedlung bleibt gleich groß. Sonst kommt ein Esser dazu." % R.M[neu_k].name, T.OLIVE.lightened(0.3))
				var sc: float = Overlay.fit(basis.size())
				for i in range(basis.size()):
					var c := PersonCard.of(s, basis[i])
					c.scale = Vector2(sc, sc)
					o.add_card(c, i)
				o.add_button("Nur aufnehmen", -1, T.OLIVE)
				var i: int = await _pick(table, o, "wahl_tausch")
				Probe.note("wahl_tausch", {"neu": neu_k, "geht": Probe.names(s, [basis[i]])[0] if i >= 0 else ""}, s)
				P.choose(s, basis[i] if i >= 0 else -1)
				table.sfx.play("erledigt")
			"kerbe":
				var kid: int = s.kerbe_id
				var kn: String = R.M[s.people[kid].k].name
				var o := Overlay.open(table, "%s hat sich bewährt" % kn, "%d Lagen erledigt. Was wird stärker? Es bleibt für den Rest des Jahres." % int(R.K.get("kerben", 3)), T.OCHRE)
				var kv: Array = R.values(s, kid)
				o.add_line("Jetzt: Kampf %d, Arbeit %d." % [kv[0], kv[1]], T.PAPER, 30)
				o.add_button("+1 Kampf", 0, T.RUST)
				o.add_button("+1 Arbeit", 1, T.OLIVE)
				var i: int = await _pick(table, o, "wahl_kerbe")
				Probe.note("wahl_kerbe", {"wer": Probe.names(s, [kid])[0], "wert": "kampf" if i == 0 else "arbeit"}, s)
				P.choose(s, i)
				table.sfx.play("meister")
			"fort":
				var weg := P.dismiss_candidates(s)
				var o := Overlay.open(table, "Wen schickt ihr fort?", "Er verlässt die Siedlung für immer. Ein Esser weniger, eine Karte weniger im Stapel.", T.RUST.lightened(0.2))
				var sc: float = Overlay.fit(weg.size())
				for i in range(weg.size()):
					var c := PersonCard.of(s, weg[i])
					c.scale = Vector2(sc, sc)
					o.add_card(c, i)
				o.add_button("Doch niemanden", -1, T.STONE)
				var i: int = await _pick(table, o, "wahl_fort")
				Probe.note("wahl_fort", {"fort": Probe.names(s, [weg[i]])[0] if i >= 0 else ""}, s)
				P.choose(s, weg[i] if i >= 0 else -1)
				table.sfx.play("klick")
			"meister":
				var cands := P.master_candidates(s)
				var o := Overlay.open(table, "Die Werkstatt steht", "Wer zieht als Meister ein? Er verlässt den Stapel für immer und isst weiter mit. Dafür bekommt einmal am Tag ein Mensch, den du spielst, zusätzlich seine Handlung, sobald heute jemand gearbeitet hat. Du kannst sie auch leer lassen.")
				var sc: float = Overlay.fit(cands.size())
				for i in range(cands.size()):
					var c := PersonCard.of(s, cands[i])
					c.scale = Vector2(sc, sc)
					o.add_card(c, i)
				o.add_button("Werkstatt leer lassen", -1, T.STONE)
				var i: int = await _pick(table, o, "wahl_meister")
				Probe.note("wahl_meister", {"zur_wahl": Probe.names(s, cands), "genommen": Probe.names(s, [cands[i]])[0] if i >= 0 else ""}, s)
				P.choose(s, cands[i] if i >= 0 else -1)
				table.sfx.play("meister" if i >= 0 else "klick")
			"ausbildung":
				var o := Overlay.open(table, "Eine Ausbildung", "Wähle eine. Danach bestimmst du, wer sie bekommt. Sie gilt für den Rest des Jahres.")
				for i in range(s.offer.size()):
					var a: Dictionary = R.K.ausbildungen[s.offer[i]]
					o.add_card(_training_card(a), i)
				var i: int = await _pick(table, o, "wahl_ausbildung")
				Probe.note("wahl_ausbildung", {"angebot": s.offer.duplicate(), "genommen": s.offer[i]}, s)
				P.choose(s, i)
				table.sfx.play("klick")
			"aus_wer":
				var cands := P.training_candidates(s)
				var a: Dictionary = R.K.ausbildungen[s.aus_pick]
				var o := Overlay.open(table, "%s: Wer lernt das?" % a.name, str(a.text))
				var sc: float = Overlay.fit(cands.size())
				for i in range(cands.size()):
					var c := PersonCard.of(s, cands[i])
					c.scale = Vector2(sc, sc)
					o.add_card(c, i)
				var i: int = await _pick(table, o, "wahl_wer_lernt")
				Probe.note("wahl_wer_lernt", {"ausbildung": s.aus_pick, "wer": Probe.names(s, [cands[i]])[0]}, s)
				P.choose(s, cands[i])
				table.sfx.play("meister")
		table.refresh()

static func _training_card(a: Dictionary) -> Control:
	var c := Control.new()
	c.size = Vector2(300, 240)
	var p := T.panel(T.PAPER, T.INK, 6, 14)
	p.size = c.size
	c.add_child(p)
	var band := ColorRect.new()
	band.color = T.OCHRE
	band.position = Vector2(6, 6); band.size = Vector2(288, 64)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(band)
	var nm := T.label(str(a.name).to_upper(), 32, T.INK, 900)
	nm.position = Vector2(6, 6); nm.size = Vector2(288, 64)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.add_child(nm)
	var t := T.text(str(a.text), 21, T.INK, 600, Vector2(22, 92), Vector2(256, 130))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(t)
	return c

## Fragt nacheinander ab, wen die Wunden treffen, und führt dann den Abend aus.
## Dazu wird der Abend auf einer Kopie gerechnet, bis eine Antwort fehlt.
## Vor dem Abend: Wohin morgen? Zwei Tafeln, eine ruhige und eine riskante.
static func _ask_way(table: Control) -> void:
	var s: Dictionary = table.s
	if s.get("wege", []).size() < 2:
		return
	var o := Overlay.open(table, "Wohin morgen?", "Der Tag geht zu Ende. Entscheide, was die Siedlung morgen angeht. Der riskante Tag bringt mehr Gelegenheiten und mehr Gefahr.", T.OCHRE)
	for i in range(s.wege.size()):
		o.add_card(_way_plate(s.wege[i]), i)
	var i: int = await _pick(table, o, "wahl_weg")
	R.choose_way(s, i)
	Probe.note("wahl_weg", {"gewählt": s.wege[i].name, "andere": s.wege[1 - i].name, "lagen": R.way_lagen(s.wege[i])}, s)
	table.sfx.play("klick")

static func _way_plate(e: Dictionary) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(470, max(400.0, 112.0 + 74.0 * R.way_lagen(e).size()))
	c.size = c.custom_minimum_size
	var riskant: bool = e.art == "riskant"
	var bg := T.panel(T.PAPER, T.RUST if riskant else T.OLIVE, 7, 16)
	bg.size = c.size
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(bg)
	c.add_child(T.text(e.name, 34, T.INK, 900, Vector2(24, 16), Vector2(422, 44)))
	c.add_child(T.text("RISKANT" if riskant else "RUHIG", 17, T.RUST if riskant else T.OLIVE.darkened(0.2), 900, Vector2(24, 60), Vector2(422, 24)))
	var y := 96.0
	var ks: Array = R.way_lagen(e)
	if ks.is_empty():
		c.add_child(T.text("Nichts Neues. Was liegt, bleibt liegen.", 20, T.INK, 600, Vector2(24, y), Vector2(422, 60)))
	for k in ks:
		var d: Dictionary = R.L[k]
		var art := T.lage_art(k, Vector2(96, 64))
		art.position = Vector2(24, y)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(art)
		var band := ColorRect.new()
		band.color = T.ART[d.art]
		band.position = Vector2(128, y); band.size = Vector2(8, 64)
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(band)
		c.add_child(T.text(d.name, 22, T.INK, 900, Vector2(146, y + 2), Vector2(300, 30)))
		c.add_child(T.text(str(T.ART_NAME[d.art]).to_upper(), 15, T.INK, 700, Vector2(146, y + 34), Vector2(300, 22)))
		y += 74
	for ch in c.get_children():
		if ch is Control:
			ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func evening(table: Control) -> void:
	var s: Dictionary = table.s
	var fire: int = table.fire_choice
	await _ask_way(table)
	var choices: Array = []
	table.sfx.play("abend")
	table.create_tween().tween_property(table.night, "color:a", 0.55, 0.6)
	await _wait(table, 0.6)
	while true:
		var sim: Dictionary = s.duplicate(true)
		var ask := {"need": false, "cands": [], "info": {}, "state": {}}
		var queue := choices.duplicate()
		E.run(sim, fire, func(st: Dictionary, cands: Array) -> int:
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
	E.run(s, fire, func(_st: Dictionary, cands: Array) -> int:
		return queue2.pop_front() if not queue2.is_empty() else cands[0])
	await _impacts(table)
	await _report(table, day)

## Spielt Wunden, Tode und Heilung des Abends einzeln aus, bevor der Bericht kommt.
static func _impacts(table: Control) -> void:
	var s: Dictionary = table.s
	var n := 0
	for e in s.log:
		if not (e.art in ["wunde", "tod", "heil"]) or n >= 8:
			continue
		n += 1
		var bad: bool = e.art != "heil"
		var dead: bool = e.art == "tod"
		var k: String = s.people[e.id].k
		var mid := Vector2(960, 470)
		var slot := Control.new()
		slot.position = mid - Vector2(90, 90)
		slot.size = Vector2(180, 180)
		slot.pivot_offset = Vector2(90, 90)
		slot.z_index = 110
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(PersonCard.head(k, 180, T.BLOOD if bad else T.OLIVE))
		slot.scale = Vector2(0.3, 0.3)
		table.add_child(slot)
		var tw := slot.create_tween()
		tw.tween_property(slot, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await _wait(table, 0.14)
		table.set_meta("einschlag", n)
		if bad:
			for c in table.lage_cards:
				if is_instance_valid(c) and c.has_method("punch") and c.get("key") == e.quelle:
					c.punch()
			T.flash(table, T.BLOOD, 0.45 if dead else 0.3, 0.35)
			T.shake(table, 30.0 if dead else 18.0, 10 if dead else 6)
			T.burst(table, mid, T.BLOOD.lightened(0.15), 26 if dead else 14)
			table.sfx.play("tod" if dead else "wunde")
			T.callout(table, "%s %s" % [str(R.M[k].name).to_upper(), "STIRBT" if dead else "VERWUNDET"], mid + Vector2(0, 150), T.RUST.lightened(0.3), 60, 0.4)
			if dead:
				slot.create_tween().tween_property(slot, "modulate", Color(0.35, 0.3, 0.3), 0.3)
				slot.create_tween().tween_property(slot, "rotation", 0.22, 0.3)
			else:
				T.hit(slot)
		else:
			T.burst(table, mid, T.OLIVE.lightened(0.3), 12)
			table.sfx.play("essen", 1.3)
			T.callout(table, "%s GEHEILT" % str(R.M[k].name).to_upper(), mid + Vector2(0, 150), T.OLIVE.lightened(0.4), 54, 0.4)
		await _wait(table, 0.75 if dead else 0.55)
		var out := slot.create_tween()
		out.tween_property(slot, "modulate:a", 0.0, 0.15)
		out.tween_callback(slot.queue_free)
		await _wait(table, 0.12)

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
		var c := PersonCard.of(st, id)
		c.scale = Vector2(sc, sc)
		o.add_card(c, i, "stirbt" if hurt else "", T.RUST.lightened(0.25))
	table.sfx.play("wunde")
	var i: int = await _pick(table, o, "wahl_wunde_%s_%d" % [q, ask.info.nr])
	Probe.note("wahl_wunde", {"quelle": q, "nr": ask.info.nr, "von": ask.info.von, "zur_wahl": Probe.names(st, cands), "getroffen": Probe.names(st, [cands[i]])[0]})
	return cands[i]

## Abendbericht aus dem Protokoll der Regelschicht: jede Folge mit ihrer Ursache.
static func _report(table: Control, day: int) -> void:
	var s: Dictionary = table.s
	var lines := []
	var harm := false
	var dead := false
	var stay := []
	var gone := []
	for e in s.log:
		match e.art:
			"brand":
				if e.n > 0:
					lines.append(["%s: %d Essen gehen verloren." % [R.L[e.k].name, e.n], T.RUST.lightened(0.3)])
			"wunde":
				lines.append(["%s: %s ist verwundet." % [source_name(e.quelle), person_name(s, e.id)], T.RUST.lightened(0.3)])
				harm = true
			"tod":
				lines.append(["%s: %s stirbt." % [source_name(e.quelle), person_name(s, e.id)], T.RUST.lightened(0.15)])
				harm = true; dead = true
			"heil":
				lines.append(["%s ist am Feuer geheilt." % person_name(s, e.id), T.OLIVE.lightened(0.35)])
			"frost":
				lines.append(["Frost: Das Feuer wärmt %s, heilt aber nicht." % person_name(s, e.id), T.PAPER_DIM])
			"zaeh":
				lines.append(["%s: %s ist zäh, die Wunde prallt ab." % [source_name(e.quelle), person_name(s, e.id)], T.OLIVE.lightened(0.35)])
			"essen":
				if e.fehlt > 0:
					lines.append(["Essenstag: %d Esser, Vorrat %d. Es fehlen %d." % [e.esser, e.vor, e.fehlt], T.RUST.lightened(0.3)])
				else:
					lines.append(["Essenstag: %d Esser, alle satt. Es bleiben %d." % [e.esser, e.vor - e.esser], T.PAPER])
			"bleibt":
				stay.append("%s (noch %d)" % [R.L[e.k].name, e.left])
			"verfallen":
				gone.append(str(R.L[e.k].name))
			"abzug":
				lines.append(["%s zieht ab, ungeschlagen (noch %d)." % [R.L[e.k].name, e.left], T.PAPER_DIM])
	if not harm:
		lines.push_front(["Niemand kommt zu Schaden.", T.PAPER])
	if not stay.is_empty():
		lines.append(["Bleibt liegen: %s." % ", ".join(stay), T.OCHRE])
	if not gone.is_empty():
		lines.append(["Verfallen: %s." % ", ".join(gone), T.PAPER_DIM])
	if s.lost:
		lines.append(["Weniger als %d sind noch auf den Beinen." % int(R.K.min_spielbar), T.RUST.lightened(0.15)])
	var z: Dictionary = R.K.zeiten[R.season_index(day)]
	var o := Overlay.open(table, "Abend von Tag %d" % ((day - 1) % int(R.K.tage_je_zeit) + 1), "%s · Tag %d von %d" % [z.name, day, R.days_total()], T.OCHRE)
	for l in lines:
		o.add_line(l[0], l[1], 30 if lines.size() <= 6 else (25 if lines.size() <= 9 else (21 if lines.size() <= 11 else 18)))
	o.add_button("Weiter" if not (s.won or s.lost) else "Zum Ergebnis", 0)
	await _pick(table, o, "abend_tag%d" % day)
