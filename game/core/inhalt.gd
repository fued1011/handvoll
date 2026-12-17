extends RefCounted
# Lädt Inhalte aus content/. Enthält keine Regeln.

static func lade(name: String) -> Dictionary:
	var f := FileAccess.open("res://content/%s.json" % name, FileAccess.READ)
	if f == null:
		push_error("Inhalt fehlt: %s" % name)
		return {}
	var d = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY:
		push_error("Inhalt nicht lesbar: %s" % name)
		return {}
	return d

static func alles(kapitel: String) -> Dictionary:
	return {"menschen": lade("menschen"), "dinge": lade("dinge"), "haeuser": lade("haeuser"), "kapitel": lade(kapitel)}
