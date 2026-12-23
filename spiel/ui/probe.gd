class_name Probe
extends RefCounted
## Schreibt mit, wie gespielt wird: eine Datei je Sitzung in proben/, eine Zeile je Ereignis.
static var aus := false
static var _datei: FileAccess = null
static var _start := 0

static func beginne() -> void:
	if aus:
		return
	var orte := [ProjectSettings.globalize_path("res://").path_join("../proben")]
	if OS.has_feature("template"):          # fertige Fassung: neben der .exe, sonst im Nutzerordner
		orte = [OS.get_executable_path().get_base_dir().path_join("Aufzeichnungen"), ProjectSettings.globalize_path("user://Aufzeichnungen")]
	for ordner: String in orte:
		DirAccess.make_dir_recursive_absolute(ordner)
		_datei = FileAccess.open(ordner.path_join("fracht_%s.jsonl" % Time.get_datetime_string_from_system().replace(":", "-")), FileAccess.WRITE)
		if _datei:
			break
	_start = Time.get_ticks_msec()

static func notiere(art: String, d := {}) -> void:
	if aus:
		return
	if _datei == null:
		beginne()
	if _datei == null:
		return
	var z := {"art": art, "t": snappedf((Time.get_ticks_msec() - _start) / 1000.0, 0.1)}
	z.merge(d)
	_datei.store_line(JSON.stringify(z))
	_datei.flush()

static func packung(l: Ladung) -> Array:
	return l.dinge.values().map(func(t: Dictionary) -> Array: return [t.art, t.x, t.y, t.d])
