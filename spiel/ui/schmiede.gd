extends Control
## Schmiede: eine Karte des Stapels wählen. Rechts steht, was aus ihr wird.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Banner := preload("res://ui/banner.gd")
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
	var g: Control = Grund.neu("res://art/lagen/schmiede.jpg")
	g.buehne = Vector2.ZERO
	add_child(g)
	add_child(Banner.neu("Schmiede", Vector2(1560, 190)))
	var rahmen := Stil.tafel(Color(0.04, 0.05, 0.07, 0.86), Stil.TINTE, 5, 16)
	rahmen.position = Vector2(50, 110)
	rahmen.size = Vector2(1180, 930)
	add_child(rahmen)
	var hinten := Stil.tafel(Color(0.04, 0.05, 0.07, 0.8), Stil.TINTE, 5, 16)
	hinten.position = Vector2(1270, 300)
	hinten.size = Vector2(600, 480)
	add_child(hinten)
	var karten: Array = []
	for paar: Dictionary in a.get("karten", []):
		karten.append(paar.karte)
		danach[int(paar.karte.uid)] = paar.danach
	raster = Raster.new()
	raster.position = Vector2(56, 116)
	raster.size = Vector2(1168, 918)
	add_child(raster)
	raster.setze(karten, 6, 0.74, true)
	raster.geklickt.connect(func(k: Dictionary) -> void:
		Ton.spiel("meister", 1.2)
		gewaehlt.emit(int(k.uid)))
	raster.beruehrt.connect(_zeige)
	var pfeil := Zeichen.neu("weiter", 54, Stil.GOLD)
	pfeil.position = Vector2(1545, 510)
	add_child(pfeil)
	nichts = Stil.knopf("Nichts schmieden", false, 24)
	nichts.position = Vector2(1420, 850)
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
	_vorher.position = Vector2(1304, 384)
	_vorher.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vorher)
	_nachher = Karte.neu(danach.get(int(k.uid), k))
	_nachher.position = Vector2(1632, 384)
	_nachher.scale = Vector2(1.12, 1.12)
	_nachher.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nachher.setze_glanz(1.0)
	add_child(_nachher)
