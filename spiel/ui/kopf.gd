extends Control
## Kopfleiste des Laufs: Dorfleben, Essen, Stapel (klickbar), Häuser, in der Mitte der Ort.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Wert := preload("res://ui/wert.gd")
const Daten := preload("res://ui/daten.gd")

signal stapel_gewuenscht

var dorf: Control
var essen: Control
var leute: Control
var titel: Label
var rechts: Label
var haeuser: HBoxContainer
var _haus := {}
var familien: HBoxContainer
var stufe: Control
var _familie := {}

func _init() -> void:
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	custom_minimum_size = Vector2(1920, 76)
	size = Vector2(1920, 76)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var reihe := HBoxContainer.new()
	reihe.position = Vector2(40, 12)
	reihe.add_theme_constant_override("separation", 34)
	add_child(reihe)
	dorf = Wert.neu("herz", Stil.ROT, "Dorf|Fällt es auf 0, ist der Lauf verloren.")
	essen = Wert.neu("brot", Stil.GOLD, "Essen|Nach jedem Kampf isst jeder Mensch. Essen ist auch dein Geld.")
	leute = Wert.neu("karte", Stil.BEIN, "Stapel|Alle deine Menschen und Befehle.")
	leute.klickbar = true
	leute.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	leute.geklickt.connect(func() -> void: stapel_gewuenscht.emit())
	for w: Control in [dorf, essen, leute]:
		reihe.add_child(w)
	stufe = Wert.neu("krone", Stil.ROT.lightened(0.2), "", 30)
	stufe.visible = false
	reihe.add_child(stufe)
	familien = HBoxContainer.new()
	familien.add_theme_constant_override("separation", 10)
	reihe.add_child(familien)
	haeuser = HBoxContainer.new()                           # Häuser rechtsbündig vor den Ton-Schaltern, nie unter dem Titel
	haeuser.add_theme_constant_override("separation", 0)
	haeuser.alignment = BoxContainer.ALIGNMENT_END
	haeuser.position = Vector2(1090, 12)
	haeuser.size = Vector2(700, 52)
	add_child(haeuser)
	titel = Stil.text("", 26, Stil.BEIN, 800)               # Name des Kampfs: eigene Zeile unter der Leiste, im Himmel des Schlachtfelds
	titel.label_settings.outline_size = 8
	titel.label_settings.outline_color = Stil.TINTE
	titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titel.position = Vector2(460, 66)
	titel.size = Vector2(1000, 40)
	add_child(titel)
	rechts = Stil.text("", 24, Stil.BEIN_MATT, 700)
	rechts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rechts.position = Vector2(1380, 20)
	rechts.size = Vector2(500, 40)
	add_child(rechts)

func _draw() -> void:
	for i in 8:
		draw_rect(Rect2(0, i * 11.0, size.x, 11.0), Color(0.03, 0.04, 0.06, 0.8 * (1.0 - i / 8.0)))

## k = lauf.kopf(), h = lauf.haeuser_ansicht()
func setze(k: Dictionary, h: Array = []) -> void:
	setze_dorf(int(k.get("dorf_leben", 0)), int(k.get("dorf_leben_max", 0)))
	essen.setze(str(int(k.get("essen", 0))))
	var wund := int(k.get("verwundete", 0))
	leute.setze(str(int(k.get("menschen", 0)) + int(k.get("befehle", 0))))
	leute.tooltip_text = "Stapel|%d Menschen, %d Befehle%s" % [int(k.get("menschen", 0)), int(k.get("befehle", 0)), (", %d verwundet" % wund) if wund > 0 else ""]
	for id: String in k.get("familien", {}):                 # Familien im Stapel: Zeichen in Familienfarbe mit Anzahl
		var anzahl := int(k.familien[id])
		if not _familie.has(id):
			var fam: Dictionary = Daten.familie(id)
			var w: Control = Wert.neu(str(fam.get("zeichen", "mensch")), Stil.FAMILIE.get(id, Stil.BEIN), "%s|%s" % [fam.get("name", id), fam.get("text", "")], 30)
			w.scheibe = true
			familien.add_child(w)
			_familie[id] = w
		_familie[id].visible = anzahl > 0
		_familie[id].setze(str(anzahl))
	var st := int(k.get("stufe", 0))                         # Stufe des Laufs mit allen Regeln bis dorthin im Hinweis
	stufe.visible = st > 0
	if st > 0:
		stufe.setze(str(st))
		var zeilen: PackedStringArray = []
		var i: Variant = Daten.inhalt()
		if i != null and i.has_method("stufen"):
			for s: Dictionary in i.stufen():
				if int(s.get("stufe", 0)) >= 1 and int(s.get("stufe", 0)) <= st:
					zeilen.append("%s|%s" % [s.get("name", "Stufe %d" % int(s.stufe)), s.get("text", "")])
		stufe.tooltip_text = "\n".join(zeilen) if not zeilen.is_empty() else "Stufe %d|" % st
	var da := {}
	for haus: Dictionary in h:
		da[haus.id] = true
		if not _haus.has(haus.id):
			var z := Wert.neu(str(haus.get("zeichen", "haus")) if haus.get("zeichen", "") != "" else "haus", Stil.GOLD, "%s|%s" % [haus.get("name", ""), haus.get("text", "")], 30)
			z.custom_minimum_size = Vector2(43, 48)
			z.size = z.custom_minimum_size
			haeuser.add_child(z)
			_haus[haus.id] = z
	for id: String in _haus.keys():
		if not da.has(id):
			_haus[id].queue_free()
			_haus.erase(id)

func setze_dorf(l: int, lmax: int) -> void:
	dorf.setze("%d/%d" % [l, lmax], Stil.ROT.lightened(0.3) if l * 3 <= lmax else Stil.BEIN)

func setze_essen(n: int) -> void:
	essen.setze(str(n))

func blitz_haus(id: String) -> void:
	if _haus.has(id):
		var z: Control = _haus[id]
		z._stoss = 1.0
		z.create_tween().tween_property(z, "_stoss", 0.0, 0.5)
