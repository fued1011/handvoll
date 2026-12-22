class_name Szene
extends Node2D
## Himmel und drei Ebenen Landschaft, die beim Fahren vorbeiziehen.
var gegend := "wiese"
var tempo := 0.0
var weg := 0.0
var wetter := ""
var _tropfen: Array = []

func _ready() -> void:
	for i in 90:
		_tropfen.append(Vector2(randf() * 1920, randf() * 700))

func _process(dt: float) -> void:
	weg += tempo * dt
	if tempo > 1.0 or wetter != "":
		queue_redraw()

func _draw() -> void:
	var h: Array = Stil.HIMMEL[gegend]
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(1920, 0), Vector2(1920, 700), Vector2(0, 700)]), PackedColorArray([h[0], h[0], h[1], h[1]]))
	if wetter == "sonne":
		draw_circle(Vector2(1440, 120), 150, Color(1, 0.9, 0.5, 0.35))
		draw_circle(Vector2(1440, 120), 74, Color("ffd45e"))
	for i in 5:
		var x := fposmod(i * 460.0 + 120 - weg * 0.05, 2300.0) - 200
		_wolke(Vector2(x, 90 + (i * 67) % 150), 0.7 + (i % 3) * 0.25)
	for e: Array in [["fern", 215.0, 0.12], ["mitte", 322.0, 0.35], ["boden", 664.0, 1.0]]:
		var t := Stil.bild("l_%s_%s" % [gegend, e[0]])
		var v: float = -fposmod(weg * e[2], 1920.0)
		for k in 2:
			draw_texture_rect(t, Rect2(v + k * 1920.0, e[1], 1921, t.get_height() + (20 if e[0] == "boden" else 0)), false)
	if wetter == "regen":
		draw_rect(Rect2(0, 0, 1920, 760), Color(0.1, 0.16, 0.25, 0.28))
		for i in _tropfen.size():
			var p: Vector2 = _tropfen[i]
			p = Vector2(fposmod(p.x - Time.get_ticks_msec() * 0.35, 1920), fposmod(p.y + Time.get_ticks_msec() * 1.1, 760))
			draw_line(p, p + Vector2(-9, 28), Color(0.75, 0.88, 1, 0.55), 3)

func _wolke(p: Vector2, k: float) -> void:
	for z in 2:
		for q: Array in [[0, 0, 30], [38, -18, 42], [84, -6, 36], [116, 4, 22], [44, -4, 32]]:
			draw_circle(p + Vector2(q[0], q[1]) * k, q[2] * k + (5 if z == 0 else 0), Stil.TINTE if z == 0 else Color("f6f1e4"))
	draw_rect(Rect2(p + Vector2(0, -6) * k, Vector2(116, 30) * k), Color("f6f1e4"))
