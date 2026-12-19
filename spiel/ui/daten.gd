extends RefCounted
## Brücke zum Inhalt des Kerns: Erklärungen zu Schlagworten, Zuständen und Absichten für die Hinweise.

static var _inhalt: Variant = null
static var _gesucht := false

static func inhalt() -> Variant:
	if not _gesucht:
		_gesucht = true
		if ResourceLoader.exists("res://core/inhalt.gd"):
			_inhalt = load("res://core/inhalt.gd")
	return _inhalt

## {id, name, text} oder leer.
static func schlagwort(id: String) -> Dictionary:
	var i: Variant = inhalt()
	if i == null:
		return {}
	var s: Variant = i.schlagwort(id)
	return s if s is Dictionary else {}

## Hinweiszeilen "Name|Text" für eine Liste von Schlagwort-ids.
static func zeilen(ids: Array) -> String:
	var z: PackedStringArray = []
	for id: String in ids:
		var s := schlagwort(id)
		if s.get("name", "") != "":
			z.append("%s|%s" % [s.name, s.get("text", "")])
	return "\n".join(z)

## Namen aller Schlagworte einer Karte, für die Hervorhebung im Kartentext.
static func namen(ids: Array) -> PackedStringArray:
	var n: PackedStringArray = []
	for id: String in ids:
		var s := schlagwort(id)
		if s.get("name", "") != "":
			n.append(s.name)
	return n
