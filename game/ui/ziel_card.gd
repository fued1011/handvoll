extends Control
## Karte eines Ziels am Tisch: Bild, Art, Restwert, was auf dem Spiel steht, wer schon dort war.

const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")
const W := 300.0
const H := 404.0

var z := ""
var zd: Dictionary
var frame: Panel
var pic: TextureRect
var marke: Panel
var zahl: Label
var folge: Label
var koepfe: HBoxContainer
var wert := 0
var zu := false

static func make(z_: String, zd_: Dictionary) -> Control:
	var c: Control = load("res://ui/ziel_card.gd").new()
	c._build(z_, zd_)
	return c

func _build(z_: String, zd_: Dictionary) -> void:
	z = z_
	zd = zd_
	size = Vector2(W, H)
	custom_minimum_size = size
	pivot_offset = size / 2
	var farbe: Color = T.ZIEL[z]
	frame = T.panel(T.PAPER, T.INK, 6, 14)
	frame.size = size
	add_child(frame)
	pic = T.lage_art(zd.bild, Vector2(W - 12, 176), 0.3)
	pic.position = Vector2(6, 6)
	add_child(pic)
	var band := ColorRect.new()
	band.color = farbe
	band.position = Vector2(6, 182); band.size = Vector2(W - 12, 34)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	for y in [180.0, 214.0]:
		var line := ColorRect.new()
		line.color = T.INK
		line.position = Vector2(6, y); line.size = Vector2(W - 12, 4)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(line)
	var art := T.label(T.ZIEL_NAME[z], 18, T.INK, 900)
	art.position = Vector2(16, 186)
	add_child(art)
	var braucht := T.label("braucht Kampf" if z == "G" else ("Kampf oder Arbeit" if z == "Z" else "braucht Arbeit"), 14, T.INK, 700)
	braucht.position = Vector2(16, 188); braucht.size = Vector2(W - 32, 24)
	braucht.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(braucht)
	var nm := T.label(zd.name, 27 if str(zd.name).length() <= 15 else 22, T.INK, 900)
	nm.position = Vector2(16, 222)
	add_child(nm)
	folge = T.text("", 17, T.INK, 600, Vector2(16, 260), Vector2(W - 32, 60))
	add_child(folge)
	if zd.has("hinweis"):
		var hp := T.panel(Color("e6d3b0"), T.INK, 3, 6)
		hp.position = Vector2(12, 326); hp.size = Vector2(W - 24, 64)
		add_child(hp)
		var hl := T.text(str(zd.hinweis), 15, T.INK, 700, Vector2(10, 6), Vector2(W - 44, 54))
		hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hp.add_child(hl)
	if zd.has("lohn"):
		var lp := T.panel(Color("ead9a6"), T.INK, 3, 6)
		lp.position = Vector2(12, 326); lp.size = Vector2(W - 24, 64)
		add_child(lp)
		var ll := T.text("Lohn: " + str(zd.lohn), 15, T.INK, 700, Vector2(10, 6), Vector2(W - 44, 54))
		ll.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lp.add_child(ll)
	koepfe = HBoxContainer.new()
	koepfe.position = Vector2(12, 128)
	koepfe.add_theme_constant_override("separation", 4)
	koepfe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(koepfe)
	marke = T.badge("0", farbe, 92)
	marke.position = Vector2(W - 70, -24)
	marke.pivot_offset = Vector2(46, 46)
	add_child(marke)
	zahl = marke.get_node("Zahl")

## Stellt Restwert und Folgezeile nach dem Tag.
func zeige(rest: int, text: String, rot: bool) -> void:
	wert = rest
	zahl.text = str(rest)
	zahl.add_theme_font_size_override("font_size", 52)
	folge.text = text
	folge.label_settings.font_color = T.BLOOD if rot else T.INK

## Zeigt beim Ziehen, wohin der Wert fiele. to < 0 nimmt die Vorschau zurück.
func preview(to: int, gratis: bool = false) -> void:
	if to < 0:
		zahl.text = str(wert)
		zahl.add_theme_font_size_override("font_size", 52)
		frame.add_theme_stylebox_override("panel", T.box(T.PAPER, T.INK, 6, 14))
		return
	zahl.text = "%d›%d" % [wert, to]
	zahl.add_theme_font_size_override("font_size", 34)
	frame.add_theme_stylebox_override("panel", T.box(T.PAPER, T.OCHRE if not gratis else T.OLIVE, 8, 14))

func kopf(bild: String) -> void:
	koepfe.add_child(PersonCard.head(bild, 46))

## Stempel über einem geschlossenen oder verlorenen Ziel.
var st: Panel = null

func stempel(text: String, farbe: Color) -> void:
	if st != null:
		return
	zu = true
	pic.modulate = Color(0.5, 0.47, 0.44)
	marke.visible = false
	st = T.panel(farbe, T.INK, 6, 6)
	st.size = Vector2(230, 58)
	st.position = Vector2((W - 230) / 2, 60)
	st.pivot_offset = st.size / 2
	st.rotation = -0.09
	var l := T.label(text, 30, T.PAPER, 900)
	l.size = st.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	st.add_child(l)
	add_child(st)

## Lässt den Stempel einschlagen.
func knall() -> void:
	if st == null:
		return
	st.scale = Vector2(2.2, 2.2)
	st.create_tween().tween_property(st, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func punch() -> void:
	marke.scale = Vector2(1.35, 1.35)
	marke.create_tween().tween_property(marke, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
