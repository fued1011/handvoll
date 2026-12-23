class_name Koerner
extends Node2D
## Einzelne Körner in und um den Wagen: Funken, Tropfen, Trümmer, Dampf, Schnee, Glitzer. Sie fallen auf die Bretter, prallen ab, laufen weg.
## Jedes Korn ist ein Bildpunkt. Alles wird in ein kleines Bild geschrieben und auf einmal gezeigt.
enum {TRUEMMER, FUNKE, TROPFEN, DAMPF, SCHNEE, GLITZER}
const HEISS := [Color("fff2b4"), Color("ffce5c"), Color("fb9c34"), Color("ee6b1f"), Color("cc3f1f"), Color("5e1822")]
const HOECHST := 2200
var breit := 128                   # Ladefläche
var hoch := 96
var tempo := 0.0                   # Fahrtwind
var _o := Vector2i(-60, -96)
var _gw := 1
var _gh := 1
var _x := PackedFloat32Array()
var _y := PackedFloat32Array()
var _vx := PackedFloat32Array()
var _vy := PackedFloat32Array()
var _l := PackedFloat32Array()     # Restzeit
var _m := PackedFloat32Array()     # Gesamtzeit
var _f := PackedInt64Array()
var _a := PackedInt32Array()
var _n := 0
var _daten := PackedByteArray()
var _bild: Image
var _tex: ImageTexture
var _heiss := PackedInt64Array()
var _grau := PackedInt64Array()

func _init() -> void:
	for q: PackedFloat32Array in [_x]:
		pass
	_x.resize(HOECHST)
	_y.resize(HOECHST)
	_vx.resize(HOECHST)
	_vy.resize(HOECHST)
	_l.resize(HOECHST)
	_m.resize(HOECHST)
	_f.resize(HOECHST)
	_a.resize(HOECHST)
	for c: Color in HEISS:
		_heiss.append(c.to_abgr32())
	for c: String in ["4a4456", "6c6678", "948fa0", "c0bcc6", "ece8e6"]:
		_grau.append(Color(c).to_abgr32())

func richte(b: int, h: int) -> void:
	breit = b * 32
	hoch = h * 32
	_gw = breit + 260
	_gh = hoch + 170
	_daten.resize(_gw * _gh * 4)
	_daten.fill(0)
	_bild = Image.create_from_data(_gw, _gh, false, Image.FORMAT_RGBA8, _daten)
	_tex = ImageTexture.create_from_image(_bild)
	_n = 0

func neu(art: int, p: Vector2, v: Vector2, dauer: float, farbe := Color.WHITE) -> void:
	if _n >= HOECHST:
		return
	_x[_n] = p.x
	_y[_n] = p.y
	_vx[_n] = v.x
	_vy[_n] = v.y
	_l[_n] = dauer
	_m[_n] = dauer
	_f[_n] = farbe.to_abgr32()
	_a[_n] = art
	_n += 1

func _process(dt: float) -> void:
	if _tex == null:
		return
	dt = minf(dt, 0.034)
	_daten.fill(0)
	var i := 0
	var zug := tempo * dt
	while i < _n:
		var l := _l[i] - dt
		if l <= 0.0:
			_n -= 1
			_x[i] = _x[_n]
			_y[i] = _y[_n]
			_vx[i] = _vx[_n]
			_vy[i] = _vy[_n]
			_l[i] = _l[_n]
			_m[i] = _m[_n]
			_f[i] = _f[_n]
			_a[i] = _a[_n]
			continue
		_l[i] = l
		var art := _a[i]
		var x := _x[i]
		var y := _y[i]
		var vx := _vx[i]
		var vy := _vy[i]
		var u := l / _m[i]
		var drin := x >= 0.0 and x < breit and y >= -2.0 and y < hoch
		if art == DAMPF:
			vy = lerpf(vy, -22.0, dt * 2.0)
			vx = lerpf(vx, sin(y * 0.13 + i) * 9.0, dt * 2.0)
		elif art == SCHNEE:
			vx += sin(l * 7.0 + i) * 60.0 * dt
			vy = lerpf(vy, 14.0, dt * 2.0)
		elif art == GLITZER:
			vy = lerpf(vy, -16.0, dt * 2.0)
			vx *= 1.0 - dt * 2.0
		else:
			vy += (260.0 if art == FUNKE else 620.0) * dt
		var nx := x + vx * dt
		var ny := y + vy * dt
		if drin:
			if nx < 0.0 or nx >= breit:
				vx = -vx * 0.4
				nx = clampf(nx, 0.0, breit - 1.0)
			if art == DAMPF:
				if ny < 1.0:                     # sammelt sich unter dem Dach und zieht zur Seite
					ny = 1.0 + float(i % 5)
					vx = (12.0 if i % 2 == 0 else -12.0) + vx * 0.5
			elif vy > 0.0 and int(ny + 1.0) / 32 != int(y + 1.0) / 32:   # trifft ein Brett
				ny = float(int(ny + 1.0) / 32 * 32 - 2)
				if art == TROPFEN:
					vx = (18.0 if i % 2 == 0 else -18.0) + vx * 0.3
					vy = 0.0 if vy < 90.0 else -vy * 0.18
				else:
					vy = 0.0 if vy < 40.0 else -vy * 0.32
					vx *= 0.55
		else:
			if ny > hoch + 44.0:                 # Straße: bleibt liegen und zieht vorbei
				ny = hoch + 44.0
				vy = -vy * 0.25
				vx *= 0.6
				nx -= zug
			elif art == DAMPF or art == FUNKE:
				nx -= zug * (1.0 - u) * 0.55
		_x[i] = nx
		_y[i] = ny
		_vx[i] = vx
		_vy[i] = vy
		var px := int(nx) - _o.x
		var py := int(ny) - _o.y
		if px > 0 and py > 0 and px < _gw - 1 and py < _gh - 1:
			var ort := (py * _gw + px) * 4
			match art:
				FUNKE:
					var s := mini(5, int((1.0 - u) * 6.0))
					_daten.encode_u32(ort, _heiss[s])
					if s < 3 and absf(vx) + absf(vy) > 70.0:      # Schweif
						_daten.encode_u32(((py - signi(int(vy / 25.0))) * _gw + px - signi(int(vx / 25.0))) * 4, _heiss[s + 2])
				DAMPF:
					var s := clampi(int(u * 4.0) + (i % 3) - 1, 0, 4) if _f[i] == 0xffffffff else -1
					var f := _grau[s] if s >= 0 else _f[i]
					if u > 0.45 or (px + py) % 2 == 0:
						_daten.encode_u32(ort, f)
						if u > 0.2:
							_daten.encode_u32(ort + 4, f)
							_daten.encode_u32(ort + _gw * 4, f)
						if u > 0.6:
							_daten.encode_u32(ort + _gw * 4 + 4, f)
				GLITZER:
					if sin(l * 26.0 + i * 1.7) > -0.2:
						_daten.encode_u32(ort, _f[i])
						if u > 0.5 and i % 4 == 0:
							for q: int in [-4, 4, -_gw * 4, _gw * 4]:
								_daten.encode_u32(ort + q, _f[i])
				TRUEMMER:
					if u > 0.25 or (px + py) % 2 == 0:
						_daten.encode_u32(ort, _f[i])
						if i % 3 == 0 and u > 0.25:
							_daten.encode_u32(ort + 4, _f[i])
				_:
					_daten.encode_u32(ort, _f[i])
		i += 1
	_bild.set_data(_gw, _gh, false, Image.FORMAT_RGBA8, _daten)
	_tex.update(_bild)
	queue_redraw()

func _draw() -> void:
	if _tex:
		draw_texture(_tex, Vector2(_o))

# --- Bündel ---------------------------------------------------------------

func funken(p: Vector2, n: int, wucht := 90.0, dauer := 0.7) -> void:
	for i in n:
		neu(FUNKE, p, Vector2.from_angle(randf() * TAU) * wucht * randf_range(0.2, 1.0) + Vector2(0, -wucht * 0.35), dauer * randf_range(0.4, 1.2))

func dampf(p: Vector2, n: int, r := 10.0, farbe := Color.WHITE, dauer := 1.6) -> void:
	for i in n:
		neu(DAMPF, p + Vector2.from_angle(randf() * TAU) * r * randf(), Vector2(randf_range(-26, 26), randf_range(-60, -8)), dauer * randf_range(0.4, 1.15), farbe)

func glitzer(p: Vector2, n: int, r := 12.0, farbe := Color("ffce5c")) -> void:
	for i in n:
		neu(GLITZER, p + Vector2.from_angle(randf() * TAU) * r * randf_range(0.3, 1.0), Vector2.from_angle(randf() * TAU) * randf_range(5, 50), randf_range(0.5, 1.3), farbe if i % 3 else Color("fff2b4"))

## Zerlegt ein Bild in seine Bildpunkte. "art" sagt, was daraus wird.
func zerfalle(bild: Image, ecke: Vector2, art: int, anteil: float, wucht: float, dauer: float, mitte := Vector2.INF, farbe := Color.TRANSPARENT) -> void:
	var g := bild.get_size()
	var m := ecke + Vector2(g) / 2.0 if mitte == Vector2.INF else mitte
	for y in g.y:
		for x in g.x:
			var c := bild.get_pixel(x, y)
			if c.a > 0.5 and randf() < anteil:
				var p := ecke + Vector2(x, y)
				var v := (p - m).normalized() * wucht * randf_range(0.3, 1.0) + Vector2(randf_range(-0.3, 0.3), randf_range(-0.7, 0.05)) * wucht
				neu(art, p, v, dauer * randf_range(0.5, 1.2), c if farbe.a == 0.0 else farbe)
