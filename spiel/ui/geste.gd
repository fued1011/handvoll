class_name Geste
extends Node2D
## Fingerzeig statt Text: Eine Hand macht vor, was geht, bis man es einmal selbst getan hat.
var fahrt: Fahrt
var _t := 0.0
static var gezogen := false
static var geschoben := false

func _process(dt: float) -> void:
	_t += dt
	if fahrt.phase == "packen":
		if not fahrt.plan.dinge.is_empty():
			gezogen = true
		if fahrt.zeit.zeige > 0:
			geschoben = true
	queue_redraw()

func _draw() -> void:
	if fahrt == null or not fahrt.visible:
		return
	if not fahrt.griff.is_empty():
		var fo := Ladung.form(fahrt.griff.art, 0)
		if fo.x != fo.y or fahrt.griff.art == "greifer":
			var p: Vector2 = fahrt._maus + Vector2(fahrt.wagen.zelle * 0.9, -fahrt.wagen.zelle * 0.75)
			draw_circle(p, 27, Stil.TINTE)
			draw_circle(p, 22, Stil.PAPIER)
			Stil.schreibe(self, "R", p, 26, Stil.TINTE, 900)
			draw_arc(p, 35, -0.4, 1.9, 14, Stil.TINTE, 9, true)
			draw_arc(p, 35, -0.4, 1.9, 14, Stil.GOLD, 4, true)
		return
	if fahrt.phase != "packen":
		return
	if not gezogen:
		var u := fposmod(_t, 2.2) / 2.2
		var von := fahrt.seiten.platz(0).get_center()
		var nach := fahrt.wagen._basis + Vector2(1.0, 1.0) * fahrt.wagen.zelle
		_hand(von.lerp(nach, smoothstep(0.15, 0.75, u)), 1.0 - smoothstep(0.85, 1.0, u), u > 0.12 and u < 0.8)
	elif not geschoben and fahrt.plan.dinge.size() >= 3:
		var u := fposmod(_t, 2.6) / 2.6
		_hand(Vector2(lerpf(fahrt.zeit.x_von(0), fahrt.zeit.x_von(fahrt.zeit.std), smoothstep(0.1, 0.8, u)), Zeitleiste.Y + 30), 1.0 - smoothstep(0.85, 1.0, u), true)

func _hand(p: Vector2, a: float, zu: bool) -> void:
	Stil.zeichne(self, "z_hand", p + Vector2(10, 26), 74 if zu else 86, Color(1, 1, 1, a))
