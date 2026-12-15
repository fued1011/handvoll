extends RefCounted
## Zeichnet eine Probe des Auftraggebers auf: jeden Zug, jede Wahl, jeden Abend.
## Eine Datei je Lauf in <Projektordner>/proben/, eine JSON-Zeile je Ereignis.

const R = preload("res://core/rules.gd")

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

static func begin(seed_value: int) -> void:
	end()
	DirAccess.make_dir_recursive_absolute(_dir())
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	_file = FileAccess.open(_dir().path_join("lauf_%s.jsonl" % stamp), FileAccess.WRITE)
	_start_ms = Time.get_ticks_msec()
	_last_ms = _start_ms
	note("start", {"zeit": Time.get_datetime_string_from_system(), "seed": seed_value, "stand": _stand()})

static func end() -> void:
	if _file != null:
		_file.close()
	_file = null

static func active() -> bool:
	return _file != null

## Schlüssel der Menschen zu einer Liste von Nummern.
static func names(s: Dictionary, ids: Array) -> Array:
	var out := []
	for id in ids:
		var p: Dictionary = s.people[id]
		var n: String = p.k
		if p.w > 0:
			n += "*"
		if not p.aus.is_empty():
			n += "+" + "+".join(p.aus)
		out.append(n)
	return out

static func lagen(s: Dictionary) -> Array:
	var out := []
	for l in s.lagen:
		out.append("%s:%d" % [l.k, int(l.left)])
	return out

## Lage des Spiels in Kurzform, hängt an jedem Ereignis.
static func snap(s: Dictionary) -> Dictionary:
	return {"tag": s.day, "vorrat": int(s.food), "handlungen": int(s.actions), "hand": names(s, s.hand),
		"lagen": lagen(s), "leute": R.living(s).size(), "spielbar": R.playable_count(s)}

static func note(kind: String, data: Dictionary, s: Dictionary = {}) -> void:
	if _file == null:
		return
	var now := Time.get_ticks_msec()
	var e := {"art": kind, "t": snappedf((now - _start_ms) / 1000.0, 0.1), "sek": snappedf((now - _last_ms) / 1000.0, 0.1)}
	_last_ms = now
	e.merge(data)
	if not s.is_empty():
		e["lage_des_spiels"] = snap(s)
	_file.store_line(JSON.stringify(e))
	_file.flush()
