extends Control
## Titel, Tisch, Ergebnis. Zeichnet Dauer und Ausgang jedes Laufs auf.

const Probe = preload("res://ui/probe.gd")
const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const Table = preload("res://ui/table.gd")
const Overlay = preload("res://ui/overlay.gd")
const Sfx = preload("res://ui/sfx.gd")
const Title = preload("res://ui/title.gd")

var sfx: Node
var table: Control
var screen: Control
var result: Control
var started_ms := 0
var session_ms := 0
var stats := {"n": 0, "siege": 0, "beste": 0}
var foto_dir := ""

func _ready() -> void:
	R.setup()
	randomize()
	sfx = Sfx.new()
	add_child(sfx)
	session_ms = Time.get_ticks_msec()
	_load_stats()
	var args := OS.get_cmdline_user_args()
	if args.size() >= 2 and args[0] == "--fotos":
		foto_dir = args[1]
		DirAccess.make_dir_recursive_absolute(foto_dir)
		load("res://tools/fotolauf.gd").run(self)
	else:
		show_title()

func _load_stats() -> void:
	if FileAccess.file_exists("user://laeufe.json"):
		var d = JSON.parse_string(FileAccess.get_file_as_string("user://laeufe.json"))
		if d is Dictionary:
			for k in stats:
				stats[k] = int(d.get(k, 0))

func _save_stats() -> void:
	if foto_dir != "":
		return
	var f := FileAccess.open("user://laeufe.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(stats))
		f.close()

## Leute, für die ein gemaltes Porträt vorliegt.
func available() -> Array:
	var out := []
	for k in R.M:
		if T.has_portrait(k):
			out.append(k)
	return out

func clear() -> void:
	if result != null and is_instance_valid(result):
		result.queue_free()
	result = null
	if screen:
		screen.queue_free()
	screen = null
	table = null

func show_title() -> void:
	clear()
	screen = Title.build(self)
	add_child(screen)

func start_run(seed_value: int, auto: bool = false, random_start: bool = false) -> void:
	clear()
	R.setup()
	started_ms = Time.get_ticks_msec()
	table = Table.new()
	table.sfx = sfx
	table.auto = auto
	if auto:
		table.shot = shot
	screen = table
	add_child(table)
	table.finished.connect(show_result)
	if (foto_dir == "" or "--aufzeichnen" in OS.get_cmdline_user_args()) and not auto:
		Probe.begin(seed_value)
	else:
		Probe.end()
	table.start(seed_value, random_start, available())

func show_result(s: Dictionary) -> void:
	_log(s, "ende")
	Probe.note("ende", {"gewonnen": s.won, "wertung": R.score(s), "tote": s.deaths, "besiegt": s.bosses, "dauer_min": snappedf((Time.get_ticks_msec() - started_ms) / 60000.0, 0.1), "alle_leute": Probe.names(s, range(s.people.size()))}, s)
	Probe.end()
	var sc := R.score(s)
	if foto_dir == "":
		stats.n += 1
		stats.siege += 1 if s.won else 0
		stats.beste = max(stats.beste, sc)
		_save_stats()
	sfx.play("sieg" if s.won else "niederlage")
	var day: int = min(s.day, R.days_total()) if s.won else s.lost_day
	var z: Dictionary = R.K.zeiten[R.season_index(day)]
	var o := Overlay.open(self, "Das Jahr ist geschafft" if s.won else "Die Siedlung ist verloren", "", T.OCHRE if s.won else T.RUST.lightened(0.15))
	if s.won:
		o.add_line("24 Tage überstanden.", T.PAPER_DIM, 26)
		T.flash(self, T.OCHRE, 0.4, 0.8)
		var fest := o.create_tween()
		for i in range(14):
			fest.tween_callback(func() -> void:
				T.burst(o, Vector2(randf_range(200, 1720), randf_range(120, 520)), [T.OCHRE, T.RUST, T.OLIVE.lightened(0.3), T.PAPER][randi() % 4], 18))
			fest.tween_interval(0.22)
	else:
		o.add_line("%s, Tag %d von %d. Weniger als %d waren noch auf den Beinen." % [z.name, day, R.days_total(), int(R.K.min_spielbar)], T.RUST.lightened(0.3), 26)
	o.add_line("%d Leute leben, %d sind gestorben." % [R.living(s).size(), s.deaths])
	o.add_heads(s)
	var beaten := []
	for zz in R.K.zeiten:
		if zz.boss in s.bosses:
			beaten.append(str(R.L[zz.boss].name))
	o.add_line("Besiegt: %s." % ", ".join(beaten) if not beaten.is_empty() else "Kein Gegner besiegt.", T.OLIVE.lightened(0.3) if not beaten.is_empty() else T.PAPER_DIM)
	var train := 0
	for p in s.people:
		train += p.aus.size()
	o.add_line("%d %s, %d %s, Vorrat %d." % [s.masters.size(), "Werkstatt" if s.masters.size() == 1 else "Werkstätten", train, "Ausbildung" if train == 1 else "Ausbildungen", s.food], T.PAPER, 26)
	o.add_line("Wertung: %d" % sc, T.OCHRE, 44)
	o.add_line("Bisher beste Wertung: %d · %d Läufe · %d Siege" % [stats.beste, stats.n, stats.siege], T.PAPER_DIM, 22)
	o.add_button("Noch einmal", 0)
	o.add_button("Zum Titel", 1, T.STONE)
	result = o
	if foto_dir != "":
		return
	var pick: int = await o.picked
	if pick == 0:
		start_run(randi(), false, stats.n > 0)
	else:
		show_title()

func _log(s: Dictionary, why: String) -> void:
	if foto_dir != "":
		return
	var f := FileAccess.open("user://proben.jsonl", FileAccess.READ_WRITE if FileAccess.file_exists("user://proben.jsonl") else FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify({"zeit": Time.get_datetime_string_from_system(), "anlass": why, "lauf": stats.n + 1,
		"dauer_s": (Time.get_ticks_msec() - started_ms) / 1000, "sitzung_s": (Time.get_ticks_msec() - session_ms) / 1000,
		"tag": s.get("day", 0), "geschafft": s.get("won", false), "wertung": R.score(s) if not s.is_empty() else 0,
		"gegner": s.get("bosses", []), "meister": s.get("masters", []).size()}))
	f.close()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and table != null and not table.s.is_empty() and not (table.s.won or table.s.lost):
		_log(table.s, "abbruch")

func _unhandled_key_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and ev.keycode == KEY_F11:
		var w := get_window()
		w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [foto_dir, n])
	print("FOTO ", n)
