extends Control
## Eine Karte: Kosten oben links, Bild groß, Name, kurzer Text, Angriff und Leben als Marken unten.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Daten := preload("res://ui/daten.gd")

const MASS := Vector2(220, 336)
const BILD := Rect2(9, 9, 202, 160)
const FELD := {"schwert": Color("7a2e22"), "schild": Color("2c4f6e"), "herz": Color("2f5e3a"), "pfeil": Color("5e4a22"), "horn": Color("6a4a1c"),
	"brot": Color("6a5424"), "feuer": Color("7a3a14"), "tausch": Color("36506a"), "hand": Color("4a3f5e"), "blitz": Color("6a5a14"),
	"schaedel": Color("4e1f2a"), "hammer": Color("3d4652"), "auge": Color("27545a"), "karte": Color("3a4a5e")}

var k: Dictionary = {}
var hinweis_text := ""                  # Erklärungen zu Familie und Schlagworten
var ohne_hinweis := false              # in der Hand zeigt die Hand die Erklärung neben der Karte statt als Fenster an der Maus
var eng := false                        # volle Hand: Werte als Spalte links im Bild, Name linksbündig, Text erst beim Anheben
var sichtbar := 220.0                   # so viele Einheiten der Kartenbreite bleiben in der Hand unverdeckt
var _tafel: Control = null              # Erklärungen neben der Karte, solange die Maus darüber ist
var matt := false          # nicht spielbar: abgedunkelt
var teuer := false         # Kosten nicht bezahlbar: Kostenzahl rot
var blitz := 0.0: set = _setze_blitz   # weißes Aufblitzen beim Ausspielen
var glanz := 0.0           # 0..1 goldener Schein (darüber, wählbar)
var _text: RichTextLabel

static func neu(ansicht: Dictionary) -> Control:
	var c: Control = load("res://ui/karte.gd").new()
	c.setze(ansicht)
	return c

func _init() -> void:
	custom_minimum_size = MASS
	size = MASS
	pivot_offset = MASS / 2.0
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.scroll_active = false
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.add_theme_font_override("normal_font", Stil.schrift(600))
	_text.add_theme_font_override("bold_font", Stil.schrift(900))
	_text.add_theme_color_override("default_color", Stil.BEIN)
	_text.add_theme_constant_override("line_separation", -2)
	add_child(_text)
	mouse_entered.connect(_zeige_tafel)
	mouse_exited.connect(_schliesse_tafel)
	tree_exiting.connect(_schliesse_tafel)

func setze(ansicht: Dictionary) -> void:
	k = ansicht
	var t: String = k.get("text", "")
	for n in Daten.namen(k.get("schlagworte", [])):
		t = t.replace(n, "[b][color=#f0b545]%s[/color][/b]" % n)
	var mensch: bool = k.get("art", "mensch") == "mensch"
	var roh: String = k.get("text", "")
	var gr := 19 if roh.length() <= 26 else (17 if roh.length() <= 48 else 15)
	_text.add_theme_font_size_override("normal_font_size", gr)
	_text.add_theme_font_size_override("bold_font_size", gr)
	_text.text = "[center]%s[/center]" % t
	_text.position = Vector2(12, 206 if mensch else 204)
	_text.size = Vector2(196, 58 if mensch else 122)
	var h := Daten.zeilen(k.get("schlagworte", []) + (["hilfe"] if k.get("hilfe") is Dictionary and not k.hilfe.is_empty() else []))
	if k.get("erschoepft", false):
		h = Daten.zeilen(["erschoepft"]) + (("\n" + h) if h != "" else "")
	var fam: Dictionary = Daten.familie(k.get("familie", ""))
	if not fam.is_empty():
		h = "%s|%s%s" % [fam.get("name", ""), fam.get("text", ""), ("\n" + h) if h != "" else ""]
	hinweis_text = h
	tooltip_text = ""                                         # nie das Fenster an der Maus: die Tafel steht neben der Karte
	queue_redraw()

## Enge Fassung für die volle Hand an- oder abschalten.
func setze_eng(an: bool, breite: float = 220.0) -> void:
	if an == eng and is_equal_approx(breite, sichtbar):
		return
	eng = an
	sichtbar = breite
	_text.visible = not an
	queue_redraw()

func setze_glanz(g: float) -> void:
	if not is_equal_approx(g, glanz):
		glanz = g
		queue_redraw()

func _setze_blitz(v: float) -> void:
	blitz = v
	queue_redraw()

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func _draw() -> void:
	if k.is_empty():
		return
	var mensch: bool = k.get("art", "mensch") == "mensch"
	var selten: String = k.get("seltenheit", "start")
	var rand: Color = Stil.SELTEN.get(selten, Stil.KANTE)
	var voll := Rect2(Vector2.ZERO, MASS)
	if glanz > 0.0:
		draw_style_box(Stil.kasten(Color(Stil.GOLD, 0.0), Color(Stil.GOLD, 0.6 * glanz), 6, 18), voll.grow(7))
	var schatten := Stil.kasten(Color(0, 0, 0, 0.0), Color(0, 0, 0, 0), 0, 14)
	schatten.shadow_color = Color(0, 0, 0, 0.5)
	schatten.shadow_size = 14
	schatten.shadow_offset = Vector2(0, 6)
	draw_style_box(schatten, voll.grow(-4))
	draw_style_box(Stil.kasten(Stil.TAFEL if mensch else Color("1a2530"), Stil.TINTE, 5, 14), voll)
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0), rand.darkened(0.1), 4 if selten in ["selten", "anfuehrer"] else 2, 11), voll.grow(-3))
	var bild_hoehe := BILD.size.y if mensch else 146.0
	var feld := Rect2(BILD.position, Vector2(BILD.size.x, bild_hoehe))
	if mensch:
		draw_rect(BILD, Color("e9dcc0"))
		Stil.male_ausschnitt(self, Stil.bild(k.get("bild", "")), BILD, 0.08)
	else:
		_motiv(feld)
	draw_rect(feld, Stil.TINTE, false, 3.0)
	# Familie: farbiges Band hinter dem Namen, Zeichen links
	var ny := 188.0 if mensch else 180.0
	var fam: String = k.get("familie", "")
	if fam != "" and Stil.FAMILIE.has(fam):
		var ff: Color = Stil.FAMILIE[fam]
		draw_rect(Rect2(8, ny - 15, MASS.x - 16, 30), ff.darkened(0.62))
		draw_rect(Rect2(8, ny - 15, 6, 30), ff)
		draw_circle(Vector2(30, ny), 15, Stil.TINTE)
		draw_circle(Vector2(30, ny), 12, ff)
		Zeichen.male(self, str(Daten.familie(fam).get("zeichen", "mensch")), Vector2(30, ny), 15, Stil.TINTE)
	var name_farbe := Stil.GRUEN.lerp(Stil.BEIN, 0.25) if k.get("aufgewertet", false) else Stil.BEIN
	var s := Stil.schrift(800)
	var nm: String = k.get("name", "")
	var platz := 196.0 if fam == "" else 150.0
	var gr := 23
	while gr > 13 and s.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > platz:
		gr -= 1
	if eng:                                                   # linksbündig in den sichtbaren Streifen einpassen
		var links := 50.0 if fam != "" else 12.0
		gr = 23
		while gr > 12 and s.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > sichtbar - links - 8.0:
			gr -= 1
		draw_string(s, Vector2(links, ny + gr * 0.36), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, name_farbe)
	else:
		Zeichen.schreibe(self, Vector2(MASS.x / 2.0 + (16 if fam != "" else 0), ny), nm, gr, name_farbe, 0)
	var rolle: String = k.get("rolle", "")
	if rolle != "" and k.get("text", "") == "":
		Zeichen.schreibe(self, Vector2(MASS.x / 2.0, ny + 36), rolle.to_upper(), 14, Stil.BEIN_MATT, 0)
	# Marken unten: Angriff, Ausdauer, Leben
	if mensch and eng:                                        # Werte untereinander am linken Rand, dort verdeckt sie keine Nachbarkarte
		var werte: Array = [["schwert", Stil.GOLD, k.get("angriff", 0)], ["herz", Stil.ROT, k.get("leben", 0)]]
		if k.has("ausdauer"):
			werte.insert(1, ["uhr", Stil.STAHL, k.get("ausdauer", 0)])
		for i in werte.size():
			_paar(Vector2(3, 50 + i * 38), werte[i][0], werte[i][1], str(int(werte[i][2])), Stil.BEIN, 66)
	elif mensch:
		var hat_ausdauer: bool = k.has("ausdauer")
		var br := 60.0 if hat_ausdauer else 82.0
		_paar(Vector2(10, 294), "schwert", Stil.GOLD, str(k.get("angriff", 0)), Stil.BEIN, br)
		if hat_ausdauer:
			_paar(Vector2(MASS.x / 2.0 - br / 2.0, 294), "uhr", Stil.STAHL, str(k.get("ausdauer", 0)), Stil.BEIN, br)
		_hilfe()
		_paar(Vector2(MASS.x - 10 - br, 294), "herz", Stil.ROT, str(k.get("leben", 0)), Stil.ROT.lightened(0.35) if k.get("verwundet", false) else Stil.BEIN, br)
	if k.get("verwundet", false):                             # Binde quer über die Bildecke
		var e := BILD.position + Vector2(BILD.size.x, 0)
		draw_colored_polygon(PackedVector2Array([e + Vector2(-78, 0), e + Vector2(-46, 0), e + Vector2(0, 46), e + Vector2(0, 78)]), Stil.ROT_TIEF)
		Zeichen.male(self, "wunde", e + Vector2(-22, 24), 26, Stil.BEIN)
	# Seltenheit: Stein oben in der Mitte
	if selten == "selten":
		var m := Vector2(MASS.x / 2.0, 3)
		draw_colored_polygon(PackedVector2Array([m + Vector2(-12, 0), m + Vector2(0, -11), m + Vector2(12, 0), m + Vector2(0, 11)]), Stil.TINTE)
		draw_colored_polygon(PackedVector2Array([m + Vector2(-8, 0), m + Vector2(0, -7), m + Vector2(8, 0), m + Vector2(0, 7)]), rand)
	elif selten == "anfuehrer":
		Zeichen.male(self, "krone", Vector2(MASS.x / 2.0, 0), 34, Stil.TINTE)
		Zeichen.male(self, "krone", Vector2(MASS.x / 2.0, -1), 26, Stil.GOLD)
	var bezahlbar := not teuer
	Zeichen.marke(self, Vector2(22, 22), 22, Stil.GOLD if bezahlbar else Stil.ROT_TIEF, str(k.get("kosten", 0)), Stil.TINTE if bezahlbar else Stil.BEIN, Stil.TINTE)
	if blitz > 0.0:
		draw_style_box(Stil.kasten(Color(1, 1, 1, 0.8 * blitz), Color(1, 1, 1, blitz), 3, 14), voll)
	if matt:
		draw_style_box(Stil.kasten(Color(0.03, 0.04, 0.06, 0.5), Color(0, 0, 0, 0), 0, 14), voll)
	if k.get("erschoepft", false):                           # war diese Runde schon auf dem Feld
		draw_circle(BILD.get_center(), 50, Color(Stil.TINTE, 0.8))
		Zeichen.male(self, "uhr", BILD.get_center(), 56, Stil.STAHL)

## Motiv eines Befehls: Strahlen in der Farbe seiner Art, darauf groß das getuschte Zeichen über einem Schlagschatten.
func _motiv(feld: Rect2) -> void:
	var fa: Color = FELD.get(k.get("zeichen", ""), Stil.TAFEL_HELL)
	var m := feld.get_center()
	draw_rect(feld, fa.darkened(0.45))
	var fuss := Vector2(m.x, feld.end.y + 30.0)
	for i in 9:                                               # Strahlen von unten
		var a := -PI + PI * (i + 0.15) / 9.0
		var b := -PI + PI * (i + 0.6) / 9.0
		var pa := fuss + Vector2(cos(a), sin(a)) * 400.0
		var pb := fuss + Vector2(cos(b), sin(b)) * 400.0
		var pts := Geometry2D.intersect_polygons(PackedVector2Array([fuss, pa, pb]), PackedVector2Array([feld.position, Vector2(feld.end.x, feld.position.y), feld.end, Vector2(feld.position.x, feld.end.y)]))
		for teil: PackedVector2Array in pts:
			draw_colored_polygon(teil, fa.darkened(0.12) if i % 2 == 0 else fa.lightened(0.04))
	draw_set_transform(m + Vector2(0, 54), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, 56, Color(0, 0, 0, 0.4))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var z: String = k.get("zeichen", "")
	for v: Vector2 in [Vector2(-5, 0), Vector2(5, 0), Vector2(0, -5), Vector2(0, 6), Vector2(-4, -4), Vector2(4, 4), Vector2(4, -4), Vector2(-4, 4)]:
		Zeichen.male(self, z, m + Vector2(0, -4) + v, 100, Stil.TINTE)
	Zeichen.male(self, z, m + Vector2(0, -4), 100, Stil.BEIN)
	Zeichen.male(self, z, m + Vector2(-3, -8), 100, Color(1, 1, 1, 0.18))

func _paar(p: Vector2, z: String, zf: Color, wert: String, wf: Color, breit: float = 82.0) -> void:
	draw_style_box(Stil.kasten(Stil.TINTE, Stil.KANTE, 1, 15), Rect2(p, Vector2(breit, 32)))
	Zeichen.male(self, z, p + Vector2(breit * 0.27, 16), 20 if breit < 70 else 22, zf)
	Zeichen.schreibe(self, p + Vector2(breit * 0.68, 15), wert, 23 if breit < 70 else 25, wf, 0)

## Zweite Zeile eines Menschen: was die Karte tut, wenn man sie auf eine besetzte Bahn zieht (Hand-Zeichen, Kosten, kurzer Text).
func _hilfe() -> void:
	var h: Variant = k.get("hilfe")
	if not (h is Dictionary) or h.is_empty():
		return
	var r := Rect2(10, 264, MASS.x - 20, 26)
	draw_style_box(Stil.kasten(Color("27323f"), Stil.KANTE, 1, 8), r)
	Zeichen.male(self, "hand", r.position + Vector2(15, 13), 18, Stil.GOLD)
	draw_circle(r.position + Vector2(40, 13), 10, Stil.GOLD)
	Zeichen.schreibe(self, r.position + Vector2(40, 12), str(int(h.get("kosten", 0))), 15, Stil.TINTE, 0)
	var s := Stil.schrift(700)
	var t: String = h.get("text", "")
	var gr := 15
	while gr > 10 and s.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > r.size.x - 62:
		gr -= 1
	draw_string(s, r.position + Vector2(56, 13 + gr * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Stil.BEIN)

## Erklärungen zu Familie und Schlagworten als Tafel neben der Karte (rechts, sonst links), ganz im Bild. Die Hand macht das selbst.
func _zeige_tafel() -> void:
	_schliesse_tafel()
	if ohne_hinweis or hinweis_text == "" or not is_inside_tree() or get_tree().current_scene == null:
		return
	var tafel := PanelContainer.new()
	tafel.add_theme_stylebox_override("panel", Stil.thema().get_stylebox("panel", "TooltipPanel"))
	tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tafel.z_index = 400
	tafel.add_child(Stil.hinweis(hinweis_text))
	tafel.modulate.a = 0.0
	get_tree().current_scene.add_child(tafel)
	_tafel = tafel
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(tafel) or _tafel != tafel:
		return
	var r := get_global_rect()
	var x := r.end.x + 14.0
	if x + tafel.size.x > 1910.0:
		x = r.position.x - 14.0 - tafel.size.x
	if x < 10.0:                                              # weder rechts noch links Platz: unter die Karte
		tafel.position = Vector2(clampf(r.position.x, 10.0, 1910.0 - tafel.size.x), minf(r.end.y + 10.0, 1070.0 - tafel.size.y))
	else:
		tafel.position = Vector2(x, clampf(r.position.y + 20.0, 80.0, 1070.0 - tafel.size.y))
	tafel.modulate.a = 1.0

func _schliesse_tafel() -> void:
	if _tafel != null and is_instance_valid(_tafel):
		_tafel.queue_free()
	_tafel = null
