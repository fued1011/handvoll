extends RefCounted
## Alles, was über dem Tisch gefragt oder gezeigt wird: Gründung, Entscheidungen am Abend, der Abend selbst, Halt, Ergebnis.

const T = preload("res://ui/theme.gd")
const Overlay = preload("res://ui/overlay.gd")
const PersonCard = preload("res://ui/person_card.gd")

var main: Control

func _auf(titel: String, unter: String, farbe: Color = T.OCHRE) -> Control:
	var o: Control = Overlay.open(main, titel, unter, farbe)
	main.offen = o
	return o

func _warte(o: Control) -> int:
	var i: int = await o.picked
	main.offen = null
	main.sfx.play("klick")
	return i

# Eine Karte mit Überschrift und Text, für Wahlen ohne Mensch.
func _tafel(titel: String, text: String, farbe: Color, chips: Array = []) -> Control:
	var c := Control.new()
	c.size = Vector2(340, 300)
	var p := T.panel(T.PAPER, T.INK, 6, 14)
	p.size = c.size
	c.add_child(p)
	var band := ColorRect.new()
	band.color = farbe
	band.position = Vector2(6, 6); band.size = Vector2(328, 62)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(band)
	var l := T.label(titel, 30, T.INK, 900)
	l.position = Vector2(6, 6); l.size = Vector2(328, 62)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.add_child(l)
	var t := T.text(text, 21, T.INK, 600, Vector2(22, 84), Vector2(296, 150))
	c.add_child(t)
	var x := 22.0
	for ch in chips:
		var chip := T.panel(T.ZIEL[ch[0]], T.INK, 3, 6)
		chip.position = Vector2(x, 240); chip.size = Vector2(140, 42)
		c.add_child(chip)
		var cl := T.label("%s %d" % [{"G": "Gefahr", "A": "Essen", "B": "Arbeit", "Z": "Chance"}[ch[0]], ch[1]], 21, T.INK, 900)
		cl.size = chip.size
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		chip.add_child(cl)
		x += 150
	return c

func _hat_bild(b: String) -> bool:
	return T.has_portrait(main.inh.menschen[b].bild)

func gruendung(mit_hof: bool = true, texte: Dictionary = {}) -> Dictionary:
	var hoefe := ["speicher", "brunnen", "scheune"]
	var o: Control
	var wahl := {"hof": "speicher"}
	if mit_hof:
		o = _auf("Wo gründet ihr?", "Der Hof bleibt das ganze Jahr.")
		for i in hoefe.size():
			var h: Dictionary = main.inh.haeuser[hoefe[i]]
			o.add_card(_tafel(h.name, h.text, T.PAPER_DIM), i)
		wahl["hof"] = hoefe[await _warte(o)]
	for runde in [1, 2]:
		var kand: Array = []
		for b in main.inh.menschen:
			if int(main.inh.menschen[b].get("wahl", 0)) == runde and _hat_bild(b):
				kand.append(b)
		o = _auf("Wer führt euch an?" if runde == 1 else "Und wer kommt noch mit?", "Rot ist Kampf, grün ist Arbeit.")
		for i in kand.size():
			var m: Dictionary = main.inh.menschen[kand[i]].duplicate()
			if texte.has(kand[i]):
				m["text"] = texte[kand[i]]
			o.add_card(PersonCard.make(m), i)
		wahl["p%d" % runde] = kand[await _warte(o)]
	return wahl

func frage(kennung: String) -> Variant:
	if kennung == "saat":
		var o := _auf("Die Saat ist im Boden", "Was macht ihr mit dem Rest?")
		o.add_card(_tafel("Saat behalten", "An Tag 7 gibt sie einmal 2 Arbeit, ohne eine Handlung zu kosten.", T.ZIEL["B"]), 0)
		o.add_card(_tafel("Gegen Essen tauschen", "Sofort 3 Essen.", T.ZIEL["A"]), 1)
		return (await _warte(o)) == 0
	var o2 := _auf("Der Händler dankt euch", "Sein Lager ist sicher. Heute Abend wird gegessen: %d Portionen, ihr habt %d Essen." % [main.lauf.portionen(), main.d.essen])
	o2.add_card(_tafel("Vorräte", "3 Essen, noch vor der Mahlzeit.", T.ZIEL["A"]), 0)
	o2.add_card(_tafel("Salbe", "Heilt heute Abend eine Wunde, noch vor der Mahlzeit. Ist niemand verwundet, gibt er Vorräte.", T.PAPER_DIM), 1)
	return "essen" if (await _warte(o2)) == 0 else "heilung"

func _kopf(p: int, wund: int) -> Control:
	var h := PersonCard.head(main.lauf.mensch(p).bild, 64, T.INK if wund == 0 else T.BLOOD)
	if wund == 2:
		h.modulate = Color(0.35, 0.3, 0.3)
	elif wund == 1:
		h.modulate = Color(1.0, 0.62, 0.55)
	return h

func abend_zeigen(was: Array, _vorher: Array) -> void:
	var lauf: RefCounted = main.lauf
	var o := _auf("Abend", "Tag %d geht zu Ende." % lauf.tag, T.OCHRE)
	var still := true
	var treffer := 0
	for bleibt in [[lauf.feuer, "am Feuer"], [lauf.gehalten, "in der Scheune"]]:
		if bleibt[0] >= 0:
			o.add_line("%s bleibt %s." % [lauf.mensch(bleibt[0]).name, bleibt[1]], T.PAPER_DIM, 22)
	var i := 0
	while i < was.size():                             # in der Reihenfolge, in der es geschah
		var e: Dictionary = was[i]
		i += 1
		still = false
		match e.art:
			"heilung":
				var wo: String = {"feuer": "erholt sich am Feuer", "scheune": "erholt sich in der Scheune", "brunnen": "wird am Brunnen versorgt", "haendler": "bekommt die Salbe des Händlers"}[e.durch]
				o.add_line("%s %s." % [lauf.mensch(e.wer).name, wo], T.SEASON_LIGHT[0], 26)
			"gewinn":
				var dd: Dictionary = lauf.inhalt.dinge[e.was]
				if dd.text != "":
					o.add_line("Neu: %s. %s" % [dd.name, dd.text], T.OCHRE, 24)
			"haus":
				o.add_line("Neues Haus: %s." % lauf.inhalt.haeuser[e.was].name, T.OCHRE, 28)
			"essen":
				o.add_line("%s%d Essen%s" % ["+" if e.delta > 0 else "−", absi(e.delta), (" · " + e.grund) if e.grund != "" else ""], T.OCHRE if e.delta > 0 else T.RUST.lightened(0.3), 26)
			"abgefangen":
				o.add_line("%s fängt eine Wunde ab." % lauf.mensch(e.wer).name, T.SEASON_LIGHT[0], 26)
			"wunde":
				var namen: Array = [lauf.mensch(e.wer).name + (" (stirbt)" if e.tot else "")]
				while i < was.size() and was[i].art == "wunde" and was[i].grund == e.grund:
					namen.append(lauf.mensch(was[i].wer).name + (" (stirbt)" if was[i].tot else ""))
					i += 1
				treffer += namen.size()
				o.add_line("%s: %s." % ["Hunger trifft" if e.grund == "hunger" else "Die Gefahr trifft", ", ".join(namen)], T.RUST.lightened(0.3), 26)
			"mahlzeit":
				o.add_line("Mahlzeit: %d Portionen%s." % [e.brauchte, "" if e.fehlte == 0 else ", %d fehlen" % e.fehlte], T.PAPER if e.fehlte == 0 else T.RUST.lightened(0.3), 26)
	if still:
		o.add_line("Ein ruhiger Abend.", T.PAPER, 28)
	var koepfe: Array = []
	for p in lauf.typ.size():
		koepfe.append(_kopf(p, lauf.wund[p]))
	o.add_row(koepfe, 80.0)
	o.add_line("%d von %d gesund. Das Dorf braucht %d." % [lauf.gesund(), lauf.typ.size(), lauf.noetig()], T.PAPER if not lauf.verloren else T.BLOOD.lightened(0.4), 24)
	if treffer > 0:
		main.sfx.play("wunde")
		T.flash(o, T.BLOOD, 0.3)
	o.add_button("Weiter", 0)
	await _warte(o)

func halt() -> void:
	var lauf: RefCounted = main.lauf
	# Zuzug
	var b: String = lauf.klopft_an(lauf.inhalt.menschen.keys().filter(func(x): return _hat_bild(x)))
	var nr0 := int(lauf.kap.halt.weg_fuer)
	var t0: Dictionary = lauf.kap.tage[nr0 - 1]
	if b != "":
		var m: Dictionary = lauf.inhalt.menschen[b]
		var wege := " Morgen: %s oder %s." % [t0.name, t0.weg.name] if t0.has("weg") else ""
		var o := _auf("Jemand klopft an", "%s will bleiben. Dann sind es %d Portionen an der Mahlzeit morgen Abend. Ihr habt %d Essen.%s" % [m.name, lauf.portionen() + 1, lauf.essen, wege])
		o.add_card(PersonCard.make(m), 0)
		o.add_button("Aufnehmen", 0, T.OLIVE)
		o.add_button("Weiterziehen lassen", 1, Color("3a3028"))
		var a: int = await _warte(o)
		if a == 0:
			lauf.zuzug(b)
		main.Probe.note("halt", {"zuzug": m.name, "aufgenommen": a == 0}, lauf)
	# Weg
	var nr := int(lauf.kap.halt.weg_fuer)
	var t: Dictionary = lauf.kap.tage[nr - 1]
	if t.has("weg"):
		var o2 := _auf("Wohin morgen?", "")
		var c0: Array = []
		for z in t.ziele:
			c0.append([z, int(t.ziele[z].wert)])
		var c1: Array = []
		for z in t.weg.ziele:
			c1.append([z, int(t.weg.ziele[z].wert)])
		o2.add_card(_tafel(t.name, t.weg.kurz0, T.PAPER_DIM, c0), 0)
		o2.add_card(_tafel(t.weg.name, t.weg.kurz, T.PAPER_DIM, c1), 1)
		lauf.weg = await _warte(o2)
		main.Probe.note("halt", {"weg": lauf.weg}, lauf)

func ergebnis(geschafft: bool) -> bool:
	var lauf: RefCounted = main.lauf
	var o: Control
	if geschafft:
		o = _auf("Der Frühling ist geschafft", "Acht Tage am Fluss liegen hinter euch.", T.SEASON_LIGHT[0])
		o.add_line("Der Hauptmann ist vertrieben." if lauf.hat.has("hauptmann") else "Der Hauptmann hat euch getroffen, aber ihr steht noch.", T.PAPER, 28)
		var dinge: Array = []
		for h in lauf.haeuser:
			dinge.append(lauf.inhalt.haeuser[h].name)
		for k in ["saat", "karren", "rad", "faehrfrau"]:
			if lauf.hat.has(k):
				dinge.append(lauf.inhalt.dinge[k].name)
		o.add_line("Ihr nehmt mit: %s." % ", ".join(dinge), T.OCHRE, 24)
		o.add_line("%d Essen im Vorrat." % lauf.essen, T.OCHRE, 24)
	else:
		o = _auf("Das Dorf ist verloren", "Tag %d. Zu wenige sind noch auf den Beinen." % lauf.tag, T.BLOOD.lightened(0.3))
		o.add_line("Nur %d von %d sind gesund. Es hätte %d gebraucht." % [lauf.gesund(), lauf.typ.size(), lauf.noetig()], T.PAPER, 28)
	var koepfe: Array = []
	for p in lauf.typ.size():
		koepfe.append(_kopf(p, lauf.wund[p]))
	o.add_row(koepfe, 80.0)
	if geschafft:
		o.add_line("Sommer, Herbst und Winter folgen in der nächsten Fassung.", T.PAPER_DIM, 22)
	o.add_button("Noch ein Dorf", 0)
	o.add_button("Zum Titel", 1, Color("3a3028"))
	return (await _warte(o)) == 0


# ---------- Versuch "Begegnung in Runden" ----------

func lohn(b: RefCounted) -> Dictionary:
	var angebot: Array = b.lohn_angebot()
	var o := _auf("Beute", "", T.OCHRE)
	for i in angebot.size():
		var l: Dictionary = angebot[i]
		if l.art == "mensch":
			var m: Dictionary = main.inh.menschen[l.wer].duplicate()
			m["text"] = b.bg.faehig.get(l.wer, "")
			o.add_card(PersonCard.make(m), i)
		else:
			var ld: Dictionary = b.bg.lohn[l.was]
			o.add_card(_tafel(ld.name, ld.text, T.OCHRE), i)
	return angebot[await _warte(o)]

func _kopf_b(b: RefCounted, p: int) -> Control:
	var h := PersonCard.head(b.mensch(p).bild, 64, T.INK if b.wund[p] == 0 else T.BLOOD)
	if b.wund[p] == 2:
		h.modulate = Color(0.35, 0.3, 0.3)
	elif b.wund[p] == 1:
		h.modulate = Color(1.0, 0.62, 0.55)
	return h

func rast(b: RefCounted, was: Array) -> void:
	var o := _auf("Rast", "", T.OCHRE)
	for e in was:
		if e.art == "mahlzeit":
			o.add_line("%d Portionen gegessen." % e.brauchte if e.fehlte == 0 else "%d Portionen fehlen." % e.fehlte, T.PAPER if e.fehlte == 0 else T.RUST.lightened(0.3), 28)
		elif e.art == "heilung":
			o.add_line("%s erholt sich." % b.mensch(e.wer).name, T.SEASON_LIGHT[0], 26)
		elif e.art == "wunde":
			o.add_line("%s hungert%s." % [b.mensch(e.wer).name, " und stirbt" if e.tot else ""], T.RUST.lightened(0.3), 26)
	var koepfe: Array = []
	for p in b.typ.size():
		koepfe.append(_kopf_b(b, p))
	o.add_row(koepfe, 80.0)
	o.add_button("Weiter", 0)
	await _warte(o)

func kampf_ergebnis(b: RefCounted, geschafft: bool) -> bool:
	var o := _auf("Geschafft" if geschafft else "Das Dorf ist verloren", "", T.SEASON_LIGHT[0] if geschafft else T.BLOOD.lightened(0.3))
	var koepfe: Array = []
	for p in b.typ.size():
		koepfe.append(_kopf_b(b, p))
	o.add_row(koepfe, 80.0)
	o.add_line("%d von %d gesund · %d Essen" % [b.gesund(), b.typ.size(), b.essen], T.PAPER, 26)
	o.add_button("Noch einmal", 0)
	o.add_button("Zum Titel", 1, Color("3a3028"))
	return (await _warte(o)) == 0


# ---------- Versuch "Das Dorf ist die Maschine" ----------

func projekt(d: RefCounted) -> String:
	var o := _auf("Was baut ihr?", "", T.OCHRE)
	for i in d.angebot.size():
		var hd: Dictionary = d.haus(d.angebot[i])
		o.add_card(_tafel(hd.name, hd.text, T.OCHRE), i)
	return d.angebot[await _warte(o)]

func schule(d: RefCounted, angebot: Array) -> String:
	var o := _auf("Schule", "", T.OCHRE)
	for i in angebot.size():
		var m: Dictionary = main.inh.menschen[angebot[i]].duplicate()
		m["text"] = d.dd.faehig.get(angebot[i], "")
		o.add_card(PersonCard.make(m), i)
	return angebot[await _warte(o)]

func _koepfe_d(d: RefCounted) -> Array:
	var r: Array = []
	for p in d.typ.size():
		var h := PersonCard.head(d.mensch(p).bild, 64, T.INK if d.wund[p] == 0 else T.BLOOD)
		if d.wund[p] == 2:
			h.modulate = Color(0.35, 0.3, 0.3)
		elif d.wund[p] == 1:
			h.modulate = Color(1.0, 0.62, 0.55)
		r.append(h)
	return r

func ueberfall(d: RefCounted, was: Array) -> void:
	var e0: Dictionary = was.filter(func(e): return e.art == "ueberfall")[0]
	var gehalten: bool = e0.wache >= e0.staerke
	var o := _auf(e0.name, "", T.SEASON_LIGHT[0] if gehalten else T.BLOOD.lightened(0.3))
	o.add_line("%d gegen %d" % [e0.wache, e0.staerke], T.PAPER, 44)
	var namen: Array = []
	for e in was:
		if e.art == "wunde" and e.grund == "ueberfall":
			namen.append(d.mensch(e.wer).name + (" †" if e.tot else ""))
		elif e.art == "raub" and e.wert > 0:
			o.add_line("−%d Essen" % e.wert, T.RUST.lightened(0.3), 28)
	if not namen.is_empty():
		o.add_line(", ".join(namen), T.RUST.lightened(0.3), 28)
		main.sfx.play("wunde")
		T.flash(o, T.BLOOD, 0.3)
	o.add_row(_koepfe_d(d), 80.0)
	o.add_button("Weiter", 0)
	await _warte(o)

func beute_d(d: RefCounted) -> Dictionary:
	var angebot: Array = d.beute_angebot()
	var o := _auf("Beute", "", T.OCHRE)
	for i in angebot.size():
		var l: Dictionary = angebot[i]
		if l.art == "mensch":
			var m: Dictionary = main.inh.menschen[l.wer].duplicate()
			m["text"] = d.dd.faehig.get(l.wer, "")
			o.add_card(PersonCard.make(m), i)
		else:
			var bd: Dictionary = d.dd.beute[l.art]
			o.add_card(_tafel(bd.name, bd.text, T.OCHRE), i)
	return angebot[await _warte(o)]

func dorf_ergebnis(d: RefCounted) -> bool:
	var o := _auf("Das Dorf steht" if d.gewonnen else "Das Dorf ist verloren", "", T.SEASON_LIGHT[0] if d.gewonnen else T.BLOOD.lightened(0.3))
	o.add_row(_koepfe_d(d), 80.0)
	o.add_line("Tag %d · %d Häuser" % [d.tag, d.haeuser.size()], T.PAPER, 26)
	o.add_button("Noch einmal", 0)
	o.add_button("Zum Titel", 1, Color("3a3028"))
	return (await _warte(o)) == 0
