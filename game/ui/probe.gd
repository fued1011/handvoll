extends RefCounted
## Zeichnet eine Probe des Auftraggebers auf: jeden Zug, jede Wahl, jeden Abend.
## Eine Datei je Lauf in <Projektordner>/proben/, eine JSON-Zeile je Ereignis.

static var _file: FileAccess = null
static var _last_ms := 0
static var _start_ms := 0

static func _dir() -> String:
	return ProjectSettings.globalize_path("res://").path_join("../proben").simplify_path()

static func _stand() -> String:
	var git := ProjectSettings.globalize_path("res://").path_join("../.git").simplify_path()
	var head := FileAccess.get_file_as_string(git.path_join("HEAD")).strip_edges()
	if head.begins_with("ref: "):
		head = FileAccess.get_file_as_string(git.path_join(head.substr(5))).strip_edges()
	return head.substr(0, 7)

static func begin(data: Dictionary) -> void:
	end()
	DirAccess.make_dir_recursive_absolute(_dir())
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	_file = FileAccess.open(_dir().path_join("lauf_%s.jsonl" % stamp), FileAccess.WRITE)
	_start_ms = Time.get_ticks_msec()
	_last_ms = _start_ms
	var e := {"zeit": Time.get_datetime_string_from_system(), "stand": _stand(), "fassung": "fruehling"}
	e.merge(data, true)
	note("start", e)

static func end() -> void:
	if _file != null:
		_file.close()
	_file = null

## kind: start, morgen, zug, hilfe, feuer, scheune, neu, wahl, abend, halt, ende.
static func note(kind: String, data: Dictionary, lauf: RefCounted = null, d: RefCounted = null) -> void:
	if _file == null:
		return
	var now := Time.get_ticks_msec()
	var e := {"art": kind, "t": snappedf((now - _start_ms) / 1000.0, 0.1), "dt": snappedf((now - _last_ms) / 1000.0, 0.1)}
	_last_ms = now
	if lauf != null:
		e["tag"] = lauf.tag
		e["gesund"] = lauf.gesund()
		e["leute"] = "".join(lauf.typ)
		e["wund"] = "".join(lauf.wund.map(func(w): return str(w)))
		e["essen"] = lauf.essen
	if d != null:
		e["essen"] = d.essen
		e["rest"] = [d.rest["G"], d.rest["A"], d.rest["B"], d.rest["Z"]]
		e["handlungen"] = d.handlungen
		e["hand"] = "".join(d.hand.map(func(p): return lauf.typ[p]))
	e.merge(data)
	_file.store_line(JSON.stringify(e))
	_file.flush()
