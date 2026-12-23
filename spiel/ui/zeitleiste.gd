class_name Zeitleiste
extends Node2D
## Stunde 0 bis Ankunft, als Schiene in der Theke. Ziehen zeigt die Ladung zu jeder Stunde.
signal gewaehlt(std: int)
signal fall_gewaehlt(fall: String)
var std := 8
var zeige := 0
var jetzt := 0
var ereignis := {}
var fest := {}               # Stunde -> Ereignis, das sicher kommt
var fall := "a"
var bekannt := ""
var frei := true
var _zieht := false
var _t := 0.0
var _zug := 0.0
var weit := 0.0              # 1 = unterwegs, Leiste sitzt am unteren Rand

func y() -> float:
	return Stil.h - 50.0 + roundf(33.0 * weit)

func _x0() -> float:
	return 22.0

func _x1() -> float:
	return Stil.b - 118.0

func _process(dt: float) -> void:
	_t += dt
	_zug = lerpf(_zug, zeige, 1.0 - exp(-dt * 18.0))
	queue_redraw()

func x_von(s: float) -> float:
	return roundf(lerpf(_x0(), _x1(), s / std))

func icon_platz(f: String) -> Vector2:
	var x := x_von(ereignis.std - 0.5)
	return Vector2(x if bekannt != "" else x + (-11 if f == "a" else 11), y() - 2)

func eingabe(e: InputEvent) -> bool:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if not e.pressed:
			var z := _zieht
			_zieht = false
			return z
		if not ereignis.is_empty() and bekannt == "":
			for f: String in ["a", "b"]:
				if e.position.distance_to(icon_platz(f)) < 11:
					fall_gewaehlt.emit(f)
					return true
		if frei and absf(e.position.y - y()) < 9 and e.position.x > _x0() - 10 and e.position.x < _x1() + 10:
			_zieht = true
			_setze(e.position.x)
			return true
	elif e is InputEventMouseMotion and _zieht:
		_setze(e.position.x)
		return true
	return false

func _setze(x: float) -> void:
	var s := clampi(roundi((x - _x0()) / (_x1() - _x0()) * std), jetzt, std)
	if s != zeige:
		gewaehlt.emit(s)

func _draw() -> void:
	var m := y()
	var a := _x0()
	var z := _x1()
	if weit > 0.0:
		draw_style_box(Stil.flaeche("u_tafel", 6, Color(1, 1, 1, weit)), Rect2(a - 14, m - 13, z - a + 46, 27))
	draw_rect(Rect2(a - 8, m - 5, z - a + 16, 11), Color("0b0a14"))
	draw_rect(Rect2(a - 7, m - 4, z - a + 14, 9), Color("1a0f14"))
	for x in range(int(a) - 5, int(z) + 5, 6):
		draw_rect(Rect2(x, m - 3, 2, 7), Color("40221f"))
	for q: float in [m - 2, m + 2]:
		draw_rect(Rect2(a - 6, q, z - a + 12, 1), Color("6c6678"))
		draw_rect(Rect2(a - 6, q, lerpf(a, z, _zug / std) - a + 6, 1), Color("fb9c34"))
	for s in std + 1:
		var x := x_von(s)
		draw_rect(Rect2(x - 3, m - 3, 7, 7), Color("0b0a14"))
		draw_rect(Rect2(x - 2, m - 2, 5, 5), Color("ffce5c") if s <= zeige else Color("7d4632"))
	Stil.zeichne(self, "z_muenze", Vector2(z + 17, m))
	if not ereignis.is_empty():
		for f: String in (["a", "b"] if bekannt == "" else [bekannt]):
			var p := icon_platz(f)
			var an := f == fall or bekannt != ""
			Stil.zeichne(self, "u_marke_hell", p, Color.WHITE if an else Color(0.42, 0.36, 0.42))
			Stil.zeichne(self, "z_" + ereignis[f], p, Color.WHITE if an else Color(0.55, 0.5, 0.55))
	for s: Variant in fest:
		var p := Vector2(x_von(int(s) - 0.5), m - 2)
		Stil.zeichne(self, "u_marke_hell", p)
		Stil.zeichne(self, "z_" + fest[s], p)
	var g := Vector2(roundf(lerpf(a, z, _zug / std)), m)
	Stil.zeichne(self, "u_marke", g)
	Stil.schreibe(self, str(zeige), g + Vector2(0, 0), 19, Stil.GOLD)
