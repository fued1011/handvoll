extends Node2D
## Titel, die drei Fahrten, danach die Reihe ohne Ende.
var ton := Ton.new()
var szene := Szene.new()
var fahrt := Fahrt.new()
var decke := CanvasLayer.new()
var rahmen := SubViewportContainer.new()     # hier drin ist alles klein; draußen nur ganzzahlig vergrößert und auf die Palette gelegt
var sicht := SubViewport.new()
var laut := Button.new()
var fahrten: Array = []
var endlos: Array = []
var nr := 0
var reihe := 0
var kasse := 0
var beste := 0
var medaillen: Array = []
var _tafel: Control = null
var _titelwagen: Wagen
const MERK := "user://fracht.cfg"

func _ready() -> void:
	fahrten = JSON.parse_string(FileAccess.get_file_as_string("res://daten/fahrten.json"))
	endlos = JSON.parse_string(FileAccess.get_file_as_string("res://daten/endlos.json"))
	add_child(ton)
	rahmen.stretch = true
	rahmen.size = Vector2(1920, 1080)
	rahmen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rahmen.material = ShaderMaterial.new()
	rahmen.material.shader = load("res://ui/licht/palette.gdshader")
	rahmen.material.set_shader_parameter("lut", load("res://px/lut.png"))
	rahmen.add_child(sicht)
	sicht.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	sicht.snap_2d_transforms_to_pixel = true
	add_child(rahmen)
	sicht.add_child(szene)
	fahrt.ton = ton
	fahrt.szene = szene
	sicht.add_child(fahrt)
	sicht.add_child(decke)
	pixel(4)
	var c := ConfigFile.new()
	if c.load(MERK) == OK:
		beste = c.get_value("reihe", "beste", 0)
	fahrt.fertig.connect(_fertig)
	var a := OS.get_cmdline_user_args()
	for q: Array in [["--fotos", "durchlauf"], ["--stand", "stand"]]:
		if a.has(q[0]):
			Probe.aus = true
			var l: Node = load("res://tools/%s.gd" % q[1]).new()
			l.haupt = self
			l.ordner = a[a.find(q[0]) + 1]
			add_child(l)
	laut.icon = Stil.bild("z_ton")
	laut.flat = true
	laut.focus_mode = Control.FOCUS_NONE
	laut.modulate.a = 0.7
	laut.pressed.connect(func() -> void:
		ton.schalte()
		laut.modulate.a = 0.25 if ton.stumm else 0.7)
	decke.add_child(laut)
	titel()

func pixel(k: int) -> void:
	Stil.setze(k)
	rahmen.stretch_shrink = k
	laut.position = Vector2(Stil.b - 112, 2)
	szene.richte()

func _weg_tafel() -> void:
	if _tafel:
		_tafel.queue_free()
		_tafel = null

func titel() -> void:
	_weg_tafel()
	fahrt.schliesse()
	pixel(4)
	szene.gegend = "wiese"
	szene.wetter = ""
	szene.tempo = 60
	szene.zeit = 0.32
	szene.zeit_ziel = 0.32
	szene.mond = Vector2(0.56, 0.34)
	szene.mond_r = 0.31
	szene.blick = 1.0
	ton.musik("musik_fahrt")
	_titelwagen = Wagen.new()
	sicht.add_child(_titelwagen)
	sicht.move_child(_titelwagen, 1)
	_titelwagen.richte(5, 3)
	laut.position = Vector2(Stil.b - 24, Stil.h - 24)
	_titelwagen._grund = Vector2(96, 119)
	_titelwagen._setze_blick(0.0)
	szene.strasse = _titelwagen.strassenhoehe()
	szene.licht_ort = Vector2(176, 26)
	szene.glut = 0.8
	_titelwagen.faehrt = true
	var l := Ladung.new(5, 3)
	for t: Array in [["ofen", 1, 1, 0], ["erz", 3, 2, 0], ["eis", 3, 1, 0], ["holz", 1, 0, 0], ["fleisch", 0, 0, 1], ["pilz", 4, 2, 0], ["pulver", 4, 0, 0], ["greifer", 4, 1, 3], ["stahl", 0, 2, 0]]:
		l.lege(t[0], t[1], t[2], t[3])
	_titelwagen.zeige(l, {}, false)
	_titelwagen.einfluss = []
	_tafel = Control.new()
	decke.add_child(_tafel)
	var z := Titelzug.new()
	_tafel.add_child(z)
	var b := Stil.knopf("Losfahren", true)
	b.position = Vector2(140, 238)
	b.custom_minimum_size = Vector2(100, 26)
	b.pressed.connect(func() -> void:
		ton.spiel("pfiff")
		nr = 0
		starte())
	_tafel.add_child(b)
	var q := Stil.knopf("Beenden")
	q.position = Vector2(246, 238)
	q.custom_minimum_size = Vector2(76, 26)
	q.pressed.connect(func() -> void: get_tree().quit())
	_tafel.add_child(q)

func starte(nochmal := false) -> void:
	_weg_tafel()
	szene.mond = Vector2(0.735, 0.20)
	szene.mond_r = 0.10
	if _titelwagen:
		_titelwagen.queue_free()
		_titelwagen = null
	if nr < fahrten.size():
		pixel(Wagen.pixel(int(fahrten[nr].b), int(fahrten[nr].h)))
		fahrt.beginne(fahrten[nr], "", fahrt.letzte_packung if nochmal else null)
	else:
		if reihe == 0:
			endlos.shuffle()
			kasse = 0
		var e: Dictionary = endlos[reihe % endlos.size()]
		pixel(Wagen.pixel(int(e.b), int(e.h)))
		fahrt.beginne(e, "Fahrt %d" % (reihe + 1))

func _fertig(e: Dictionary) -> void:
	var in_reihe := nr >= fahrten.size()
	if in_reihe and e.ok:
		reihe += 1
		kasse += e.wert
		if reihe > beste:
			beste = reihe
			var c := ConfigFile.new()
			c.set_value("reihe", "beste", beste)
			c.save(MERK)
	_tafel = Control.new()
	decke.add_child(_tafel)
	var g := Ergebnis.new()
	g.e = e
	g.auftrag = fahrt.seiten.auftrag
	g.in_reihe = in_reihe
	g.reihe = reihe
	g.kasse = kasse
	g.beste = beste
	_tafel.add_child(g)
	var knoepfe: Array = []
	if not in_reihe:
		knoepfe.append(["Nochmal", starte.bind(true), not e.ok])
		if e.ok:
			knoepfe.append(["Weiter", func() -> void: nr += 1; starte(), true])
	elif e.ok:
		knoepfe.append(["Nächste Fahrt", starte, true])
	else:
		knoepfe.append(["Zum Titel", func() -> void: reihe = 0; titel(), false])
		knoepfe.append(["Neue Reihe", func() -> void: reihe = 0; starte(), true])
	var x := roundf(Stil.b / 2.0 - knoepfe.size() * 48.0)
	for k: Array in knoepfe:
		var b := Stil.knopf(k[0], k[2])
		b.position = Vector2(x + 3, roundf(Stil.h / 2.0) + 65)
		b.custom_minimum_size = Vector2(90, 26)
		b.pressed.connect(func() -> void:
			ton.spiel("klick")
			Probe.notiere("knopf", {"text": k[0], "nr": nr, "reihe": reihe})
			(k[1] as Callable).call())
		_tafel.add_child(b)
		x += 96

class Titelzug extends Control:
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	## Das Logo fällt Spalte für Spalte ein und wippt dann ganz leicht.
	func _draw() -> void:
		var l := Stil.bild("logo")
		var g := l.get_size()
		var o := Vector2(floorf((Stil.b - g.x) / 2.0), 3)
		for x in range(0, int(g.x), 4):
			var u := clampf(t * 1.7 - x / g.x * 0.9, 0, 1)
			var y := roundf(-(1 - u) * (1 - u) * 90.0 + sin(t * 1.3 + x * 0.012) * 1.2)
			draw_texture_rect_region(l, Rect2(o + Vector2(x, y), Vector2(4, g.y)), Rect2(x, 0, 4, g.y))

class Ergebnis extends Control:
	var e := {}
	var auftrag: Array = []
	var in_reihe := false
	var reihe := 0
	var kasse := 0
	var beste := 0
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var braun := Color("34101a")
		for y in range(0, Stil.h, 2):
			draw_rect(Rect2(0, y, Stil.b, 1), Color("0b0a14"))
		draw_rect(Rect2(0, 0, Stil.b, Stil.h), Color(0.04, 0.03, 0.08, 0.45))
		var m := Vector2(Stil.b / 2.0, Stil.h / 2.0 - roundf(50 * pow(1 - minf(1, t * 4), 2))).floor()
		draw_style_box(Stil.flaeche("u_papier", 10), Rect2(m - Vector2(122, 94), Vector2(244, 192)))
		Stil.schreibe(self, "Geliefert" if e.ok else "Geplatzt", m + Vector2(0, -66), 43, braun if e.ok else Color("942a24"))
		for i in 3:
			var p := m + Vector2((i - 1) * 54, -26 - (4 if i == 1 else 0))
			var u := clampf((t - 0.25 - i * 0.22) * 6, 0, 1)
			Stil.zeichne(self, "z_medaille_g", p, Color(0.62, 0.42, 0.30, 0.45))
			if i < e.medaille and u > 0:
				Stil.zeichne(self, "z_medaille_g", p - Vector2(0, roundf((1 - u) * 14)), Stil.MEDAILLE[i])
				var w := t - 0.42 - i * 0.22
				if w > 0.0 and w < 0.5:
					for q in 10:
						draw_rect(Rect2((p + Vector2(0, 8) + Vector2.from_angle(q * TAU / 10.0) * (14 + w * 50)).floor(), Vector2(2, 2)), Color("fb9c34"))
		var n := auftrag.size()
		for i in n:
			var a: Array = auftrag[i]
			var x := (i - (n - 1) / 2.0) * 74.0
			draw_texture(Stil.bild("u_fach"), (m + Vector2(x - 36, 2)).floor())
			Stil.zeichne(self, "m_" + a[0], m + Vector2(x - 17, 20))
			Stil.schreibe(self, "%d/%d" % [a[2], a[1]], m + Vector2(x + 18, 21), 19, Color("37502f") if a[2] >= a[1] else Color("942a24"))
		var z := int(e.wert * clampf((t - 0.3) * 1.6, 0, 1))
		var ym := 50 if not in_reihe else 46
		Stil.zeichne(self, "z_muenze", m + Vector2(-18, ym))
		Stil.schreibe(self, str(z), m + Vector2(10, ym), 27, braun)
		if in_reihe:
			Stil.schreibe(self, "Reihe %d   beste %d   Kasse %d" % [reihe, beste, kasse], m + Vector2(0, 98), 8, Stil.BEIN, true)
