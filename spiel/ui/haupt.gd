extends Node2D
## Titel, Brief, Zahltag, Belohnung, Ende. Hält die Reise und speichert sie.
var ton := Ton.new()
var szene := Szene.new()
var spiel := Spielbild.new()
var decke := CanvasLayer.new()
var rahmen := SubViewportContainer.new()     # rechnet in Einheiten, zeichnet in voller Auflösung
var sicht := SubViewport.new()
var laut := Button.new()
var laden: Laden = null
var merk := {"reisen": 0, "siege": 0, "weit": 0, "fenster": false, "gelernt": false}   # bleibt über Reisen
var _tafel: Control = null
var _pause: Control = null
var _titelwagen: Wagenbild
const MERK := "user://laden_merk.txt"
static var REISE := "user://laden_reise.txt"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	spiel.process_mode = Node.PROCESS_MODE_PAUSABLE
	szene.process_mode = Node.PROCESS_MODE_PAUSABLE
	get_tree().paused = false
	get_tree().auto_accept_quit = false
	add_child(ton)
	rahmen.stretch = true
	rahmen.size = Vector2(1920, 1080)
	rahmen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rahmen.material = ShaderMaterial.new()
	rahmen.material.shader = load("res://ui/licht/farbe.gdshader")
	rahmen.add_child(sicht)
	sicht.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sicht.size_2d_override_stretch = true
	add_child(rahmen)
	sicht.add_child(szene)
	spiel.ton = ton
	spiel.szene = szene
	sicht.add_child(spiel)
	sicht.add_child(decke)
	Stil.setze(4)
	sicht.size_2d_override = Vector2i(Stil.b, Stil.h)
	szene.richte()
	spiel.gesichert.connect(_sichere)
	spiel.zahltag_gezahlt.connect(_belohnung)
	spiel.pleite.connect(_ende.bind(false))
	var probe := OS.get_cmdline_user_args().has("--fotos") or OS.get_cmdline_user_args().has("--stand")
	if not probe and FileAccess.file_exists(MERK):
		var d: Variant = str_to_var(FileAccess.get_file_as_string(MERK))
		if d is Dictionary:
			merk.merge(d, true)
	if not probe and merk.fenster:
		_fenster()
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

func _merke() -> void:
	if not Probe.aus:
		FileAccess.open(MERK, FileAccess.WRITE).store_string(var_to_str(merk))

func _sichere() -> void:
	merk.weit = maxi(merk.weit, laden.region * 4 + laden.halt)
	if laden.halt > 0:
		merk.gelernt = true
	_merke()
	if not Probe.aus or REISE.contains("klicktest"):
		FileAccess.open(REISE, FileAccess.WRITE).store_string(laden.sichere())

func _weg_tafel() -> void:
	if _tafel:
		_tafel.queue_free()
		_tafel = null

func _neue_tafel(inhalt: Control) -> void:
	_weg_tafel()
	_tafel = Control.new()
	_tafel.process_mode = Node.PROCESS_MODE_PAUSABLE
	decke.add_child(_tafel)
	_tafel.add_child(inhalt)

func _knopf(text: String, haupt: bool, p: Vector2, tat: Callable, breite := 100.0) -> Button:
	var b := Stil.knopf(text, haupt)
	b.position = p.round()
	b.custom_minimum_size = Vector2(breite, 26)
	b.pressed.connect(func() -> void:
		ton.spiel("klick")
		Probe.notiere("knopf", {"text": text})
		tat.call())
	if _tafel.get_children().any(func(k: Node) -> bool: return k is Brief):      # erst liegt der Brief, dann kommt der Knopf
		b.modulate.a = 0.0
		b.ready.connect(func() -> void:
			var tw := b.create_tween()
			tw.tween_interval(0.55)
			tw.tween_property(b, "modulate:a", 1.0, 0.2))
	_tafel.add_child(b)
	return b

func titel() -> void:
	spiel.schliesse()
	laut.position = Vector2(Stil.b - 24, 2)
	laut.visible = true
	szene.gegend = "wiese"
	szene.tempo = 34
	szene.zeit = 0.32
	szene.zeit_ziel = 0.32
	szene.mond = Vector2(0.56, 0.34)
	szene.mond_r = 0.31
	szene.blick = 1.0
	szene.stadt("haus")
	szene._stadt.position.x = -900
	ton.musik("musik_fahrt")
	if _titelwagen == null:
		_titelwagen = Wagenbild.new()
		_titelwagen.lok = true
		_titelwagen.faehrt = true
		sicht.add_child(_titelwagen)
		sicht.move_child(_titelwagen, 1)
	var r := Raster.new(15, 9)
	for t: Array in [["ofen", 3, 4, 0], ["erz", 4, 5, 0], ["mehl", 6, 6, 0], ["schwert", 0, 1, 0], ["axt", 1, 5, 0], ["schild", 9, 0, 0], ["runenschwert", 2, 0, 0], ["werkbank", 9, 5, 0], ["laterne", 12, 5, 0], ["eisen", 9, 7, 0], ["brot", 9, 5, 0], ["kraut", 13, 3, 0], ["heiltrank", 12, 3, 0], ["zaubertrank", 14, 3, 0], ["holz", 4, 3, 0], ["festmahl", 4, 1, 0], ["honig", 8, 3, 0], ["kohle", 8, 2, 0], ["met", 14, 1, 0], ["kristall", 13, 1, 0], ["mehl", 0, 7, 0]]:
		r.lege(t[0], t[1], t[2], t[3])
	_titelwagen.richte(r, 168.0, 238.0)
	szene.strasse = 258.0
	szene.licht_ort = Vector2(230, 26)
	szene.glut = 0.8
	_neue_tafel(Titelzug.new())
	var y := 118.0
	var alt: Laden = Laden.lade(FileAccess.get_file_as_string(REISE)) if FileAccess.file_exists(REISE) else null
	if alt:
		_knopf("Weiterfahren", true, Vector2(10, y), func() -> void:
			laden = alt
			_betritt())
		y += 30
	_knopf("Neue Reise", alt == null, Vector2(10, y), _aufbruch)
	y += 30
	_knopf("Beenden", false, Vector2(10, y), _beende)

## Vollbild und Fenster wechseln: F11, Alt+Enter oder im Menü.
func _fenster() -> void:
	var w := get_window()
	if merk.fenster:
		w.mode = Window.MODE_WINDOWED
		var platz := DisplayServer.screen_get_usable_rect(w.current_screen)
		var k := maxi(1, mini((platz.size.x - 16) / 480, (platz.size.y - 48) / 270))
		w.size = Vector2i(480, 270) * k
		w.position = platz.position + (platz.size - w.size) / 2 + Vector2i(0, 14)
	else:
		w.mode = Window.MODE_FULLSCREEN

func _wechsle_fenster() -> void:
	merk.fenster = not merk.fenster
	_fenster()
	_merke()

func _sichere_jetzt() -> void:
	if laden and _tafel == null and spiel.aktiv and laden.phase in ["ort", "fahrt"]:
		_sichere()

func _beende() -> void:
	_sichere_jetzt()
	get_tree().quit()

func _notification(was: int) -> void:
	if was == NOTIFICATION_WM_CLOSE_REQUEST:
		_beende()

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.keycode == KEY_F11 or (e.keycode == KEY_ENTER and e.alt_pressed):
		_wechsle_fenster()
		get_viewport().set_input_as_handled()
	elif e.keycode == KEY_ESCAPE and spiel.aktiv:
		_menue()
		get_viewport().set_input_as_handled()

func _menue() -> void:
	if _pause:
		_pause.queue_free()
		_pause = null
		get_tree().paused = false
		return
	get_tree().paused = true
	_pause = Control.new()
	_pause.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause.size = Vector2(Stil.b, Stil.h)
	decke.add_child(_pause)
	_pause.add_child(_dunkel())
	var y := Stil.h / 2.0 - 76
	for z: Array in [["Weiter", _menue], ["Vollbild" if merk.fenster else "Fenster", func() -> void:
			_wechsle_fenster()
			_menue()
			_menue()], ["Ton an" if ton.stumm else "Ton aus", func() -> void:
			laut.pressed.emit()
			_menue()
			_menue()]] + [["Zum Titel", func() -> void:
			_sichere_jetzt()
			get_tree().paused = false
			get_tree().reload_current_scene()], ["Beenden", _beende]]:
		var b := Stil.knopf(z[0], z[0] == "Weiter")
		b.position = Vector2(Stil.b / 2.0 - 55, y).round()
		b.custom_minimum_size = Vector2(110, 26)
		var tat: Callable = z[1]
		b.pressed.connect(func() -> void:
			ton.spiel("klick")
			tat.call())
		_pause.add_child(b)
		y += 31

func _dunkel() -> Dunkel:
	return Dunkel.new()

func _aufbruch() -> void:
	laden = Laden.neu(randi() if not Probe.aus else 7, not merk.gelernt)
	merk.reisen += 1
	_merke()
	ton.spiel("pfiff")
	var b := Brief.new()
	b.kunde = "ansgar"
	b.titel = "An den Lehrling"
	b.text = "Dein Meister ist tot. Sein Wagen gehört dir, seine Schulden auch. In vier Halten will ich %d Gold." % laden.schuld()
	_neue_tafel(_dunkel())
	_tafel.add_child(b)
	_knopf("Laden öffnen", true, Vector2(Stil.b / 2.0 - 50, Stil.h / 2.0 + 30), _betritt)

func _betritt() -> void:
	_weg_tafel()
	if _titelwagen:
		_titelwagen.queue_free()
		_titelwagen = null
	szene.mond = Vector2(0.60, 0.16)
	szene.mond_r = 0.10
	szene.blick = 0.0
	laut.visible = false
	spiel.beginne(laden)
	_sichere()

## Nach der Rate: eins von drei Stücken, geschenkt. Es liegt danach am Stand.
func _belohnung() -> void:
	if laden.letzte_region():
		_ende(true)
		return
	spiel.aktiv = false
	_neue_tafel(_dunkel())
	var k := Karten.new()
	k.titel = "Bezahlt. Such dir eins aus."
	var drei := laden.drei_stuecke()
	for a: String in drei:
		k.karten.append({"bild": a, "name": Raster.art(a).name, "text": Raster.art(a).text, "offen": true, "fuss": "%d mal %d Felder" % [Raster.mass(a).x, Raster.mass(a).y]})
	k.gewaehlt.connect(func(i: int) -> void:
		ton.spiel("greifer")
		Probe.notiere("stueck", {"name": drei[i]})
		laden.naechste_region()
		laden.ort.geraete[drei[i]] = 0
		laden.leute = []
		laden.uhr = laden.dauer
		_weg_tafel()
		spiel.beginne(laden)
		_sichere())
	_tafel.add_child(k)

func _ende(sieg: bool) -> void:
	spiel.aktiv = false
	DirAccess.remove_absolute(REISE)
	if sieg:
		merk.siege += 1
	_merke()
	ton.spiel("medaille" if sieg else "geplatzt")
	Probe.notiere("ende", {"sieg": sieg, "region": laden.region, "gold": laden.gold, "bilanz": laden.bilanz})
	var b := Brief.new()
	b.kunde = "ansgar"
	b.titel = "Schuldenfrei" if sieg else "Der Wagen gehört mir"
	b.text = "Quittiert. Dein Meister hat das nie geschafft." if sieg else "Dir fehlen %d. Steig ab." % (laden.schuld() - laden.gold)
	b.zeilen = [["Bedient", str(laden.bilanz.bedient)], ["Gegangen", str(laden.bilanz.verpasst)], ["Verdient", str(laden.bilanz.verdient)]]
	b.bestes = laden.bilanz.bestes
	b.wert = laden.bilanz.wert
	_neue_tafel(_dunkel())
	_tafel.add_child(b)
	_knopf("Zum Titel", false, Vector2(Stil.b / 2.0 - 106, Stil.h / 2.0 + 80), titel)
	_knopf("Neue Reise", true, Vector2(Stil.b / 2.0 + 6, Stil.h / 2.0 + 80), _aufbruch)

class Dunkel extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		draw_rect(Rect2(0, 0, Stil.b, Stil.h), Color(0.04, 0.03, 0.08, 0.72))

## Drei Karten zur Wahl.
class Karten extends Control:
	signal gewaehlt(i: int)
	var titel := ""
	var karten: Array = []
	var t := 0.0
	var _an := -1
	const G := Vector2(134, 164)
	func _platz(i: int) -> Rect2:
		var n := karten.size()
		return Rect2(Vector2(Stil.b / 2.0 + (i - n / 2.0) * (G.x + 10) + 5, Stil.h / 2.0 - 70).floor(), G)
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _input(e: InputEvent) -> void:
		if e is InputEventMouse:
			_an = -1
			for i in karten.size():
				if _platz(i).has_point(e.position) and karten[i].offen:
					_an = i
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _an >= 0 and t > 0.5:
			var i := _an
			set_process_input(false)
			get_viewport().set_input_as_handled()    # sonst greift derselbe Klick in den Wagen dahinter
			gewaehlt.emit(i)
	func _draw() -> void:
		Stil.schreibe(self, titel, Vector2(Stil.b / 2.0, Stil.h / 2.0 - 96), 27, Stil.GOLD, true)
		for i in karten.size():
			var k: Dictionary = karten[i]
			var r := _platz(i)
			var u := clampf(t * 4.0 - i * 0.35, 0, 1)
			r.position.y += roundf((1 - u) * (1 - u) * 160.0) - (4 if i == _an else 0)
			draw_style_box(Stil.flaeche("u_papier", 10, Color.WHITE if k.offen else Color(0.45, 0.42, 0.5)), r)
			if i == _an:
				draw_rect(r.grow(1), Stil.GOLD, false, 1)
			var m := r.position + Vector2(G.x / 2.0, 0)
			Ware.klein(self, k.bild, m + Vector2(0, 32), Vector2(56, 40))
			Stil.schreibe(self, k.name, m + Vector2(0, 62), 21 if Stil.breite(k.name, 21) < 118 else 19, Color("34101a"))
			Stil.absatz(self, k.text, r.position + Vector2(10, 82), G.x - 20, 19, Color("5c3228"), true)
			if k.fuss != "":
				Stil.schreibe(self, k.fuss, r.position + Vector2(G.x / 2.0, G.y - 14), 19, Color("a4623f"))

## Ein Brief: Anfang und Ende der Reise.
class Brief extends Control:
	var kunde := ""
	var titel := ""
	var text := ""
	var zeilen: Array = []
	var bestes := ""
	var wert := 0
	var t := 0.0
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var m := Vector2(Stil.b / 2.0, Stil.h / 2.0).floor()
		var h := 118.0 if zeilen.is_empty() else 176.0
		var o := m + Vector2(-150, -96 + roundf(pow(1 - minf(1, t * 3), 2) * 200.0))
		draw_style_box(Stil.flaeche("u_papier", 10), Rect2(o, Vector2(300, h)))
		draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(o + Vector2(12, 14), Vector2(62, 62)))
		draw_texture(Stil.bild("p_" + kunde), o + Vector2(15, 17))
		Stil.schreibe_links(self, titel, o + Vector2(86, 24), 21, Color("34101a"))
		Stil.absatz(self, text.substr(0, int(t * 60.0)), o + Vector2(86, 44), 200, 19, Color("5c3228"))
		var y := 96.0
		for z: Array in zeilen:
			Stil.schreibe_links(self, z[0], o + Vector2(20, y), 19, Color("7d4632"))
			Stil.schreibe_links(self, z[1], o + Vector2(130, y), 19, Color("34101a"))
			y += 16
		if bestes != "":
			draw_texture(Stil.bild("u_fach"), o + Vector2(190, 92))
			Ware.klein(self, bestes, o + Vector2(209, 110), Vector2(28, 30))
			Stil.schreibe(self, "+%d" % wert, o + Vector2(254, 111), 27, Color("37502f"))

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
		for x in range(0, int(g.x), 6):
			var u := clampf(t * 1.7 - x / g.x * 0.9, 0, 1)
			var y := -(1 - u) * (1 - u) * 90.0
			draw_texture_rect_region(l, Rect2(o + Vector2(x, y), Vector2(6, g.y)), Rect2(x, 0, 6, g.y))

