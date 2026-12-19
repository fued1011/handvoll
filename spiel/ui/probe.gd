extends RefCounted
## Zeichnet eine Probe des Auftraggebers auf: eine Datei je Lauf in <Projektordner>/../proben/, eine JSON-Zeile je Ereignis.

static var aus := false               # im automatischen Durchlauf wird nicht aufgezeichnet
static var _datei: FileAccess = null
static var _zuletzt := 0
static var _start := 0

static func _ordner() -> String:
	return ProjectSettings.globalize_path("res://").path_join("../proben").simplify_path()

static func _stand() -> String:
	var git := ProjectSettings.globalize_path("res://").path_join("../.git").simplify_path()
	var head := FileAccess.get_file_as_string(git.path_join("HEAD")).strip_edges()
	if head.begins_with("ref: "):
		head = FileAccess.get_file_as_string(git.path_join(head.substr(5))).strip_edges()
	return head.substr(0, 7)

static func beginn(daten: Dictionary) -> void:
	ende()
	if aus:
		return
	DirAccess.make_dir_recursive_absolute(_ordner())
	var stempel := Time.get_datetime_string_from_system().replace(":", "-")
	_datei = FileAccess.open(_ordner().path_join("lauf_%s.jsonl" % stempel), FileAccess.WRITE)
	_start = Time.get_ticks_msec()
	_zuletzt = _start
	var e := {"zeit": Time.get_datetime_string_from_system(), "stand": _stand(), "fassung": "neu"}
	e.merge(daten, true)
	notiz("start", e)

static func ende() -> void:
	if _datei != null:
		_datei.close()
	_datei = null

static func dauer() -> float:
	return snappedf((Time.get_ticks_msec() - _start) / 1000.0, 0.1)

## art: start, weg, karte, runde, kampfende, beute, haus, mahlzeit, zuzug, schmiede, rast, ereignis, haendler, ende.
static func notiz(art: String, daten: Dictionary, kopf: Dictionary = {}) -> void:
	if _datei == null:
		return
	var jetzt := Time.get_ticks_msec()
	var e := {"art": art, "t": snappedf((jetzt - _start) / 1000.0, 0.1), "dt": snappedf((jetzt - _zuletzt) / 1000.0, 0.1)}
	_zuletzt = jetzt
	for f: String in ["dorf_leben", "essen", "menschen", "befehle", "verwundete", "tote", "reihe"]:
		if kopf.has(f):
			e[f] = kopf[f]
	e.merge(daten)
	_datei.store_line(JSON.stringify(e))
	_datei.flush()

## Kurzfassung eines Kampfstands für eine Zeile.
static func kampfstand(a: Dictionary) -> Dictionary:
	var bahnen: Array = []
	for b: Dictionary in a.get("bahnen", []):
		var m: Variant = b.get("mensch")
		var g: Variant = b.get("angreifer")
		bahnen.append([("%s %d/%d" % [m.id, m.angriff, m.leben]) if m != null else "", ("%s %d/%d z%d" % [g.id, g.angriff, g.leben, g.zaehler]) if g != null else ""])
	return {"runde": a.get("runde", 0), "dorf_leben": a.get("dorf_leben", 0), "essen": a.get("essen", 0), "bahnen": bahnen,
		"wartende": a.get("wartende", []).size(), "hand": a.get("hand", []).map(func(k: Dictionary) -> String: return k.id)}
