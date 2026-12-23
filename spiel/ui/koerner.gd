class_name Koerner
extends Node2D
## Funken, Tropfen, Trümmer, Dampf, Schnee und Glitzer im Wagen. Sie fallen auf die Bretter, prallen ab, laufen weg.
## Weiche Tupfer in zwei Lagen: eine deckt (Dampf, Tropfen, Trümmer), eine leuchtet (Funken, Glitzer).
enum {TRUEMMER, FUNKE, TROPFEN, DAMPF, SCHNEE, GLITZER}
const HOECHST := 900
var breit := 128                   # Ladefläche
var hoch := 96
var tempo := 0.0                   # Fahrtwind
var _k: Array[Dictionary] = []     # {a Art, p Ort, v Tempo, l Restzeit, m Gesamtzeit, f Farbe, g Größe}
var _lagen: Array[MultiMeshInstance2D] = []
var _puffer: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array()]

func _init() -> void:
	for i in 2:
		var m := MultiMeshInstance2D.new()
		m.multimesh = MultiMesh.new()
		m.multimesh.transform_format = MultiMesh.TRANSFORM_2D
		m.multimesh.use_colors = true
		var q := QuadMesh.new()
		q.size = Vector2(2, 2)
		m.multimesh.mesh = q
		m.multimesh.instance_count = HOECHST
		m.multimesh.visible_instance_count = 0
		m.texture = _tupfer(i == 1)
		if i == 1:
			m.material = Stil.additiv()
		_puffer[i].resize(HOECHST * 12)
		add_child(m)
		_lagen.append(m)

## Funken haben einen harten hellen Kern, Dampf ist nur Hof.
static func _tupfer(hell: bool) -> ImageTexture:
	var b := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
			b.set_pixel(x, y, Color(1, 1, 1, clampf(pow(maxf(0.0, 1.0 - d), 2.0) + (smoothstep(0.42, 0.22, d) if hell else 0.0), 0, 1) if hell else pow(maxf(0.0, 1.0 - d * d), 1.6)))
	return ImageTexture.create_from_image(b)

func richte(b: int, h: int) -> void:
	breit = b * 32
	hoch = h * 32
	_k.clear()

func neu(art: int, p: Vector2, v: Vector2, dauer: float, farbe := Color.WHITE) -> void:
	if _k.size() >= HOECHST:
		return
	var g := 0.0
	match art:
		DAMPF: g = randf_range(4.0, 8.0)
		FUNKE: g = randf_range(0.55, 1.0)
		TROPFEN: g = randf_range(0.7, 1.3)
		TRUEMMER: g = randf_range(0.7, 1.7)
		SCHNEE: g = randf_range(0.6, 1.2)
		GLITZER: g = randf_range(0.7, 1.5)
	_k.append({"a": art, "p": p, "v": v, "l": dauer, "m": dauer, "f": farbe, "g": g, "z": randf() * TAU})

func _process(dt: float) -> void:
	dt = minf(dt, 0.034)
	var zug := tempo * dt
	var n := [0, 0]
	var i := 0
	while i < _k.size():
		var t := _k[i]
		t.l -= dt
		if t.l <= 0.0:
			_k[i] = _k[-1]
			_k.pop_back()
			continue
		var art: int = t.a
		var p: Vector2 = t.p
		var v: Vector2 = t.v
		var u: float = t.l / t.m
		match art:
			DAMPF:
				v = v.lerp(Vector2(sin(p.y * 0.05 + t.z) * 5.0, -13.0), dt * 1.8)
			SCHNEE:
				v = Vector2(v.x + sin(t.l * 3.0 + t.z) * 18.0 * dt, lerpf(v.y, 10.0, dt * 2.0))
			GLITZER:
				v = Vector2(v.x * (1.0 - dt * 2.0), lerpf(v.y, -10.0, dt * 2.0))
			_:
				v.y += (150.0 if art == FUNKE else 560.0) * dt
		var q := p + v * dt
		if p.x >= 0.0 and p.x < breit and p.y >= -2.0 and p.y < hoch:
			if q.x < 0.0 or q.x >= breit:
				v.x *= -0.4
				q.x = clampf(q.x, 0.0, breit - 1.0)
			if art == DAMPF:
				if q.y < 5.0:                     # sammelt sich unter dem Dach und zieht zur Seite
					q.y = 5.0
					v.x = lerpf(v.x, 9.0 if t.z < PI else -9.0, dt * 3.0)
			elif v.y > 0.0 and int(q.y + 1.0) / hoch != int(p.y + 1.0) / hoch:   # trifft ein Brett
				q.y = float(int(q.y + 1.0) / hoch * hoch - 2)
				if art == TROPFEN:
					v = Vector2((12.0 if t.z < PI else -12.0) + v.x * 0.3, 0.0 if v.y < 90.0 else -v.y * 0.15)
				else:
					v = Vector2(v.x * 0.55, 0.0 if v.y < 40.0 else -v.y * 0.3)
		elif q.y > hoch + 44.0:                   # Straße: bleibt liegen und zieht vorbei
			q.y = hoch + 44.0
			v = Vector2(v.x * 0.6, -v.y * 0.25)
			q.x -= zug
		elif art == DAMPF or art == FUNKE:
			q.x -= zug * (1.0 - u) * 0.55
		t.p = q
		t.v = v
		var f: Color = t.f
		var lang: float = t.g
		var dick: float = t.g
		var lage := 0
		match art:
			FUNKE:
				lage = 1
				f = Color(1.0, 0.86, 0.5).lerp(Color(1.0, 0.32, 0.06), minf(1.0, (1.0 - u) * 1.5))
				f.a = smoothstep(0.0, 0.35, u)
				lang = dick * (1.0 + minf(4.0, v.length() * 0.035))
			GLITZER:
				lage = 1
				f.a = smoothstep(0.0, 0.5, u) * smoothstep(1.0, 0.85, u)
			DAMPF:
				if f == Color.WHITE:
					f = Color(0.80, 0.80, 0.86)
				f.a = 0.20 * smoothstep(0.0, 0.7, u) * smoothstep(1.0, 0.86, u)
				dick *= 1.0 + (1.0 - u) * 1.6
				lang = dick
			TROPFEN:
				f.a = 0.9 * smoothstep(0.0, 0.25, u)
				lang = dick * (1.0 + minf(2.0, v.length() * 0.012))
			_:
				f.a = smoothstep(0.0, 0.3, u)
		var r := v.normalized() if lang > dick else Vector2.RIGHT
		var j: int = n[lage] * 12
		var b := _puffer[lage]
		b[j] = r.x * lang
		b[j + 1] = -r.y * dick
		b[j + 3] = q.x
		b[j + 4] = r.y * lang
		b[j + 5] = r.x * dick
		b[j + 7] = q.y
		b[j + 8] = f.r
		b[j + 9] = f.g
		b[j + 10] = f.b
		b[j + 11] = f.a
		_puffer[lage] = b
		n[lage] += 1
		i += 1
	for l in 2:
		_lagen[l].multimesh.visible_instance_count = n[l]
		if n[l] > 0:
			_lagen[l].multimesh.buffer = _puffer[l]

# --- Bündel ---------------------------------------------------------------

func funken(p: Vector2, n: int, wucht := 90.0, dauer := 0.7) -> void:
	for i in ceili(n * 0.5):
		neu(FUNKE, p, Vector2.from_angle(randf() * TAU) * wucht * randf_range(0.2, 1.0) + Vector2(0, -wucht * 0.35), dauer * randf_range(0.5, 1.4))

func dampf(p: Vector2, n: int, r := 10.0, farbe := Color.WHITE, dauer := 1.6) -> void:
	for i in ceili(n * 0.22):
		neu(DAMPF, p + Vector2.from_angle(randf() * TAU) * r * randf(), Vector2(randf_range(-18, 18), randf_range(-38, -6)), dauer * randf_range(0.6, 1.3), farbe)

func glitzer(p: Vector2, n: int, r := 12.0, farbe := Color("ffce5c")) -> void:
	for i in ceili(n * 0.45):
		neu(GLITZER, p + Vector2.from_angle(randf() * TAU) * r * randf_range(0.3, 1.0), Vector2.from_angle(randf() * TAU) * randf_range(5, 40), randf_range(0.6, 1.4), farbe if i % 3 else Color("fff2b4"))

## Zerlegt ein Bild in Bröckchen seiner eigenen Farbe. "art" sagt, was daraus wird.
func zerfalle(bild: Image, ecke: Vector2, art: int, anteil: float, wucht: float, dauer: float, mitte := Vector2.INF, farbe := Color.TRANSPARENT) -> void:
	var g := bild.get_size()
	var m := ecke + Vector2(g) if mitte == Vector2.INF else mitte
	for y in g.y:
		for x in g.x:
			var c := bild.get_pixel(x, y)
			if c.a > 0.5 and randf() < anteil * 0.45:
				var p := ecke + Vector2(x + randf_range(-1.5, 1.5), y + randf_range(-1.5, 1.5)) * 2.0
				var v := (p - m).normalized() * wucht * randf_range(0.3, 1.0) + Vector2(randf_range(-0.3, 0.3), randf_range(-0.7, 0.05)) * wucht
				neu(art, p, v, dauer * randf_range(0.5, 1.2), Color(c, 1.0) if farbe.a == 0.0 else farbe)
