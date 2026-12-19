extends Control
## Titelbild: Name, drei Menschen als Karten, Beginn.

const Stil := preload("res://ui/stil.gd")
const Grund := preload("res://ui/grund.gd")
const Karte := preload("res://ui/karte.gd")
const Ton := preload("res://ui/ton.gd")

signal beginnen
signal beenden

var start: Button
var ende: Button

func _init() -> void:
	size = Vector2(1920, 1080)
	var g: Control = Grund.neu("res://art/lagen/wache.jpg", Color(0, 0, 0, 0.1))
	g.helle = 1.0
	g.buehne = Vector2.ZERO
	g.links_dunkel = 0.62
	add_child(g)
	var name_ := Stil.text("HANDVOLL", 150, Stil.BEIN, 900)
	name_.label_settings.outline_size = 16
	name_.label_settings.outline_color = Stil.TINTE
	name_.label_settings.shadow_color = Color(0, 0, 0, 0.6)
	name_.label_settings.shadow_size = 24
	name_.label_settings.shadow_offset = Vector2(0, 10)
	name_.position = Vector2(140, 330)
	add_child(name_)
	var strich := ColorRect.new()
	strich.color = Stil.GOLD
	strich.position = Vector2(148, 520)
	strich.size = Vector2(120, 6)
	add_child(strich)
	var unter := Stil.text("Jede Karte ist ein Mensch deines Dorfes.", 32, Stil.BEIN_MATT, 600)
	unter.position = Vector2(146, 550)
	add_child(unter)
	start = Stil.knopf("Aufbrechen", true, 34)
	start.position = Vector2(146, 670)
	start.size = Vector2(340, 88)
	start.pressed.connect(func() -> void:
		Ton.spiel("klick")
		beginnen.emit())
	add_child(start)
	ende = Stil.knopf("Beenden", false, 24)
	ende.position = Vector2(146, 790)
	ende.size = Vector2(200, 58)
	ende.pressed.connect(func() -> void: beenden.emit())
	add_child(ende)

## Drei Karten als Fächer rechts. ansichten: Kartenansichten (leer = keine Karten).
func zeige_karten(ansichten: Array) -> void:
	var lage := [[Vector2(1180, 470), -0.2, 1.25], [Vector2(1580, 450), 0.18, 1.25], [Vector2(1380, 420), -0.02, 1.5]]
	for i in mini(3, ansichten.size()):
		var c: Control = Karte.neu(ansichten[i])
		c.position = lage[i][0]
		c.rotation = lage[i][1]
		c.scale = Vector2.ONE * lage[i][2]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		c.modulate.a = 0.0
		var ziel: Vector2 = c.position
		c.position += Vector2(0, 80)
		var tw := c.create_tween().set_parallel()
		tw.tween_property(c, "modulate:a", 1.0, 0.35).set_delay(0.12 * i)
		tw.tween_property(c, "position", ziel, 0.45).set_delay(0.12 * i).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
