extends Control
## Das Pergament der Wegkarte: Blatt mit dunklen Rändern, Dorf links, Heerlager rechts, Wälder, Hügel und ein Fluss in Tusche.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

const BLATT := Rect2(36, 92, 1848, 964)
const PAPIER := Color("d8c392")
const TUSCHE := Color(0.22, 0.14, 0.07)

var _baeume: Array = []
var _huegel: Array = []
var _flecken: Array = []
var _fluss := PackedVector2Array()
var dorf := Vector2(150, 590)
var lager := Vector2(1790, 590)

func _init() -> void:
	size = Vector2(1920, 1080)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## orte: Stellen, die frei bleiben müssen (Dorf und alle Knoten).
func setze(orte: Array, saat: int) -> void:
	dorf = orte[0]
	var rng := RandomNumberGenerator.new()
	rng.seed = 4711 + saat
	for i in 26:
		_flecken.append([Vector2(rng.randf_range(BLATT.position.x, BLATT.end.x), rng.randf_range(BLATT.position.y, BLATT.end.y)), rng.randf_range(40, 150), rng.randf_range(0.03, 0.08)])
	var x := rng.randf_range(820, 1100)
	var y := BLATT.position.y + 6
	while y < BLATT.end.y - 6:
		_fluss.append(Vector2(x, y))
		x += rng.randf_range(-34, 34)
		y += 38
	for versuch in 420:
		var p := Vector2(rng.randf_range(BLATT.position.x + 50, BLATT.end.x - 50), rng.randf_range(BLATT.position.y + 60, BLATT.end.y - 40))
		var frei := p.distance_to(lager) > 170.0
		for o: Vector2 in orte:
			frei = frei and p.distance_to(o) > 92.0
		for fp: Vector2 in _fluss:
			frei = frei and p.distance_to(fp) > 42.0
		if not frei:
			continue
		if rng.randf() < 0.72:
			_baeume.append([p, rng.randf_range(0.8, 1.3)])
		else:
			_huegel.append([p, rng.randf_range(0.8, 1.4)])
	_baeume.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0d0f14"))
	draw_rect(Rect2(BLATT.position + Vector2(8, 12), BLATT.size), Color(0, 0, 0, 0.6))
	draw_rect(BLATT, PAPIER)
	for fl: Array in _flecken:
		draw_circle(fl[0].clamp(BLATT.position + Vector2(fl[1], fl[1]), BLATT.end - Vector2(fl[1], fl[1])), fl[1], Color(0.45, 0.3, 0.12, fl[2]))
	var rand := Color(0.4, 0.26, 0.1)
	for i in 4:                                               # dunklere Ränder
		var seiten := [Rect2(BLATT.position, Vector2(BLATT.size.x, 90)), Rect2(BLATT.position.x, BLATT.end.y - 90, BLATT.size.x, 90),
			Rect2(BLATT.position, Vector2(110, BLATT.size.y)), Rect2(BLATT.end.x - 110, BLATT.position.y, 110, BLATT.size.y)]
		var r: Rect2 = seiten[i]
		var p := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
		var a := Color(rand, 0.5)
		var b := Color(rand, 0.0)
		draw_polygon(p, PackedColorArray([[a, a, b, b], [b, b, a, a], [a, b, b, a], [b, a, a, b]][i]))
	draw_rect(BLATT, TUSCHE, false, 5.0)
	draw_rect(BLATT.grow(-12), Color(TUSCHE, 0.55), false, 2.0)
	# Fluss
	draw_polyline(_fluss, Color(TUSCHE, 0.8), 16.0, true)
	draw_polyline(_fluss, Color("7fa3b0"), 10.0, true)
	for h: Array in _huegel:
		var p: Vector2 = h[0]
		var g: float = h[1]
		draw_arc(p, 30 * g, PI * 1.08, PI * 1.92, 14, Color(TUSCHE, 0.7), 3.0, true)
		draw_arc(p + Vector2(34, 6) * g, 22 * g, PI * 1.1, PI * 1.9, 12, Color(TUSCHE, 0.6), 3.0, true)
		for i in 3:
			draw_line(p + Vector2(-12 + i * 10, -20) * g, p + Vector2(-16 + i * 10, -8) * g, Color(TUSCHE, 0.4), 2.0)
	for bm: Array in _baeume:
		var p: Vector2 = bm[0]
		var g: float = bm[1]
		var krone := PackedVector2Array([p + Vector2(-14, 4) * g, p + Vector2(0, -34) * g, p + Vector2(14, 4) * g])
		draw_colored_polygon(krone, Color("6f7f42"))
		draw_colored_polygon(PackedVector2Array([p + Vector2(2, -28) * g, p + Vector2(14, 4) * g, p + Vector2(2, 4) * g]), Color(TUSCHE, 0.25))
		krone.append(krone[0])
		draw_polyline(krone, TUSCHE, 2.5, true)
		draw_line(p + Vector2(0, 4) * g, p + Vector2(0, 12) * g, TUSCHE, 3.0)
	_male_dorf()
	_male_lager()

func _haus(p: Vector2, g: float, dach: Color) -> void:
	var wand := PackedVector2Array([p + Vector2(-22, 0) * g, p + Vector2(-22, -22) * g, p + Vector2(22, -22) * g, p + Vector2(22, 0) * g])
	draw_colored_polygon(wand, Color("efe2bd"))
	var d := PackedVector2Array([p + Vector2(-30, -20) * g, p + Vector2(0, -50) * g, p + Vector2(30, -20) * g])
	draw_colored_polygon(d, dach)
	wand.append(wand[0])
	d.append(d[0])
	draw_polyline(wand, TUSCHE, 3.0, true)
	draw_polyline(d, TUSCHE, 3.0, true)
	draw_rect(Rect2(p + Vector2(-5, -14) * g, Vector2(10, 14) * g), TUSCHE)

func _male_dorf() -> void:
	draw_circle(dorf, 92, Color(0.45, 0.3, 0.12, 0.16))
	_haus(dorf + Vector2(-34, -6), 1.0, Color("b8661c"))
	_haus(dorf + Vector2(30, -18), 0.85, Color("a3301c"))
	_haus(dorf + Vector2(0, 40), 1.15, Color("b8661c"))
	for i in 9:                                               # Palisade als Bogen zur Feindseite
		var w := -1.1 + i * 0.275
		var p := dorf + Vector2(cos(w), sin(w)) * 86.0
		var pf := PackedVector2Array([p + Vector2(-7, 12), p + Vector2(-7, -8), p + Vector2(0, -18), p + Vector2(7, -8), p + Vector2(7, 12)])
		draw_colored_polygon(pf, Color("9a6226"))
		pf.append(pf[0])
		draw_polyline(pf, TUSCHE, 2.5, true)

func _male_lager() -> void:
	draw_circle(lager, 120, Color(0.35, 0.1, 0.08, 0.14))
	for i in 5:
		var p := lager + Vector2([-50, 44, -10, 60, -70][i], [-70, -84, 96, 84, 70][i])
		var zelt := PackedVector2Array([p + Vector2(-24, 14), p + Vector2(0, -24), p + Vector2(24, 14)])
		draw_colored_polygon(zelt, Color("e6dcc0") if i % 2 == 0 else Color("a3301c"))
		zelt.append(zelt[0])
		draw_polyline(zelt, TUSCHE, 3.0, true)
		draw_line(p + Vector2(0, -24), p + Vector2(0, -38), TUSCHE, 3.0)
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -38), p + Vector2(14, -33), p + Vector2(0, -28)]), Color("7a1f14"))
