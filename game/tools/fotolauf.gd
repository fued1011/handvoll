extends RefCounted
## Automatischer Durchlauf über die echte Bedienung, mit Bildschirmfotos und
## Nachtests. Aufruf: godot --path game -- --fotos <ordner>

const R = preload("res://core/rules.gd")
const P = preload("res://core/play.gd")
const B = preload("res://core/bots.gd")
const Flow = preload("res://ui/flow.gd")
const Title = preload("res://ui/title.gd")

static func wait(main: Control, sec: float) -> void:
	await main.get_tree().create_timer(sec).timeout

static func click(main: Control, pos: Vector2) -> void:
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = down; ev.position = pos; ev.global_position = pos
		Input.parse_input_event(ev)
		await main.get_tree().process_frame
		await main.get_tree().process_frame

static func by_key(s: Dictionary) -> Dictionary:
	var d := {}
	for id in range(s.people.size()):
		d[s.people[id].k] = id
	return d

## Hand und Stapel für gestellte Fälle festlegen.
## Wartet, bis Startwahl und Morgen vorbei sind und der Tisch Eingaben annimmt.
static func bereit(main: Control) -> void:
	await wait(main, 0.6)
	var guard := 0
	while guard < 100 and is_instance_valid(main.table) and (main.table.busy or main.table.s.pending != ""):
		guard += 1
		await wait(main, 0.2)
	await wait(main, 0.3)

static func deal(table: Control, hand: Array) -> Dictionary:
	var t: Dictionary = table.s
	for k in hand:
		if not by_key(t).has(k):
			R.add_person(t, k, "deck")
			t.pool.erase(k)
	t.hand = []; t.deck = []; t.discard = []
	for id in range(t.people.size()):
		if t.people[id].k in hand:
			t.hand.append(id)
		else:
			t.deck.append(id)
	table.refresh()
	return by_key(t)

static func run(main: Control) -> void:
	main.show_title()
	await wait(main, 1.2)
	await main.shot("01_titel")
	Title.how_to(main.screen)
	await wait(main, 0.5)
	await main.shot("02_wie_es_geht")
	await _klicktest(main)
	await _gestellt(main)
	await _niederlage(main)
	await _saft(main)
	await _jahr(main)
	print("FOTOS OK")
	main.clear()
	main.T._fonts.clear()
	main.T._tex.clear()
	await main.get_tree().process_frame
	await main.get_tree().process_frame
	main.get_tree().quit()

## Auswahl und Ziehen mit echten Mausereignissen, ohne automatische Wahl.
static func _klicktest(main: Control) -> void:
	main.start_run(7, false)
	await wait(main, 2.8)
	var table: Control = main.table
	await main.shot("00_startwahl")
	await click(main, Vector2(960, 450))
	await wait(main, 1.2)
	await main.shot("00_startwahl_2")
	await click(main, Vector2(960, 450))
	await wait(main, 1.2)
	print("STARTWAHL pending='%s' leute=%d" % [table.s.pending, table.s.people.size()])
	print("STARTTEST busy=%s hand=%d" % [table.busy, table.s.hand.size()])
	var a: Vector2 = Vector2.ZERO
	var b: Vector2 = Vector2.ZERO
	var mv: Array = B.legal(table.s)[0]
	var card: Control = table.hand_cards[mv[0]]
	var lage: Control = table.lage_cards[mv[1]]
	a = card.global_position + card.size / 2
	b = lage.global_position + lage.size / 2
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT; press.pressed = true; press.position = a; press.global_position = a
	Input.parse_input_event(press)
	for i in range(1, 9):
		var mo := InputEventMouseMotion.new()
		mo.position = a.lerp(b, i / 8.0); mo.global_position = mo.position; mo.relative = (b - a) / 8.0
		Input.parse_input_event(mo)
		await main.get_tree().process_frame
	await main.shot("03_ziehen")
	var rel := InputEventMouseButton.new()
	rel.button_index = MOUSE_BUTTON_LEFT; rel.pressed = false; rel.position = b; rel.global_position = b
	Input.parse_input_event(rel)
	await wait(main, 1.2)
	print("ZIEHTEST gespielt=%d handlungen=%d" % [table.s.played.size(), table.s.actions])
	await main.shot("04_nach_zug")
	table.s.offer = table.s.pool.slice(0, 3)
	table.s.pending = "neu"
	table.s.day = 2
	table.busy = true
	Flow.resolve_pending(table)
	await wait(main, 0.6)
	await click(main, Vector2(960, 450))
	await wait(main, 0.8)
	await main.shot("04b_tausch")
	var offen: String = table.s.pending
	await click(main, Vector2(960, 923))
	await wait(main, 0.6)
	print("TAUSCHTEST vorher='%s' nachher='%s' lebende=%d" % [offen, table.s.pending, R.living(table.s).size()])
	table.s.day = 1
	print("KLICKTEST neuankoemmling pending='%s' leute=%d" % [table.s.pending, table.s.people.size()])
	table.busy = false
	# Tag beenden mit echtem Klick auf den Knopf, Bericht mit Klick schließen
	var eb: Control = table.side.get_node("Ende")
	table.s.lagen = table.s.lagen.filter(func(l): return l.art != "gefahr")
	table.refresh()
	await wait(main, 0.2)
	eb = table.side.get_node("Ende")
	await click(main, eb.global_position + eb.size / 2)
	await wait(main, 0.9)
	await main.shot("05a_wahl_weg_klick")
	await click(main, Vector2(712, 495))
	await wait(main, 0.4)
	print("WEGTEST plan_morgen='%s'" % str(table.s.plan[1].get("name", "")))
	await wait(main, 1.6)
	await main.shot("05_abendbericht_klick")
	await click(main, Vector2(960, 742))
	await wait(main, 1.5)
	print("ENDETEST tag=%d busy=%s" % [table.s.day, table.busy])

static func _gestellt(main: Control) -> void:
	main.start_run(7, true)
	await bereit(main)
	var table: Control = main.table
	var t: Dictionary = table.s
	# Neuaufbau mitten in der Zuganimation darf nicht einfrieren
	var mv: Array = B.legal(t)[0]
	table.do_play(mv[0], mv[1], -1)
	await wait(main, 0.08)
	table.refresh()
	await wait(main, 2.0)
	print("NACHTEST busy=%s" % table.busy)
	# Verwundeter wird abgelehnt, Gret heilt
	main.start_run(7, true)
	await bereit(main)
	table = main.table
	t = table.s
	var by := deal(table, ["gret", "oswin", "hedda", "mila", "tam"])
	t.actions = 3
	t.people[by.oswin].w = 1
	table.refresh()
	table.try_play(by.oswin, 0)
	await wait(main, 0.3)
	await main.shot("06_abgelehnt")
	table.try_play(by.gret, 0)
	await wait(main, 0.2)
	await main.shot("07_gret_fragt")
	await table.do_play(by.gret, 0, by.oswin)
	# Oswin erledigt eine Arbeit und zieht nach
	var ai := -1
	for i in range(t.lagen.size()):
		if t.lagen[i].art == "arbeit":
			ai = i
	t.lagen[ai].left = 3
	table.refresh()
	var hb: int = t.hand.size()
	await table.do_play(by.oswin, ai, -1)
	await wait(main, 0.3)
	print("OSWINTEST hand %d->%d" % [hb, t.hand.size()])
	await main.shot("08_oswin_zieht_nach")
	await table.do_play(by.hedda, 0, -1)
	await wait(main, 0.3)
	await main.shot("09_merker_nach_hedda")
	# Werkstatt: Meisterwahl, Umschalten, Einsatz
	main.start_run(7, true)
	await bereit(main)
	table = main.table
	t = table.s
	by = deal(table, ["rik", "oswin", "hedda", "tam", "jorn"])
	t.actions = 3
	t.pending = "meister"
	await Flow.resolve_pending(table)
	R.remove_everywhere(t, t.masters[0])
	t.masters = [by.rik]
	R.remove_everywhere(t, by.rik)
	t.werk_bereit = false
	table.refresh()
	await wait(main, 0.2)
	await main.shot("10a_werkstatt_ruht")
	t.werk_bereit = true
	table.refresh()
	await wait(main, 0.2)
	await main.shot("10_werkstatt_bereit")
	table.toggle_master(0)
	await wait(main, 0.2)
	await main.shot("11_werkstatt_aktiv")
	var gi := 0
	for i in range(t.lagen.size()):
		if t.lagen[i].art == "gefahr":
			gi = i
	var before: int = t.lagen[gi].left
	await table.do_play(by.tam, gi, -1)
	await wait(main, 0.3)
	print("WERKSTATTTEST gefahr %d->%s verbraucht=%s essen=%d" % [before, str(t.lagen[gi].left) if gi < t.lagen.size() and t.lagen[gi].art == "gefahr" else "erledigt", t.masters_used, t.food])
	await main.shot("12_werkstatt_verbraucht")
	# Ausbildung wählen und vergeben
	t.offer = R.K.ausbildungen.keys()
	t.pending = "ausbildung"
	await Flow.resolve_pending(table)
	await wait(main, 0.3)
	await main.shot("13_nach_ausbildung")

## Wirkungen mitten im Flug: Kombo, besiegter Gegner, Einschlag am Abend.
static func _saft(main: Control) -> void:
	main.start_run(7, true)
	await bereit(main)
	var table: Control = main.table
	var t: Dictionary = table.s
	var by := deal(table, ["hedda", "tam", "jorn", "oswin", "mila"])
	t.actions = 3
	table.refresh()
	var gi := 0
	for i in range(t.lagen.size()):
		if t.lagen[i].art == "gefahr":
			gi = i
	await table.do_play(by.hedda, gi, -1)
	table.do_play(by.tam, gi, -1)
	await wait(main, 0.42)
	await main.shot("30_saft_doppelt")
	await wait(main, 1.5)
	main.start_run(7, true)
	await bereit(main)
	table = main.table
	t = table.s
	by = deal(table, ["hedda", "tam", "jorn", "oswin", "mila"])
	t.actions = 3
	t.lagen[0].boss = true
	t.lagen[0].left = 1
	table.refresh()
	table.do_play(by.oswin, 0, -1)
	await wait(main, 0.5)
	await main.shot("31_saft_gegner_besiegt")
	await wait(main, 2.5)
	main.start_run(7, true)
	await bereit(main)
	table = main.table
	t = table.s
	by = deal(table, ["hedda", "tam", "jorn", "oswin", "mila"])
	t.actions = 3
	t.people[by.oswin].kerben = 2
	t.lagen[0].left = 1
	table.refresh()
	await main.shot("34_kerben_auf_karte")
	await table.do_play(by.oswin, 0, -1)
	print("KERBENTEST plus=%s kerben=%d pending='%s'" % [str(t.people[by.oswin].plus), int(t.people[by.oswin].kerben), t.pending])
	main.start_run(11, true)
	await bereit(main)
	table = main.table
	table.s.day = 3
	table.s.food = 2
	table.refresh()
	table.end_day()
	await wait(main, 0.75)
	await main.shot("32_saft_abend_a")
	await wait(main, 0.3)
	var guard := 0
	var seen := false
	while is_instance_valid(table) and table.busy and guard < 300:
		guard += 1
		await wait(main, 0.07)
		if not seen and table.has_meta("einschlag"):
			seen = true
			await wait(main, 0.1)
			await main.shot("33_saft_einschlag")
	await wait(main, 1.0)

static func _niederlage(main: Control) -> void:
	main.start_run(11, true)
	await bereit(main)
	var table: Control = main.table
	table.s.day = 3
	table.s.food = 2
	table.refresh()
	await table.end_day()
	await wait(main, 1.0)
	await main.shot("97_niederlage")

## Ein ganzes Jahr mit dem klugen Bot über die Bedienfunktionen des Tischs.
static func _jahr(main: Control) -> void:
	main.start_run(21, true)
	await bereit(main)
	var table: Control = main.table
	await main.shot("20_tag1")
	# Dieser Durchlauf soll jeden Bildschirm des Jahres erreichen, nicht die Abstimmung messen:
	# Die Auswahlen werden hier blind mit der ersten Möglichkeit beantwortet. Deshalb leichte Zahlen.
	for zi in range(R.K.zeiten.size()):
		R.K.zeiten[zi].stufe = -3
	for k in ["hauptmann", "raubritter", "belagerung", "winterheer"]:
		R.L[k].st = 8
	var shots := [1, 4, 6, 7, 10, 13, 16, 19, 22, 24]
	var guard := 0
	while not (table.s.won or table.s.lost) and guard < 400:
		guard += 1
		var s: Dictionary = table.s
		var mv := B.best_move(s)
		if mv.is_empty():
			var f := B.fire_smart(s)
			if f >= 0:
				table.set_fire(f)
			await wait(main, 0.15)
			if s.day in shots:
				await main.shot("tag%02d_vor_abend" % s.day)
			var day: int = s.day
			await table.end_day()
			await wait(main, 0.3)
			if not (table.s.won or table.s.lost) and table.s.day in shots:
				await main.shot("tag%02d_morgen" % table.s.day)
			if table.s.day == day and not (table.s.won or table.s.lost):
				print("FEHLER tag bleibt stehen ", day)
				break
			continue
		table.masters_on = mv[1].duplicate()
		await table.do_play(mv[0][0], mv[0][1], B.heal_target(s))
		await wait(main, 0.05)
	await wait(main, 1.0)
	var e: Dictionary = table.s
	print("JAHRTEST leichte_zahlen=true tag=%d gewonnen=%s verloren=%s leute=%d meister=%d gegner=%s" % [e.day, e.won, e.lost, R.living(e).size(), e.masters.size(), e.bosses])
	await main.shot("99_ergebnis")
