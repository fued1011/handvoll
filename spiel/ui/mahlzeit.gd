extends Control
## Mahlzeit nach dem Kampf: Das Dorf isst. Man sieht die Leute, die Portionen und was fehlt.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Ton := preload("res://ui/ton.gd")

signal gegessen

var knopf: Button
var m: Dictionary = {}
var leute: Array = []
var gezeigt := 0                      # so viele Portionen sind schon verteilt
var laeuft := false

func _init() -> void:
	size = Vector2(1920, 1080)

## ansicht = lauf.mahlzeit_ansicht(), menschen = Kartenansichten der Menschen im Stapel
func setze(ansicht: Dictionary, menschen: Array) -> void:
	m = ansicht
	leute = menschen
	add_child(Grund.neu("res://art/lagen/acker.jpg"))
	var t := Stil.text("Mahlzeit", 54, Stil.BEIN, 900)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.position = Vector2(0, 150)
	t.size = Vector2(1920, 70)
	add_child(t)
	var mal := Control.new()
	mal.name = "Mal"
	mal.size = size
	mal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mal.draw.connect(_male.bind(mal))
	add_child(mal)
	knopf = Stil.knopf("Auftischen", true, 28)
	knopf.position = Vector2(960 - 140, 900)
	knopf.size = Vector2(280, 72)
	knopf.pressed.connect(_tische_auf)
	add_child(knopf)

func _tische_auf() -> void:
	if laeuft:
		return
	laeuft = true
	knopf.disabled = true
	var satt := int(m.portionen) - int(m.fehlt)
	for i in satt:
		gezeigt = i + 1
		get_node("Mal").queue_redraw()
		Ton.spiel("essen", 0.9 + 0.03 * i, -10.0)
		await get_tree().create_timer(minf(0.07, 0.7 / maxf(1.0, satt))).timeout
	if int(m.fehlt) > 0:
		Ton.spiel("wunde")
	await get_tree().create_timer(0.3).timeout
	gegessen.emit()

func _male(c: Control) -> void:
	var n := leute.size()
	var schritt := 118.0
	var satt := int(m.portionen) - int(m.fehlt)
	for i in n:
		var zeile := i / 12
		var in_zeile := mini(12, n - zeile * 12)
		var p := Vector2(960 + (i % 12 - (in_zeile - 1) / 2.0) * schritt, 400 + zeile * 150.0)
		var hungert := i >= n - int(m.fehlt)
		var hat := not hungert and satt > 0 and gezeigt * (n - int(m.fehlt)) >= (i + 1) * satt
		c.draw_circle(p + Vector2(0, 5), 50, Color(0, 0, 0, 0.5))
		c.draw_circle(p, 50, Stil.TINTE)
		var r := Rect2(p - Vector2(42, 42), Vector2(84, 84))
		Stil.male_ausschnitt(c, Stil.bild(str(leute[i].get("bild", ""))), r, 0.1, Color(1, 1, 1) if not hungert else Color(0.75, 0.5, 0.5))
		c.draw_arc(p, 46, 0, TAU, 48, Stil.TINTE, 9.0, true)
		c.draw_arc(p, 50, 0, TAU, 48, Stil.ROT if hungert else (Stil.GOLD if hat else Stil.KANTE), 3.0, true)
		if hat:
			Zeichen.male(c, "brot", p + Vector2(30, 34), 40, Stil.TINTE)
			Zeichen.male(c, "brot", p + Vector2(30, 34), 32, Stil.GOLD)
		elif hungert:
			Zeichen.male(c, "wunde", p + Vector2(30, 34), 36, Stil.TINTE)
			Zeichen.male(c, "wunde", p + Vector2(30, 34), 28, Stil.ROT)
	var y := 400 + ((n - 1) / 12 + 1) * 150.0 + 70.0
	var rest := int(m.essen) - gezeigt
	Zeichen.male(c, "brot", Vector2(880, y), 76, Stil.GOLD)
	Zeichen.schreibe(c, Vector2(990, y - 2), str(rest), 72, Stil.BEIN)
	if not laeuft:
		Zeichen.schreibe(c, Vector2(1110, y), "−%d" % int(m.portionen), 40, Stil.ROT.lightened(0.25) if int(m.fehlt) > 0 else Stil.BEIN_MATT)
