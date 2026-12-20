extends Control
## Das Schlachtfeld: Hintergrund, Dorf, drei Bahnen, eigene Menschen links, Angreifer rechts, Wartende dahinter.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Einheit := preload("res://ui/einheit.gd")
const Dorf := preload("res://ui/dorf.gd")
const Szene := preload("res://ui/szene.gd")
const Absichten := preload("res://ui/absichten.gd")
const Hinweisknoten := preload("res://ui/hinweisknoten.gd")

const BAHN_Y: Array[float] = [222.0, 420.0, 618.0]
const BAHN_HOEHE := 184.0
const BAHN_X := 300.0
const BAHN_ENDE := 1430.0
const EIGEN_X := 570.0
const FEIND_X := 1160.0
const WARTE_X: Array[float] = [1580.0, 1760.0]
const WARTE_MASS := 0.6
const FELD_ENDE := 740.0

var dorf: Control
var szene: Control
var absichten: Control
var _plaetze: Control
var _leinwand: SubViewport
var erbe: Array = [[], [], []]         # je Bahn: was der Nächste dort bekommt (kurze Texte)
var erbe_marken: Array[Control] = []
var geist_werte := {}                 # Vorschau beim Ziehen eines Menschen: {bahn, angriff, leben, schild} mit Erbe eingerechnet
var _oben: Control
var einheiten := {}                  # uid -> Einheit
var hintergrund := ""
var stufe := "kampf"
var ziele: Array = []                # gerade gültige Ziele beim Ziehen
var ziel_stufe := 0                  # 0 = erster Schritt, 1 = zweite Wahl bei "eigener_bahn"
var gewaehlt := {}                   # Ziel unter der Maus
var geist_bild := ""                 # Bild des Menschen, der gerade gezogen wird (Schatten in der Bahn)
var mehr_wartende := 0
var _zeit := 0.0
var _ebene: Control

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	szene = Szene.new()                                     # viel Zeichnung: einmal in ein Bild malen, nicht jedes Bild neu
	_leinwand = SubViewport.new()
	_leinwand.size = Vector2i(1920, 1080)
	_leinwand.disable_3d = true
	_leinwand.render_target_update_mode = SubViewport.UPDATE_ONCE
	_leinwand.add_child(szene)
	add_child(_leinwand)
	szene.neu_gemalt.connect(func() -> void: _leinwand.render_target_update_mode = SubViewport.UPDATE_ONCE)
	var bild := TextureRect.new()
	bild.texture = _leinwand.get_texture()
	bild.size = Vector2(1920, 1080)
	bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bild)
	add_child(szene.lebendig)
	_plaetze = Control.new()
	_plaetze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plaetze.draw.connect(_male_plaetze)
	add_child(_plaetze)
	dorf = Dorf.new()
	dorf.position = Vector2(0, 96)
	add_child(dorf)
	absichten = Absichten.new(self)
	add_child(absichten)
	for i in 3:                                               # Erbe-Marke links oben in der Bahn, mit Hinweis
		var marke: Control = Hinweisknoten.new()
		marke.position = Vector2(298, BAHN_Y[i] - 86)
		marke.size = Vector2(150, 40)
		marke.visible = false
		marke.draw.connect(_male_erbe.bind(marke, i))
		add_child(marke)
		erbe_marken.append(marke)
	_ebene = Control.new()
	_ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ebene)
	_oben = Control.new()
	_oben.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_oben.draw.connect(_male_geist)
	add_child(_oben)

func platz_eigen(bahn: int) -> Vector2:
	return Vector2(EIGEN_X, BAHN_Y[bahn]) - Einheit.MASS / 2.0

func platz_feind(bahn: int) -> Vector2:
	return Vector2(FEIND_X, BAHN_Y[bahn]) - Einheit.MASS / 2.0

func platz_wartend(i: int) -> Vector2:
	return Vector2(WARTE_X[mini(i / 3, 1)], BAHN_Y[i % 3]) - Einheit.MASS / 2.0

func mitte_dorf(bahn: int) -> Vector2:
	return Vector2(290.0, BAHN_Y[clampi(bahn, 0, 2)] if bahn >= 0 else BAHN_Y[1])

func einheit(uid: int) -> Control:
	var n: Variant = einheiten.get(uid)
	return n if n != null and is_instance_valid(n) else null

func mitte(uid: int) -> Vector2:
	var n := einheit(uid)
	return n.position + Einheit.MASS / 2.0 if n != null else mitte_dorf(-1)

func neue_einheit(daten: Dictionary, feind: bool, pos: Vector2, mass: float = 1.0) -> Control:
	var alt := einheit(int(daten.uid))
	if alt != null:
		alt.queue_free()
	var n: Control = Einheit.neu(daten, feind)
	n.position = pos
	n.heim = pos
	n.scale = Vector2(mass, mass)
	n.wartend = mass < 0.9
	_ebene.add_child(n)
	einheiten[int(daten.uid)] = n
	return n

func entferne(uid: int) -> void:
	var n := einheit(uid)
	if n != null:
		n.queue_free()
	einheiten.erase(uid)

## Stimmung der Szene nach dem Bild der Begegnung.
func setze_ort(bild: String, s: String, stimmung: String = "") -> void:
	stufe = s
	if bild + stimmung != hintergrund:
		hintergrund = bild + stimmung
		szene.setze(bild, stimmung)
		dorf.ton = {"nacht": Color(0.6, 0.68, 0.95), "schnee": Color(0.82, 0.9, 1.0), "feuer": Color(1.0, 0.8, 0.7), "seuche": Color(0.85, 0.95, 0.75),
			"wald": Color(0.85, 0.95, 0.85)}.get(stimmung if stimmung != "" else Szene.ZU_STIMMUNG.get(bild.get_file().get_basename(), "abend"), Color.WHITE)
		dorf.queue_redraw()

## Bringt das Feld ohne Bewegung auf den Stand von ansicht().
func baue(a: Dictionary) -> void:
	setze_ort(a.get("hintergrund", ""), a.get("stufe", "kampf"), a.get("stimmung", ""))
	dorf.setze(int(a.dorf_leben), int(a.dorf_leben_max))
	var da := {}
	for b: Dictionary in a.bahnen:
		var i := int(b.bahn)
		setze_erbe(i, b.get("erbe", []))
		if b.get("mensch") != null:
			_stelle(b.mensch, false, platz_eigen(i), 1.0)
			da[int(b.mensch.uid)] = true
		if b.get("angreifer") != null:
			_stelle(b.angreifer, true, platz_feind(i), 1.0)
			da[int(b.angreifer.uid)] = true
	var w: Array = a.get("wartende", [])
	mehr_wartende = maxi(0, w.size() - 6)
	for i in mini(w.size(), 6):
		_stelle(w[i], true, platz_wartend(i), WARTE_MASS)
		da[int(w[i].uid)] = true
	for uid: int in einheiten.keys():
		if not da.has(uid):
			entferne(uid)
	queue_redraw()

func _stelle(daten: Dictionary, feind: bool, pos: Vector2, mass: float) -> void:
	var n := einheit(int(daten.uid))
	if n == null:
		n = neue_einheit(daten, feind, pos, mass)
	else:
		n.setze(daten)
	n.position = pos
	n.heim = pos
	n.scale = Vector2(mass, mass)
	n.wartend = mass < 0.9
	n.rotation = 0.0
	n.set_meta("starr", false)
	n.z_index = 0
	n.visible = true
	n.modulate = Color.WHITE
	n.blitz = 0.0

## Gültige Ziele beim Ziehen hervorheben. stufe 1 = zweite Wahl (Bahn "nach").
func setze_ziele(z: Array, zstufe: int = 0, bild: String = "") -> void:
	ziele = z
	ziel_stufe = zstufe
	geist_bild = bild
	gewaehlt = {}
	var filter := Control.MOUSE_FILTER_STOP if z.is_empty() else Control.MOUSE_FILTER_IGNORE   # beim Ziehen keine Hinweise
	dorf.mouse_filter = filter
	for n: Control in einheiten.values():
		if is_instance_valid(n):
			n.ziel_glanz = 0.0
			n.mouse_filter = filter
	dorf.ziel_glanz = 0.0
	if zstufe == 0:
		for zi: Dictionary in z:
			if zi.get("art", "") in ["eigener", "angreifer", "eigener_bahn", "hilfe", "abloesen"]:
				var n := einheit(int(zi.uid))
				if n != null:
					n.ziel_zeichen = {"hilfe": "hand", "abloesen": "tausch"}.get(zi.get("art", ""), "")
					n.ziel_glanz = 1.0
	queue_redraw()

## Das gültige Ziel unter dem Punkt p (großzügig: die ganze Bahnzeile zählt), sonst leer.
func ziel_bei(p: Vector2) -> Dictionary:
	if ziele.is_empty() or p.y > FELD_ENDE:
		return {}
	var bahn := -1
	for i in 3:
		if absf(p.y - BAHN_Y[i]) <= 99.0:
			bahn = i
	for zi: Dictionary in ziele:
		var art: String = zi.get("art", "")
		if art == "keins":
			return zi
		if bahn < 0 or p.x < 60.0:
			continue
		if ziel_stufe == 1:
			if int(zi.get("nach", -1)) == bahn:
				return zi
		elif art in ["bahn", "hilfe", "abloesen"] and int(zi.bahn) == bahn and p.x < 1560.0:
			return zi
		elif art in ["eigener", "eigener_bahn"] and int(zi.bahn) == bahn and p.x < 870.0:
			return zi
		elif art == "angreifer" and int(zi.bahn) == bahn and p.x > 760.0:
			return zi
	return {}

func waehle(z: Dictionary) -> void:
	if z.hash() != gewaehlt.hash():
		gewaehlt = z
		queue_redraw()

func loesche_vorschau() -> void:
	for n: Control in einheiten.values():
		if is_instance_valid(n):
			n.zeige_vorschau(-1, false)
			if n.vorschau_abtritt or n.vorschau_tod:
				n.vorschau_abtritt = false
				n.vorschau_tod = false
				n.queue_redraw()
	dorf.vorschau = -1
	dorf.queue_redraw()

## Zeigt an jeder betroffenen Einheit "Leben alt › neu" und wer fiele.
func zeige_vorschau(v: Dictionary) -> void:
	loesche_vorschau()
	var ende: Array = v.get("faellt", []) + v.get("besiegt", [])
	var sch: Dictionary = v.get("schaden", {})
	for schluessel: Variant in sch:
		var uid := int(schluessel)
		if uid == 0:
			dorf.vorschau = maxi(0, dorf.leben - int(sch[schluessel]))
			dorf.queue_redraw()
			continue
		var n := einheit(uid)
		if n != null:
			n.zeige_vorschau(maxi(0, int(n.e.get("leben", 0)) - int(sch[schluessel])), false)
	for u: Variant in ende:
		var n := einheit(int(u))
		if n != null:
			n.zeige_vorschau(0, true)
	for u: Variant in v.get("tote", []):
		var n := einheit(int(u))
		if n != null:
			n.vorschau_tod = true
			n.queue_redraw()
	if v.get("niederlage", false):
		dorf.vorschau = 0
		dorf.queue_redraw()
	for u: Variant in v.get("abtritte", []):
		var n := einheit(int(u))
		if n != null:
			n.vorschau_abtritt = true
			n.queue_redraw()
	if int(v.get("dorfschaden", 0)) > 0:
		dorf.vorschau = maxi(0, dorf.leben - int(v.dorfschaden))
		dorf.queue_redraw()

func _process(delta: float) -> void:
	_zeit += delta
	_plaetze.queue_redraw()
	_oben.queue_redraw()
	for marke in erbe_marken:
		if marke.visible:
			marke.queue_redraw()
	for n: Control in einheiten.values():                    # nichts steht still: leichtes Wiegen, wer gleich handelt, beugt sich vor und zittert
		if not is_instance_valid(n) or n.get_meta("starr", false):
			continue
		var gleich: bool = n.feind and not n.wartend and int(n.e.get("zaehler", 9)) <= 1 and not n.e.get("zustaende", {}).has("betaeubt")
		if gleich:
			n.rotation = -0.045 + 0.012 * sin(_zeit * 21.0 + n.uid)
		else:
			n.rotation = 0.014 * sin(_zeit * 1.7 + n.uid * 1.3)

## Standplätze auf den Wegen, leuchtende Ziele beim Ziehen.
func _male_plaetze() -> void:
	var c := _plaetze
	var puls := 0.5 + 0.5 * sin(_zeit * 6.0)
	var keins := false
	for zi: Dictionary in ziele:
		keins = keins or zi.get("art", "") == "keins"
	for i in 3:
		var platz := Rect2(platz_eigen(i), Einheit.MASS)
		var frei := true
		var ziel_hier := false
		var ist_gewaehlt := false
		for zi: Dictionary in ziele:
			var passt: bool = (ziel_stufe == 0 and zi.get("art", "") == "bahn" and int(zi.bahn) == i) or (ziel_stufe == 1 and int(zi.get("nach", -1)) == i)
			if passt:
				ziel_hier = true
				ist_gewaehlt = ist_gewaehlt or zi.hash() == gewaehlt.hash()
		for n: Control in einheiten.values():
			if is_instance_valid(n) and not n.feind and n.heim.distance_to(platz.position) < 4.0:
				frei = false
		for x: float in [EIGEN_X, FEIND_X]:
			c.draw_set_transform(Vector2(x, BAHN_Y[i] + 84), 0.0, Vector2(1.0, 0.22))
			c.draw_circle(Vector2.ZERO, 104, Color(0, 0, 0, 0.3))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if ziel_hier:
			c.draw_style_box(Stil.kasten(Color(Stil.GOLD, 0.25 if ist_gewaehlt else 0.1), Color(Stil.GOLD, 1.0 if ist_gewaehlt else 0.5 + 0.4 * puls), 5 if ist_gewaehlt else 3, 16), platz.grow(8 if ist_gewaehlt else 4))
			if ist_gewaehlt and geist_bild != "" and frei:
				Stil.male_ausschnitt(c, Stil.bild(geist_bild), platz.grow(-4), 0.1, Color(1, 1, 1, 0.6))
		elif frei:
			c.draw_style_box(Stil.kasten(Color(0, 0, 0, 0.14), Color(1, 1, 1, 0.16), 2, 14), platz.grow(-8))
	if keins:
		var alle := Rect2(BAHN_X - 10, BAHN_Y[0] - 104, BAHN_ENDE - BAHN_X + 20, BAHN_Y[2] - BAHN_Y[0] + 208)
		var an := not gewaehlt.is_empty()
		c.draw_style_box(Stil.kasten(Color(Stil.GOLD, 0.1 if an else 0.03), Color(Stil.GOLD, 1.0 if an else 0.4 + 0.4 * puls), 5 if an else 3, 26), alle)
	if mehr_wartende > 0:
		Zeichen.schreibe(c, Vector2((WARTE_X[0] + WARTE_X[1]) / 2.0, BAHN_Y[2] + 108), "+%d" % mehr_wartende, 36, Stil.BEIN)

## Was in der Bahn auf den Nächsten wartet.
func setze_erbe(bahn: int, texte: Array) -> void:
	erbe[bahn] = texte.duplicate()
	var marke := erbe_marken[bahn]
	marke.visible = not texte.is_empty()
	var breit := 0.0
	for t: String in texte:
		breit = maxf(breit, Stil.schrift(800).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x)
	marke.size = Vector2(52.0 + breit, 12.0 + 26.0 * maxi(1, texte.size()))
	marke.tooltip_text = "Erbe|Wer als Nächster in diese Bahn tritt, bekommt das:\n" + "\n".join(texte)
	marke.queue_redraw()

func _male_erbe(marke: Control, _bahn: int) -> void:
	var puls := 0.5 + 0.5 * sin(_zeit * 4.0)
	var r := Rect2(Vector2.ZERO, marke.size)
	marke.draw_style_box(Stil.kasten(Color("2a2010"), Stil.GOLD.lerp(Stil.BEIN, puls * 0.5), 3, 12), r)
	marke.draw_circle(Vector2(22, r.size.y / 2.0), 15, Stil.GOLD)
	Zeichen.male(marke, "hoch", Vector2(22, r.size.y / 2.0), 18, Stil.TINTE)
	var s := Stil.schrift(800)
	var texte: Array = erbe[_bahn]
	for i in texte.size():
		marke.draw_string(s, Vector2(44, 26 + 26 * i), str(texte[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Stil.BEIN)

## Beim Ziehen eines Menschen über eine Bahn: seine Werte, wie er dort stünde (Erbe und Antritt eingerechnet).
func _male_geist() -> void:
	if geist_werte.is_empty() or gewaehlt.is_empty() or int(gewaehlt.get("bahn", -1)) != int(geist_werte.get("bahn", -2)):
		return
	var p := platz_eigen(int(geist_werte.bahn)) + Vector2(0, Einheit.MASS.y - 30)
	var teile: Array = [["schwert", Stil.GOLD, int(geist_werte.get("angriff", 0))], ["herz", Stil.ROT, int(geist_werte.get("leben", 0))]]
	if int(geist_werte.get("schild", 0)) > 0:
		teile.append(["schild", Stil.STAHL, int(geist_werte.schild)])
	var breit := 78.0 * teile.size() + 8.0
	var r := Rect2(p + Vector2((Einheit.MASS.x - breit) / 2.0, 0), Vector2(breit, 48))
	_oben.draw_style_box(Stil.kasten(Stil.TINTE, Stil.GOLD, 3, 22), r)
	for i in teile.size():
		var m := r.position + Vector2(30 + i * 78.0, 24)
		Zeichen.male(_oben, teile[i][0], m, 26, teile[i][1])
		Zeichen.schreibe(_oben, m + Vector2(34, -1), str(teile[i][2]), 30, Stil.GOLD if geist_werte.get("mehr", false) else Stil.BEIN, 0)
