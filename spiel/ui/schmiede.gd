extends Control
## Schmiede: eine Karte des Stapels wählen. Rechts steht, was aus ihr wird.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Raster := preload("res://ui/raster.gd")
const Karte := preload("res://ui/karte.gd")
const Ton := preload("res://ui/ton.gd")

signal gewaehlt(uid: int)

var raster: ScrollContainer
var nichts: Button
var danach := {}                      # uid -> Kartenansicht nach der Aufwertung
var _vorher: Control
var _nachher: Control

func _init() -> void:
	size = Vector2(1920, 1080)

func setze(a: Dictionary) -> void:
	add_child(Grund.neu("res://art/lagen/schmiede.jpg"))
	var t := Stil.text("Schmiede", 54, Stil.BEIN, 900)
	t.position = Vector2(90, 104)
	add_child(t)
	var karten: Array = []
	for paar: Dictionary in a.get("karten", []):
		karten.append(paar.karte)
		danach[int(paar.karte.uid)] = paar.danach
	raster = Raster.new()
	raster.position = Vector2(60, 190)
	raster.size = Vector2(1190, 850)
	add_child(raster)
	raster.setze(karten, 5, 0.9, true)
	raster.geklickt.connect(func(k: Dictionary) -> void:
		Ton.spiel("meister", 1.2)
		gewaehlt.emit(int(k.uid)))
	raster.beruehrt.connect(_zeige)
	var pfeil := Zeichen.neu("weiter", 54, Stil.GOLD)
	pfeil.position = Vector2(1553, 480)
	add_child(pfeil)
	nichts = Stil.knopf("Nichts schmieden", false, 24)
	nichts.position = Vector2(1430, 950)
	nichts.size = Vector2(300, 60)
	nichts.pressed.connect(func() -> void:
		Ton.spiel("klick")
		gewaehlt.emit(0))
	add_child(nichts)
	if not karten.is_empty():
		_zeige(karten[0])

func _zeige(k: Dictionary) -> void:
	for alt: Control in [_vorher, _nachher]:
		if alt != null:
			alt.queue_free()
	_vorher = Karte.neu(k)
	_vorher.position = Vector2(1300, 350)
	_vorher.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vorher)
	_nachher = Karte.neu(danach.get(int(k.uid), k))
	_nachher.position = Vector2(1640, 350)
	_nachher.scale = Vector2(1.12, 1.12)
	_nachher.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nachher.setze_glanz(1.0)
	add_child(_nachher)
