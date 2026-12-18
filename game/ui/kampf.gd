extends Control
## Versuch "Begegnung in Runden": die Gefahr mit Stärke und offener Absicht, davor die Wachen, daneben Ziele, unten die Hand.
## Zahlen und Zeichen am Tisch, Regeln nur im Hinweis beim Darüberfahren.

signal begegnung_ende

const T = preload("res://ui/theme.gd")
const Icon = preload("res://ui/icon.gd")
const PersonCard = preload("res://ui/person_card.gd")
const ZielCard = preload("res://ui/ziel_card.gd")
const Probe = preload("res://ui/probe.gd")
const HAND_Y := 716.0
const GX := 300.0
const GY := 150.0
const GW := 420.0
const GH := 400.0

var b: RefCounted
var sfx: Node
var ebene: Control
var karten := {}                # Mensch -> PersonCard
var zielkarten := {}            # Kennung -> ZielCard
var gegner: Control
var gegner_zahl: Label
var absicht_zahl: Label
var bahn: Panel
var feld_feuer: Panel
var feuer := -1
var gesperrt := false
var zieht: Control = null
var griff := Vector2.ZERO
var ueber := ""
var neu_gezogen := true

func start(b_: RefCounted) -> void:
	b = b_
	feuer = -1
	gesperrt = false
	neu_gezogen = true
	T.clear(self)
	size = Vector2(1920, 1080)
	var back := T.crop("res://art/lagen/%s.jpg" % b.g.bild, Vector2(1920, 1080), 0.5)
	back.modulate = Color(0.2, 0.17, 0.15)
	add_child(back)
	ebene = Control.new()
	ebene.size = size
	ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ebene)
	_zeichne()

func _tip(c: Control, text: String) -> void:
	c.tooltip_text = text
	c.mouse_filter = Control.MOUSE_FILTER_PASS

func _zahl(text: String, px: int, farbe: Color, pos: Vector2) -> Label:
	var l := T.label(text, px, farbe, 900)
	l.position = pos
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.label_settings.outline_size = 10
	l.label_settings.outline_color = T.INK
	ebene.add_child(l)
	return l

func _zeichne() -> void:
	T.clear(ebene)
	karten = {}
	zielkarten = {}
	_kopf()
	_gegner()
	_ziele()
	_hand()
	_rechts()

func _kopf() -> void:
	var brot := Icon.make("brot", 52, T.OCHRE)
	brot.position = Vector2(40, 28)
	ebene.add_child(brot)
	_zahl(str(b.essen), 50, T.PAPER, Vector2(102, 20))
	var pl := _zahl("/ %d" % b.portionen(), 28, T.SEASON_LIGHT[0] if b.essen >= b.portionen() else T.OCHRE, Vector2(102 + (64 if b.essen > 9 else 40), 42))
	var vf := Control.new()
	vf.position = Vector2(34, 16); vf.size = Vector2(200, 76)
	ebene.add_child(vf)
	_tip(vf, "Vorrat / Portionen der Mahlzeit nach dieser Begegnung. Jede fehlende Portion ist eine Wunde.")
	var x := 300.0
	var reihe: Array = []
	for w in [0, 1, 2]:
		for p in b.typ.size():
			if b.wund[p] == w:
				reihe.append(w)
	for i in reihe.size():
		var w: int = reihe[i]
		var f := T.panel(T.PAPER if w == 0 else (T.BLOOD if w == 1 else Color("2a2420")), T.INK, 3, 6)
		f.position = Vector2(x, 36); f.size = Vector2(24, 30)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ebene.add_child(f)
		x += 28
		if i + 1 == b.noetig():
			var m := ColorRect.new()
			m.color = T.OCHRE
			m.position = Vector2(x + 1, 28); m.size = Vector2(5, 46)
			m.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ebene.add_child(m)
			x += 12
	var df := Control.new()
	df.position = Vector2(294, 26); df.size = Vector2(x - 294 + 6, 50)
	ebene.add_child(df)
	_tip(df, "Das Dorf: hell gesund, rot verwundet, dunkel tot.\nReichen die Gesunden nach einer Runde nicht bis zur Marke, ist das Dorf verloren.")
	var st := Icon.make("stapel", 38, T.PAPER)
	st.position = Vector2(1640, 34)
	ebene.add_child(st)
	_zahl(str(b.stapel.size()), 28, T.PAPER, Vector2(1686, 34))
	var at := Icon.make("stapel", 38, Color("6b6255"))
	at.position = Vector2(1760, 34)
	ebene.add_child(at)
	_zahl(str(b.ablage.size()), 28, T.PAPER_DIM, Vector2(1806, 34))
	var sf := Control.new()
	sf.position = Vector2(1630, 26); sf.size = Vector2(240, 54)
	ebene.add_child(sf)
	_tip(sf, "Stapel und Ablage. Ist der Stapel leer, wird die Ablage neu gemischt.")
	var rl := T.label("RUNDE %d" % b.runde, 26, T.PAPER, 900)
	rl.position = Vector2(0, 30); rl.size = Vector2(1920, 40)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebene.add_child(rl)

func _gegner() -> void:
	gegner = Control.new()
	gegner.position = Vector2(GX, GY); gegner.size = Vector2(GW, GH)
	gegner.pivot_offset = gegner.size / 2
	ebene.add_child(gegner)
	var fr := T.panel(T.PAPER, T.INK, 7, 16)
	fr.size = gegner.size
	gegner.add_child(fr)
	var pic := T.lage_art(b.g.bild, Vector2(GW - 14, 286), 0.3)
	pic.position = Vector2(7, 7)
	gegner.add_child(pic)
	var band := ColorRect.new()
	band.color = T.RUST
	band.position = Vector2(7, 293); band.size = Vector2(GW - 14, 8)
	gegner.add_child(band)
	var nm := T.label(b.g.name, 30, T.INK, 900)
	nm.position = Vector2(20, 306)
	gegner.add_child(nm)
	var koepfe := HBoxContainer.new()
	koepfe.position = Vector2(14, 232)
	koepfe.add_theme_constant_override("separation", 4)
	gegner.add_child(koepfe)
	for p in b.angreifer:
		koepfe.add_child(PersonCard.head(b.mensch(p).bild, 52))
	# Absicht: Schwert, Zahl, Tropfen
	var a: Dictionary = b.absicht()
	var zeile := HBoxContainer.new()
	zeile.position = Vector2(18, 348)
	zeile.add_theme_constant_override("separation", 6)
	gegner.add_child(zeile)
	zeile.add_child(Icon.make("schwert", 40, T.BLOOD))
	absicht_zahl = T.label(str(b.durch()) if b.block == 0 else "%d›%d" % [int(a.angriff), b.durch()], 34, T.BLOOD, 900)
	zeile.add_child(absicht_zahl)
	for i in mini(b.wunden_drohen(), 6):
		zeile.add_child(Icon.make("tropfen", 34, T.BLOOD))
	if a.has("raub"):
		zeile.add_child(Icon.make("brot", 34, T.OCHRE))
		zeile.add_child(T.label("−%d" % int(a.raub), 28, T.INK, 900))
	if a.has("wachsen"):
		zeile.add_child(T.label("  +%d" % int(a.wachsen), 28, T.RUST, 900))
	var dann: Dictionary = b.absicht(b.runde + 1)
	var dl := T.label("dann %d" % int(dann.angriff), 20, T.INK.lightened(0.3), 800)
	dl.position = Vector2(GW - 120, 358); dl.size = Vector2(100, 28)
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gegner.add_child(dl)
	var marke := T.badge(str(b.staerke), T.RUST, 118)
	marke.position = Vector2(GW - 88, -34)
	gegner.add_child(marke)
	gegner_zahl = marke.get_node("Zahl")
	gegner_zahl.add_theme_font_size_override("font_size", 60)
	for c in gegner.get_children():
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tip := "Die Gefahr. Die große Zahl ist ihre Stärke: Kampf drückt sie, bei 0 ist die Begegnung gewonnen.\nDas Schwert ist ihr Angriff am Ende dieser Runde. Je volle 3 Punkte, die durchkommen, gibt es eine Wunde."
	if a.has("raub"):
		tip += "\nKommt der Angriff durch, nimmt sie dazu %d Essen." % int(a.raub)
	if a.has("wachsen"):
		tip += "\nAm Ende der Runde wächst ihre Stärke um %d." % int(a.wachsen)
	_tip(gegner, tip)
	# Die Bahn davor: Wachen
	bahn = T.panel(Color(0.1, 0.08, 0.06, 0.85), T.STONE if b.wachen.is_empty() else T.PAPER, 5, 12)
	bahn.position = Vector2(GX, GY + GH + 14); bahn.size = Vector2(GW, 92)
	ebene.add_child(bahn)
	var sch := Icon.make("schild", 60, T.STONE.lightened(0.2) if b.block == 0 else T.PAPER)
	sch.position = Vector2(16, 16)
	bahn.add_child(sch)
	if b.block > 0:
		var bl := T.label(str(b.block), 40, T.PAPER, 900)
		bl.position = Vector2(88, 18)
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bahn.add_child(bl)
	var wk := HBoxContainer.new()
	wk.position = Vector2(150, 16)
	wk.add_theme_constant_override("separation", 4)
	wk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bahn.add_child(wk)
	for p in b.wachen:
		wk.add_child(PersonCard.head(b.mensch(p).bild, 60))
	bahn.tooltip_text = "Davorstellen. Wer hier steht, hält mit seinem Kampf den Angriff auf. Kommt trotzdem etwas durch, trifft es die Wachen zuerst."

func _ziele() -> void:
	var x := GX + GW + 60.0
	for z in b.ziele:
		var zd: Dictionary = z.daten
		var c: Control = ZielCard.make(zd.art, zd)
		c.position = Vector2(x, GY + 14)
		ebene.add_child(c)
		c.zeige(z.rest, 0, "")
		for p in b.arbeiter.get(zd.id, []):
			c.kopf(b.mensch(p).bild)
		if z.rest == 0:
			c.stempel("GESCHAFFT", T.ZIEL[zd.art].darkened(0.15))
		zielkarten[zd.id] = c
		x += ZielCard.W + 40.0

func _hand() -> void:
	feld_feuer = T.panel(Color(0.1, 0.08, 0.06, 0.82), T.RUST, 5, 14)
	feld_feuer.position = Vector2(34, HAND_Y + 10); feld_feuer.size = Vector2(168, 296)
	feld_feuer.tooltip_text = "Feuer. Eine Karte, die du nicht spielst, darf hierher: Sie ist geschützt, wird geheilt und bleibt für die nächste Runde auf der Hand."
	ebene.add_child(feld_feuer)
	var fl := Icon.make("flamme", 96, T.RUST.lightened(0.1))
	fl.position = Vector2(36, 100)
	fl.modulate = Color(1, 1, 1, 0.75)
	feld_feuer.add_child(fl)
	var n: int = b.hand.size()
	var abstand: float = minf(22.0, (1250.0 - n * PersonCard.W) / maxf(1.0, n - 1))
	var hx := 290.0 + (1250.0 - n * PersonCard.W - (n - 1) * abstand) / 2.0
	for i in n:
		var p: int = b.hand[i]
		var m: Dictionary = b.mensch(p).duplicate()
		m["text"] = b.bg.faehig.get(b.typ[p], "")
		m["kampf"] = b.kampf(p)
		var k: Control = PersonCard.make(m, b.wund[p] == 1)
		k.pid = p
		k.home = Vector2(hx + i * (PersonCard.W + abstand), HAND_Y)
		k.position = k.home
		k.z_index = i
		if b.hedda and b.wund[p] == 0 and p != feuer:
			k.add_tag("×2")
		ebene.add_child(k)
		karten[p] = k
		if p == feuer:
			k.scale = Vector2(0.72, 0.72)
			k.pivot_offset = Vector2.ZERO
			k.position = feld_feuer.position + Vector2(8, 52)
		elif neu_gezogen:
			var ziel: Vector2 = k.position
			k.position = Vector2(1700, -340)
			k.rotation = 0.3
			var tw := k.create_tween()
			tw.tween_interval(0.06 * i)
			tw.tween_property(k, "position", ziel, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(k, "rotation", 0.0, 0.3)
	neu_gezogen = false
	if b.nr == 0 and b.runde == 1 and b.handlungen == int(b.bg.handlungen) and feuer < 0:
		var hl := T.label("Zieh einen Menschen auf die Gefahr, davor oder auf ein Ziel.", 24, T.PAPER, 800)
		hl.position = Vector2(0, 668); hl.size = Vector2(1920, 36)
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hl.label_settings.outline_size = 8
		hl.label_settings.outline_color = T.INK
		hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ebene.add_child(hl)

func _rechts() -> void:
	for i in int(b.bg.handlungen):
		var pip := T.panel(T.OCHRE if i < b.handlungen else Color(0.2, 0.17, 0.14), T.INK, 4, 8)
		pip.position = Vector2(1580 + i * 52, 760); pip.size = Vector2(44, 44)
		pip.tooltip_text = "Handlungen. Jeder Einsatz kostet eine."
		ebene.add_child(pip)
	var leiste := HBoxContainer.new()
	leiste.position = Vector2(1580, 822)
	leiste.add_theme_constant_override("separation", 4)
	leiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebene.add_child(leiste)
	for i in mini(b.wunden_drohen(), 7):
		leiste.add_child(Icon.make("tropfen", 40, T.BLOOD))
	var ende := T.button("Runde beenden", 34, T.RUST)
	ende.name = "Ende"
	ende.position = Vector2(1560, 884); ende.size = Vector2(326, 86)
	ende.tooltip_text = "Die Gefahr greift an. Danach ziehst du neu."
	ende.pressed.connect(_ende)
	ebene.add_child(ende)

# ---------- Ziehen ----------

func _wohin(pos: Vector2) -> String:
	if Rect2(gegner.global_position, gegner.size).has_point(pos):
		return "angriff"
	if Rect2(bahn.global_position, bahn.size).grow(8).has_point(pos):
		return "wache"
	for k in zielkarten:
		if Rect2(zielkarten[k].global_position, zielkarten[k].size).has_point(pos):
			return k
	if Rect2(feld_feuer.global_position, feld_feuer.size).grow(16).has_point(pos):
		return "feuer"
	return ""

func _input(ev: InputEvent) -> void:
	if gesperrt or b == null:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed and zieht == null:
			var treffer: Control = null
			for p in karten:
				var k: Control = karten[p]
				if Rect2(k.global_position, k.size * k.scale).has_point(ev.position) and (treffer == null or k.z_index > treffer.z_index):
					treffer = k
			if treffer != null:
				zieht = treffer
				griff = ev.position - treffer.global_position if treffer.pid != feuer else Vector2(PersonCard.W / 2, PersonCard.H / 2)
				treffer.scale = Vector2.ONE
				treffer.z_index = 50
				treffer.global_position = ev.position - griff
				sfx.play("karte")
		elif not ev.pressed and zieht != null:
			_los(ev.position)
	elif ev is InputEventMouseMotion and zieht != null:
		zieht.global_position = ev.position - griff
		var w := _wohin(ev.position)
		if w != ueber:
			_vorschau_weg()
			ueber = w
			var v: Dictionary = b.vorschau(zieht.pid, w) if w != "" and w != "feuer" else {"ok": false}
			if v.ok:
				if w == "angriff":
					gegner_zahl.text = "%d›%d" % [b.staerke, maxi(0, b.staerke - int(v.wert))]
					gegner_zahl.add_theme_font_size_override("font_size", 38)
				elif w == "wache":
					absicht_zahl.text = "%d›%d" % [b.durch(), maxi(0, b.durch() - int(v.wert))]
					bahn.add_theme_stylebox_override("panel", T.box(Color(0.1, 0.08, 0.06, 0.85), T.OCHRE, 6, 12))
				else:
					zielkarten[w].preview(maxi(0, int(b.ziel(w).rest) - int(v.wert)), v.frei)

func _vorschau_weg() -> void:
	gegner_zahl.text = str(b.staerke)
	gegner_zahl.add_theme_font_size_override("font_size", 60)
	absicht_zahl.text = str(b.durch()) if b.block == 0 else "%d›%d" % [int(b.absicht().angriff), b.durch()]
	bahn.add_theme_stylebox_override("panel", T.box(Color(0.1, 0.08, 0.06, 0.85), T.STONE if b.wachen.is_empty() else T.PAPER, 5, 12))
	for k in zielkarten:
		zielkarten[k].preview(-1)

func _los(pos: Vector2) -> void:
	var k := zieht
	zieht = null
	ueber = ""
	var p: int = k.pid
	var w := _wohin(pos)
	if w == "feuer":
		feuer = p
		sfx.play("klick")
		Probe.note("feuer", {"wer": b.mensch(p).name, "runde": b.runde})
		_zeichne()
		return
	if p == feuer:
		feuer = -1
	if w == "":
		_zeichne()
		return
	var v: Dictionary = b.vorschau(p, w)
	if not v.ok:
		sfx.play("nein")
		_zeichne()
		return
	var essen_vor: int = b.essen
	var hand_vor: int = b.hand.size()
	b.spiele(p, w)
	Probe.note("zug", {"wer": b.mensch(p).name, "wohin": w, "wert": v.wert, "frei": v.frei, "runde": b.runde, "staerke": b.staerke, "block": b.block, "handlungen": b.handlungen})
	neu_gezogen = false
	_zeichne()
	sfx.play("treffer", 1.0 + 0.06 * int(v.wert))
	if w == "angriff":
		T.floating(ebene, "−%d" % int(v.wert), Vector2(GX + GW - 60, GY + 40), T.PAPER, 64 if int(v.wert) >= 4 else 50)
		T.shake(gegner, 6.0 + 2.0 * int(v.wert))
		T.burst(ebene, Vector2(GX + GW / 2, GY + 150), T.RUST, 6 + 2 * int(v.wert))
	elif w == "wache":
		T.floating(ebene, "+%d" % int(v.wert), bahn.position + Vector2(80, -30), T.PAPER, 46)
	else:
		var c: Control = zielkarten[w]
		c.punch()
		T.floating(ebene, "−%d" % int(v.wert), c.position + Vector2(130, 30), T.PAPER, 46)
		if b.ziel(w).rest == 0:
			c.knall()
			sfx.play("erledigt", 1.0, 0.12)
	if b.essen > essen_vor:
		T.floating(ebene, "+%d" % (b.essen - essen_vor), Vector2(110, 90), T.OCHRE, 40, 40.0)
		sfx.play("essen", 1.0, 0.15)
	if b.hand.size() >= hand_vor:
		sfx.play("karte", 1.2, 0.2)
	if b.vorbei:
		gesperrt = true
		sfx.play("erledigt", 0.8, 0.3)
		T.flash(self, T.PAPER, 0.25)
		await get_tree().create_timer(0.9).timeout
		Probe.note("sieg", {"gegner": b.g.name, "runden": b.runde, "essen": b.essen, "wund": "".join(b.wund.map(func(x): return str(x)))})
		begegnung_ende.emit()

func _ende() -> void:
	if gesperrt:
		return
	gesperrt = true
	var angriff: int = b.durch()
	var runde_vor: int = b.runde
	var was: Array = b.runde_beenden(feuer)
	Probe.note("runde", {"gegner": b.g.name, "runde": runde_vor, "durch": angriff, "feuer": b.mensch(feuer).name if feuer >= 0 else "",
		"wunden": was.filter(func(e): return e.art == "wunde").size(), "staerke": b.staerke, "essen": b.essen, "wund": "".join(b.wund.map(func(x): return str(x)))})
	sfx.play("abend")
	# Die Gefahr schlägt zu
	var tw := gegner.create_tween()
	tw.tween_property(gegner, "position:y", GY + 46.0, 0.12).set_trans(Tween.TRANS_BACK)
	tw.tween_property(gegner, "position:y", GY, 0.2)
	await get_tree().create_timer(0.16).timeout
	var y := 0.0
	for e in was:
		match e.art:
			"wunde":
				sfx.play("wunde", 1.0, 0.05 + y * 0.002)
				T.flash(self, T.BLOOD, 0.22)
				if karten.has(e.wer) and is_instance_valid(karten[e.wer]):
					T.shake(karten[e.wer], 10.0)
					karten[e.wer].modulate = Color(1.0, 0.5, 0.45)
				T.floating(ebene, "%s %s" % [b.mensch(e.wer).name, "†" if e.tot else "verwundet"], Vector2(GX + GW + 40, 600 + y), T.BLOOD.lightened(0.45), 34, 30.0)
				y += 40.0
			"raub":
				if e.wert > 0:
					T.floating(ebene, "−%d" % e.wert, Vector2(110, 90), T.RUST.lightened(0.3), 44, 40.0)
			"wachsen":
				T.floating(ebene, "+%d" % e.wert, Vector2(GX + GW - 60, GY + 40), T.RUST.lightened(0.3), 56)
			"heilung":
				T.floating(ebene, "%s geheilt" % b.mensch(e.wer).name, Vector2(60, HAND_Y - 40), T.SEASON_LIGHT[0], 30, 30.0)
	if was.size() > 0 and was[0].art == "angriff" and was[0].durch < 3:
		T.floating(ebene, "abgewehrt", Vector2(GX + 110, GY + GH + 20), T.PAPER, 40, 30.0)
	await get_tree().create_timer(0.9 if y > 0.0 else 0.55).timeout
	if b.verloren:
		begegnung_ende.emit()
		return
	if not b.hand.has(feuer):
		feuer = -1
	gesperrt = false
	neu_gezogen = true
	_zeichne()
