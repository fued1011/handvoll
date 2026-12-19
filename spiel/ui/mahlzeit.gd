extends Control
## Mahlzeit nach dem Kampf: Das Dorf isst. Man sieht die Leute, die Portionen und was fehlt.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Banner := preload("res://ui/banner.gd")
const Ton := preload("res://ui/ton.gd")

signal gegessen

var knopf: Button
var m: Dictionary = {}
var leute: Array = []
var gezeigt := 0                      # so viele Portionen sind schon verteilt
var laeuft := false
var hungrig := {}                     # Platz in der Liste -> hungert

func _init() -> void:
	size = Vector2(1920, 1080)

## ansicht = lauf.mahlzeit_ansicht(), menschen = Kartenansichten der Menschen im Stapel
func setze(ansicht: Dictionary, menschen: Array) -> void:
	m = ansicht
	leute = menschen
	var hungern: Array = m.get("hungern", []).map(func(u: Variant) -> int: return int(u))
	hungrig = {}
	for i in leute.size():                                   # der Kern nennt die Hungernden; ohne Angabe die letzten der Liste
		if m.has("hungern"):
			hungrig[i] = hungern.has(int(leute[i].get("uid", 0)))
		else:
			hungrig[i] = i >= leute.size() - int(m.fehlt)
	var g: Control = Grund.neu("res://art/lagen/acker.jpg")
	g.buehne = Vector2(300, 860)
	add_child(g)
	add_child(Banner.neu("Mahlzeit", Vector2(960, 170)))
	var mal := Control.new()
	mal.name = "Mal"
	mal.size = size
	mal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mal.draw.connect(_male.bind(mal))
	add_child(mal)
	knopf = Stil.knopf("Auftischen", true, 28)
	knopf.position = Vector2(960 - 140, 930)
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
		await get_tree().create_timer(minf(0.04, 0.32 / maxf(1.0, satt))).timeout
	if int(m.fehlt) > 0:
		Ton.spiel("wunde")
	await get_tree().create_timer(0.12).timeout
	gegessen.emit()

## Die Leute sitzen am langen Tisch, vor jedem Satten liegt ein Brot, vor Hungernden ein roter Tropfen.
func _male(c: Control) -> void:
	var n := leute.size()
	var je := 12
	var zeilen := (n - 1) / je + 1
	var satte := 0
	for i in n:
		satte += 0 if hungrig[i] else 1
	var satt := int(m.portionen) - int(m.fehlt)
	var nr := 0
	for z in zeilen:
		var in_zeile := mini(je, n - z * je)
		var tisch_y := 470.0 + z * 190.0 - (zeilen - 1) * 60.0
		var breite := in_zeile * 122.0 + 120.0
		for i in in_zeile:
			var idx := z * je + i
			var p := Vector2(960 + (i - (in_zeile - 1) / 2.0) * 122.0, tisch_y - 58.0)
			var hungert: bool = hungrig[idx]
			if not hungert:
				nr += 1
			var hat: bool = not hungert and satt > 0 and gezeigt * satte >= nr * satt
			c.draw_circle(p + Vector2(0, 5), 54, Color(0, 0, 0, 0.5))
			c.draw_circle(p, 54, Stil.TINTE)
			Stil.male_rund(c, Stil.bild(str(leute[idx].get("bild", ""))), p, 49, 0.08, Color(1, 1, 1) if not hungert else Color(0.8, 0.55, 0.55))
			c.draw_arc(p, 51, 0, TAU, 48, Stil.ROT if hungert else (Stil.GOLD if hat else Stil.BEIN_MATT), 4.0, true)
		Stil.male_brett(c, Rect2(960 - breite / 2.0, tisch_y, breite, 46))
		for bein: float in [-1.0, 1.0]:
			c.draw_rect(Rect2(960 + bein * (breite / 2.0 - 50) - 14, tisch_y + 46, 28, 60), Color("5e3916"))
			c.draw_rect(Rect2(960 + bein * (breite / 2.0 - 50) - 14, tisch_y + 46, 28, 60), Stil.TINTE, false, 4.0)
		nr -= 0
		var zaehler := 0
		for i in in_zeile:
			var idx := z * je + i
			var p := Vector2(960 + (i - (in_zeile - 1) / 2.0) * 122.0, tisch_y + 12.0)
			if hungrig[idx]:
				Zeichen.male(c, "wunde", p, 40, Stil.TINTE)
				Zeichen.male(c, "wunde", p, 30, Stil.ROT)
			else:
				zaehler += 1
				var vor := 0
				for j in idx:
					vor += 0 if hungrig[j] else 1
				if satt > 0 and gezeigt * satte >= (vor + 1) * satt:
					Zeichen.male(c, "brot", p, 54, Stil.TINTE)
					Zeichen.male(c, "brot", p, 44, Stil.GOLD)
	var y := 470.0 + (zeilen - 1) * 130.0 + 190.0
	var rest := int(m.essen) - gezeigt
	c.draw_style_box(Stil.kasten(Color(0.04, 0.05, 0.07, 0.8), Stil.GOLD_TIEF, 3, 30), Rect2(960 - 190, y - 52, 380, 104))
	Zeichen.male(c, "brot", Vector2(860, y), 76, Stil.GOLD)
	Zeichen.schreibe(c, Vector2(970, y - 2), str(rest), 72, Stil.BEIN)
	if not laeuft:
		Zeichen.schreibe(c, Vector2(1080, y), "−%d" % int(m.portionen), 40, Stil.ROT.lightened(0.25) if int(m.fehlt) > 0 else Stil.BEIN_MATT)
