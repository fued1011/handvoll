extends Control
## Das Schlachtfeld: Hintergrund, Dorf, drei Bahnen, eigene Menschen links, Angreifer rechts, Wartende dahinter.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Einheit := preload("res://ui/einheit.gd")
const Dorf := preload("res://ui/dorf.gd")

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
	dorf = Dorf.new()
	dorf.position = Vector2(34, 128)
	add_child(dorf)
	_ebene = Control.new()
	_ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ebene)

func platz_eigen(bahn: int) -> Vector2:
	return Vector2(EIGEN_X, BAHN_Y[bahn]) - Einheit.MASS / 2.0

func platz_feind(bahn: int) -> Vector2:
	return Vector2(FEIND_X, BAHN_Y[bahn]) - Einheit.MASS / 2.0

func platz_wartend(i: int) -> Vector2:
	return Vector2(WARTE_X[mini(i / 3, 1)], BAHN_Y[i % 3]) - Einheit.MASS / 2.0

func mitte_dorf(bahn: int) -> Vector2:
	return Vector2(dorf.position.x + dorf.size.x - 30, BAHN_Y[clampi(bahn, 0, 2)] if bahn >= 0 else dorf.position.y + dorf.size.y / 2.0)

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
	_ebene.add_child(n)
	einheiten[int(daten.uid)] = n
	return n

func entferne(uid: int) -> void:
	var n := einheit(uid)
	if n != null:
		n.queue_free()
	einheiten.erase(uid)

## Bringt das Feld ohne Bewegung auf den Stand von ansicht().
func baue(a: Dictionary) -> void:
	hintergrund = a.get("hintergrund", "")
	stufe = a.get("stufe", "kampf")
	dorf.setze(int(a.dorf_leben), int(a.dorf_leben_max))
	var da := {}
	for b: Dictionary in a.bahnen:
		var i := int(b.bahn)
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
	n.rotation = 0.0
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
			if zi.get("art", "") in ["eigener", "angreifer", "eigener_bahn"]:
				var n := einheit(int(zi.uid))
				if n != null:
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
		elif art == "bahn" and int(zi.bahn) == bahn and p.x < 1560.0:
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
	if int(v.get("dorfschaden", 0)) > 0:
		dorf.vorschau = maxi(0, dorf.leben - int(v.dorfschaden))
		dorf.queue_redraw()

func _process(delta: float) -> void:
	_zeit += delta
	queue_redraw()

func _draw() -> void:
	var voll := Rect2(Vector2.ZERO, size)
	draw_rect(voll, Stil.NACHT)
	var t := Stil.weich(hintergrund)
	if t != null:
		Stil.male_ausschnitt(self, t, voll, 0.5, Color(0.7, 0.7, 0.76))
	var schleier := Color(0.03, 0.045, 0.07)
	if stufe == "hart":
		schleier = Color(0.09, 0.03, 0.03)
	elif stufe == "haupt":
		schleier = Color(0.1, 0.02, 0.05)
	draw_rect(voll, Color(schleier, 0.55))
	for i in 10:                                              # oben und unten ins Dunkle
		draw_rect(Rect2(0, i * 14.0, size.x, 14.0), Color(schleier, 0.6 * (1.0 - i / 10.0)))
		draw_rect(Rect2(0, FELD_ENDE + i * 34.0, size.x, 34.0), Color(Stil.NACHT, minf(0.95, 0.12 * (i + 1))))
	var puls := 0.5 + 0.5 * sin(_zeit * 6.0)
	var keins := false
	for zi: Dictionary in ziele:
		keins = keins or zi.get("art", "") == "keins"
	for i in 3:
		var r := Rect2(BAHN_X, BAHN_Y[i] - BAHN_HOEHE / 2.0, BAHN_ENDE - BAHN_X, BAHN_HOEHE)
		draw_style_box(Stil.kasten(Color(0.02, 0.03, 0.045, 0.46), Color(1, 1, 1, 0.1), 2, 18), r)
		draw_style_box(Stil.kasten(Color(1, 1, 1, 0.025), Color(0, 0, 0, 0), 0, 14), Rect2(r.position + Vector2(6, 6), Vector2(r.size.x - 12, r.size.y * 0.45)))
		draw_line(Vector2((EIGEN_X + FEIND_X) / 2.0 - 30, r.position.y + 26), Vector2((EIGEN_X + FEIND_X) / 2.0 - 30, r.end.y - 26), Color(1, 1, 1, 0.06), 2.0)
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
		if ziel_hier:
			draw_style_box(Stil.kasten(Color(Stil.GOLD, 0.2 if ist_gewaehlt else 0.07), Color(Stil.GOLD, 1.0 if ist_gewaehlt else 0.45 + 0.4 * puls), 5 if ist_gewaehlt else 3, 16), platz.grow(8 if ist_gewaehlt else 4))
			if ist_gewaehlt and geist_bild != "" and frei:
				Stil.male_ausschnitt(self, Stil.bild(geist_bild), platz.grow(-4), 0.1, Color(1, 1, 1, 0.55))
		elif frei:
			draw_style_box(Stil.kasten(Color(1, 1, 1, 0.025), Color(1, 1, 1, 0.1), 2, 14), platz.grow(-6))
	_male_drohungen(puls)
	if keins:
		var alle := Rect2(BAHN_X - 10, BAHN_Y[0] - 104, BAHN_ENDE - BAHN_X + 20, BAHN_Y[2] - BAHN_Y[0] + 208)
		var an := not gewaehlt.is_empty()
		draw_style_box(Stil.kasten(Color(Stil.GOLD, 0.1 if an else 0.03), Color(Stil.GOLD, 1.0 if an else 0.4 + 0.4 * puls), 5 if an else 3, 26), alle)
	if mehr_wartende > 0:
		Zeichen.schreibe(self, Vector2((WARTE_X[0] + WARTE_X[1]) / 2.0, BAHN_Y[2] + 108), "+%d" % mehr_wartende, 36, Stil.BEIN_MATT)

## Wer als Nächster zuschlägt (Zähler 1), zeigt mit einem roten Pfeil auf sein Ziel: Mensch oder Dorf.
func _male_drohungen(puls: float) -> void:
	for n: Control in einheiten.values():
		if not is_instance_valid(n) or not n.feind or n.scale.x < 0.9 or n.position.distance_to(n.heim) > 2.0:
			continue
		var ab: Dictionary = n.e.get("absicht", {})
		if int(n.e.get("zaehler", 9)) > 1 or n.e.get("zustaende", {}).has("betaeubt") or not ab.get("art", "") in ["angriff", "dorf", "brand"]:
			continue
		var ziel_uid := int(ab.get("ziel", -1))
		if ziel_uid < 0:
			continue
		var von: Vector2 = n.heim + Vector2(-66, Einheit.MASS.y / 2.0 + 34)
		var nach := Vector2(dorf.position.x + dorf.size.x + 14, von.y)
		var z := einheit(ziel_uid)
		if ziel_uid != 0 and z != null:
			nach = z.heim + Vector2(Einheit.MASS.x + 16, Einheit.MASS.y / 2.0 + 34)
		var f := Color(Stil.ROT, 0.45 + 0.4 * puls)
		var richtung: Vector2 = (nach - von).normalized()
		var laenge: float = von.distance_to(nach)
		var s := fmod(_zeit * 60.0, 30.0) - 30.0
		while s < laenge - 22.0:
			var a := maxf(0.0, s)
			var b := minf(laenge - 22.0, s + 16.0)
			if b > a:
				draw_line(von + richtung * (laenge - a), von + richtung * (laenge - b), f, 6.0, true)
			s += 30.0
		var quer := Vector2(-richtung.y, richtung.x)
		draw_colored_polygon(PackedVector2Array([nach, nach - richtung * 26.0 + quer * 15.0, nach - richtung * 26.0 - quer * 15.0]), f)
