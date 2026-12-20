extends Control
## Die nächste Mahlzeit als Zeichen: Essen gegen Portionen. Beim Darüberfahren über einen Menschen springt sie auf den Stand mit ihm.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

var m: Dictionary = {}                 # {essen, portionen, portionen_mit}
var mit := false                       # zeigt gerade den Stand mit dem Menschen unter der Maus
var mehr := 0                          # zusätzliche Portionen (ein Hungriger isst für zwei)
var preis := 0                         # was er kostet (Zuzug, Händler)
var _stoss := 0.0
var _zeit := 0.0

static func neu(mahlzeit: Dictionary, ort: Vector2) -> Control:
	var k: Control = load("res://ui/mahlzeitmarke.gd").new()
	k.m = mahlzeit
	k.size = Vector2(330, 72)
	k.position = ort
	k.tooltip_text = "Mahlzeit|Nach dem nächsten Kampf isst jeder Mensch eine Portion. Fehlt Essen, wird jemand verwundet."
	return k

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func essen() -> int:
	return int(m.get("essen", 0)) - (preis if mit else 0)

func portionen() -> int:
	return int(m.get("portionen_mit", m.get("portionen", 0))) + mehr if mit else int(m.get("portionen", 0))

func reicht() -> bool:
	return essen() >= portionen()

## an = Maus über einem Menschen, der p Essen kostet.
func zeige(an: bool, p: int = 0, zusatz: int = 0) -> void:
	if an == mit and p == preis:
		return
	mit = an
	preis = p if an else 0
	mehr = zusatz if an else 0
	_stoss = 1.0
	create_tween().tween_property(self, "_stoss", 0.0, 0.25)

func _process(delta: float) -> void:
	_zeit += delta
	queue_redraw()

func _draw() -> void:
	var knapp := not reicht()
	var puls := 0.5 + 0.5 * sin(_zeit * 8.0)
	var r := Rect2(Vector2.ZERO, size)
	var rand := Stil.ROT.lerp(Stil.BEIN, puls * 0.5) if knapp else (Stil.GOLD if mit else Stil.KANTE)
	draw_style_box(Stil.kasten(Stil.ROT_TIEF if knapp else Color("141a22e6"), Stil.TINTE, 5, 36), r)
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0), rand, 3, 32), r.grow(-4))
	var g := 1.0 + 0.3 * _stoss
	Zeichen.male(self, "brot", Vector2(48, 36), 44, Stil.GOLD)
	Zeichen.schreibe(self, Vector2(106, 34), str(essen()), int(38 * (g if preis > 0 else 1.0)), Stil.BEIN, 0)
	Zeichen.male(self, "weiter", Vector2(164, 36), 18, Stil.BEIN_MATT)
	Zeichen.male(self, "mensch", Vector2(216, 36), 40, Stil.ROT.lightened(0.2) if knapp else Stil.BEIN)
	Zeichen.schreibe(self, Vector2(276, 34), str(portionen()), int(38 * g), Stil.ROT.lightened(0.35) if knapp else (Stil.GOLD if mit else Stil.BEIN), 0)
	if knapp:
		draw_circle(Vector2(size.x - 4, 6), 22, Stil.TINTE)
		Zeichen.male(self, "wunde", Vector2(size.x - 4, 6), 26, Stil.ROT)
