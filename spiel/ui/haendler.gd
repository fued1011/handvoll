extends Control
## Händler: Karten und Häuser gegen Essen, einmal eine Karte fortschicken, dann weiter.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Banner := preload("res://ui/banner.gd")
const Karte := preload("res://ui/karte.gd")
const Haustafel := preload("res://ui/haustafel.gd")
const Optionstafel := preload("res://ui/optionstafel.gd")
const Wahlfeld := preload("res://ui/wahlfeld.gd")
const Raster := preload("res://ui/raster.gd")
const Ton := preload("res://ui/ton.gd")
const Mahlzeitmarke := preload("res://ui/mahlzeitmarke.gd")

signal kaufe(art: String, index: int)
signal entferne(uid: int)
signal verlasse

var karten: Array[Control] = []
var haeuser: Array[Control] = []
var fort: Control = null
var mahlzeit: Control = null
var weiter: Button
var auswahl: Control = null           # Raster zum Fortschicken, wenn offen
var _inhalt: Control
var _stapel: Callable

func _init() -> void:
	size = Vector2(1920, 1080)
	var g: Control = Grund.neu("res://art/lagen/wanderhaendler.jpg")
	g.buehne = Vector2(190, 990)
	g.buehne_stark = 0.6
	add_child(g)
	add_child(Banner.neu("Händler", Vector2(250, 150)))
	var bretter := Control.new()
	bretter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bretter.draw.connect(func() -> void:
		Stil.male_brett(bretter, Rect2(330, 190 + Karte.MASS.y * 0.98 + 2, 1260, 22))
		Stil.male_brett(bretter, Rect2(480, 906, 960, 22)))
	add_child(bretter)
	weiter = Stil.knopf("Weiter", true, 28)
	weiter.position = Vector2(1600, 960)
	weiter.size = Vector2(240, 70)
	weiter.pressed.connect(func() -> void:
		Ton.spiel("klick")
		verlasse.emit())
	add_child(weiter)

## a = lauf.haendler_ansicht(), stapel = Callable() -> Kartenansichten des eigenen Stapels
func setze(a: Dictionary, stapel: Callable) -> void:
	_stapel = stapel
	if _inhalt != null:
		_inhalt.queue_free()
	_inhalt = Control.new()
	add_child(_inhalt)
	karten = []
	haeuser = []
	mahlzeit = null
	if a.get("mahlzeit") is Dictionary and not a.mahlzeit.is_empty():
		mahlzeit = Mahlzeitmarke.neu(a.mahlzeit, Vector2(480, 114))
		_inhalt.add_child(mahlzeit)
	var oben := HBoxContainer.new()
	oben.add_theme_constant_override("separation", 44)
	oben.alignment = BoxContainer.ALIGNMENT_CENTER
	oben.position = Vector2(0, 190)
	oben.size = Vector2(1920, 400)
	oben.alignment = BoxContainer.ALIGNMENT_CENTER
	_inhalt.add_child(oben)
	var i := 0
	for x: Dictionary in a.get("karten", []):
		var f: Control = Wahlfeld.neu(Karte.neu(x.karte), 0.98, int(x.preis), x.bezahlbar)
		if x.verkauft:
			f.setze_verkauft()
		f.geklickt.connect(func() -> void: kaufe.emit("karte", i))
		if mahlzeit != null and x.karte.get("art", "") == "mensch" and not x.verkauft:
			f.mouse_entered.connect(mahlzeit.zeige.bind(true, int(x.preis), 1 if x.karte.get("schlagworte", []).has("hungrig") else 0))
			f.mouse_exited.connect(mahlzeit.zeige.bind(false))
		oben.add_child(f)
		karten.append(f)
		i += 1
	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 44)
	unten.alignment = BoxContainer.ALIGNMENT_CENTER
	unten.position = Vector2(0, 632)
	unten.size = Vector2(1920, 350)
	_inhalt.add_child(unten)
	i = 0
	for x: Dictionary in a.get("haeuser", []):
		var f: Control = Wahlfeld.neu(Haustafel.neu(x.haus), 0.88, int(x.preis), x.bezahlbar)
		if x.verkauft:
			f.setze_verkauft()
		f.geklickt.connect(func() -> void: kaufe.emit("haus", i))
		unten.add_child(f)
		haeuser.append(f)
		i += 1
	var e: Dictionary = a.get("entfernen", {})
	var tafel: Control = Optionstafel.neu({"zeichen": "kreuzchen", "wert": 0, "name": "Fortschicken"}, Stil.ROT.lightened(0.15), "Fortschicken|Eine Karte verlässt den Stapel für immer. Menschen, die gehen, essen nicht mehr.")
	fort = Wahlfeld.neu(tafel, 0.76, int(e.get("preis", 0)), e.get("bezahlbar", false) and not e.get("verbraucht", false))
	if e.get("verbraucht", false):
		fort.setze_verkauft()
	fort.geklickt.connect(_oeffne_auswahl)
	unten.add_child(fort)

func _oeffne_auswahl() -> void:
	Ton.spiel("klick")
	auswahl = Control.new()
	auswahl.size = size
	auswahl.z_index = 50
	auswahl.mouse_filter = Control.MOUSE_FILTER_STOP
	var dunkel := ColorRect.new()
	dunkel.color = Color(0.02, 0.03, 0.045, 0.94)
	dunkel.size = size
	dunkel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	auswahl.add_child(dunkel)
	var t := Stil.text("Fortschicken", 40, Stil.ROT.lightened(0.2), 900)
	t.position = Vector2(90, 40)
	auswahl.add_child(t)
	var zu := Stil.knopf("Zurück", false, 24)
	zu.name = "Zurueck"
	zu.position = Vector2(1650, 36)
	zu.size = Vector2(190, 58)
	zu.pressed.connect(func() -> void:
		auswahl.queue_free()
		auswahl = null)
	auswahl.add_child(zu)
	var r: ScrollContainer = Raster.new()
	r.name = "Raster"
	r.position = Vector2(60, 110)
	r.size = Vector2(1800, 950)
	auswahl.add_child(r)
	r.setze(_stapel.call(), 8, 0.86, true)
	r.geklickt.connect(func(k: Dictionary) -> void:
		auswahl.queue_free()
		auswahl = null
		entferne.emit(int(k.uid)))
	add_child(auswahl)
