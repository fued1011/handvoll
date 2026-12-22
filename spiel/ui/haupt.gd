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
	szene.gegend = "wueste"
	szene.wetter = ""
	szene.tempo = 260
	ton.musik("musik_fahrt")
	_titelwagen = Wagen.new()
	add_child(_titelwagen)
	_titelwagen.richte(5, 3)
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
	b.position = Vector2(780, 860)
	b.custom_minimum_size = Vector2(360, 100)
	b.pressed.connect(func() -> void:
		ton.spiel("pfiff")
		nr = 0
		starte())
	_tafel.add_child(b)
	var q := Stil.knopf("Beenden")
	q.position = Vector2(850, 984)
	q.custom_minimum_size = Vector2(220, 60)
	q.pressed.connect(func() -> void: get_tree().quit())
	_tafel.add_child(q)

func starte(nochmal := false) -> void:
	_weg_tafel()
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
		b.position = Vector2(x + 10, 730)
		b.custom_minimum_size = Vector2(300, 90)
		b.pressed.connect(func() -> void:
			ton.spiel("klick")
			Probe.notiere("knopf", {"text": k[0], "nr": nr, "reihe": reihe})
			(k[1] as Callable).call())
		_tafel.add_child(b)
		x += 320

class Titelzug extends Control:
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var w := "Lebende Fracht"
		var f := Stil.schrift(900)
		var x := 960 - f.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 132).x / 2.0
		for i in w.length():
			var b := w[i]
			var u := clampf(t * 2.4 - i * 0.11, 0, 1)
			var y := 142 - (1 - u) * (1 - u) * 260 + sin(t * 1.6 + i * 0.6) * 5
			draw_string_outline(f, Vector2(x, y), b, HORIZONTAL_ALIGNMENT_LEFT, -1, 132, 26, Stil.TINTE)
			draw_string(f, Vector2(x, y), b, HORIZONTAL_ALIGNMENT_LEFT, -1, 132, Stil.GOLD if i < 7 else Stil.BEIN)
			x += f.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, 132).x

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
		draw_rect(Rect2(0, 0, 1920, 1080), Color(0.05, 0.04, 0.05, 0.5 * minf(1, t * 4)))
		var o := Vector2(0, -40 * pow(1 - minf(1, t * 4), 2))
		draw_style_box(Stil.kasten(Stil.PAPIER, Stil.TINTE, 7, 22, 6), Rect2(Vector2(560, 250) + o, Vector2(800, 610)))
		Stil.schreibe(self, "Geliefert" if e.ok else "Auftrag geplatzt", Vector2(960, 312) + o, 54, Stil.TINTE if e.ok else Color("a8392c"), 900)
		for i in 3:
			var p := Vector2(790 + i * 170, 440 - (18 if i == 1 else 0)) + o
			var u := clampf((t - 0.25 - i * 0.22) * 5, 0, 1)
			Stil.zeichne(self, "z_medaille", p, 128, Color(0.4, 0.35, 0.3, 0.28))
			if i < e.medaille and u > 0:
				Stil.zeichne(self, "z_medaille", p, 140 + 110 * (1 - u), Color(Stil.MEDAILLE[i], u))
		var x := 960 - auftrag.size() * 90 + 90 - 90
		for a: Array in auftrag:
			var ok: bool = a[2] >= a[1]
			Stil.zeichne(self, a[0], Vector2(x + 50, 590) + o, 76)
			Stil.schreibe(self, "%d/%d" % [a[2], a[1]], Vector2(x + 126, 590) + o, 34, Color("4f8a2f") if ok else Color("a8392c"), 900)
			x += 180
		Stil.zeichne(self, "z_muenze", Vector2(880, 672) + o, 52)
		Stil.schreibe(self, str(e.wert), Vector2(980, 672) + o, 54, Stil.TINTE, 900)
		if in_reihe:
			Stil.schreibe(self, "Reihe %d   ·   beste %d   ·   Kasse %d" % [reihe, beste, kasse], Vector2(960, 842) + o, 24, Color("7a6c56"), 800)
