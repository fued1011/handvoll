extends Control
## Versuch "Das Dorf ist die Maschine": oben Überfall und Vorräte, in der Mitte die Häuser mit ihren Plätzen, unten die Hand.
## Zahlen und Zeichen am Tisch, Regeln im Hinweis beim Darüberfahren.

signal tag_ende(feuer: int)
signal schule_gefragt(p: int)

const T = preload("res://ui/theme.gd")
const Icon = preload("res://ui/icon.gd")
const PersonCard = preload("res://ui/person_card.gd")
const Probe = preload("res://ui/probe.gd")
const HAND_Y := 716.0
const HW := 232.0
const HH := 258.0

var d: RefCounted
var sfx: Node
var ebene: Control
var karten := {}
var hauskarten := {}
var feld_feuer: Panel
var feuer := -1
var gesperrt := false
var zieht: Control = null
var griff := Vector2.ZERO
var ueber := ""
var neu_gezogen := true
var neues_haus := ""

func start(d_: RefCounted) -> void:
	d = d_
	feuer = -1 if not d.hand.has(feuer) else feuer
	gesperrt = false
	neu_gezogen = true
	if ebene == null:
		size = Vector2(1920, 1080)
		var back := T.crop("res://art/lagen/wache.jpg", Vector2(1920, 1080), 0.5)
		back.modulate = Color(0.22, 0.19, 0.16)
		add_child(back)
		ebene = Control.new()
		ebene.size = size
		ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(ebene)
	zeichne()

func _tip(c: Control, text: String) -> void:
	c.tooltip_text = text
	c.mouse_filter = Control.MOUSE_FILTER_PASS

func _zahl(text: String, px: int, farbe: Color, pos: Vector2, eltern: Control = null) -> Label:
	var l := T.label(text, px, farbe, 900)
	l.position = pos
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.label_settings.outline_size = 10
	l.label_settings.outline_color = T.INK
	(eltern if eltern != null else ebene).add_child(l)
	return l

func _flaeche(pos: Vector2, groesse: Vector2, tip: String) -> void:
	var f := Control.new()
	f.position = pos; f.size = groesse
	ebene.add_child(f)
	_tip(f, tip)

func zeichne() -> void:
	T.clear(ebene)
	karten = {}
	hauskarten = {}
	_kopf()
	_haeuser()
	_hand()
	_rechts()

func drohen() -> Dictionary:
	var hunger: int = maxi(0, d.portionen() - d.essen)
	var kampf: int = maxi(0, d.staerke() - d.wache()) / 3 if d.ueberfall_heute() else 0
	return {"hunger": hunger, "kampf": kampf}

func _kopf() -> void:
	_zahl("TAG %d" % d.tag, 30, T.PAPER, Vector2(40, 34))
	# Überfall: Schwert und Stärke, Tage bis dahin als Felder, Schild und Wache
	var x := 200.0
	var sw := Icon.make("schwert", 60, T.RUST.lightened(0.15))
	sw.rand = Color("f3e9d2")
	sw.position = Vector2(x, 24)
	ebene.add_child(sw)
	_zahl(str(d.staerke()), 54, T.BLOOD.lightened(0.35), Vector2(x + 58, 14))
	var bis: int = d.tage_bis()
	for i in mini(bis, 6):
		var f := T.panel(T.PAPER_DIM, T.INK, 3, 6)
		f.position = Vector2(x + 150 + i * 30, 38); f.size = Vector2(24, 30)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ebene.add_child(f)
	if bis == 0:
		_zahl("HEUTE", 28, T.BLOOD.lightened(0.4), Vector2(x + 150, 34))
	var sx := x + 150 + maxf(bis * 30.0, 110.0 if bis == 0 else 0.0) + 24
	var reicht: bool = d.wache() >= d.staerke()
	var sch := Icon.make("schild", 52, T.SEASON_LIGHT[0] if reicht else T.STONE.lightened(0.2))
	sch.position = Vector2(sx, 26)
	ebene.add_child(sch)
	_zahl(str(d.wache()), 44, T.SEASON_LIGHT[0] if reicht else T.PAPER, Vector2(sx + 58, 22))
	_flaeche(Vector2(x - 6, 14), Vector2(sx + 130 - x, 84), "%s. Das Schwert ist die Stärke des Überfalls, die Felder die Tage bis dahin.\nDer Schild ist deine Wache. Fehlt etwas, gibt es je volle 3 Punkte eine Wunde, und sie nehmen %d Essen mit." % [d.ueberfall().name, int(d.dd.raub)])
	# Vorräte
	var vx := 760.0
	var brot := Icon.make("brot", 52, T.OCHRE)
	brot.position = Vector2(vx, 28)
	ebene.add_child(brot)
	var el := _zahl(str(d.essen), 48, T.PAPER, Vector2(vx + 60, 20))
	_zahl("/ %d" % d.portionen(), 28, T.SEASON_LIGHT[0] if d.essen >= d.portionen() else T.OCHRE, Vector2(vx + 70 + el.get_minimum_size().x, 42))
	_flaeche(Vector2(vx - 6, 16), Vector2(210, 80), "Essen / Portionen heute Abend. Jede fehlende Portion ist eine Wunde.")
	var ho := Icon.make("holz", 56, Color("a8743a"))
	ho.position = Vector2(vx + 230, 26)
	ebene.add_child(ho)
	_zahl(str(d.holz), 48, T.PAPER, Vector2(vx + 294, 20))
	_flaeche(Vector2(vx + 224, 16), Vector2(140, 80), "Holz. Jeder Einsatz am Bauplatz kostet 1.")
	# Dorf
	var px := 1190.0
	var reihe: Array = []
	for w in [0, 1, 2]:
		for p in d.typ.size():
			if d.wund[p] == w:
				reihe.append(w)
	for i in reihe.size():
		var w: int = reihe[i]
		var f := T.panel(T.PAPER if w == 0 else (T.BLOOD if w == 1 else Color("2a2420")), T.INK, 3, 6)
		f.position = Vector2(px, 38); f.size = Vector2(22, 30)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ebene.add_child(f)
		px += 26
		if i + 1 == d.noetig():
			var m := ColorRect.new()
			m.color = T.OCHRE
			m.position = Vector2(px + 1, 30); m.size = Vector2(5, 46)
			m.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ebene.add_child(m)
			px += 12
	_flaeche(Vector2(1184, 26), Vector2(px - 1184 + 6, 54), "Das Dorf: hell gesund, rot verwundet, dunkel tot.\nReichen die Gesunden nach einem Abend nicht bis zur Marke, ist das Dorf verloren.")
	var st := Icon.make("stapel", 38, T.PAPER)
	st.position = Vector2(1660, 34)
	ebene.add_child(st)
	_zahl(str(d.stapel.size()), 28, T.PAPER, Vector2(1706, 34))
	var at := Icon.make("stapel", 38, Color("6b6255"))
	at.position = Vector2(1770, 34)
	ebene.add_child(at)
	_zahl(str(d.ablage.size()), 28, T.PAPER_DIM, Vector2(1816, 34))
	_flaeche(Vector2(1650, 26), Vector2(230, 54), "Stapel und Ablage. Ist der Stapel leer, wird die Ablage neu gemischt.")

func _haeuser() -> void:
	var n: int = d.haeuser.size()
	var je := 6 if n > 5 else 5
	for i in n:
		var h: String = d.haeuser[i]
		var hd: Dictionary = d.haus(h)
		var zeile := i / je
		var in_zeile: int = mini(je, n - zeile * je)
		var x0 := (1920.0 - in_zeile * HW - (in_zeile - 1) * 26.0) / 2.0
		var c := Control.new()
		c.position = Vector2(x0 + (i % je) * (HW + 26.0), 130 + zeile * (HH + 22.0))
		c.size = Vector2(HW, HH)
		c.pivot_offset = c.size / 2
		ebene.add_child(c)
		hauskarten[h] = c
		var besetzt: bool = d.belegt.has(h)
		var fr := T.panel(T.PAPER, T.INK, 6, 14)
		fr.name = "Rahmen"
		fr.size = c.size
		c.add_child(fr)
		var pic := T.crop("res://art/%s.jpg" % hd.bild, Vector2(HW - 12, 140), 0.3)
		pic.position = Vector2(6, 6)
		if besetzt or hd.get("kein_platz", false):
			pic.modulate = Color(0.55, 0.52, 0.5)
		c.add_child(pic)
		var line := ColorRect.new()
		line.color = T.INK
		line.position = Vector2(6, 146); line.size = Vector2(HW - 12, 5)
		c.add_child(line)
		var nm := T.label(hd.name, 25, T.INK, 900)
		nm.position = Vector2(14, 154)
		c.add_child(nm)
		# Was der Platz tut: Punkt in der Farbe des Wertes, Pfeil, Zeichen
		var zl := HBoxContainer.new()
		zl.position = Vector2(14, 198)
		zl.add_theme_constant_override("separation", 6)
		c.add_child(zl)
		if hd.has("nutzt"):
			var punkt := T.panel(T.RUST if hd.nutzt == "kampf" else T.OLIVE, T.INK, 3, 14)
			punkt.custom_minimum_size = Vector2(28, 28)
			zl.add_child(punkt)
			zl.add_child(T.label("›", 28, T.INK, 900))
		if h == "bauplatz":
			var ziel: String = d.haus(d.projekt).name if d.projekt != "" else "—"
			zl.add_child(T.label(ziel, 20, T.INK, 900))
			if d.projekt != "":
				var fl := T.label("%d/%d" % [d.fortschritt, int(d.haus(d.projekt).kosten)], 26, T.INK, 900)
				fl.position = Vector2(HW - 76, 154); fl.size = Vector2(62, 32)
				fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				c.add_child(fl)
		else:
			if hd.get("zahl", "") != "":
				zl.add_child(T.label(hd.zahl, 28, T.INK, 900))
			if hd.get("gibt", "") != "":
				zl.add_child(Icon.make(hd.gibt, 34, {"brot": T.OCHRE, "holz": Color("a8743a"), "schild": T.STONE, "stapel": T.PAPER_DIM}[hd.gibt]))
		if besetzt:
			var kopf := PersonCard.head(d.mensch(d.belegt[h]).bild, 64)
			kopf.position = Vector2(HW - 76, 72)
			c.add_child(kopf)
		if h == "wachturm":
			var wk := HBoxContainer.new()
			wk.position = Vector2(10, 92)
			wk.add_theme_constant_override("separation", 2)
			c.add_child(wk)
			for e in d.wachen:
				wk.add_child(PersonCard.head(d.mensch(e.p).bild, 48, T.STONE))
		for k in c.get_children():
			if k is Control:
				k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tip(c, "%s. %s" % [hd.name, hd.text])
		if h == neues_haus:
			c.scale = Vector2(0.2, 0.2)
			c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	neues_haus = ""

func _hand() -> void:
	feld_feuer = T.panel(Color(0.1, 0.08, 0.06, 0.82), T.RUST, 5, 14)
	feld_feuer.position = Vector2(34, HAND_Y + 10); feld_feuer.size = Vector2(168, 296)
	feld_feuer.tooltip_text = "Feuer. Eine Karte, die du nicht setzt, darf hierher: Sie wird geheilt, ist am Abend geschützt und bleibt für morgen auf der Hand."
	ebene.add_child(feld_feuer)
	var fl := Icon.make("flamme", 96, T.RUST.lightened(0.1))
	fl.position = Vector2(36, 100)
	fl.modulate = Color(1, 1, 1, 0.75)
	feld_feuer.add_child(fl)
	var n: int = d.hand.size()
	var abstand: float = minf(22.0, (1280.0 - n * PersonCard.W) / maxf(1.0, n - 1))
	var hx := 260.0 + (1280.0 - n * PersonCard.W - (n - 1) * abstand) / 2.0
	for i in n:
		var p: int = d.hand[i]
		var m: Dictionary = d.mensch(p).duplicate()
		m["text"] = d.dd.faehig.get(d.typ[p], "")
		var k: Control = PersonCard.make(m, d.wund[p] == 1)
		k.pid = p
		k.home = Vector2(hx + i * (PersonCard.W + abstand), HAND_Y)
		k.position = k.home
		k.z_index = i
		if p != feuer and d.wund[p] == 0:
			if d.hedda:
				k.add_tag("×2")
			if d.bonus > 0:
				k.add_tag("+%d" % d.bonus)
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
	if d.tag == 1 and d.belegt.is_empty() and feuer < 0:
		var hl := T.label("Zieh einen Menschen auf ein Haus.", 24, T.PAPER, 800)
		hl.position = Vector2(0, 668); hl.size = Vector2(1920, 36)
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hl.label_settings.outline_size = 8
		hl.label_settings.outline_color = T.INK
		hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ebene.add_child(hl)

func _rechts() -> void:
	var dr := drohen()
	var leiste := HBoxContainer.new()
	leiste.position = Vector2(1590, 822)
	leiste.add_theme_constant_override("separation", 4)
	leiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebene.add_child(leiste)
	for i in mini(int(dr.kampf) + int(dr.hunger), 7):
		leiste.add_child(Icon.make("tropfen", 40, T.BLOOD))
	var ende := T.button("Tag beenden", 34, T.RUST)
	ende.name = "Ende"
	ende.position = Vector2(1570, 884); ende.size = Vector2(316, 86)
	var tip := "Am Abend isst das Dorf."
	if d.ueberfall_heute():
		tip = "Heute Abend kommt der Überfall. Danach isst das Dorf."
	if int(dr.hunger) > 0:
		tip += "\nEs fehlen %d Portionen." % int(dr.hunger)
	if int(dr.kampf) > 0:
		tip += "\nDer Überfall bringt %d %s." % [int(dr.kampf), "Wunde" if int(dr.kampf) == 1 else "Wunden"]
	ende.tooltip_text = tip
	ende.pressed.connect(_ende)
	ebene.add_child(ende)

# ---------- Ziehen ----------

func _wohin(pos: Vector2) -> String:
	for h in hauskarten:
		if Rect2(hauskarten[h].global_position, hauskarten[h].size).has_point(pos):
			return h
	if Rect2(feld_feuer.global_position, feld_feuer.size).grow(16).has_point(pos):
		return "feuer"
	return ""

func _rahmen(h: String, farbe: Color, breit: int) -> void:
	if hauskarten.has(h):
		hauskarten[h].get_node("Rahmen").add_theme_stylebox_override("panel", T.box(T.PAPER, farbe, breit, 14))

func _input(ev: InputEvent) -> void:
	if gesperrt or d == null:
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
				for h in d.haeuser:                  # zeigen, wohin diese Karte kann
					if d.vorschau(treffer.pid, h).ok:
						_rahmen(h, T.OCHRE, 7)
		elif not ev.pressed and zieht != null:
			_los(ev.position)
	elif ev is InputEventMouseMotion and zieht != null:
		zieht.global_position = ev.position - griff
		var w := _wohin(ev.position)
		if w != ueber:
			var alt := ebene.get_node_or_null("Vorschau")
			if alt != null:
				alt.free()
			ueber = w
			if w != "" and w != "feuer":
				var v: Dictionary = d.vorschau(zieht.pid, w)
				if v.ok and int(v.wert) > 0:
					var l := _zahl("+%d" % int(v.wert), 60, T.PAPER, hauskarten[w].position + Vector2(70, 30))
					l.name = "Vorschau"
					l.z_index = 40

func _los(pos: Vector2) -> void:
	var k := zieht
	zieht = null
	ueber = ""
	var p: int = k.pid
	var w := _wohin(pos)
	if w == "feuer":
		feuer = p
		sfx.play("klick")
		Probe.note("feuer", {"wer": d.mensch(p).name, "tag": d.tag})
		zeichne()
		return
	if p == feuer:
		feuer = -1
	if w == "" or not d.vorschau(p, w).ok:
		if w != "":
			sfx.play("nein")
		zeichne()
		return
	if w == "schule":
		gesperrt = true
		zeichne()
		schule_gefragt.emit(p)
		return
	setze(p, w, "")

func setze(p: int, w: String, wahl: String) -> void:
	var name_: String = d.mensch(p).name
	var was: Array = d.setze(p, w, wahl)
	Probe.note("zug", {"wer": name_, "haus": w, "tag": d.tag, "essen": d.essen, "holz": d.holz, "wache": d.wache(), "hand": d.hand.size(), "was": was})
	gesperrt = false
	for e in was:
		if e.art == "haus":
			neues_haus = e.was
	zeichne()
	var c: Control = hauskarten[w]
	var ort: Vector2 = c.position + Vector2(80, 20)
	var y := 0.0
	sfx.play("treffer", 1.0)
	c.scale = Vector2(1.08, 1.08)
	c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.18)
	for e in was:
		match e.art:
			"essen":
				T.floating(ebene, "+%d" % e.wert, Vector2(820, 96), T.OCHRE, 44, 40.0)
				sfx.play("essen", 1.0, 0.1)
			"holz":
				T.floating(ebene, "+%d" % e.wert, Vector2(1054, 96), Color("d39a55"), 44, 40.0)
			"bau", "wache":
				T.floating(ebene, "+%d" % e.wert, ort + Vector2(0, y), T.PAPER, 54)
				y += 40.0
			"haus":
				sfx.play("erledigt", 1.0, 0.15)
				T.flash(self, T.OCHRE, 0.25)
				if hauskarten.has(e.was):
					T.burst(ebene, hauskarten[e.was].position + Vector2(HW / 2, 100), T.OCHRE, 18)
			"zieh":
				sfx.play("karte", 1.2, 0.12)
				neu_gezogen = false
			"heilung", "beruf":
				sfx.play("erledigt", 1.2, 0.1)

func _ende() -> void:
	if gesperrt:
		return
	gesperrt = true
	sfx.play("abend")
	tag_ende.emit(feuer)
