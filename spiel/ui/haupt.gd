extends Node2D
## Titel, Aufbruch, Zahltag, Umbauten, Ende, Frachtbuch. Hält die Reise und speichert sie.
var ton := Ton.new()
var szene := Szene.new()
var fahrt := Fahrt.new()
var decke := CanvasLayer.new()
var rahmen := SubViewportContainer.new()     # rechnet in Einheiten, zeichnet in voller Auflösung
var sicht := SubViewport.new()
var laut := Button.new()
var lauf: Lauf = null
var merk := {"entdeckt": {}, "reisen": 0, "siege": 0, "weit": 0, "stufe": 0, "fenster": false, "gelernt": false, "gesagt": {}}   # bleibt über Reisen
var _tafel: Control = null
var _pause: Control = null
var _titelwagen: Wagen
const MERK := "user://frachtbuch.txt"
static var REISE := "user://reise.txt"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	fahrt.process_mode = Node.PROCESS_MODE_PAUSABLE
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
	fahrt.ton = ton
	fahrt.szene = szene
	sicht.add_child(fahrt)
	sicht.add_child(decke)
	pixel(4)
	fahrt.angekommen.connect(_sichere)
	fahrt.zahlen.connect(_zahltag)
	fahrt.pleite.connect(_ende.bind(false))
	fahrt.groesse_neu.connect(func() -> void:
		_stelle_auf(false)
		fahrt.wagen.beben(4)
		fahrt.wagen.koerner.dampf(Vector2(fahrt.plan.b * 16, 10), 90, 60.0, Color("7d4632"), 1.2))
	fahrt.entdeckt.connect(func(x: String) -> void:
		merk.entdeckt[x] = true
		_merke())
	var probe := OS.get_cmdline_user_args().has("--fotos") or OS.get_cmdline_user_args().has("--stand")
	if not probe and FileAccess.file_exists(MERK):
		var d: Variant = str_to_var(FileAccess.get_file_as_string(MERK))
		if d is Dictionary:
			merk.merge(d, true)
	if not probe and merk.fenster:
		_fenster()
	fahrt.lehre.merk = merk
	fahrt.gelernt.connect(_merke)
	fahrt.kennt = merk.entdeckt
	Hinweis.entdeckt = merk.entdeckt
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
	sicht.size_2d_override = Vector2i(Stil.b, Stil.h)
	laut.position = Vector2(Stil.b - 112, 2)
	szene.richte()

func _merke() -> void:
	if not Probe.aus:
		FileAccess.open(MERK, FileAccess.WRITE).store_string(var_to_str(merk))

func _sichere() -> void:
	merk.weit = maxi(merk.weit, lauf.region * 4 + lauf.fahrt)
	_merke()
	if not Probe.aus or REISE.contains("klicktest"):
		FileAccess.open(REISE, FileAccess.WRITE).store_string(lauf.sichere())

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
	_tafel.add_child(b)
	return b

func titel() -> void:
	fahrt.schliesse()
	pixel(4)
	laut.position = Vector2(Stil.b - 24, 2)
	szene.gegend = "wiese"
	szene.wetter = ""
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
		_titelwagen = Wagen.new()
		sicht.add_child(_titelwagen)
		sicht.move_child(_titelwagen, 1)
	_titelwagen.richte(5, 3)
	_titelwagen._grund = Vector2(150, 114)
	_titelwagen._setze_blick(0.0)
	szene.strasse = _titelwagen.strassenhoehe()
	szene.licht_ort = Vector2(230, 26)
	szene.glut = 0.8
	_titelwagen.faehrt = true
	var l := Ladung.new(5, 3)
	for t: Array in [["ofen", 1, 1, 0], ["erz", 3, 2, 0], ["runenklinge", 3, 1, 0], ["holz", 1, 0, 0], ["fleisch", 0, 0, 0], ["heiltrank", 4, 2, 0], ["pulver", 4, 0, 0], ["greifer", 4, 1, 3], ["stahl", 0, 2, 0]]:
		l.lege(t[0], t[1], t[2], t[3])
	_titelwagen.zeige(l, {}, false)
	_titelwagen.einfluss = []
	_neue_tafel(Titelzug.new())
	var y := 118.0
	var alt: Lauf = Lauf.lade(FileAccess.get_file_as_string(REISE)) if FileAccess.file_exists(REISE) else null
	if alt:
		_knopf("Weiterfahren", true, Vector2(10, y), func() -> void: 
			lauf = alt
			fahrt.mitgebracht.clear()
			for id: int in lauf.ladung.dinge:
				if not lauf.gekauft.has(id):
					fahrt.mitgebracht[id] = true
			_betritt())
		y += 30
	_knopf("Neue Reise", alt == null, Vector2(10, y), _aufbruch)
	y += 30
	_knopf("Frachtbuch", false, Vector2(10, y), _buch)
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

## Am Markt wird der jetzige Stand gesichert, unterwegs gilt der vor der Abfahrt.
func _sichere_jetzt() -> void:
	if lauf and _tafel == null and fahrt.phase == "packen" and not fahrt._laeuft:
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
	elif e.keycode == KEY_ESCAPE and fahrt.phase != "zu":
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
			_menue()]] + ([["Ohne Hilfe", func() -> void:
			fahrt.lehre.ueberspringe()
			_menue()]] if fahrt.lehre.aktiv() else []) + [["Zum Titel", func() -> void:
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

## Startwagen wählen. Die anderen beiden schaltet man frei.
func _aufbruch() -> void:
	if not merk.gelernt:                 # die erste Reise beginnt ohne Wahl
		_erste_reise()
		return
	_neue_tafel(_dunkel())
	var s: Array = Lauf.daten().starts
	var k := Karten.new()
	k.titel = "Womit fährst du los?"
	for i in s.size():
		var offen: bool = [true, merk.weit >= 4, merk.weit >= 8][i]
		var bild: String = ["ofen", "eiskiste", "pulver"][i]
		k.karten.append({"bild": bild, "name": s[i].name if offen else "Verschlossen", "text": s[i].text if offen else ["", "Zahl die erste Schuld.", "Zahl die zweite Schuld."][i], "offen": offen, "fuss": "%d Gold" % int(s[i].gold) if offen else ""})
	k.gewaehlt.connect(func(i: int) -> void:
		lauf = Lauf.neu(i, int(merk.stufe), randi() if not Probe.aus else 7)
		merk.reisen += 1
		_merke()
		ton.spiel("pfiff")
		_brief())
	_tafel.add_child(k)
	_knopf("Zurück", false, Vector2(Stil.b / 2.0 - 40, Stil.h - 34), titel, 80)
	if int(merk.siege) > 0:
		var b := _knopf("Zollstufe %d" % int(merk.stufe), false, Vector2(Stil.b - 112, Stil.h - 34), func() -> void:
			merk.stufe = (int(merk.stufe) + 1) % (int(merk.siege) + 1)
			_aufbruch())
		b.tooltip_text = ""

## Wer noch nie gefahren ist, bekommt den Schmiedewagen, wenig Auswahl und den Knecht an die Seite.
func _erste_reise() -> void:
	lauf = Lauf.neu(0, 0, randi() if not Probe.aus else 7)
	for z: Dictionary in lauf.ziele:
		z.angebot = {"erz": [4, 3], "eis": [4, 2], "holz": [2, 4], "fleisch": [3, 6]}
		z.geraete = {}
	merk.reisen += 1
	_merke()
	ton.spiel("pfiff")
	_brief()

func _brief() -> void:
	var b := Brief.new()
	b.kunde = "ansgar"
	b.titel = "An den Alchemisten"
	b.text = "Dein Meister ist tot, sein Wagen gehört dir. Seine Schulden auch. In vier Fahrten stehe ich vor dir und will %d Gold." % _rate(0) if not merk.gelernt else "Drei Raten: %d, %d und %d. Nach jeder vierten Fahrt stehe ich vor dir." % [_rate(0), _rate(1), _rate(2)]
	_neue_tafel(_dunkel())
	_tafel.add_child(b)
	_knopf("Aufbrechen", true, Vector2(Stil.b / 2.0 - 50, Stil.h / 2.0 + 30), _betritt)

func _rate(i: int) -> int:
	return roundi(int(Lauf.daten().regionen[i].schuld) * (1.0 + 0.15 * lauf.stufe))

func _betritt() -> void:
	_weg_tafel()
	if _titelwagen:
		_titelwagen.queue_free()
		_titelwagen = null
	szene.mond = Vector2(0.735, 0.20)
	szene.mond_r = 0.10
	szene.zeit = 0.0
	fahrt.seiten.gold_gezeigt = -1.0
	_stelle_auf(true)
	_sichere()

func _stelle_auf(neu: bool) -> void:
	pixel(Wagen.pixel(lauf.ladung.b, lauf.ladung.h))
	fahrt.lauf = lauf
	fahrt.halte_markt(neu)
	szene.stadt(lauf.ort.bau)
	if neu and lauf.fahrt == 0 and not fahrt.lehre.aktiv():
		fahrt.blase.sage(lauf.ort.kunde, lauf.ort.spruch)

func _zahltag() -> void:
	var betrag := lauf.schuld()
	lauf.zahle()
	ton.spiel("medaille")
	Probe.notiere("bezahlt", {"region": lauf.region, "rest": lauf.gold})
	if lauf.letzte_region():
		_ende(true)
		return
	fahrt.phase = "ende"
	fahrt.blase.weg()
	_neue_tafel(_dunkel())
	var k := Karten.new()
	k.titel = "%d bezahlt. Der Schmied baut dir was ein." % betrag
	var drei := lauf.drei_umbauten()
	for u: String in drei:
		k.karten.append({"bild": Seiten.UMBILD[u], "name": Lauf.daten().umbauten[u][0], "text": Lauf.daten().umbauten[u][1], "offen": true, "fuss": ""})
	k.gewaehlt.connect(func(i: int) -> void:
		lauf.umbauten[drei[i]] = true
		ton.spiel("greifer")
		Probe.notiere("umbau", {"name": drei[i]})
		lauf.naechste_region()
		_weg_tafel()
		_stelle_auf(true)
		_sichere())
	_tafel.add_child(k)

func _ende(sieg: bool) -> void:
	fahrt.phase = "ende"
	fahrt.blase.weg()
	DirAccess.remove_absolute(REISE)
	if sieg:
		merk.siege += 1
	merk.weit = maxi(merk.weit, lauf.region * 4 + lauf.fahrt)
	_merke()
	ton.spiel("medaille" if sieg else "geplatzt")
	Probe.notiere("ende", {"sieg": sieg, "region": lauf.region, "gold": lauf.gold, "fahrten": lauf.bilanz.fahrten})
	var b := Brief.new()
	b.kunde = "ansgar"
	b.titel = "Schuldenfrei" if sieg else "Der Wagen gehört mir"
	b.text = "Quittiert. Dein Meister hat das nie geschafft." if sieg else "Dir fehlen %d. Steig ab." % (lauf.schuld() - lauf.gold)
	b.zeilen = [["Fahrten", str(lauf.bilanz.fahrten)], ["Verkauft für", str(lauf.bilanz.verkauft)], ["Übrig" if sieg else "In der Tasche", str(lauf.gold)]]
	b.bestes = lauf.bilanz.bestes
	b.wert = lauf.bilanz.wert
	_neue_tafel(_dunkel())
	_tafel.add_child(b)
	_knopf("Zum Titel", false, Vector2(Stil.b / 2.0 - 106, Stil.h / 2.0 + 80), titel)
	_knopf("Neue Reise", true, Vector2(Stil.b / 2.0 + 6, Stil.h / 2.0 + 80), _aufbruch)

func _buch() -> void:
	_neue_tafel(_dunkel())
	var b := Buch.new()
	b.entdeckt = merk.entdeckt
	b.merk = merk
	_tafel.add_child(b)
	_knopf("Zurück", false, Vector2(Stil.b / 2.0 - 40, Stil.h - 32), titel, 80)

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
			draw_texture(Stil.bild("u_fach"), (m + Vector2(-19, 12)).floor())
			Stil.zeichne(self, "m_" + k.bild, m + Vector2(0, 30), Color.WHITE if k.offen else Color(0.1, 0.08, 0.1))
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
			Stil.zeichne(self, "m_" + bestes, o + Vector2(209, 110))
			Stil.schreibe(self, "+%d" % wert, o + Vector2(254, 111), 27, Color("37502f"))

## Alles, was du je hergestellt hast. Der Rest bleibt ein Schatten.
class Buch extends Control:
	var entdeckt := {}
	var merk := {}
	const REIHE := ["glut", "roheisen", "stahl", "kohle", "braten", "rauchfleisch", "trockenpilz", "glas", "glutstein", "froststein", "axt", "heiltrank", "brandflasche", "festmahl", "runenklinge"]
	var _an := -1
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _platz(i: int) -> Vector2:
		return Vector2(Stil.b / 2.0 - 150 + (i % 5) * 62, 56 + (i / 5) * 58).floor()
	func _input(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			_an = -1
			for i in REIHE.size():
				if Rect2(_platz(i), Vector2(52, 52)).has_point(e.position):
					_an = i
			queue_redraw()
	func _draw() -> void:
		var o := Vector2(Stil.b / 2.0 - 164, 10)
		draw_style_box(Stil.flaeche("u_papier", 10), Rect2(o, Vector2(328, 222)))
		Stil.schreibe_links(self, "Frachtbuch", o + Vector2(16, 20), 21, Color("34101a"))
		var da := REIHE.filter(func(a: String) -> bool: return entdeckt.has(a)).size()
		Stil.schreibe_links(self, "%d von %d" % [da, REIHE.size()], o + Vector2(120, 20), 19, Color("a4623f"))
		Stil.schreibe_links(self, "Reisen %d   Siege %d" % [int(merk.reisen), int(merk.siege)], o + Vector2(190, 20), 19, Color("7d4632"))
		for i in REIHE.size():
			var a: String = REIHE[i]
			var p := _platz(i)
			var kenn: bool = entdeckt.has(a)
			draw_texture(Stil.bild("u_fach_an" if i == _an else "u_fach"), p + Vector2(7, 0))
			Stil.zeichne(self, "m_" + a, p + Vector2(26, 18), Color.WHITE if kenn else Color(0.02, 0.02, 0.03))
			Stil.schreibe(self, Ladung.stoff(a).name if kenn else "???", p + Vector2(26, 45), 8, Color("34101a"))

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

