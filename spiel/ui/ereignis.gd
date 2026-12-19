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
	add_child(Grund.neu(bild))
	var rahmen := Control.new()
	rahmen.position = Vector2(150, 200)
	rahmen.size = Vector2(640, 700)
	rahmen.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, rahmen.size)
		var schatten := Stil.kasten(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 18)
		schatten.shadow_color = Color(0, 0, 0, 0.6)
		schatten.shadow_size = 26
		rahmen.draw_style_box(schatten, r)
		Stil.male_ausschnitt(rahmen, Stil.bild(bild), r.grow(-6))
		rahmen.draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Stil.TINTE, 8, 16), r)
		rahmen.draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Stil.BEIN.darkened(0.3), 3, 12), r.grow(-3)))
	add_child(rahmen)
	var t := Stil.text(str(e.get("titel", "")), 56, Stil.BEIN, 900)
	t.position = Vector2(880, 210)
	t.size = Vector2(900, 70)
	add_child(t)
	var text := Stil.text(str(e.get("text", "")), 28, Stil.BEIN_MATT, 600)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.position = Vector2(880, 300)
	text.size = Vector2(820, 140)
	add_child(text)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 18)
	liste.position = Vector2(880, 470)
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
