extends Control
## Kopfleiste: Kapitel und Tage, Vorrat und Mahlzeit, das Dorf, der Tisch von morgen.

const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")
const Abend = preload("res://core/abend.gd")

const KURZ := {"G": "Gefahr", "A": "Essen", "B": "Arbeit", "Z": "Chance"}

var essen_zahl: Label

func zeige(lauf: RefCounted, d: RefCounted) -> void:
	T.clear(self)
	size = Vector2(1920, 128)
	var bg := ColorRect.new()
	bg.color = T.TABLE_LIGHT
	bg.size = size
	add_child(bg)
	var line := ColorRect.new()
	line.color = T.SEASON_LIGHT[0]
	line.position = Vector2(0, 124); line.size = Vector2(1920, 4)
	add_child(line)
	var kl := T.label(str(lauf.kap.name).to_upper(), 24, T.SEASON_LIGHT[0], 900)
	kl.position = Vector2(34, 8)
	add_child(kl)
	var n: int = lauf.kap.tage.size()
	for i in n:
		var nr := i + 1
		var heute: bool = nr == lauf.tag
		var b := T.panel(T.SEASON_LIGHT[0] if heute else (T.PAPER_DIM if nr > lauf.tag else Color("6b6255")), T.INK, 4, 8)
		b.position = Vector2(34 + i * 50, 44); b.size = Vector2(44, 44)
		add_child(b)
		var l := T.label(str(nr), 24, T.INK, 900)
		l.size = b.size
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(l)
		var unter := ""
		if lauf.ist_mahlzeit(nr):
			unter = "Essen"
		if nr == n:
			unter = "Ende"
		if unter != "":
			var ul := T.label(unter, 14, T.OCHRE, 800)
			ul.position = Vector2(34 + i * 50 - 14, 92); ul.size = Vector2(72, 20)
			ul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			add_child(ul)
	# Vorrat
	var eb := T.badge(str(d.essen), T.OCHRE, 84, T.INK)
	eb.position = Vector2(470, 20)
	add_child(eb)
	essen_zahl = eb.get_node("Zahl")
	var vl := T.label("Vorrat", 26, T.PAPER, 900)
	vl.position = Vector2(566, 14)
	add_child(vl)
	var bis: int = lauf.tage_bis_mahlzeit()
	var port: int = lauf.portionen()
	var wann := "heute Abend" if bis == 0 else ("morgen" if bis == 1 else "in %d Tagen" % bis)
	var ml := T.label("Mahlzeit %s: %d Portionen" % [wann, port] if bis >= 0 else "Keine Mahlzeit mehr", 18, T.PAPER, 600)
	ml.position = Vector2(566, 50)
	add_child(ml)
	if bis >= 0:
		var fehlt: int = port - d.essen
		var fl := T.label("es fehlen noch %d" % fehlt if fehlt > 0 else "das reicht", 18, T.OCHRE if fehlt > 0 else T.SEASON_LIGHT[0], 800)
		fl.position = Vector2(566, 76)
		add_child(fl)
	# Das Dorf
	var x := 870.0
	for p in lauf.typ.size():
		var m: Dictionary = lauf.mensch(p)
		var w: int = lauf.wund[p]
		var auf_hand: bool = d.hand.has(p)
		var h := PersonCard.head(m.bild, 50, T.BLOOD if w > 0 else (T.OCHRE if auf_hand else T.INK))
		h.position = Vector2(x, 12 if auf_hand else 18)
		if w == 2:
			h.modulate = Color(0.3, 0.26, 0.26)
		elif w == 1:
			h.modulate = Color(1.0, 0.62, 0.55) if not lauf.ablage.has(p) else Color(0.6, 0.38, 0.34)
		elif lauf.ablage.has(p):
			h.modulate = Color(0.5, 0.47, 0.44)
		add_child(h)
		x += 54
	var gl := T.label("%d gesund · unter %d ist das Dorf verloren" % [lauf.gesund(), lauf.noetig()], 18, T.PAPER, 600)
	gl.position = Vector2(870, 70)
	add_child(gl)
	var sl := T.label("Gelb: heute auf der Hand · hell: kommt noch (%d) · dunkel: war schon dran (%d)" % [lauf.stapel.size(), lauf.ablage.size()], 15, T.PAPER_DIM, 600)
	sl.position = Vector2(870, 94)
	add_child(sl)
	# Morgen
	var mk := T.label("MORGEN", 18, T.OCHRE, 900)
	mk.position = Vector2(1500, 10)
	add_child(mk)
	if lauf.tag >= n:
		var el := T.label("Der letzte Tag.", 20, T.PAPER, 700)
		el.position = Vector2(1500, 40)
		add_child(el)
		return
	var td: Dictionary = lauf.tagdaten(lauf.tag + 1)
	var nl := T.label(td.name, 20, T.PAPER, 800)
	nl.position = Vector2(1500, 36)
	add_child(nl)
	var merk: Dictionary = lauf.hat                     # was der heutige Tisch schon gesichert hat, zählt für morgen mit
	lauf.hat = d.hat.duplicate()
	for regel in d.daten.get("abend", []):
		if regel.has("gib") and Abend._gilt(regel, d, lauf.hat):
			lauf.hat[regel.gib] = true
	var zl: Dictionary = lauf.zeile(lauf.tag + 1)
	lauf.hat = merk
	var cx := 1500.0
	for z in ["G", "A", "B", "Z"]:
		if zl[z] <= 0:
			continue
		var chip := T.panel(T.ZIEL[z], T.INK, 3, 6)
		chip.position = Vector2(cx, 70); chip.size = Vector2(124, 40)
		add_child(chip)
		var cl := T.label("%s %d" % [KURZ[z], zl[z]], 19, T.INK, 900)
		cl.size = chip.size
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		chip.add_child(cl)
		cx += 132
	var roh: Dictionary = lauf.kap.tage[lauf.tag]
	if roh.has("weg") and lauf.kap.has("halt") and lauf.tag == int(lauf.kap.halt.nach):
		var teile: Array = []
		for z in roh.weg.ziele:
			teile.append("%s %d" % [KURZ[z], int(roh.weg.ziele[z].wert)])
		var wl := T.label("oder %s: %s" % [roh.weg.name, ", ".join(teile)], 15, T.PAPER_DIM, 700)
		wl.position = Vector2(1500, 110 - 2)
		add_child(wl)
		line.position.y = 132
		size.y = 136
		bg.size.y = 136
