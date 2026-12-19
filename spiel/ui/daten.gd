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

## Wert einer dauerhaften Eigenschaft (Panzer 1, Dornen 2) aus den Rohdaten der Karte oder des Angreifers, 0 = ohne Zahl.
static func wert(e: Dictionary, wort: String, feind: bool) -> int:
	var i: Variant = inhalt()
	if i == null:
		return 0
	var roh: Dictionary = {}
	if feind:
		var tab: Dictionary = i.tabelle("angreifer")
		roh = tab.get(e.get("id", ""), {})
		for ph: Dictionary in roh.get("phasen", []):
			if ph.get("name", "") == e.get("name", ""):
				roh = ph
	else:
		roh = i.tabelle("karten").get(e.get("id", ""), {})
	return int(roh.get(wort, 0))

## Familie einer Karte: {id, name, text, zeichen} oder leer.
static func familie(id: String) -> Dictionary:
	var i: Variant = inhalt()
	if id == "" or i == null or not i.has_method("familien"):
		return {}
	return i.familien().get(id, {})
