extends Control
## Auswahl aus einer Reihe von Angeboten (Anführer, Beute, Zuzug, Haus). Meldet den Index oder -1 für "auslassen".

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Banner := preload("res://ui/banner.gd")
const Wahlfeld := preload("res://ui/wahlfeld.gd")
const Ton := preload("res://ui/ton.gd")

signal gewaehlt(index: int)

var felder: Array[Control] = []
var auslassen: Button = null
var reihe: HBoxContainer
var kopfzeile: Control

func _init() -> void:
	size = Vector2(1920, 1080)

## inhalte: Knoten je Angebot. preise: leer oder je Angebot {preis, bezahlbar}. beigabe: Zeichen+Zahl neben dem Titel (z. B. Essen der Beute).
func setze(bild: String, titel: String, inhalte: Array, mass: float, preise: Array = [], auslassen_text: String = "", beigabe: Dictionary = {}) -> void:
	var g: Control = Grund.neu(bild)
	g.buehne = Vector2(270, 900)
	add_child(g)
	add_child(Banner.neu(titel, Vector2(960, 170)))
	var brett := Control.new()
	brett.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(brett)
	if not beigabe.is_empty():
		kopfzeile = Control.new()
		kopfzeile.position = Vector2(960, 246)
		add_child(kopfzeile)
		var z := Zeichen.neu(str(beigabe.zeichen), 44, Stil.GOLD)
		z.position = Vector2(-70, 0)
		kopfzeile.add_child(z)
		var w := Stil.zahl(str(beigabe.text), 40, Stil.GOLD)
		w.position = Vector2(-16, -6)
		w.size = Vector2(110, 56)
		kopfzeile.add_child(w)
	reihe = HBoxContainer.new()
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 56)
	reihe.position = Vector2(0, 300)
	reihe.size = Vector2(1920, 560)
	add_child(reihe)
	for i in inhalte.size():
		var p: Dictionary = preise[i] if i < preise.size() else {}
		var f: Control = Wahlfeld.neu(inhalte[i], mass, int(p.get("preis", -1)), p.get("bezahlbar", true))
		f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		f.geklickt.connect(_nimm.bind(i))
		reihe.add_child(f)
		felder.append(f)
		f.modulate.a = 0.0
		var tw := f.create_tween()
		tw.tween_interval(0.08 * i)
		tw.tween_property(f, "modulate:a", 1.0, 0.2)
	var breite := 56.0 * (felder.size() - 1)
	var karten_hoehe := 0.0
	var feld_hoehe := 0.0
	for f in felder:
		breite += f.size.x
		karten_hoehe = maxf(karten_hoehe, f.inhalt.size.y * f.mass)
		feld_hoehe = maxf(feld_hoehe, f.size.y)
	var brett_r := Rect2(960 - breite / 2.0 - 90, 580 - feld_hoehe / 2.0 + karten_hoehe + 2, breite + 180, 24)
	brett.draw.connect(func() -> void: Stil.male_brett(brett, brett_r))
	if auslassen_text != "":
		auslassen = Stil.knopf(auslassen_text, false, 24)
		auslassen.position = Vector2(960 - 130, 950)
		auslassen.size = Vector2(260, 60)
		auslassen.pressed.connect(_nimm.bind(-1))
		add_child(auslassen)

func _nimm(i: int) -> void:
	Ton.spiel("klick")
	gewaehlt.emit(i)
