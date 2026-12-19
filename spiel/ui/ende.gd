extends Control
## Ende des Laufs: Sieg oder Niederlage, was der Lauf gekostet hat, schneller Neustart.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Karte := preload("res://ui/karte.gd")
const Wert := preload("res://ui/wert.gd")

signal neu
signal titel

var nochmal: Button
var zum_titel: Button

func _init() -> void:
	size = Vector2(1920, 1080)

func setze(e: Dictionary) -> void:
	var sieg: bool = e.get("sieg", false)
	var f := Stil.GOLD if sieg else Stil.ROT
	add_child(Grund.neu("res://art/lagen/wache.jpg" if sieg else "res://art/lagen/brand.jpg", Color(0.05, 0.05, 0.04, 0.6) if sieg else Color(0.09, 0.02, 0.02, 0.72)))
	var t := Stil.text("DAS DORF STEHT" if sieg else "DAS DORF IST GEFALLEN", 96, f, 900)
	t.label_settings.outline_size = 14
	t.label_settings.outline_color = Stil.TINTE
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.position = Vector2(0, 110)
	t.size = Vector2(1920, 120)
	add_child(t)
	var u := Stil.text(("%s besiegt" if sieg else "%s") % str(e.get("gegner", "")), 34, Stil.BEIN, 700)
	u.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	u.position = Vector2(0, 232)
	u.size = Vector2(1920, 44)
	add_child(u)
	var reihe := HBoxContainer.new()
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 70)
	reihe.position = Vector2(0, 310)
	reihe.size = Vector2(1920, 70)
	add_child(reihe)
	for z: Array in [["haus", Stil.GOLD, "%d / %d" % [int(e.get("reihe", 0)) + 1, int(e.get("reihen", 0))], "Weg|So weit bist du gekommen."],
			["schwert", Stil.BEIN, str(int(e.get("kaempfe", 0))), "Kämpfe|"], ["uhr", Stil.STAHL, str(int(e.get("runden", 0))), "Runden|"],
			["wunde", Stil.ROT, str(int(e.get("verwundete", 0))), "Verwundete|"], ["schaedel", Stil.BEIN_MATT, str(e.get("tote", []).size()), "Tote|"]]:
		var w: Control = Wert.neu(z[0], z[1], z[3], 44)
		w.setze(z[2])
		reihe.add_child(w)
	var karten: Array = e.get("tote", []) + e.get("stapel", [])
	var tote: int = e.get("tote", []).size()
	var n := mini(karten.size(), 22)
	var schritt := minf(150.0, 1560.0 / maxf(1.0, n - 1.0))
	for i in n:
		var c: Control = Karte.neu(karten[i])
		c.scale = Vector2(0.72, 0.72)
		c.position = Vector2(960 + (i - (n - 1) / 2.0) * schritt, 560 + (30 if i < tote else 0)) - Karte.MASS / 2.0
		c.rotation = deg_to_rad((i - (n - 1) / 2.0) * 0.8)
		if i < tote:
			c.modulate = Color(0.42, 0.36, 0.38)
			var s := Zeichen.neu("schaedel", 90, Stil.BEIN)
			s.position = Vector2(65, 50)
			c.add_child(s)
		add_child(c)
	nochmal = Stil.knopf("Neuer Lauf", true, 32)
	nochmal.position = Vector2(960 - 330, 880)
	nochmal.size = Vector2(320, 84)
	nochmal.pressed.connect(func() -> void: neu.emit())
	add_child(nochmal)
	zum_titel = Stil.knopf("Zum Titel", false, 26)
	zum_titel.position = Vector2(960 + 30, 890)
	zum_titel.size = Vector2(240, 66)
	zum_titel.pressed.connect(func() -> void: titel.emit())
	add_child(zum_titel)
	var sw := Stil.text("Startwert %d" % int(e.get("startwert", 0)), 16, Stil.KANTE, 600)
	sw.position = Vector2(40, 1040)
	add_child(sw)
