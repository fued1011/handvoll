class_name Geste
extends Node2D
## Fingerzeig statt Text: Eine Hand macht vor, was geht, bis man es einmal selbst getan hat.
var fahrt: Fahrt
var _t := 0.0
static var gezogen := false
static var geschoben := false

func _process(dt: float) -> void:
	_t += dt
	if fahrt.lauf and fahrt.phase == "packen":
		if fahrt._zuege > 0:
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
			var p: Vector2 = (fahrt._maus + Vector2(26, -24)).floor()
			Stil.zeichne(self, "u_marke", p)
			Stil.schreibe(self, "R", p, 19, Stil.GOLD)
		return
	if fahrt.phase != "packen" or fahrt.lauf.fahrt > 0:
		return
	if not gezogen:
		var u := fposmod(_t, 2.2) / 2.2
		_hand(fahrt.seiten.platz(0).get_center().lerp(fahrt.wagen._basis + Vector2(32, 32), smoothstep(0.15, 0.75, u)), u < 0.95)
	elif not geschoben and fahrt.plan.dinge.size() >= 4 and fahrt.lauf.region == 0 and fahrt.lauf.fahrt == 0:
		var u := fposmod(_t, 2.6) / 2.6
		_hand(Vector2(lerpf(fahrt.zeit.x_von(0), fahrt.zeit.x_von(fahrt.zeit.std), smoothstep(0.1, 0.8, u)), fahrt.zeit.y() + 4), u < 0.95)

func _hand(p: Vector2, an: bool) -> void:
	if an:
		Stil.zeichne(self, "z_hand", p + Vector2(3, 7))
