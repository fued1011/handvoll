extends Control
## Ende des Laufs: Sieg oder Niederlage, was der Lauf gekostet hat, schneller Neustart.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Karte := preload("res://ui/karte.gd")
const Wert := preload("res://ui/wert.gd")
const Banner := preload("res://ui/banner.gd")

signal neu
signal titel

var nochmal: Button
var zum_titel: Button

func _init() -> void:
	size = Vector2(1920, 1080)

func setze(e: Dictionary) -> void:
	var sieg: bool = e.get("sieg", false)
	var f := Stil.GOLD if sieg else Stil.ROT
	var g: Control = Grund.neu("res://art/lagen/wache.jpg" if sieg else "res://art/lagen/brand.jpg", Color(0.05, 0.04, 0.03, 0.2) if sieg else Color(0.12, 0.02, 0.02, 0.35))
	g.buehne = Vector2(420, 860)
	g.buehne_stark = 0.7
	add_child(g)
	var t := Stil.text("DAS DORF STEHT" if sieg else "DAS DORF IST GEFALLEN", 96, f, 900)
	t.label_settings.outline_size = 16
	t.label_settings.outline_color = Stil.TINTE
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.position = Vector2(0, 110)
	t.size = Vector2(1920, 120)
	add_child(t)
	add_child(Banner.neu(("%s besiegt" if sieg else "%s") % str(e.get("gegner", "")), Vector2(960, 270), Stil.GOLD_TIEF.darkened(0.3) if sieg else Stil.ROT_TIEF, 32))
	var reihe := HBoxContainer.new()
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 64)
	reihe.position = Vector2(0, 330)
	reihe.size = Vector2(1920, 100)
	add_child(reihe)
	for z: Array in [["haus", Stil.GOLD, "%d / %d" % [int(e.get("reihe", 0)) + 1, int(e.get("reihen", 0))], "Weg"],
			["schwert", Stil.BEIN, str(int(e.get("kaempfe", 0))), "Kämpfe"], ["uhr", Stil.STAHL, str(int(e.get("runden", 0))), "Runden"],
			["wunde", Stil.ROT, str(int(e.get("verwundete", 0))), "Verwundete"], ["schaedel", Stil.BEIN_MATT, str(e.get("tote", []).size()), "Tote"]]:
		var spalte := VBoxContainer.new()
		spalte.add_theme_constant_override("separation", -4)
		var w: Control = Wert.neu(z[0], z[1], "", 44)
		w.setze(z[2])
		w.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		spalte.add_child(w)
		var wort := Stil.text(z[3], 20, Stil.BEIN_MATT, 700)
		wort.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		spalte.add_child(wort)
		reihe.add_child(spalte)
	# Karten nebeneinander, nichts verdeckt: Tote zuerst, bis zu zwei Reihen
	var karten: Array = e.get("tote", []) + e.get("stapel", [])
	var tote: int = e.get("tote", []).size()
	var je := 13
	var mass := 0.58
	var n := mini(karten.size(), je * 2)
	var zeilen := (n - 1) / je + 1
	for i in n:
		var z := i / je
		var in_zeile := mini(je, n - z * je)
		var c: Control = Karte.neu(karten[i])
		c.scale = Vector2(mass, mass)
		c.position = Vector2(960 + (i % je - (in_zeile - 1) / 2.0) * 136.0, (640 if zeilen == 1 else 540) + z * 206.0) - Karte.MASS / 2.0
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		if i < tote:
			c.modulate = Color(0.5, 0.42, 0.44)
			var s := Zeichen.neu("schaedel", 100, Stil.BEIN)
			s.position = Vector2(60, 40)
			c.add_child(s)
		add_child(c)
	if karten.size() > n:
		var mehr := Stil.zahl("+%d" % (karten.size() - n), 40, Stil.BEIN)
		mehr.position = Vector2(1790, 700)
		mehr.size = Vector2(110, 60)
		add_child(mehr)
	nochmal = Stil.knopf("Neuer Lauf", true, 32)
	nochmal.position = Vector2(960 - 330, 920)
	nochmal.size = Vector2(320, 84)
	nochmal.pressed.connect(func() -> void: neu.emit())
	add_child(nochmal)
	zum_titel = Stil.knopf("Zum Titel", false, 26)
	zum_titel.position = Vector2(960 + 30, 930)
	zum_titel.size = Vector2(240, 66)
	zum_titel.pressed.connect(func() -> void: titel.emit())
	add_child(zum_titel)
