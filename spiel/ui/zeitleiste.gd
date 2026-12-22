class_name Zeitleiste
extends Node2D
## Stunde 0 bis Ankunft. Ziehen zeigt die Ladung zu jeder Stunde. Das Ereignis der Strecke sitzt auf seiner Stunde.
signal gewaehlt(std: int)
signal fall_gewaehlt(fall: String)
const X0 := 470.0
const X1 := 1450.0
const Y := 806.0
var std := 8
var zeige := 0
var jetzt := 0            # so weit ist die Fahrt schon
var ereignis := {}
var fall := "a"           # welcher Ausgang wird gerade gezeigt
var bekannt := ""         # welcher ist es wirklich (nach dem Ausguck)
var frei := true
var _zieht := false
var _t := 0.0

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func x_von(s: float) -> float:
	return lerpf(X0, X1, s / std)

func icon_platz(f: String) -> Vector2:
	var x := x_von(ereignis.std - 0.5)
	if bekannt != "":
		return Vector2(x, Y - 4)
	return Vector2(x + (-31 if f == "a" else 31), Y - 4)

func eingabe(e: InputEvent) -> bool:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if not e.pressed:
			var z := _zieht
			_zieht = false
			return z
		if not ereignis.is_empty() and bekannt == "":
			for f: String in ["a", "b"]:
				if e.position.distance_to(icon_platz(f)) < 30:
					fall_gewaehlt.emit(f)
					return true
		if frei and absf(e.position.y - Y) < 34 and e.position.x > X0 - 40 and e.position.x < X1 + 60:
			_zieht = true
			_setze(e.position.x)
			return true
	elif e is InputEventMouseMotion and _zieht:
		_setze(e.position.x)
		return true
	return false

func _setze(x: float) -> void:
	var s := clampi(roundi((x - X0) / (X1 - X0) * std), jetzt, std)
	if s != zeige:
		gewaehlt.emit(s)

func _draw() -> void:
	draw_style_box(Stil.kasten(Stil.TAFEL, Stil.TINTE, 5, 20, 5), Rect2(X0 - 62, Y - 40, X1 - X0 + 150, 84))
	draw_line(Vector2(X0, Y + 8), Vector2(X1, Y + 8), Stil.TINTE, 18, true)
	draw_line(Vector2(X0, Y + 8), Vector2(X1, Y + 8), Color("6b5a46"), 9, true)
	draw_line(Vector2(X0, Y + 8), Vector2(x_von(zeige), Y + 8), Stil.GOLD, 9, true)
	for s in std + 1:
		var p := Vector2(x_von(s), Y + 8)
		draw_circle(p, 12, Stil.TINTE)
		draw_circle(p, 8, Stil.GOLD if s <= zeige else Color("8a765c"))
	Stil.zeichne(self, "z_muenze", Vector2(X1 + 44, Y + 4), 48)
	if not ereignis.is_empty():
		for f: String in (["a", "b"] if bekannt == "" else [bekannt]):
			var p := icon_platz(f)
			var an := f == fall or bekannt != ""
			var r := 29.0 + (2.0 * sin(_t * 4.0) if bekannt != "" and jetzt < int(ereignis.std) else 0.0)
			draw_circle(p, r, Stil.TINTE)
			draw_circle(p, r - 4, Stil.PAPIER if an else Color("6f6354"))
			Stil.zeichne(self, "z_" + ereignis[f], p, 40, Color.WHITE if an else Color(1, 1, 1, 0.45))
	var g := Vector2(x_von(zeige), Y + 8)
	draw_colored_polygon(PackedVector2Array([g + Vector2(-15, 34), g + Vector2(15, 34), g + Vector2(0, 12)]), Stil.TINTE)
	draw_circle(g, 18, Stil.TINTE)
	draw_circle(g, 13, Stil.BEIN)
	Stil.schreibe(self, str(zeige), g, 19, Stil.TINTE, 900)
