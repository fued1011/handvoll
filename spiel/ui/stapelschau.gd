extends Control
## Überlagerung: alle Karten eines Stapels und die Häuser ansehen. Klick daneben oder auf "Zurück" schließt.

const Stil := preload("res://ui/stil.gd")
const Raster := preload("res://ui/raster.gd")
const Haustafel := preload("res://ui/haustafel.gd")
const Ton := preload("res://ui/ton.gd")

signal geschlossen

var zurueck: Button
var raster: ScrollContainer

func _init() -> void:
	size = Vector2(1920, 1080)
	z_index = 200
	mouse_filter = Control.MOUSE_FILTER_STOP

func setze(titel: String, karten: Array, haeuser: Array = []) -> void:
	var dunkel := ColorRect.new()
	dunkel.color = Color(0.02, 0.03, 0.045, 0.93)
	dunkel.size = size
	dunkel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dunkel)
	var t := Stil.text("%s  ·  %d" % [titel, karten.size()], 40, Stil.BEIN, 900)
	t.position = Vector2(90, 40)
	add_child(t)
	zurueck = Stil.knopf("Zurück", true, 24)
	zurueck.position = Vector2(1650, 36)
	zurueck.size = Vector2(190, 58)
	zurueck.pressed.connect(schliesse)
	add_child(zurueck)
	raster = Raster.new()
	raster.position = Vector2(60, 110)
	raster.size = Vector2(1800, 950 if haeuser.is_empty() else 640)
	add_child(raster)
	raster.setze(karten, 8, 0.86, false)
	if not haeuser.is_empty():
		var reihe := HBoxContainer.new()
		reihe.alignment = BoxContainer.ALIGNMENT_CENTER
		reihe.add_theme_constant_override("separation", 20)
		reihe.position = Vector2(60, 772)
		reihe.size = Vector2(1800, 290)
		add_child(reihe)
		for h: Dictionary in haeuser:
			var tafel: Control = Haustafel.neu(h)
			var halter := Control.new()
			halter.custom_minimum_size = Haustafel.MASS * 0.88
			tafel.scale = Vector2(0.88, 0.88)
			halter.add_child(tafel)
			reihe.add_child(halter)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.12)

func schliesse() -> void:
	Ton.spiel("klick")
	geschlossen.emit()
	queue_free()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
		schliesse()
