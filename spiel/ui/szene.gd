extends Control
## Die gezeichnete Szene des Schlachtfelds: Himmel, Horizont, Boden mit drei Wegen zum Dorf. Stimmung je Begegnung.

const Stil := preload("res://ui/stil.gd")

const HORIZONT := 132.0
const LINKS := 250.0
const STIMMUNG := {
	"nacht": {"oben": Color("0b1226"), "unten": Color("27365c"), "wolke": Color("070b18"), "fern": Color("141d33"), "nah": Color("0d1422"),
		"boden": Color("26331f"), "weg": Color("4a4130"), "gras": Color("3c5230"), "licht": Color("cfd8ff"), "mond": true},
	"feuer": {"oben": Color("1c0d0c"), "unten": Color("b8431a"), "wolke": Color("120807"), "fern": Color("3a1509"), "nah": Color("1c0c08"),
		"boden": Color("3a2416"), "weg": Color("6a4424"), "gras": Color("54401c"), "licht": Color("ffb056"), "feuer": true},
	"schnee": {"oben": Color("1c2738"), "unten": Color("6f8299"), "wolke": Color("121a27"), "fern": Color("51627a"), "nah": Color("2c394c"),
		"boden": Color("8d9cab"), "weg": Color("5f6a74"), "gras": Color("c9d4dc"), "licht": Color("ffffff"), "schnee": true},
	"abend": {"oben": Color("2a2a3a"), "unten": Color("d0612a"), "wolke": Color("17151c"), "fern": Color("5a3a22"), "nah": Color("2a1d14"),
		"boden": Color("4b4322"), "weg": Color("7c5a31"), "gras": Color("6c6a2c"), "licht": Color("ffcf7a"), "zelte": true},
	"wald": {"oben": Color("16241c"), "unten": Color("6f8a4e"), "wolke": Color("0e1811"), "fern": Color("2c452c"), "nah": Color("132015"),
		"boden": Color("33431f"), "weg": Color("5d4b2b"), "gras": Color("4f6a2e"), "licht": Color("e8f0b0")},
	"seuche": {"oben": Color("1a2016"), "unten": Color("7d8a3a"), "wolke": Color("10140c"), "fern": Color("3a4420"), "nah": Color("191e10"),
		"boden": Color("3a3f22"), "weg": Color("5c5632"), "gras": Color("56602a"), "licht": Color("d6e87a"), "nebel": true},
}
const ZU_STIMMUNG := {"woelfe": "nacht", "brand": "feuer", "frost": "schnee", "winterheer": "schnee", "jagd": "wald", "seuche": "seuche"}

signal neu_gemalt

var s: Dictionary = STIMMUNG["abend"]
var bahn_y: Array[float] = [222.0, 420.0, 618.0]
var feld_ende := 740.0
var _wege: Array = []                 # je Weg {oben, unten, spuren}
var _huegel: Array = []
var _wolken: Array = []
var _kleinkram: Array = []            # {art, p, g, f}
var _zeit := 0.0
var _flocken: Array = []
var lebendig: Control                 # bewegte Teile; das Feld hängt sie über das einmal gemalte Bild

func _init() -> void:
	size = Vector2(1920, 1080)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	lebendig = Control.new()
	lebendig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lebendig.draw.connect(_malelebendig)

## bild = Hintergrundbild der Begegnung (nur der Name bestimmt die Stimmung).
func setze(bild: String, stimmung: String = "") -> void:
	var name_ := bild.get_file().get_basename()
	s = STIMMUNG[stimmung] if STIMMUNG.has(stimmung) else STIMMUNG[ZU_STIMMUNG.get(name_, "abend")]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(name_) + 7
	_wege = []
	for y in bahn_y:
		var oben := PackedVector2Array()
		var unten := PackedVector2Array()
		var x := LINKS
		while x <= 1980.0:
			oben.append(Vector2(x, y - 76.0 + rng.randf_range(-5, 5)))
			unten.append(Vector2(x, y + 80.0 + rng.randf_range(-5, 5)))
			x += rng.randf_range(50, 90)
		var spuren: Array = []
		for versatz: float in [-26.0, 30.0]:
			var sp := PackedVector2Array()
			x = LINKS + rng.randf_range(0, 60)
			while x <= 1980.0:
				sp.append(Vector2(x, y + versatz + rng.randf_range(-4, 4)))
				x += rng.randf_range(40, 70)
			spuren.append(sp)
		_wege.append({"oben": oben, "unten": unten, "spuren": spuren})
	_huegel = []
	for lage in 2:
		var p := PackedVector2Array([Vector2(LINKS - 20, HORIZONT + 30)])
		var x := LINKS - 20
		var hoehe := 34.0 if lage == 0 else 16.0
		while x <= 1960.0:
			p.append(Vector2(x, HORIZONT - hoehe * (0.4 + 0.6 * absf(sin(x * (0.004 + 0.003 * lage) + lage * 2.0))) - rng.randf_range(0, 8)))
			x += rng.randf_range(60, 130)
		p.append(Vector2(1960, HORIZONT + 30))
		_huegel.append(p)
	_wolken = []
	for i in 9:
		var m := Vector2(rng.randf_range(LINKS, 1900), rng.randf_range(14, 96))
		var l := rng.randf_range(120, 330)
		var d := rng.randf_range(7, 15)
		_wolken.append(PackedVector2Array([m + Vector2(-l, 0), m + Vector2(-l * 0.4, -d), m + Vector2(l * 0.2, -d * 0.4), m + Vector2(l, -d * 1.2),
			m + Vector2(l * 0.5, d * 0.5), m + Vector2(-l * 0.1, d), m + Vector2(-l * 0.6, d * 0.4)]))
	_kleinkram = []
	for i in 230:
		var p := Vector2(rng.randf_range(LINKS + 30, 1900), rng.randf_range(HORIZONT + 10, feld_ende))
		var auf_weg := false
		for y in bahn_y:
			auf_weg = auf_weg or absf(p.y - y) < 84.0
		var wurf := rng.randf()
		if auf_weg and wurf < 0.8:
			continue
		_kleinkram.append({"art": "stein" if (auf_weg or wurf > 0.86) else "gras", "p": p, "g": rng.randf_range(0.7, 1.3), "f": rng.randf()})
	_kleinkram.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.p.y < b.p.y)
	_flocken = []
	if s.has("schnee"):
		for i in 90:
			_flocken.append(Vector3(rng.randf_range(0, 1920), rng.randf_range(0, 800), rng.randf_range(0.5, 1.5)))
	queue_redraw()
	neu_gemalt.emit()

func _process(delta: float) -> void:
	_zeit += delta
	if s.has("feuer") or s.has("schnee") or s.has("zelte") or s.has("nebel"):
		lebendig.queue_redraw()

func _verlauf(r: Rect2, oben: Color, unten: Color) -> void:
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([oben, oben, unten, unten]))

func _draw() -> void:
	var tusche := Stil.TINTE
	# Himmel
	_verlauf(Rect2(0, 0, 1920, HORIZONT + 20), s.oben, s.unten)
	if s.has("mond"):
		var m := Vector2(1420, 58)
		draw_circle(m, 62, Color(s.licht, 0.07))
		draw_circle(m, 44, Color(s.licht, 0.12))
		draw_circle(m, 30, Color("e9e4c8"))
		draw_arc(m, 30, 0, TAU, 32, tusche, 3.0, true)
	for w: PackedVector2Array in _wolken:
		draw_colored_polygon(w, s.wolke)
	# Horizont
	draw_colored_polygon(_huegel[0], s.fern)
	draw_polyline(_huegel[0], Color(tusche, 0.7), 3.0, true)
	draw_colored_polygon(_huegel[1], s.nah)
	_baeume()
	if s.has("zelte"):
		for i in 6:
			var p := Vector2(1240 + i * 112, HORIZONT + 6 - 6 * (i % 2))
			draw_colored_polygon(PackedVector2Array([p + Vector2(-26, 0), p + Vector2(0, -30), p + Vector2(26, 0)]), s.nah.lightened(0.12))
			draw_polyline(PackedVector2Array([p + Vector2(-26, 0), p + Vector2(0, -30), p + Vector2(26, 0)]), tusche, 3.0)
			draw_line(p + Vector2(0, -30), p + Vector2(0, -44), tusche, 3.0)
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -44), p + Vector2(14, -40), p + Vector2(0, -35)]), Stil.ROT)
	# Boden: nach hinten dunstig, nach vorn satt
	_verlauf(Rect2(0, HORIZONT + 18, 1920, feld_ende - HORIZONT - 18), s.boden.lerp(s.fern, 0.45), s.boden)
	_verlauf(Rect2(0, feld_ende, 1920, 1080 - feld_ende), s.boden, Stil.NACHT)
	draw_line(Vector2(LINKS, HORIZONT + 18), Vector2(1920, HORIZONT + 18), Color(tusche, 0.8), 4.0)
	for i in _wege.size():
		var w: Dictionary = _wege[i]
		var fl := PackedVector2Array(w.oben)
		var zurueck: PackedVector2Array = w.unten.duplicate()
		zurueck.reverse()
		fl.append_array(zurueck)
		var hell: Color = s.weg.lerp(s.fern, 0.16 - 0.08 * i).lightened(0.06)
		draw_colored_polygon(fl, hell)
		draw_polyline(w.oben, Color(tusche, 0.75), 4.0, true)
		draw_polyline(w.unten, Color(tusche, 0.75), 4.0, true)
		var schatten: PackedVector2Array = w.unten.duplicate()
		for j in schatten.size():
			schatten[j] += Vector2(0, -7)
		draw_polyline(schatten, Color(tusche, 0.22), 9.0, true)
		for sp: PackedVector2Array in w.spuren:
			draw_polyline(sp, Color(tusche, 0.3), 3.0, true)
	for k: Dictionary in _kleinkram:
		_ding(k)
	# von rechts kommt das Dunkel, vorn wird es Nacht
	draw_polygon(PackedVector2Array([Vector2(1380, HORIZONT), Vector2(1920, HORIZONT), Vector2(1920, feld_ende), Vector2(1380, feld_ende)]),
		PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.02, 0.04, 0.6), Color(0.02, 0.02, 0.04, 0.6), Color(0, 0, 0, 0)]))
	_verlauf(Rect2(0, feld_ende - 70, 1920, 110), Color(Stil.NACHT, 0.0), Color(Stil.NACHT, 0.9))
	draw_rect(Rect2(0, feld_ende + 40, 1920, 1080 - feld_ende - 40), Color(Stil.NACHT, 0.9))

## Was sich bewegt: Brände am Horizont, Lagerfeuer, Nebel, Schnee.
func _malelebendig() -> void:
	var c := lebendig
	if s.has("feuer"):
		for i in 5:
			_brand(Vector2(820 + i * 230 + 40 * sin(i * 3.1), HORIZONT + 4), 0.8 + 0.25 * sin(i * 1.7), i)
	if s.has("zelte"):
		for i in 3:
			c.draw_circle(Vector2(1288 + i * 224, HORIZONT + 4), 5.0 + 1.5 * sin(_zeit * 9.0 + i), Stil.GLUT)
	if s.has("nebel"):
		for i in 5:
			var x := fmod(_zeit * 12.0 + i * 500.0, 2600.0) - 400.0
			c.draw_rect(Rect2(x, 190.0 + i * 120.0, 620, 26), Color(s.licht, 0.06))
	for f: Vector3 in _flocken:
		var p := Vector2(fmod(f.x + _zeit * 40.0 * f.z + 30.0 * sin(_zeit + f.y), 1920.0), fmod(f.y + _zeit * 70.0 * f.z, 800.0))
		c.draw_circle(p, 2.2 * f.z, Color(1, 1, 1, 0.75))

func _baeume() -> void:
	var p: PackedVector2Array = _huegel[1]
	for i in range(1, p.size() - 1):
		if i % 3 == 0 and not s.has("zelte"):
			continue
		var fuss := p[i] + Vector2(0, 4)
		var h := 26.0 + 14.0 * absf(sin(i * 2.3))
		var baum := PackedVector2Array([fuss + Vector2(-13, 0), fuss + Vector2(-7, -h * 0.45), fuss + Vector2(-10, -h * 0.45), fuss + Vector2(0, -h), fuss + Vector2(10, -h * 0.45), fuss + Vector2(7, -h * 0.45), fuss + Vector2(13, 0)])
		draw_colored_polygon(baum, s.nah.darkened(0.2))
		if s.has("schnee"):
			draw_colored_polygon(PackedVector2Array([fuss + Vector2(-6, -h * 0.62), fuss + Vector2(0, -h), fuss + Vector2(6, -h * 0.62)]), Color("dfe8ee"))

## Brennendes Gehöft am Horizont: dunkler Giebel, darüber züngelnde Flamme.
func _brand(p: Vector2, g: float, i: int) -> void:
	lebendig.draw_circle(p + Vector2(0, -20), 90 * g, Color(s.licht, 0.08))
	var z := sin(_zeit * 8.0 + i * 2.0) * 5.0
	var z2 := sin(_zeit * 11.0 + i) * 4.0
	lebendig.draw_colored_polygon(PackedVector2Array([p + Vector2(-30, 0) * g, p + Vector2(-22 + z2, -34) * g, p + Vector2(-10, -22) * g, p + Vector2(z, -62) * g, p + Vector2(10, -26) * g,
		p + Vector2(22 - z2, -40) * g, p + Vector2(30, 0) * g]), Stil.GLUT)
	lebendig.draw_colored_polygon(PackedVector2Array([p + Vector2(-14, 0) * g, p + Vector2(-4 + z2, -24) * g, p + Vector2(z * 0.5, -40) * g, p + Vector2(12, -18) * g, p + Vector2(16, 0) * g]), Color("ffd35a"))
	lebendig.draw_colored_polygon(PackedVector2Array([p + Vector2(-34, 6) * g, p + Vector2(-34, -10) * g, p + Vector2(-8, -24) * g, p + Vector2(18, -8) * g, p + Vector2(18, 6) * g]), s.nah)

func _ding(k: Dictionary) -> void:
	var p: Vector2 = k.p
	var g: float = k.g * (0.75 + 0.5 * (p.y - HORIZONT) / (feld_ende - HORIZONT))
	if k.art == "stein":
		var f: Color = s.weg.lerp(Color("8a8478"), 0.5).darkened(0.1 + 0.2 * k.f)
		var st := PackedVector2Array([p + Vector2(-11, 3) * g, p + Vector2(-7, -5) * g, p + Vector2(3, -8) * g, p + Vector2(11, -2) * g, p + Vector2(9, 4) * g])
		draw_colored_polygon(st, f)
		st.append(st[0])
		draw_polyline(st, Color(Stil.TINTE, 0.8), 2.5, true)
	else:
		var f: Color = s.gras.lerp(s.licht, 0.12 * k.f)
		for b: float in [-9.0, -3.0, 4.0, 10.0]:
			var spitze := p + Vector2(b * 1.5 + 3.0 * sin(b), -15.0 - 5.0 * absf(sin(b * 2.0))) * g
			draw_colored_polygon(PackedVector2Array([p + Vector2(b - 3, 0) * g, spitze, p + Vector2(b + 3, 0) * g]), f)
			draw_line(p + Vector2(b - 3, 0) * g, spitze, Color(Stil.TINTE, 0.55), 1.5, true)
