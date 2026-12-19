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
	familien = HBoxContainer.new()
	familien.add_theme_constant_override("separation", 2)
	reihe.add_child(familien)
	haeuser = HBoxContainer.new()
	haeuser.add_theme_constant_override("separation", 10)
	reihe.add_child(haeuser)
	titel = Stil.text("", 26, Stil.BEIN, 800)
	titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titel.position = Vector2(560, 18)
	titel.size = Vector2(800, 40)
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
			var w: Control = Wert.neu(str(fam.get("zeichen", "mensch")), Stil.FAMILIE.get(id, Stil.BEIN), "%s|%s" % [fam.get("name", id), fam.get("text", "")], 24)
			familien.add_child(w)
			_familie[id] = w
		_familie[id].visible = anzahl > 0
		_familie[id].setze(str(anzahl))
	var da := {}
	for haus: Dictionary in h:
		da[haus.id] = true
		if not _haus.has(haus.id):
			var z := Wert.neu(str(haus.get("zeichen", "haus")) if haus.get("zeichen", "") != "" else "haus", Stil.GOLD, "%s|%s" % [haus.get("name", ""), haus.get("text", "")], 30)
			z.custom_minimum_size = Vector2(46, 48)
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
