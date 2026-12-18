extends Control
## Kopfleiste: Tage, Vorrat, Dorf, Stapel, der Tisch von morgen. Zahlen und Zeichen, keine Sätze.
## Was etwas bedeutet, steht im Hinweis beim Darüberfahren.

const T = preload("res://ui/theme.gd")
const Icon = preload("res://ui/icon.gd")
const PersonCard = preload("res://ui/person_card.gd")
const Abend = preload("res://core/abend.gd")
const KURZ := {"G": "Gefahr", "A": "Essen", "B": "Arbeit", "Z": "Chance"}

func _tip(c: Control, text: String) -> void:
	c.tooltip_text = text
	c.mouse_filter = Control.MOUSE_FILTER_PASS

func zeige(lauf: RefCounted, d: RefCounted) -> void:
	T.clear(self)
	size = Vector2(1920, 112)
	var bg := ColorRect.new()
	bg.color = T.TABLE_LIGHT
	bg.size = size
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var line := ColorRect.new()
	line.color = T.SEASON_LIGHT[0]
	line.position = Vector2(0, 108); line.size = Vector2(1920, 4)
	add_child(line)
	# Tage. Mahlzeiten tragen ein Brot, der letzte Tag einen roten Rand.
	var kl := T.label(str(lauf.kap.name).to_upper(), 22, T.SEASON_LIGHT[0], 900)
	kl.position = Vector2(34, 6)
	add_child(kl)
	var n: int = lauf.kap.tage.size()
	for i in n:
		var nr := i + 1
		var heute: bool = nr == lauf.tag
		var b := T.panel(T.SEASON_LIGHT[0] if heute else (T.PAPER_DIM if nr > lauf.tag else Color("6b6255")), T.BLOOD if nr == n else T.INK, 4, 8)
		b.position = Vector2(34 + i * 50, 38); b.size = Vector2(44, 44)
		add_child(b)
		var l := T.label(str(nr), 24, T.INK, 900)
		l.size = b.size
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(l)
		if lauf.ist_mahlzeit(nr):
			var br := Icon.make("brot", 24, T.OCHRE if nr >= lauf.tag else Color("6b6255"))
			br.position = Vector2(34 + i * 50 + 10, 82)
			add_child(br)
			_tip(b, "Am Abend dieses Tages wird gegessen.")
		if nr == n:
			_tip(b, "Der letzte Tag des Kapitels.")
	# Vorrat: Essen / Portionen der nächsten Mahlzeit
	var bis: int = lauf.tage_bis_mahlzeit()
	var port: int = lauf.portionen()
	var brot := Icon.make("brot", 56, T.OCHRE)
	brot.position = Vector2(470, 26)
	add_child(brot)
	var el := T.label(str(d.essen), 54, T.PAPER, 900)
	el.position = Vector2(536, 18)
	add_child(el)
	if bis >= 0:
		var pl := T.label("/ %d" % port, 30, T.SEASON_LIGHT[0] if d.essen >= port else T.OCHRE, 800)
		pl.position = Vector2(536 + el.get_minimum_size().x + 10, 42)
		add_child(pl)
	var vf := Control.new()
	vf.position = Vector2(462, 14); vf.size = Vector2(220, 84)
	add_child(vf)
	_tip(vf, "Vorrat / Portionen der nächsten Mahlzeit. Jede fehlende Portion ist eine Wunde.")
	# Dorf: ein Feld je Mensch, Gesunde zuerst. Die Marke zeigt, wie viele gesund bleiben müssen.
	var x := 730.0
	var reihe: Array = []
	for w in [0, 1, 2]:
		for p in lauf.typ.size():
			if lauf.wund[p] == w:
				reihe.append(w)
	for i in reihe.size():
		var w: int = reihe[i]
		var f := T.panel(T.PAPER if w == 0 else (T.BLOOD if w == 1 else Color("2a2420")), T.INK, 3, 6)
		f.position = Vector2(x, 20); f.size = Vector2(24, 30)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(f)
		x += 28
		if i + 1 == lauf.noetig():
			var m := ColorRect.new()
			m.color = T.OCHRE
			m.position = Vector2(x + 1, 12); m.size = Vector2(5, 46)
			m.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(m)
			x += 12
	var df := Control.new()
	df.position = Vector2(724, 10); df.size = Vector2(x - 724 + 6, 50)
	add_child(df)
	_tip(df, "Das Dorf: hell gesund, rot verwundet, dunkel tot.\nReichen die Gesunden nach einem Abend nicht bis zur Marke, ist das Dorf verloren.")
	# Stapel und Ablage
	var sx := 730.0
	var st := Icon.make("stapel", 34, T.PAPER)
	st.position = Vector2(sx, 62)
	add_child(st)
	var sl := T.label(str(lauf.stapel.size()), 24, T.PAPER, 900)
	sl.position = Vector2(sx + 40, 64)
	add_child(sl)
	var hx := sx + 74.0
	var im_stapel: Array = lauf.stapel.duplicate()
	im_stapel.sort_custom(func(a, b): return lauf.typ[a] < lauf.typ[b])
	for p in im_stapel:
		var h := PersonCard.head(lauf.mensch(p).bild, 36, T.INK if lauf.wund[p] == 0 else T.BLOOD)
		h.position = Vector2(hx, 62)
		add_child(h)
		hx += 38
	var sf := Control.new()
	sf.position = Vector2(sx - 4, 58); sf.size = Vector2(hx - sx + 8, 44)
	add_child(sf)
	_tip(sf, "Der Stapel: Diese Leute kommen noch, die Reihenfolge ist gemischt.\nIst er leer, wird die Ablage neu gemischt.")
	var at := Icon.make("stapel", 34, Color("6b6255"))
	at.position = Vector2(hx + 16, 62)
	add_child(at)
	var al := T.label(str(lauf.ablage.size()), 24, T.PAPER_DIM, 900)
	al.position = Vector2(hx + 56, 64)
	add_child(al)
	var af := Control.new()
	af.position = Vector2(hx + 12, 58); af.size = Vector2(80, 44)
	add_child(af)
	_tip(af, "Die Ablage: Wer heute gespielt wurde oder auf der Hand blieb, landet hier.")
	# Morgen
	var mk := T.label("MORGEN", 18, T.OCHRE, 900)
	mk.position = Vector2(1450, 8)
	add_child(mk)
	if lauf.tag >= n:
		return
	var merk: Dictionary = lauf.hat                     # was der heutige Tisch schon gesichert hat, zählt für morgen mit
	lauf.hat = d.hat.duplicate()
	for regel in d.daten.get("abend", []):
		if regel.has("gib") and Abend._gilt(regel, d, lauf.hat):
			lauf.hat[regel.gib] = true
	var zl: Dictionary = lauf.zeile(lauf.tag + 1)
	lauf.hat = merk
	var td: Dictionary = lauf.tagdaten(lauf.tag + 1)
	var roh: Dictionary = lauf.kap.tage[lauf.tag]
	var zweiweg: bool = roh.has("weg") and lauf.kap.has("halt") and lauf.tag == int(lauf.kap.halt.nach)
	var zeilen: Array = [[td.name, zl]]
	if zweiweg:
		var w2 := {"G": 0, "A": 0, "B": 0, "Z": 0}
		for z in roh.weg.ziele:
			w2[z] = int(roh.weg.ziele[z].wert)
		zeilen.append([roh.weg.name, w2])
	var y := 36.0 if zweiweg else 44.0
	for ze in zeilen:
		var cx := 1450.0
		for z in ["G", "A", "B", "Z"]:
			if ze[1][z] <= 0:
				continue
			var chip := T.badge(str(ze[1][z]), T.ZIEL[z], 34 if zweiweg else 44)
			chip.position = Vector2(cx, y)
			add_child(chip)
			_tip(chip, "%s %d" % [T.ZIEL_NAME[z].capitalize(), ze[1][z]])
			cx += 40 if zweiweg else 52
		var nl := T.label(ze[0], 18 if zweiweg else 20, T.PAPER, 800)
		nl.position = Vector2(cx + 10, y + (4 if zweiweg else 8))
		add_child(nl)
		y += 36
