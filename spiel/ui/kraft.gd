extends Control
## Kraft der Runde als Marken: volle golden, verbrauchte leer.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

var kraft := 0
var kraft_max := 3
var _alt := 0                      # Stand vor der letzten Änderung: verbrauchte Marken schrumpfen sichtbar weg
var _weg := 0.0                    # 1 → 0 während des Schrumpfens
var naechste := 0                  # aufgesparte Kraft für die nächste Runde

func _init() -> void:
	size = Vector2(300, 110)
	tooltip_text = "Kraft|Karten kosten Kraft. Jede Runde füllt sie sich neu."

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func setze(k: int, kmax: int) -> void:
	if k != kraft or kmax != kraft_max:
		_alt = kraft
		_weg = 1.0
		kraft = k
		kraft_max = kmax
		create_tween().tween_property(self, "_weg", 0.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	queue_redraw()

func _process(_d: float) -> void:
	if _weg > 0.0:
		queue_redraw()

func _draw() -> void:
	var n := maxi(kraft, kraft_max)
	var schritt := minf(62.0, 250.0 / maxf(1.0, n))
	for i in n:
		var m := Vector2(34 + i * schritt, 38)
		var voll := i < kraft
		var geht := _weg > 0.0 and i >= kraft and i < _alt       # gerade verbraucht
		var kommt := _weg > 0.0 and i < kraft and i >= _alt     # gerade aufgefüllt
		draw_circle(m + Vector2(0, 4), 29, Color(0, 0, 0, 0.5))
		draw_circle(m, 28, Stil.TINTE)
		draw_circle(m, 24, Stil.GOLD if voll else Stil.TAFEL)
		if voll:
			draw_arc(m, 21, -PI * 0.95, -PI * 0.3, 12, Stil.GOLD.lightened(0.5), 2.5, true)
		draw_arc(m, 24, 0, TAU, 32, Stil.GOLD_TIEF if voll else Stil.KANTE, 2.0, true)
		Zeichen.male(self, "blitz", m, 30, Stil.TINTE if voll else Stil.KANTE)
		if geht:
			draw_circle(m, 24.0 * _weg, Color(Stil.GOLD, _weg))
			draw_arc(m, 24.0 + 26.0 * (1.0 - _weg), 0, TAU, 28, Color(Stil.GOLD, _weg), 4.0 * _weg + 1.0, true)
		elif kommt:
			draw_arc(m, 24.0 + 22.0 * _weg, 0, TAU, 28, Color(Stil.BEIN, _weg), 3.0, true)
	if naechste > 0:
		Zeichen.schreibe(self, Vector2(34, 92), "+%d" % naechste, 30, Stil.GOLD)
