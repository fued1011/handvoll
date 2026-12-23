class_name Gesicht
extends Node2D
## Augen einer Ware. Sie zeigen, wie es ihr geht: ruhig, Angst, Schlaf, froh, wild, hinüber. Ein Blick statt eines Zeichens.
const ORT := {   # Mitte und Abstand in Feldbreiten (ungedreht), Radius, Schräge
	"ofen": [1.0, 0.44, 0.30, 0.125], "becken": [0.50, 0.65, 0.13, 0.068], "erz": [0.48, 0.55, 0.16, 0.088], "glut": [0.42, 0.71, 0.125, 0.068], "roheisen": [0.42, 0.71, 0.125, 0.068],
	"stahl": [0.42, 0.71, 0.125, 0.068], "eis": [0.50, 0.57, 0.175, 0.088], "holz": [1.42, 0.42, 0.14, 0.092], "kohle": [0.48, 0.55, 0.16, 0.088], "brand": [0.48, 0.62, 0.15, 0.080],
	"fleisch": [0.50, 1.22, 0.155, 0.094], "rauchfleisch": [0.50, 1.22, 0.155, 0.094], "braten": [0.50, 1.22, 0.155, 0.094], "faul": [0.50, 1.22, 0.155, 0.094], "pilz": [0.41, 0.74, 0.078, 0.052], "trockenpilz": [0.41, 0.74, 0.078, 0.052],
	"pulver": [0.50, 0.53, 0.155, 0.095], "asche": [0.50, 0.70, 0.14, 0.066], "schlamm": [0.46, 0.76, 0.14, 0.066], "wasser": [0.50, 0.60, 0.16, 0.080], "rauch": [0.50, 0.50, 0.17, 0.086], "greifer": [0.27, 0.50, 0.0, 0.085]}
var art := ""
var zelle := 100.0
var laune := "ruhig"
var ziel := Vector2.INF          # wohin sie schaut (Weltpunkt), INF = umher
var _blick := Vector2.ZERO
var _lid := 0.0
var _zu := randf_range(0.5, 4.0)
var _such := Vector2.ZERO
var _weit := 1.0
var _t := randf() * 9.0

func _process(dt: float) -> void:
	_t += dt
	_zu -= dt
	if _zu < -0.13:
		_zu = randf_range(1.4, 5.0) if laune != "angst" else randf_range(0.5, 1.6)
		if randf() < 0.6:
			_such = Vector2.from_angle(randf() * TAU) * randf_range(0.2, 1.0)
	_lid = lerpf(_lid, 1.0 if _zu < 0.0 else 0.0, 1.0 - exp(-dt * 38.0))
	var r := _such
	if ziel != Vector2.INF:
		r = (ziel - global_position).limit_length(140.0) / 140.0
		if r.length() > 0.2:
			r = r.normalized()
	_blick = _blick.lerp(r.rotated(-global_rotation), 1.0 - exp(-dt * 11.0))
	_weit = lerpf(_weit, 1.22 if laune == "angst" else 1.0, 1.0 - exp(-dt * 9.0))
	queue_redraw()

func _draw() -> void:
	if not ORT.has(art):
		return
	var o: Array = ORT[art]
	var r: float = o[3] * zelle * _weit * 0.88
	var ab: float = o[2] * zelle * lerpf(1.0, 1.12, _weit - 1.0)
	var zitter := Vector2(sin(_t * 51.0), cos(_t * 43.0)) * zelle * 0.008 if laune == "angst" else Vector2.ZERO
	if art == "greifer":
		draw_circle(_blick * r * 0.42, r * 0.46, Stil.TINTE, true, -1, true)
		draw_circle(_blick * r * 0.42 - Vector2(r, r) * 0.14, r * 0.13, Color.WHITE, true, -1, true)
		return
	for s: float in [-1.0, 1.0]:
		var c := Vector2(s * ab, 0) + zitter
		if laune == "hin":
			var k := r * 0.75
			draw_line(c - Vector2(k, k), c + Vector2(k, k), Stil.TINTE, r * 0.5, true)
			draw_line(c + Vector2(-k, k), c + Vector2(k, -k), Stil.TINTE, r * 0.5, true)
			continue
		if laune == "froh" or laune == "schlaf":
			var auf := -1.0 if laune == "froh" else 1.0
			var pts := PackedVector2Array()
			for i in 11:
				var u := i / 10.0 * 2.0 - 1.0
				pts.append(c + Vector2(u * r * 1.05, auf * (1.0 - u * u) * r * 0.85 - auf * r * 0.3))
			draw_polyline(pts, Color("fff6e0"), r * 1.05, true)
			draw_circle(pts[0], r * 0.52, Color("fff6e0"), true, -1, true)
			draw_circle(pts[10], r * 0.52, Color("fff6e0"), true, -1, true)
			draw_polyline(pts, Stil.TINTE, r * 0.56, true)
			draw_circle(pts[0], r * 0.28, Stil.TINTE, true, -1, true)
			draw_circle(pts[10], r * 0.28, Stil.TINTE, true, -1, true)
			continue
		var offen := maxf(0.10, 1.0 - _lid)
		draw_set_transform(c, 0, Vector2(1, 1.12 * offen))
		draw_circle(Vector2.ZERO, r * 1.24, Stil.TINTE, true, -1, true)
		draw_circle(Vector2.ZERO, r, Color("ffe08a") if Ding.GLUEHT.has(art) else Color("fff6e0"), true, -1, true)
		if offen > 0.4:
			var p := r * (0.36 if laune == "angst" else 0.54)
			var w := _blick * r * 0.42
			draw_circle(w, p, Stil.TINTE, true, -1, true)
			draw_circle(w - Vector2(p, p) * 0.36, p * 0.34, Color.WHITE, true, -1, true)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if laune == "wild":
			draw_line(c + Vector2(-s * r * 1.45, -r * 0.42), c + Vector2(s * r * 1.45, -r * 1.55), Stil.TINTE, r * 0.72, true)
		elif laune == "angst":
			draw_line(c + Vector2(-s * r * 0.9, -r * 2.05), c + Vector2(s * r * 0.95, -r * 1.55), Stil.TINTE, r * 0.38, true)
	if laune == "schlaf":
		for i in 2:
			var u := fposmod(_t * 0.35 + i * 0.5, 1.0)
			var p := Vector2(ab + r * (1.5 + u * 2.0), -r * (1.5 + u * 5.0))
			var k := r * (0.5 + u * 0.6)
			draw_polyline(PackedVector2Array([p, p + Vector2(k, 0), p + Vector2(0, k), p + Vector2(k, k)]), Color(0.85, 0.95, 1.0, sin(u * PI)), r * 0.24, true)
