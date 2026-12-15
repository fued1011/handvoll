extends Control
## Titel, Tisch, Ergebnis. Zeichnet Dauer und Neustarts jeder Probe auf.

const R = preload("res://core/rules.gd")
const B = preload("res://core/bots.gd")
const T = preload("res://ui/theme.gd")
const Table = preload("res://ui/table.gd")
const Overlay = preload("res://ui/overlay.gd")
const Sfx = preload("res://ui/sfx.gd")

var sfx: Node
var table: Control
var screen: Control
var runs := 0
var started_ms := 0
var session_ms := 0
var foto_dir := ""
var variant := ""
var result: Control

func _ready() -> void:
	R.setup()
	randomize()
	sfx = Sfx.new()
	add_child(sfx)
	session_ms = Time.get_ticks_msec()
	var args := OS.get_cmdline_user_args()
	if args.size() >= 2 and args[0] == "--fotos":
		foto_dir = args[1]
		DirAccess.make_dir_recursive_absolute(foto_dir)
		_fotos()
	else:
		show_title()

func _clear() -> void:
	if result != null and is_instance_valid(result):
		result.queue_free()
	result = null
	if screen:
		screen.queue_free()
	screen = null
	table = null

func show_title() -> void:
	_clear()
	screen = Control.new()
	screen.size = Vector2(1920, 1080)
	add_child(screen)
	var keys := ["hedda", "yrsa", "oswin", "mila", "rik"]
	for i in range(keys.size()):
		var holder := Control.new()
		holder.position = Vector2(150 + i * 330, 110)
		holder.size = Vector2(300, 400)
		holder.pivot_offset = holder.size / 2
		holder.rotation = [-0.05, 0.03, -0.02, 0.04, -0.03][i]
		screen.add_child(holder)
		var mat := T.panel(T.PAPER, T.INK, 8, 16)
		mat.size = holder.size
		holder.add_child(mat)
		var pic := T.crop("res://art/menschen/%s.jpg" % keys[i], Vector2(284, 384), 0.0)
		pic.position = Vector2(8, 8)
		holder.add_child(pic)
	var t := T.label("HANDVOLL", 150, T.PAPER, 900)
	t.position = Vector2(0, 540); t.size = Vector2(1920, 170)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.label_settings.outline_size = 24
	t.label_settings.outline_color = T.INK
	screen.add_child(t)
	var sub := T.label("Acht Leute. Sechs Tage. Am sechsten kommt der Räuberhauptmann.", 32, T.OCHRE, 700)
	sub.position = Vector2(0, 720); sub.size = Vector2(1920, 50)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	screen.add_child(sub)
	var ask := T.label("Welche Fassung willst du spielen?", 24, T.PAPER_DIM, 700)
	ask.position = Vector2(0, 790); ask.size = Vector2(1920, 34)
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	screen.add_child(ask)
	var opts := [["Wie bisher", "", "Fünf Leute auf der Hand, drei Handlungen."], ["Nachziehen", "nachzug", "Vier Leute auf der Hand. Nach jedem Zug kommt ein neuer nach."]]
	for i in range(2):
		var b := T.button(opts[i][0], 36, T.RUST if i == 0 else T.OLIVE)
		b.position = Vector2(470 + i * 520, 836); b.size = Vector2(460, 92)
		var v: String = opts[i][1]
		b.pressed.connect(func(): sfx.play("klick"); start_run(randi(), v))
		screen.add_child(b)
		var d := T.label(opts[i][2], 19, T.PAPER, 600)
		d.position = Vector2(440 + i * 520, 940); d.size = Vector2(520, 30)
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		screen.add_child(d)

func start_run(seed_value: int, variant_: String = "") -> void:
	_clear()
	variant = variant_
	R.setup()
	if variant == "nachzug":
		R.K.hand = 4
		R.K.nachzug = 1
	runs += 1
	started_ms = Time.get_ticks_msec()
	table = Table.new()
	table.sfx = sfx
	screen = table
	add_child(table)
	table.finished.connect(show_result)
	table.start(seed_value)

func show_result(s: Dictionary) -> void:
	_log(s, "ende")
	sfx.play("sieg" if s.won else "niederlage")
	var o := Overlay.open(self, "Der Frühling ist geschafft" if s.won else "Die Siedlung ist verloren", "", T.OCHRE if s.won else T.RUST.lightened(0.15))
	var alive := R.living(s).size()
	o.add_line("Tag %d von %d" % [min(s.day, int(R.K.tage)), int(R.K.tage)], T.PAPER_DIM, 26)
	o.add_line("%d Leute leben, %d sind gestorben." % [alive, s.deaths])
	o.add_line("Vorrat: %d Essen." % s.food)
	if s.lost:
		o.add_line("Weniger als %d waren noch auf den Beinen." % int(R.K.min_spielbar), T.RUST.lightened(0.3))
	elif s.boss_done:
		o.add_line("Der Räuberhauptmann ist besiegt.", T.OLIVE.lightened(0.3))
	else:
		o.add_line("Der Räuberhauptmann ist nicht besiegt, aber ihr steht noch.", T.PAPER_DIM)
	o.add_line("Wertung: %d" % R.score(s), T.OCHRE, 44)
	if variant == "nachzug":
		o.add_line("Fassung Nachziehen. Zum Vergleich: stumpf gespielt rund 34, sehr gut rund 44.", T.PAPER_DIM, 22)
	else:
		o.add_line("Fassung wie bisher. Zum Vergleich: stumpf gespielt rund 25, sehr gut rund 33.", T.PAPER_DIM, 22)
	o.add_button("Noch einmal", 0)
	o.add_button("Zum Titel", 1, T.STONE)
	result = o
	if foto_dir != "":
		return
	var pick: int = await o.picked
	if pick == 0:
		start_run(randi(), variant)
	else:
		show_title()

func _log(s: Dictionary, why: String) -> void:
	var f := FileAccess.open("user://proben.jsonl", FileAccess.READ_WRITE if FileAccess.file_exists("user://proben.jsonl") else FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify({"zeit": Time.get_datetime_string_from_system(), "anlass": why, "lauf": runs, "fassung": variant if variant != "" else "bisher",
		"dauer_s": (Time.get_ticks_msec() - started_ms) / 1000, "sitzung_s": (Time.get_ticks_msec() - session_ms) / 1000,
		"tag": s.get("day", 0), "geschafft": s.get("won", false), "wertung": R.score(s) if not s.is_empty() else 0}))
	f.close()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and table != null and not table.s.is_empty() and not (table.s.won or table.s.lost):
		_log(table.s, "abbruch")

func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [foto_dir, n])
	print("FOTO ", n)

## Zieht eine Karte mit echten Mausereignissen auf eine Lage.
func _drag(card: Control, lage: Control) -> void:
	var a: Vector2 = card.global_position + card.size / 2
	var b: Vector2 = lage.global_position + lage.size / 2
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT; press.pressed = true; press.position = a; press.global_position = a
	Input.parse_input_event(press)
	for i in range(1, 9):
		var mo := InputEventMouseMotion.new()
		mo.position = a.lerp(b, i / 8.0); mo.global_position = mo.position; mo.relative = (b - a) / 8.0
		Input.parse_input_event(mo)
		await get_tree().process_frame
	await _shot("05_ziehen")
	var rel := InputEventMouseButton.new()
	rel.button_index = MOUSE_BUTTON_LEFT; rel.pressed = false; rel.position = b; rel.global_position = b
	Input.parse_input_event(rel)
	await get_tree().create_timer(0.8).timeout

## Spielt einen Frühling über die Bedienfunktionen des Tischs und macht Bilder.
func _fotos() -> void:
	show_title()
	await get_tree().create_timer(0.5).timeout
	await _shot("01_titel")
	# Fassung Nachziehen: Hand bleibt nach einem Zug bei vier
	start_run(7, "nachzug")
	await get_tree().create_timer(0.6).timeout
	await _shot("20_nachzug_tag1")
	var nm: Array = B.legal(table.s)[0]
	await table.do_play(nm[0], nm[1], -1)
	await get_tree().create_timer(0.5).timeout
	print("NACHZUGTEST hand=%d handlungen=%d" % [table.s.hand.size(), table.s.actions])
	await _shot("21_nachzug_nach_zug")
	start_run(7)
	table.auto = true
	table.shot = _shot
	await get_tree().create_timer(0.5).timeout
	var Flow = load("res://ui/flow.gd")
	# Klicktest: Auswahl mit echtem Mausklick, ohne automatische Wahl
	table.auto = false
	table.s.offer = table.s.pool.slice(0, 3)
	table.s.pending = "neu"
	Flow.resolve_pending(table)
	await get_tree().create_timer(0.5).timeout
	for pos in [Vector2(960, 480), Vector2(700, 480)]:
		for down in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = down; ev.position = pos; ev.global_position = pos
			Input.parse_input_event(ev)
			await get_tree().process_frame
		await get_tree().create_timer(0.3).timeout
		if table.s.pending == "":
			break
	print("KLICKTEST neuankoemmling pending='%s' leute=%d" % [table.s.pending, table.s.people.size()])
	table.auto = true
	table.s.offer = table.s.pool.slice(0, 3)
	table.s.pending = "neu"
	await Flow.resolve_pending(table)
	table.s.pending = "meister"
	await Flow.resolve_pending(table)
	table.smith_on = true
	table.refresh()
	await get_tree().create_timer(0.3).timeout
	await _shot("06_mit_schmiede")
	# Nachtest: Neuaufbau mitten in der Zuganimation darf den Tisch nicht einfrieren
	var mv: Array = B.legal(table.s)[0]
	table.do_play(mv[0], mv[1], -1)
	await get_tree().create_timer(0.08).timeout
	table.refresh()
	await get_tree().create_timer(2.0).timeout
	print("NACHTEST busy=%s" % table.busy)
	# Gret heilt, Merker nach Hedda, abgelehnter Zug, Hungerwahl, Niederlage
	start_run(7)
	table.auto = true
	table.shot = _shot
	await get_tree().create_timer(0.3).timeout
	var t: Dictionary = table.s
	t.hand = []; t.deck = []
	for id in range(t.people.size()):
		if t.people[id].k in ["gret", "oswin", "hedda", "mila", "tam"]:
			t.hand.append(id)
		else:
			t.deck.append(id)
	var by := {}
	for id in range(t.people.size()):
		by[t.people[id].k] = id
	t.people[by.oswin].w = 1
	table.refresh()
	table.try_play(by.oswin, 0)
	await get_tree().create_timer(0.2).timeout
	await _shot("07_abgelehnt")
	table.try_play(by.gret, 0)
	await get_tree().create_timer(0.2).timeout
	await _shot("08_gret_fragt")
	await table.do_play(by.gret, 0, by.oswin)
	t.lagen[1].left = 3
	table.refresh()
	var hand_before: int = t.hand.size()
	var deck_before: int = t.deck.size() + t.discard.size()
	await table.do_play(by.oswin, 1, -1)
	await get_tree().create_timer(0.3).timeout
	print("OSWINTEST lage=%s hand %d->%d sichtbar=%d stapel+ablage %d->%d" % [t.lagen.map(func(l): return l.k), hand_before, t.hand.size(), table.hand_cards.size(), deck_before, t.deck.size() + t.discard.size()])
	await _shot("12_oswin_zieht_nach")
	t.lagen.insert(1, {"k": "fischgrund", "art": "arbeit", "left": 4, "absorb": 0})
	table.refresh()
	t.lagen[1].left = 2
	table.refresh()
	table.do_play(by.tam, 1, -1)
	await get_tree().create_timer(0.42).timeout
	await _shot("10_erledigt")
	await get_tree().create_timer(1.2).timeout
	await _shot("11_nach_erledigt")
	await table.do_play(by.hedda, t.lagen.size() - 1, -1)
	await get_tree().create_timer(0.3).timeout
	await _shot("09_merker_nach_hedda")
	t.day = 3; t.food = 4
	table.refresh()
	await table.end_day()
	await get_tree().create_timer(0.8).timeout
	await _shot("98_niederlage")
	start_run(7)
	table.auto = true
	table.shot = _shot
	await get_tree().create_timer(0.5).timeout
	await _shot("02_tag1")
	var first := true
	while not (table.s.won or table.s.lost):
		var s: Dictionary = table.s
		var moves := B.legal(s)
		if moves.is_empty() or s.played.size() >= 6:
			var f := B.fire_smart(s)
			if f >= 0:
				table.set_fire(f)
			await get_tree().create_timer(0.2).timeout
			await _shot("tag%d_vor_abend" % s.day)
			await table.end_day()
			await get_tree().create_timer(0.3).timeout
			if not (table.s.won or table.s.lost):
				await _shot("tag%d_morgen" % table.s.day)
			continue
		var best: Array = moves[0]
		for m in moves:
			if B._greedy_key(s, m) > B._greedy_key(s, best):
				best = m
		if first:
			first = false
			table.selected = best[0]
			table.refresh()
			table.lage_cards[best[1]].preview(max(int(s.lagen[best[1]].left) - R.amount(s, best[0], best[1], false), 0), int(s.lagen[best[1]].left))
			await _shot("03_vorschau")
		if s.day == 2 and s.played.is_empty() and table.hand_cards.has(best[0]):
			await _drag(table.hand_cards[best[0]], table.lage_cards[best[1]])
		else:
			await table.do_play(best[0], best[1], B.heal_target(s))
		await get_tree().create_timer(0.15).timeout
		if s.day == 1:
			await _shot("04_nach_zug_%d" % s.played.size())
			await get_tree().create_timer(1.0).timeout
	await get_tree().create_timer(0.6).timeout
	await _shot("99_ergebnis")
	print("FOTOS OK")
	_clear()
	T._fonts.clear()
	T._tex.clear()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()
