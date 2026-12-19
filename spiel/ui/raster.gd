extends ScrollContainer
## Karten als Raster zum Blättern und Anklicken (Stapel ansehen, Schmiede, Händler).

const Karte := preload("res://ui/karte.gd")
const Wahlfeld := preload("res://ui/wahlfeld.gd")

signal geklickt(karte: Dictionary)
signal beruehrt(karte: Dictionary)

var felder: Array[Control] = []
var gitter: GridContainer

func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var rand := MarginContainer.new()
	for seite in ["left", "right", "top", "bottom"]:
		rand.add_theme_constant_override("margin_" + seite, 28)
	rand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(rand)
	gitter = GridContainer.new()
	gitter.add_theme_constant_override("h_separation", 22)
	gitter.add_theme_constant_override("v_separation", 26)
	gitter.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rand.add_child(gitter)

func setze(karten: Array, spalten: int, mass: float, klickbar: bool) -> void:
	for f in felder:
		f.queue_free()
	felder = []
	gitter.columns = spalten
	for k: Dictionary in karten:
		var f: Control = Wahlfeld.neu(Karte.neu(k), mass)
		if klickbar:
			f.geklickt.connect(func() -> void: geklickt.emit(k))
		else:
			f.mouse_default_cursor_shape = Control.CURSOR_ARROW
		f.mouse_entered.connect(func() -> void: beruehrt.emit(k))
		gitter.add_child(f)
		felder.append(f)

func feld(uid: int) -> Control:
	for f in felder:
		if int(f.inhalt.k.get("uid", 0)) == uid:
			return f
	return null
