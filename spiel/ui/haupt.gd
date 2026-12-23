extends Node2D
## Titel, die drei Fahrten, danach die Reihe ohne Ende.
var ton := Ton.new()
var szene := Szene.new()
var fahrt := Fahrt.new()
var decke := CanvasLayer.new()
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
	add_child(szene)
	fahrt.ton = ton
	fahrt.szene = szene
	add_child(fahrt)
	add_child(decke)
	var c := ConfigFile.new()
	if c.load(MERK) == OK:
		beste = c.get_value("reihe", "beste", 0)
	fahrt.fertig.connect(_fertig)
	var a := OS.get_cmdline_user_args()
	if a.has("--fotos"):
		Probe.aus = true
		var l: Node = load("res://tools/durchlauf.gd").new()
		l.haupt = self
		l.ordner = a[a.find("--fotos") + 1]
		add_child(l)
	if a.has("--stand"):
		Probe.aus = true
		var l: Node = load("res://tools/stand.gd").new()
		l.haupt = self
		l.ordner = a[a.find("--stand") + 1]
		add_child(l)
	var laut := Button.new()
	laut.icon = Stil.bild("z_ton")
	laut.expand_icon = true
	laut.flat = true
	laut.focus_mode = Control.FOCUS_NONE
	laut.position = Vector2(1846, 1026)
	laut.size = Vector2(54, 46)
	laut.modulate.a = 0.75
	laut.pressed.connect(func() -> void:
		ton.schalte()
		laut.modulate.a = 0.25 if ton.stumm else 0.75)
	decke.add_child(laut)
	titel()

func _weg_tafel() -> void:
	if _tafel:
		_tafel.queue_free()
		_tafel = null

func titel() -> void:
	_weg_tafel()
	fahrt.schliesse()
	szene.gegend = "wiese"
	szene.wetter = ""
	szene.tempo = 260
	szene.zeit = 0.34
	szene.zeit_ziel = 0.34
	szene.mond = Vector2(1010, 400)
	szene.mond_r = 400
	szene.blick = 0.0
	ton.musik("musik_fahrt")
	_titelwagen = Wagen.new()
	add_child(_titelwagen)
	_titelwagen.richte(5, 3)
	_titelwagen.scale = Vector2(0.74, 0.74)
	_titelwagen._basis = Vector2(630, 462)
	_titelwagen.faehrt = true
	var l := Ladung.new(5, 3)
	for t: Array in [["ofen", 1, 1, 0], ["erz", 3, 2, 0], ["eis", 3, 1, 0], ["holz", 1, 0, 0], ["fleisch", 0, 0, 1], ["pilz", 4, 2, 0], ["pulver", 4, 0, 0], ["greifer", 4, 1, 3]]:
		l.lege(t[0], t[1], t[2], t[3])
	_titelwagen.zeige(l, {}, false)
	_titelwagen.einfluss = []
	_tafel = Control.new()
	decke.add_child(_tafel)
	var z := Titelzug.new()
	_tafel.add_child(z)
	var b := Stil.knopf("Losfahren", true)
	b.position = Vector2(770, 846)
	b.custom_minimum_size = Vector2(380, 116)
	b.pressed.connect(func() -> void:
		ton.spiel("pfiff")
		nr = 0
		starte())
	_tafel.add_child(b)
	var q := Stil.knopf("Beenden")
	q.position = Vector2(840, 972)
	q.custom_minimum_size = Vector2(240, 84)
	q.pressed.connect(func() -> void: get_tree().quit())
	_tafel.add_child(q)

func starte(nochmal := false) -> void:
	_weg_tafel()
	szene.mond = Vector2(1395, 225)
	szene.mond_r = 112
	if _titelwagen:
		_titelwagen.queue_free()
		_titelwagen = null
	if nr < fahrten.size():
		fahrt.beginne(fahrten[nr], "", fahrt.letzte_packung if nochmal else null)
	else:
		if reihe == 0:
			endlos.shuffle()
			kasse = 0
		fahrt.beginne(endlos[reihe % endlos.size()], "Fahrt %d" % (reihe + 1))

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
	var x := 960.0 - knoepfe.size() * 160.0
	for k: Array in knoepfe:
		var b := Stil.knopf(k[0], k[2])
		b.position = Vector2(x + 10, 790)
		b.custom_minimum_size = Vector2(300, 108)
		b.pressed.connect(func() -> void:
			ton.spiel("klick")
			Probe.notiere("knopf", {"text": k[0], "nr": nr, "reihe": reihe})
			(k[1] as Callable).call())
		_tafel.add_child(b)
		x += 320

class Titelzug extends Control:
	var t := 0.0
	const GROSS := 214
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var w := "Lebende Fracht"
		var f := Stil.schrift(1)
		var x := 960 - f.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, GROSS).x / 2.0
		var da := clampf(t * 0.9, 0, 1)
		Stil.schein(self, Vector2(960, 150), 760, Color(0.03, 0.01, 0.06, 0.42 * da))
		for lage in 3:     # erst Rand, dann Tiefe, dann Gold
			var px := x
			for i in w.length():
				var b := w[i]
				var u := clampf(t * 2.2 - i * 0.09, 0, 1)
				var p := Vector2(px, 212 + (1 - u) * (1 - u) * 60 + sin(t * 1.2 + i * 0.5) * 2.5)
				if lage == 0:
					draw_string_outline(f, p + Vector2(0, 7), b, HORIZONTAL_ALIGNMENT_LEFT, -1, GROSS, 34, Color(0.07, 0.03, 0.06, u))
				elif lage == 1:
					draw_string(f, p + Vector2(0, 7), b, HORIZONTAL_ALIGNMENT_LEFT, -1, GROSS, Color(0.52, 0.24, 0.10, u))
				else:
					var g := pow(maxf(0.0, sin(t * 0.9 - i * 0.22)), 24.0)
					draw_string(f, p, b, HORIZONTAL_ALIGNMENT_LEFT, -1, GROSS, Color(Color("f6c25a").lerp(Color("fffbe0"), g), u))
				px += f.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, GROSS).x

class Ergebnis extends Control:
	var e := {}
	var auftrag: Array = []
	var in_reihe := false
	var reihe := 0
	var kasse := 0
	var beste := 0
	var t := 0.0
	var _glanz := Control.new()
	func _ready() -> void:
		_glanz.material = Stil.additiv()
		_glanz.draw.connect(_male_glanz)
		_glanz.show_behind_parent = false
		add_child(_glanz)
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
		_glanz.queue_redraw()
	func _platz(i: int) -> Vector2:
		return Vector2(776 + i * 184, 452 - (20 if i == 1 else 0))
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1920, 1080), Color(0.03, 0.015, 0.05, 0.6 * minf(1, t * 4)))
		var o := Vector2(0, -60 * pow(1 - minf(1, t * 4), 2))
		draw_style_box(Stil.flaeche("f_pergament", 110), Rect2(Vector2(500, 196) + o, Vector2(920, 690)))
		Stil.schreibe(self, "Geliefert" if e.ok else "Auftrag geplatzt", Vector2(960, 304) + o, 112, Color("4a1c14") if e.ok else Color("9c2a22"), 1)
		for i in 3:
			var p := _platz(i) + o
			var u := clampf((t - 0.25 - i * 0.22) * 5, 0, 1)
			Stil.zeichne(self, "z_medaille", p, 142, Color(0.36, 0.22, 0.16, 0.28))
			if i < e.medaille and u > 0:
				Stil.zeichne(self, "z_medaille", p, 162 + 120 * (1 - u), Color(Stil.MEDAILLE[i], u))
		var n := auftrag.size()
		for i in n:
			var a: Array = auftrag[i]
			var ok: bool = a[2] >= a[1]
			var x := 960.0 + (i - (n - 1) / 2.0) * 224.0
			draw_texture_rect(Stil.bild("f_fach"), Rect2(Vector2(x - 96, 556) + o, Vector2(92, 92)), false)
			Stil.zeichne(self, a[0], Vector2(x - 50, 602) + o, 76)
			Stil.schreibe(self, "%d/%d" % [a[2], a[1]], Vector2(x + 44, 602) + o, 48, Color("3d6b22") if ok else Color("9c2a22"), 900)
		var z := int(e.wert * clampf((t - 0.3) * 1.6, 0, 1))
		Stil.zeichne(self, "z_muenze", Vector2(960 - 72, 700) + o, 66)
		Stil.schreibe(self, str(z), Vector2(960 + 36, 700) + o, 78, Color("4a1c14"), 900)
		if in_reihe:
			Stil.schreibe(self, "Reihe %d   ·   beste %d   ·   Kasse %d" % [reihe, beste, kasse], Vector2(960, 756) + o, 32, Color("7a4a32"), 700)
	func _male_glanz() -> void:
		for i in e.medaille:
			var u: float = t - 0.25 - i * 0.22
			if u > 0.0:
				Stil.schein(_glanz, _platz(i), 130 + 90 * u, Color(Stil.MEDAILLE[i], maxf(0.10, 0.8 - u * 1.4)))
