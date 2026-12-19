extends Control
## Ereignis: Bild, Titel, zwei Sätze, Antworten.

const Stil := preload("res://ui/stil.gd")
const Grund := preload("res://ui/grund.gd")
const Antwort := preload("res://ui/antwort.gd")
const Ton := preload("res://ui/ton.gd")

signal gewaehlt(index: int)

var antworten: Array[Control] = []
var bild := ""

func _init() -> void:
	size = Vector2(1920, 1080)

func setze(e: Dictionary) -> void:
	bild = e.get("bild", "")
	var g: Control = Grund.neu(bild)
	g.buehne = Vector2.ZERO
	g.rechts_dunkel = 0.62
	g.helle = 1.0
	g.schleier = Color(0, 0, 0, 0.05)
	add_child(g)
	var t := Stil.text(str(e.get("titel", "")), 56, Stil.BEIN, 900)
	t.position = Vector2(960, 250)
	t.size = Vector2(900, 70)
	add_child(t)
	var text := Stil.text(str(e.get("text", "")), 28, Stil.BEIN_MATT, 600)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.position = Vector2(960, 340)
	text.size = Vector2(820, 140)
	add_child(text)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 18)
	liste.position = Vector2(960, 520)
	add_child(liste)
	var i := 0
	for a: Dictionary in e.get("antworten", []):
		var n: Control = Antwort.neu(a)
		n.geklickt.connect(_nimm.bind(i))
		liste.add_child(n)
		antworten.append(n)
		i += 1

func _nimm(i: int) -> void:
	Ton.spiel("klick")
	gewaehlt.emit(i)
