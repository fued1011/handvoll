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
var _zug := 0.0           # Zeiger, läuft der gewählten Stunde weich nach
var _brett: StyleBoxTexture

func _process(dt: float) -> void:
	_t += dt
	_zug = lerpf(_zug, zeige, 1.0 - exp(-dt * 18.0))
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
				if (e.position - position).distance_to(icon_platz(f)) < 30:
					fall_gewaehlt.emit(f)
					return true
		if frei and absf(e.position.y - position.y - Y) < 34 and e.position.x > X0 - 40 and e.position.x < X1 + 60:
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
	var b := StyleBoxTexture.new() if _brett == null else _brett
	if _brett == null:
		b.texture = Stil.bild("f_knopf2")
		b.texture_margin_left = 40
		b.texture_margin_right = 40
		b.texture_margin_top = 30
		b.texture_margin_bottom = 40
		_brett = b
	draw_style_box(b, Rect2(X0 - 84, Y - 46, X1 - X0 + 190, 104))
	for i in 50:      # Schwellen und zwei Schienen
		var x := lerpf(X0 - 14, X1 + 14, i / 49.0)
		draw_rect(Rect2(x - 4, Y - 11, 8, 30), Color("120a0e"))
		draw_rect(Rect2(x - 3, Y - 10, 6, 26), Color("6a4033"))
	for y: float in [Y - 5, Y + 11]:
		draw_line(Vector2(X0 - 20, y), Vector2(X1 + 20, y), Stil.TINTE, 9, true)
		draw_line(Vector2(X0 - 18, y), Vector2(X1 + 18, y), Color("7d6a70"), 4.5, true)
		draw_line(Vector2(X0 - 18, y), Vector2(x_von(_zug), y), Stil.GOLD, 4.5, true)
	for s in std + 1:
		var p := Vector2(x_von(s), Y + 3)
		draw_circle(p, 13, Stil.TINTE, true, -1, true)
		draw_circle(p, 9.5, Stil.MESSING if s <= zeige else Color("7a6058"), true, -1, true)
		draw_circle(p, 5, Color("fff0c0") if s <= zeige else Color("3a2528"), true, -1, true)
	Stil.zeichne(self, "z_muenze", Vector2(X1 + 54, Y + 2), 56)
	if not ereignis.is_empty():
		for f: String in (["a", "b"] if bekannt == "" else [bekannt]):
			var p := icon_platz(f)
			var an := f == fall or bekannt != ""
			var r := 33.0 + (2.5 * sin(_t * 4.0) if bekannt != "" and jetzt < int(ereignis.std) else 0.0)
			Stil.zeichne(self, "f_marke", p, r * 2.0 + (4 if an else -4), Color.WHITE if an else Color(0.62, 0.55, 0.6))
			draw_circle(p, r * 0.74, Stil.PAPIER if an else Color("6a5650"), true, -1, true)
			Stil.zeichne(self, "z_" + ereignis[f], p, 40, Color.WHITE if an else Color(1, 1, 1, 0.4))
	var g := Vector2(x_von(_zug), Y + 3)
	draw_colored_polygon(PackedVector2Array([g + Vector2(-15, 24), g + Vector2(15, 24), g + Vector2(0, 46)]), Stil.TINTE)
	Stil.zeichne(self, "f_marke", g, 66)
	Stil.schreibe(self, str(zeige), g, 34, Stil.GOLD, 900)
