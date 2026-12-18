extends Control
## Karte eines Ziels am Tisch: Bild, Art, Restwert, was droht (als Zeichen), was es bringt (ein Wort), wer schon dort war.
## Die Sätze dazu stehen im Hinweis beim Darüberfahren, nicht auf der Karte.

const T = preload("res://ui/theme.gd")
const Icon = preload("res://ui/icon.gd")
const PersonCard = preload("res://ui/person_card.gd")
const W := 340.0
const H := 372.0
const ERKLAERT := {"G": "GEFAHR. Kampf drückt sie. Bleibt sie offen, gibt es am Abend Wunden: eine, und eine mehr je 4 Punkte Rest.",
	"A": "VERSORGUNG. Jeder Punkt Arbeit bringt 1 Essen.", "B": "ARBEIT. Wer sie abschließt, bekommt den Lohn.",
	"Z": "GELEGENHEIT. Hier zählt der höhere Wert eines Menschen, Kampf oder Arbeit."}

var z := ""
var zd: Dictionary
var frame: Panel
var pic: TextureRect
var marke: Panel
var zahl: Label
var droht: HBoxContainer
var koepfe: HBoxContainer
var wert := 0
var zu := false
var st: Panel = null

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
	pic = T.lage_art(zd.bild, Vector2(W - 12, 226), 0.3)
	pic.position = Vector2(6, 6)
	add_child(pic)
	var band := ColorRect.new()
	band.color = farbe
	band.position = Vector2(6, 232); band.size = Vector2(W - 12, 34)
	add_child(band)
	for y in [230.0, 264.0]:
		var line := ColorRect.new()
		line.color = T.INK
		line.position = Vector2(6, y); line.size = Vector2(W - 12, 4)
		add_child(line)
	var art := T.label(T.ZIEL_NAME[z], 18, T.INK, 900)
	art.position = Vector2(16, 236)
	add_child(art)
	var nm := T.label(zd.name, 27 if str(zd.name).length() <= 15 else 22, T.INK, 900)
	nm.position = Vector2(16, 272)
	add_child(nm)
	droht = HBoxContainer.new()
	droht.position = Vector2(14, 320)
	droht.add_theme_constant_override("separation", 2)
	add_child(droht)
	if zd.has("lohn"):
		var ll := T.label(str(zd.lohn), 19, T.INK, 900)
		var w: float = ll.get_minimum_size().x + 28.0
		var lp := T.panel(T.OCHRE, T.INK, 4, 8)
		lp.size = Vector2(w, 40)
		lp.position = Vector2(W - w - 14, 316)
		add_child(lp)
		ll.size = lp.size
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ll.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lp.add_child(ll)
	koepfe = HBoxContainer.new()
	koepfe.position = Vector2(12, 178)
	koepfe.add_theme_constant_override("separation", 4)
	add_child(koepfe)
	marke = T.badge("0", farbe, 92)
	marke.position = Vector2(W - 70, -24)
	marke.pivot_offset = Vector2(46, 46)
	add_child(marke)
	zahl = marke.get_node("Zahl")
	for c in get_children():
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tip: String = ERKLAERT[z]
	for k in ["folge_text", "lohn_text"]:
		if zd.has(k):
			tip += "\n" + str(zd[k])
	tooltip_text = tip
	mouse_filter = Control.MOUSE_FILTER_PASS

## Stellt Restwert und das, was am Abend droht: wunden als Tropfen, dazu ein kurzes Wort (Frist, −2 Essen).
func zeige(rest: int, wunden: int, wort: String) -> void:
	wert = rest
	zahl.text = str(rest)
	zahl.add_theme_font_size_override("font_size", 52)
	T.clear(droht)
	if rest <= 0:
		return
	for i in mini(wunden, 7):
		droht.add_child(Icon.make("tropfen", 30, T.BLOOD))
	if wort != "":
		var l := T.label(("  " if wunden > 0 else "") + wort, 20, T.BLOOD if z == "G" else T.INK, 900)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		droht.add_child(l)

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
func stempel(text: String, farbe: Color) -> void:
	if st != null:
		return
	zu = true
	pic.modulate = Color(0.5, 0.47, 0.44)
	marke.visible = false
	st = T.panel(farbe, T.INK, 6, 6)
	st.size = Vector2(230, 58)
	st.position = Vector2((W - 230) / 2, 84)
	st.pivot_offset = st.size / 2
	st.rotation = -0.09
	st.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
