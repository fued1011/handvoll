extends Control
## Der Tag am Tisch: Ziele oben, Hand unten, Feuer links, Handlungen und Vorschau rechts.
## Menschen werden mit der Maus auf ein Ziel oder ans Feuer gezogen.

signal tag_ende(feuer_platz: int, scheune_platz: int)

const T = preload("res://ui/theme.gd")
const PersonCard = preload("res://ui/person_card.gd")
const ZielCard = preload("res://ui/ziel_card.gd")
const Hud = preload("res://ui/hud.gd")
const Abend = preload("res://core/abend.gd")
const Probe = preload("res://ui/probe.gd")
const HAND_Y := 706.0

var lauf: RefCounted
var d: RefCounted
var d0: RefCounted
var sfx: Node
var hud: Control
var ebene: Control
var ziele := {}                # Buchstabe -> ZielCard
var karten: Array = []         # PersonCard je Handplatz (null, wenn gespielt)
var feuer_platz := -1
var scheune_platz := -1
var feld_feuer: Panel
var feld_scheune: Panel
var gesperrt := false
var zieht: Control = null
var griff := Vector2.ZERO
var ueber := ""
var schiebt_von := ""          # Senta: von diesem Ziel werden gerade Punkte gezogen
var marke_schub: Panel = null
var erster_tag_hinweis := true

func start(lauf_: RefCounted, d_: RefCounted) -> void:
	lauf = lauf_
	d = d_
	d0 = d.kopie()
	feuer_platz = -1
	scheune_platz = -1
	gesperrt = false
	zieht = null
	_ziel_von = {}
	_bau()
	for i in karten.size():                       # die Hand wird ausgeteilt
		var k: Control = karten[i]
		if k == null:
			continue
		var ziel: Vector2 = k.position
		k.position = Vector2(-260, HAND_Y + 40)
		k.rotation = -0.2
		var tw := k.create_tween()
		tw.tween_interval(0.07 * i)
		tw.tween_property(k, "position", ziel, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(k, "rotation", 0.0, 0.28)

func _bau() -> void:
	T.clear(self)
	size = Vector2(1920, 1080)
	var back := T.crop("res://art/lagen/wache.jpg", Vector2(1920, 1080), 0.5)
	back.modulate = Color(0.3, 0.26, 0.22)
	add_child(back)
	hud = Hud.new()
	add_child(hud)
	ebene = Control.new()
	ebene.size = size
	ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ebene)
	_zeichne()

func _zeichne() -> void:
	T.clear(ebene)
	hud.zeige(lauf, d)
	ziele = {}
	karten = []
	var titel := T.label("TAG %d  ·  %s" % [lauf.tag, str(d.daten.name).to_upper()], 26, T.PAPER, 900)
	titel.position = Vector2(0, 142); titel.size = Vector2(1920, 36)
	titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ebene.add_child(titel)
	# Ziele
	var da: Array = []
	for z in ["G", "A", "B", "Z"]:
		if d.anfang[z] > 0:
			da.append(z)
	var x := (1920.0 - da.size() * ZielCard.W - (da.size() - 1) * 36.0) / 2.0
	for z in da:
		var c: Control = ZielCard.make(z, d.daten.ziele[z])
		c.position = Vector2(x, 214)
		ebene.add_child(c)
		ziele[z] = c
		x += ZielCard.W + 36.0
		c.zeige(d.rest[z], _folge(z), z == "G")
		for platz in d.hand.size():
			if d.gespielt[platz] and _ziel_von.get(platz, "") == z:
				c.kopf(lauf.mensch(d.hand[platz]).bild)
		if d.verdorben[z]:
			c.stempel("VERLOREN", T.STONE)
		elif d.rest[z] == 0:
			c.stempel("GESCHAFFT", T.ZIEL[z].darkened(0.15))
	# Hand
	var n: int = d.hand.size()
	var hx := (1920.0 - n * PersonCard.W - (n - 1) * 22.0) / 2.0
	for platz in n:
		var p: int = d.hand[platz]
		var pos := Vector2(hx + platz * (PersonCard.W + 22.0), HAND_Y)
		if d.gespielt[platz]:
			karten.append(null)
			var leer := T.panel(Color(0, 0, 0, 0.25), Color(0.5, 0.45, 0.4, 0.5), 3, 14)
			leer.position = pos; leer.size = Vector2(PersonCard.W, PersonCard.H)
			ebene.add_child(leer)
			continue
		var k: Control = PersonCard.make(lauf.mensch(p), lauf.wund[p] == 1)
		k.platz = platz
		k.pid = p
		k.home = pos
		k.position = pos
		var am_feuer: bool = platz == feuer_platz or platz == scheune_platz
		if d.hedda and lauf.wund[p] == 0 and not am_feuer:
			k.add_tag("×2")
		var gratis: bool = lauf.typ[p] == "U" and d.rest["G"] > 0
		for z in ["G", "A", "B", "Z"]:
			if lauf.typ[p] == "O" and d.besucht[z] and d.rest[z] > 0:
				gratis = true
		if gratis and lauf.wund[p] == 0 and not am_feuer:
			k.add_tag("gratis", T.SEASON_LIGHT[0])
		ebene.add_child(k)
		karten.append(k)
	_felder()
	_rechts()
	_dinge()
	for platz in [feuer_platz, scheune_platz]:
		if platz >= 0 and karten[platz] != null:
			_lege_ans_feld(karten[platz], feld_feuer if platz == feuer_platz else feld_scheune)
	var hinweis := ""
	if lauf.tag == 1 and not d.begonnen:
		hinweis = "Zieh einen Menschen auf ein Ziel. Du hast %d Handlungen." % d.handlungen
	elif lauf.tag == 1 and d.handlungen == 0 and feuer_platz < 0:
		hinweis = "Wer übrig ist, darf ans Feuer: geschützt, geheilt und morgen wieder dabei."
	elif d.senta_darf and _schub_geht():
		hinweis = "Senta: Zieh jetzt Punkte von einem Ziel auf ein anderes (höchstens 3, einer bleibt stehen). Oder spiel weiter."
		for z in ziele:
			if d.rest[z] > 0:
				ziele[z].frame.add_theme_stylebox_override("panel", T.box(T.PAPER, T.OCHRE, 8, 14))
	elif d.hedda:
		hinweis = "Hedda hat vorgearbeitet: Der Nächste zählt doppelt."
	var hl := T.label(hinweis, 24, T.PAPER, 800)
	hl.position = Vector2(0, 650); hl.size = Vector2(1920, 36)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hl.label_settings.outline_size = 8
	hl.label_settings.outline_color = T.INK
	ebene.add_child(hl)

var _ziel_von := {}

func _schub_geht() -> bool:
	for von in ["G", "A", "B", "Z"]:
		for nach in ["G", "A", "B", "Z"]:
			if d.kopie().tu({"art": "schieben", "von": von, "nach": nach}):
				return true
	return false

func _folge(z: String) -> String:
	var zd: Dictionary = d.daten.ziele[z]
	if d.rest[z] == 0:
		return ""
	if z == "G":
		var w: int = d.wunden_bei_ende()
		var s := "Bleibt sie offen: %d %s" % [w, "Wunde" if w == 1 else "Wunden"]
		if zd.has("folge") and not str(zd.folge).contains("Wunde"):
			s += ". " + str(zd.folge)
		elif zd.has("folge") and str(zd.folge).contains("Essen"):
			s += " und 2 Essen weg"
		return s
	if z == "A":
		var s2 := "1 Essen je Punkt"
		if zd.has("folge"):
			s2 += ". " + str(zd.folge)
		return s2
	return str(zd.get("folge", ""))

func _felder() -> void:
	feld_feuer = _feld("FEUER", "Heilt und schützt.\nMorgen wieder\nauf der Hand.", Vector2(34, HAND_Y + 10), T.RUST)
	feld_scheune = null
	if lauf.haeuser.has("scheune"):
		feld_scheune = _feld("SCHEUNE", "Ein zweiter\nPlatz wie das\nFeuer.", Vector2(214, HAND_Y + 10), T.OCHRE)

func _feld(titel: String, text: String, pos: Vector2, farbe: Color) -> Panel:
	var p := T.panel(Color(0.1, 0.08, 0.06, 0.82), farbe, 5, 14)
	p.position = pos; p.size = Vector2(168, 296)
	ebene.add_child(p)
	var l := T.label(titel, 22, farbe.lightened(0.25), 900)
	l.position = Vector2(0, 16); l.size = Vector2(168, 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	var t := T.text(text, 17, T.PAPER, 600, Vector2(10, 110), Vector2(148, 120))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(t)
	return p

func _lege_ans_feld(k: Control, feld: Panel) -> void:
	k.scale = Vector2(0.72, 0.72)
	k.pivot_offset = Vector2.ZERO
	k.position = feld.position + Vector2(8, 52)
	k.z_index = 2

func _rechts() -> void:
	var hl := T.label("HANDLUNGEN", 20, T.PAPER, 900)
	hl.position = Vector2(1560, 600)
	ebene.add_child(hl)
	var lx := 1560.0                                  # Legende: was die zwei Zahlen auf den Karten bedeuten
	for paar in [[T.RUST, "Kampf"], [T.OLIVE, "Arbeit"]]:
		var punkt := T.panel(paar[0], T.INK, 3, 11)
		punkt.position = Vector2(lx, 556); punkt.size = Vector2(22, 22)
		ebene.add_child(punkt)
		var ll := T.label(paar[1], 18, T.PAPER, 800)
		ll.position = Vector2(lx + 30, 554)
		ll.label_settings.outline_size = 6
		ll.label_settings.outline_color = T.INK
		ebene.add_child(ll)
		lx += 120
	for i in int(lauf.kap.handlungen):
		var pip := T.panel(T.OCHRE if i < d.handlungen else Color(0.2, 0.17, 0.14), T.INK, 4, 8)
		pip.position = Vector2(1560 + i * 44, 632); pip.size = Vector2(36, 36)
		ebene.add_child(pip)
	var vor := _abend_vorab()
	var schlimm: bool = vor.verloren
	var box := T.panel(Color(0.1, 0.08, 0.06, 0.9), T.BLOOD if schlimm else (T.RUST if vor.wunden > 0 else T.OLIVE), 5, 12)
	box.position = Vector2(1540, 684); box.size = Vector2(346, 216)
	ebene.add_child(box)
	var bt := T.label("WENN DU JETZT BEENDEST", 17, T.PAPER, 900)
	bt.position = Vector2(16, 10)
	box.add_child(bt)
	var y := 40.0
	for zeile in vor.zeilen:
		var l := T.text(zeile[0], 18, zeile[1], 700, Vector2(16, y), Vector2(316, 48))
		box.add_child(l)
		y += 26.0 * (1 + int(str(zeile[0]).length() / 34))
	var ende := T.button("Tag beenden", 36, T.RUST)
	ende.name = "Ende"
	ende.position = Vector2(1540, 914); ende.size = Vector2(346, 86)
	ende.pressed.connect(_ende)
	ebene.add_child(ende)
	var neu_ := T.button("Tag neu beginnen", 20, Color("3a3028"))
	neu_.name = "Neu"
	neu_.position = Vector2(1540, 1010); neu_.size = Vector2(346, 48)
	neu_.disabled = not d.begonnen and feuer_platz < 0 and scheune_platz < 0
	neu_.pressed.connect(_neu)
	ebene.add_child(neu_)

# Rechnet den Abend auf einer Kopie durch und sagt, was er brächte.
func _abend_vorab() -> Dictionary:
	var l2: RefCounted = lauf.kopie()
	var d2: RefCounted = d.kopie()
	d2.lauf = l2
	var was: Array = Abend.abend(l2, d2, feuer_platz, scheune_platz)
	var zeilen: Array = []
	var wunden := 0
	var tote := 0
	var hunger := 0
	for e in was:
		if e.art == "wunde":
			wunden += 1
			tote += 1 if e.tot else 0
			hunger += 1 if e.grund == "hunger" else 0
	if d.rest["G"] > 0:
		var w: int = wunden - hunger
		var ab: int = was.filter(func(e): return e.art == "abgefangen").size()
		zeilen.append(["%s: %d %s%s" % [d.daten.ziele["G"].name, w, "Wunde" if w == 1 else "Wunden", " (Kuno fängt 1 ab)" if ab > 0 else ""], T.RUST.lightened(0.3)])
	for e in was:
		if e.art == "heilung" and e.durch == "brunnen":
			zeilen.append(["Der Brunnen heilt %s" % lauf.mensch(e.wer).name, T.SEASON_LIGHT[0]])
	for z in ["A", "B", "Z"]:
		if d.verdorben[z]:
			zeilen.append(["%s: verloren" % d.daten.ziele[z].name, T.PAPER_DIM])
		elif d.rest[z] > 0 and d.daten.ziele[z].has("lohn"):
			zeilen.append(["%s: kein Lohn" % d.daten.ziele[z].name, T.PAPER_DIM])
	if lauf.ist_mahlzeit(lauf.tag):
		if hunger > 0:
			zeilen.append(["Mahlzeit: %d fehlen, %d %s" % [hunger, hunger, "Wunde" if hunger == 1 else "Wunden"], T.RUST.lightened(0.3)])
		else:
			zeilen.append(["Mahlzeit: alle werden satt", T.SEASON_LIGHT[0]])
	if tote > 0:
		zeilen.append(["%d %s" % [tote, "stirbt" if tote == 1 else "sterben"], T.BLOOD.lightened(0.35)])
	if l2.verloren:
		zeilen.append(["DAS DORF WÄRE VERLOREN", T.BLOOD.lightened(0.4)])
	if zeilen.is_empty():
		zeilen.append(["Nichts droht.", T.SEASON_LIGHT[0]])
	return {"zeilen": zeilen, "wunden": wunden, "verloren": l2.verloren}

func _dinge() -> void:
	var y := 214.0
	for h in lauf.haeuser:
		var hd: Dictionary = lauf.inhalt.haeuser[h]
		y = _schild(hd.name, hd.text, y, T.PAPER_DIM, "")
	for ding in d.hat:
		var dd: Dictionary = lauf.inhalt.dinge[ding]
		if dd.text == "" or (dd.has("bis") and lauf.tag > int(dd.bis)):
			continue
		var nutzbar: bool = dd.has("nutzen") and d.kopie().tu({"art": ding})
		y = _schild(dd.name, dd.text, y, T.OCHRE, ding if nutzbar else "")
	if d.daten.get("essen_zahlt", false) and d.rest["G"] > 0:
		var b := T.button("1 Essen zahlen: Hauptmann −1", 18, T.OCHRE.darkened(0.25))
		b.name = "Zahl"
		b.position = Vector2(34, y + 6); b.size = Vector2(330, 52)
		b.disabled = d.essen <= 0
		b.pressed.connect(func(): _hilfe("zahl"))
		ebene.add_child(b)

func _schild(titel: String, text: String, y: float, farbe: Color, zug: String) -> float:
	var zeilen: int = 1 + int(text.length() / 36)
	var h := 44.0 + zeilen * 21.0 + (46.0 if zug != "" else 0.0)
	var p := T.panel(Color(0.1, 0.08, 0.06, 0.82), farbe.darkened(0.2), 4, 10)
	p.position = Vector2(34, y); p.size = Vector2(330, h)
	ebene.add_child(p)
	var l := T.label(titel.to_upper(), 18, farbe, 900)
	l.position = Vector2(14, 8)
	p.add_child(l)
	p.add_child(T.text(text, 16, T.PAPER, 500, Vector2(14, 34), Vector2(304, zeilen * 22.0)))
	if zug != "":
		var b := T.button("Jetzt einsetzen", 18, T.OCHRE.darkened(0.25))
		b.name = "Nutze_" + zug
		b.position = Vector2(34 + 14, y + h - 48); b.size = Vector2(302, 40)
		b.pressed.connect(func(): _hilfe(zug))
		ebene.add_child(b)
	return y + h + 10.0

func _hilfe(zug: String) -> void:
	if gesperrt:
		return
	var vor: int = d.rest["B"] if zug != "zahl" else d.rest["G"]
	if not d.tu({"art": zug}):
		return
	Probe.note("hilfe", {"was": zug}, lauf, d)
	sfx.play("treffer" if zug != "zahl" else "essen")
	_zeichne()
	var z := "B" if zug != "zahl" else "G"
	if ziele.has(z):
		ziele[z].punch()
		T.floating(ebene, "−%d" % (vor - d.rest[z]), ziele[z].position + Vector2(120, 40), T.PAPER, 48)
		if d.rest[z] == 0:
			ziele[z].knall()

func _neu() -> void:
	if gesperrt:
		return
	Probe.note("neu", {}, lauf, d)
	d = d0.kopie()
	_ziel_von = {}
	feuer_platz = -1
	scheune_platz = -1
	sfx.play("klick")
	_zeichne()

func _ende() -> void:
	if gesperrt:
		return
	gesperrt = true
	sfx.play("abend")
	_ziel_von = {}
	tag_ende.emit(feuer_platz, scheune_platz)

# ---------- Ziehen ----------

func _karte_bei(pos: Vector2) -> Control:
	for i in range(karten.size() - 1, -1, -1):
		var k: Control = karten[i]
		if k != null and Rect2(k.global_position, k.size * k.scale).has_point(pos):
			return k
	return null

func _ziel_bei(pos: Vector2) -> String:
	for z in ziele:
		if Rect2(ziele[z].global_position, ziele[z].size).grow(10).has_point(pos):
			return z
	return ""

func _input(ev: InputEvent) -> void:
	if gesperrt or d == null:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed and zieht == null:
			var k := _karte_bei(ev.position)
			if k != null:
				zieht = k
				griff = ev.position - k.global_position
				k.z_index = 20
				k.scale = Vector2.ONE
				if k.platz == feuer_platz or k.platz == scheune_platz:
					griff = Vector2(PersonCard.W / 2, PersonCard.H / 2)
				k.global_position = ev.position - griff
				sfx.play("karte")
			elif d.senta_darf and _schub_geht():
				var z := _ziel_bei(ev.position)
				if z != "" and d.rest[z] > 1:
					schiebt_von = z
					marke_schub = T.badge(str(mini(3, d.rest[z] - 1)), T.PAPER, 72, T.INK)
					marke_schub.z_index = 30
					ebene.add_child(marke_schub)
					marke_schub.global_position = ev.position - Vector2(36, 36)
					ziele[z].preview(d.rest[z] - mini(3, d.rest[z] - 1))
					sfx.play("karte")
		elif not ev.pressed and zieht != null:
			_loslassen(ev.position)
		elif not ev.pressed and schiebt_von != "":
			_schub_ende(ev.position)
	elif ev is InputEventMouseMotion and zieht != null:
		zieht.global_position = ev.position - griff
		_schau(ev.position)
	elif ev is InputEventMouseMotion and schiebt_von != "":
		marke_schub.global_position = ev.position - Vector2(36, 36)
		var z2 := _ziel_bei(ev.position)
		for zz in ziele:
			if zz != schiebt_von:
				if zz == z2 and d.rest[zz] > 0:
					ziele[zz].preview(d.rest[zz] + mini(3, d.rest[schiebt_von] - 1))
				else:
					ziele[zz].preview(-1)

func _schub_ende(pos: Vector2) -> void:
	var von := schiebt_von
	schiebt_von = ""
	var nach := _ziel_bei(pos)
	var vor: int = d.rest[von]
	if nach != "" and d.tu({"art": "schieben", "von": von, "nach": nach}):
		Probe.note("schieben", {"von": von, "nach": nach, "punkte": vor - d.rest[von]}, lauf, d)
		sfx.play("treffer", 1.2)
		_zeichne()
		ziele[von].punch()
		ziele[nach].punch()
		T.floating(ebene, "−%d" % (vor - d.rest[von]), ziele[von].position + Vector2(110, 30), T.PAPER, 44)
		T.floating(ebene, "+%d" % (vor - d.rest[von]), ziele[nach].position + Vector2(110, 30), T.PAPER, 44)
		return
	d.senta_darf = true
	_zeichne()

func _schau(pos: Vector2) -> void:
	var z := _ziel_bei(pos)
	if z == ueber:
		return
	if ueber != "" and ziele.has(ueber):
		ziele[ueber].preview(-1)
	ueber = z
	if z == "":
		return
	var v: Dictionary = d.vorschau(zieht.platz, z)
	if v.ok:
		ziele[z].preview(maxi(0, d.rest[z] - int(v.wert)), v.frei)

func _loslassen(pos: Vector2) -> void:
	var k := zieht
	zieht = null
	if ueber != "" and ziele.has(ueber):
		ziele[ueber].preview(-1)
	ueber = ""
	var platz: int = k.platz
	var z := _ziel_bei(pos)
	if z != "":
		var v: Dictionary = d.vorschau(platz, z)
		if v.ok:
			_spiele(platz, z, v)
			return
		sfx.play("nein")
		T.floating(ebene, _nein(v.grund), pos + Vector2(-120, -60), T.PAPER, 30)
	elif feld_feuer != null and Rect2(feld_feuer.global_position, feld_feuer.size).grow(20).has_point(pos):
		_ans_feuer(platz, true)
		return
	elif feld_scheune != null and Rect2(feld_scheune.global_position, feld_scheune.size).grow(20).has_point(pos):
		_ans_feuer(platz, false)
		return
	elif platz == feuer_platz or platz == scheune_platz:
		if platz == feuer_platz:
			feuer_platz = -1
		else:
			scheune_platz = -1
		Probe.note("feuer_zurueck", {"platz": platz}, lauf, d)
	_zeichne()

func _nein(grund: String) -> String:
	match grund:
		"verwundet": return "Verwundet. Nur das Feuer hilft."
		"keine Handlung mehr": return "Keine Handlung mehr."
		"kann hier nichts tun": return "Kann hier nichts tun."
		"kein offenes Ziel": return "Schon geschafft."
	return grund

func _ans_feuer(platz: int, feuer: bool) -> void:
	if not d.feuer_moeglich(platz):
		_zeichne()
		return
	if feuer:
		if scheune_platz == platz:
			scheune_platz = -1
		feuer_platz = platz
	else:
		if feuer_platz == platz:
			feuer_platz = -1
		scheune_platz = platz
	Probe.note("feuer" if feuer else "scheune", {"wer": lauf.mensch(d.hand[platz]).name}, lauf, d)
	sfx.play("klick")
	_zeichne()

func _spiele(platz: int, z: String, v: Dictionary) -> void:
	var essen_vor: int = d.essen
	var rest_vor: int = d.rest[z]
	var verdorben_vor: Dictionary = d.verdorben.duplicate()
	var p: int = d.hand[platz]
	if platz == feuer_platz:
		feuer_platz = -1
	if platz == scheune_platz:
		scheune_platz = -1
	d.tu({"art": "mensch", "platz": platz, "ziel": z})
	_ziel_von[platz] = z
	Probe.note("zug", {"wer": lauf.mensch(p).name, "ziel": z, "wert": v.wert, "frei": v.frei}, lauf, d)
	_zeichne()
	var c: Control = ziele[z]
	c.punch()
	sfx.play("treffer", 1.0 + 0.08 * int(v.wert))
	T.floating(ebene, "−%d" % (rest_vor - d.rest[z]), c.position + Vector2(110, 30), T.PAPER, 54 if int(v.wert) >= 4 else 44)
	if int(v.wert) >= 4:
		T.shake(c, 8.0)
	if d.rest[z] == 0 and not d.verdorben[z]:
		c.knall()
		T.burst(ebene, c.position + Vector2(150, 100), T.ZIEL[z], 14)
		sfx.play("erledigt", 1.0, 0.12)
	if d.essen > essen_vor:
		T.floating(ebene, "+%d Essen" % (d.essen - essen_vor), Vector2(470, 110), T.OCHRE, 40, 50.0)
		sfx.play("essen", 1.0, 0.2)
	for zz in ziele:
		if d.verdorben[zz] and not verdorben_vor[zz]:
			ziele[zz].knall()
			sfx.play("nein", 0.8, 0.25)
