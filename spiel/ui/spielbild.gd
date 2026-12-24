class_name Spielbild
extends Node2D
## Das laufende Spiel: links der Wagen, rechts wer etwas will. Alles geht mit Ziehen.
signal zahltag_gezahlt
signal pleite
signal gesichert
signal passagiere_da
const X0 := 262.0                      # ab hier die rechte Seite
const PERSON := Rect2(262, 30, 110, 146)
const ZETTEL := Rect2(362, 40, 114, 132)
const PLAN := Rect2(262, 4, 136, 168)
const STAND_Y := 178.0
const UNTEN := 239.0
var l: Laden
var ton: Ton
var szene: Szene
var bild := Wagenbild.new()
var hinweis := Hinweis.new()
var hoechst := 0.05                      # ein Ruckler soll keine Zeit verschlucken
var aktiv := false
var pause := false
var schnell := false
var modus := "leute"                   # leute, plan, zahltag
var wer := 0
var hand := {}                         # {art, d, von, id, alt, seit}
var knopf_weiter := Button.new()
var knopf_zurueck := Button.new()
var gold_gezeigt := -1.0
var _maus := Vector2.ZERO
var _t := 0.0
var _hinten := Node2D.new()
var _vorn := Node2D.new()
var _handbild := Node2D.new()
var _texte: Array = []                 # [Text, Ort, Alter, Farbe]
var _auftritt := 0.0                   # Person kommt herein
var _antwort := ""                     # letzter Satz der Person
var _antwort_t := 0.0
var _schuettel := 0.0
var _drueber := ""
var _seit := 0.0
var _ruhe := 0.0                       # so lange hat niemand etwas getan
var _gesehen := {}
var _abgang: Array = []                # Person geht: [wer, Alter]
var _kassen: Array = []                # laufende Verkäufe: {r: Rechnung, i, t, gold}
var _muenzen: Array = []               # fliegende Münzen: [von, Alter, Wert]
var _schild := 0.0                     # Ortsname groß im Bild
var _feuer := 0.0                      # Andrang zuckt bei jedem Verkauf

func _ready() -> void:
	for n: Node in [_hinten, bild, _vorn, _handbild, hinweis]:
		add_child(n)
	_vorn.z_index = 4
	_handbild.z_index = 6
	hinweis.z_index = 8
	hinweis.visible = false
	_vorn.draw.connect(_male_seite)
	_handbild.draw.connect(_male_hand)
	knopf_weiter = Stil.knopf("Weiterziehen", true)
	knopf_weiter.custom_minimum_size = Vector2(92, 25)
	knopf_weiter.position = Vector2(166, UNTEN)
	knopf_weiter.pressed.connect(_weiter)
	knopf_zurueck = Stil.knopf("Zurück", false)
	knopf_zurueck.custom_minimum_size = Vector2(50, 25)
	knopf_zurueck.position = Vector2(112, UNTEN)
	knopf_zurueck.pressed.connect(func() -> void:
		ton.spiel("klick")
		modus = "leute"
		pause = false
		_naechste_person())
	for b: Button in [knopf_weiter, knopf_zurueck]:
		b.z_index = 5
		add_child(b)

func beginne(laden: Laden) -> void:
	l = laden
	aktiv = true
	visible = true
	hand = {}
	gold_gezeigt = l.gold
	_texte.clear()
	_stelle_wagen()
	szene.gegend = l.ort.get("gegend", "wiese")
	szene.stadt(l.ort.get("bau", "haus"))
	szene.zeit = 0.0
	szene.tempo = 0.0
	if l.phase == "fahrt":
		modus = "plan"
		bild.faehrt = true
		szene.tempo = -70.0
		szene.zieht_ab = true
	else:
		_im_ort()
		if not l.passagiere.is_empty():
			passagiere_da.emit()

func schliesse() -> void:
	aktiv = false
	visible = false
	hinweis.weg()

func _stelle_wagen() -> void:
	bild.richte(l.raster, 32.0, 200.0)
	szene.strasse = 220.0

func _im_ort() -> void:
	bild.faehrt = false
	create_tween().tween_property(szene, "tempo", 0.0, 1.2)
	modus = "leute"
	pause = false
	wer = 0
	ton.musik("musik_packen")
	_naechste_person()

func _naechste_person() -> void:
	_auftritt = 0.0
	_antwort = ""
	for i in l.leute.size():
		if not l.leute[i].weg:
			wer = i
			return
	if l.phase == "ort":
		if l.halt >= Laden.HALTE:
			modus = "zahltag"
		elif modus != "plan" and _kassen.is_empty() and _muenzen.is_empty():      # sonst erst, wenn das Geld in der Kasse ist
			_plane()

func _plane() -> void:
	modus = "plan"
	pause = true
	if l.wahl < 0 or l.wahl >= l.ziele.size():
		l.waehle(0)
	Probe.notiere("plan", {"gold": l.gold, "halt": l.halt, "region": l.region})

func person() -> Dictionary:
	return l.leute[wer] if modus == "leute" and wer < l.leute.size() and not l.leute[wer].weg else {}

func _feierabend() -> bool:
	return l.phase == "ort" and l.uhr <= 0.0

func _weiter() -> void:
	ton.spiel("klick")
	_ruhe = 0.0
	if modus == "zahltag":
		if l.zahle():
			ton.spiel("medaille")
			zahltag_gezahlt.emit()
		else:
			pleite.emit()
		return
	if l.phase != "ort":
		return
	if modus == "leute":
		if l.halt >= Laden.HALTE:
			modus = "zahltag"
			pause = true
			_auftritt = 0.0
			return
		_plane()
		return
	fahr_los()

func fahr_los() -> void:
	_lege_zurueck()
	Probe.notiere("abfahrt", {"ziel": l.ziele[l.wahl].name, "gold": l.gold, "bestellt": l.ziele[l.wahl].leute.map(func(q: Dictionary) -> Array: return [q.art, q.n, q.preis]), "wagen": l.raster.dinge.values().map(func(t: Dictionary) -> Array: return [t.art, t.x, t.y, t.d])})
	l.fahr_los()
	pause = false
	schnell = false
	bild.faehrt = true
	szene.zieht_ab = true
	create_tween().tween_property(szene, "tempo", -70.0, 1.6)
	szene.zeit_ziel = 0.5
	ton.spiel("pfiff")
	ton.musik("musik_fahrt")
	gesichert.emit()

# --- Zeit ------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not aktiv or l == null:
		return
	_t += dt
	_ruhe += dt
	_auftritt = minf(1.0, _auftritt + dt * 2.6)
	_antwort_t -= dt
	_schuettel = move_toward(_schuettel, 0, dt * 3.0)
	for q: Array in _abgang:
		q[1] += dt * 2.4
	_abgang = _abgang.filter(func(q: Array) -> bool: return q[1] < 1.0)
	for q: Array in _texte:
		q[2] += dt
	_texte = _texte.filter(func(q: Array) -> bool: return q[2] < 1.7)
	_kassiere(dt)
	var soll := float(l.gold)      # was noch in der Luft ist, liegt noch nicht in der Kasse
	for k: Dictionary in _kassen:
		soll -= k.gold
	for m: Array in _muenzen:
		soll -= m[2]
	gold_gezeigt = lerpf(gold_gezeigt, soll, 1.0 - exp(-dt * 14.0)) if absf(gold_gezeigt - soll) > 0.6 else soll
	_schild = maxf(0.0, _schild - dt)
	_feuer = maxf(0.0, _feuer - dt * 3.0)
	if not steht():
		var mal := 2.5 if schnell and l.phase == "fahrt" else 1.0
		for z: Dictionary in l.schritt(minf(dt, hoechst) * mal):
			_ereignis(z)
	if modus == "leute" and l.phase == "ort" and l.passagiere.is_empty() and _kassen.is_empty() and _muenzen.is_empty() and not l.leute.is_empty() and l.leute.all(func(q: Dictionary) -> bool: return q.weg):
		_naechste_person()
	if _feierabend() and modus == "leute" and _kassen.is_empty() and _muenzen.is_empty():
		if l.halt >= Laden.HALTE:
			modus = "zahltag"
			_auftritt = 0.0
		else:
			_plane()
	if hand.get("von", "") == "wagen" and not l.raster.dinge.has(hand.id):
		hand = {}
	bild.verdeckt = hand.id if hand.get("von", "") == "wagen" else 0
	bild.gitter = move_toward(bild.gitter, 1.0 if not hand.is_empty() else 0.0, dt * 6.0)
	bild.leucht = _wer_nimmt()
	_knoepfe()
	_suche_hinweis(dt)
	_hinten.queue_redraw()
	_vorn.queue_redraw()
	_handbild.queue_redraw()

func steht() -> bool:
	return pause or _feierabend() or modus == "zahltag" or not l.passagiere.is_empty()

## Ein Verkauf läuft ab: erst der Grundpreis, dann legt jeder etwas drauf, dann fliegen die Münzen.
func _kassiere(dt: float) -> void:
	for k: Dictionary in _kassen:
		k.t += dt
		if k.i < k.r.size() - 1 and k.t > 0.15:
			k.t = 0.0
			k.i += 1
			var z: Dictionary = k.r[k.i]
			ton.spiel("tick", -2, 1.0 + 0.16 * k.i)
			if z.id != 0 and l.raster.dinge.has(z.id):
				bild.pop(z.id, 0.8)
				_sage_text(z.text, bild.position + bild.mitte(z.id) - Vector2(0, 8), Stil.GOLD)
		elif k.i >= k.r.size() - 1 and k.t > 0.26:
			k["aus"] = true
			var n := clampi(1 + int(k.gold / 12.0), 1, 14)
			for i in n:
				_muenzen.append([k.ort + Vector2(randf_range(-9, 9), randf_range(-7, 7)), -0.028 * i, float(k.gold) / n, randf_range(-20, 20)])
			if k.gold >= 60:
				bild.beben(2.0 + minf(4.0, k.gold / 100.0))
				ton.spiel("medaille", -9)
	_kassen = _kassen.filter(func(k: Dictionary) -> bool: return not k.has("aus"))
	for m: Array in _muenzen:
		var vor: float = m[1]
		m[1] += dt * 2.3
		if vor < 1.0 and m[1] >= 1.0:
			ton.spiel("muenze", -13, 1.0 + 0.035 * mini(12, _muenzen.size()))
	_muenzen = _muenzen.filter(func(m: Array) -> bool: return m[1] < 1.0)

func _knoepfe() -> void:
	knopf_weiter.visible = l.phase == "ort" and (modus != "leute" or not l.lehre)
	if modus == "zahltag":
		var reicht := l.gold >= l.schuld()
		knopf_weiter.text = "Zahlen" if reicht or _noch_wert() + l.gold >= l.schuld() else "Aufgeben"
		knopf_weiter.disabled = not reicht and knopf_weiter.text == "Zahlen"
	else:
		knopf_weiter.text = "Losfahren" if modus == "plan" else "Weiterziehen"
		knopf_weiter.disabled = false
	knopf_zurueck.visible = l.phase == "ort" and modus == "plan" and not _feierabend() and l.leute.any(func(q: Dictionary) -> bool: return not q.weg)

func _noch_wert() -> int:
	var s := 0
	for id: int in l.raster.dinge:
		s += maxi(0, l.rueckgabe(id))
	return s

func _ereignis(z: Dictionary) -> void:
	match z.t:
		"fertig":
			for id: int in z.neu:
				bild.setze_ort(id, bild.feld_ecke(id))
				bild.pop(id)
			var m := bild.mitte(z.neu[0])
			var g: String = l.raster.dinge[z.geraet].art
			if g == "kessel":
				bild.koerner.dampf(m, 20, 12)
				ton.spiel("zisch", -8)
			else:
				bild.koerner.funken(m, 26 if g == "ofen" else 18, 70)
				ton.spiel("stahl" if g == "werkbank" else "glut", -6)
			bild.koerner.glitzer(m, 14)
			Probe.notiere("fertig", {"art": z.art})
		"tier":
			if l.raster.dinge.has(z.id):
				bild.pop(z.id, 0.8)
				if z.text != "":
					_sage_text(z.text, bild.position + bild.mitte(z.id) - Vector2(0, 8), Stil.GOLD)
		"los":
			ton.spiel("tick", -10)
		"voll":
			_sage_text("Kein Platz", bild.position + bild.kammer_rechteck(z.geraet).get_center(), Stil.ROT)
			ton.spiel("nein", -8)
		"neu":
			bild.setze_ort(z.id, bild.feld_ecke(z.id))
			bild.pop(z.id)
			ton.spiel("pilz", -12)
		"griff":
			ton.spiel("greifer", -12)
		"begegnung":
			modus = "leute"
			schnell = false
			wer = 0
			_auftritt = 0.0
			ton.spiel("raeuber" if l.leute[0].typ == "raub" else "halt")
			Probe.notiere("begegnung", {"typ": l.leute[0].typ})
		"zoll":
			_sage_text("-%d" % z.gold, Vector2(430, 40), Stil.ROT)
			ton.spiel("raeuber")
		"gefressen":
			bild.beben(4)
			_sage_text("Weg", bild.position + Vector2(z.x, z.y) * Ware.Z, Stil.ROT)
			ton.spiel("bah")
		"erfroren":
			_sage_text("Zu kalt", bild.position + bild.mitte(z.id), Color("8fc4ff"))
			ton.spiel("geplatzt")
		"abgeholt":
			_sage_text("+%d" % z.gold if z.gold > 0 else "Wertlos", bild.position + Vector2(z.x + 1, z.y + 1) * Ware.Z, Stil.GOLD if z.gold > 0 else Stil.ROT)
			ton.spiel("muenze")
		"geschluepft":
			bild.pop(z.id, 1.0)
			bild.beben(5)
			bild.koerner.funken(bild.mitte(z.id), 40, 90)
			_sage_text("Geschlüpft!", bild.position + bild.mitte(z.id) - Vector2(0, 16), Stil.GOLD)
			ton.spiel("medaille")
		"angekommen":
			_lege_zurueck()
			szene.gegend = l.ort.gegend
			szene.stadt(l.ort.bau, true)
			szene.zeit = 0.75
			szene.zeit_ziel = 0.0
			ton.spiel("halt")
			_schild = 3.2
			_im_ort()
			if l.kraeht > 0.0:
				for t: Dictionary in l.raster.tiere("ankunft"):
					bild.pop(t.id, 0.9)
			gesichert.emit()
			passagiere_da.emit()

func _sage_text(t: String, p: Vector2, f: Color) -> void:
	_texte.append([t, p, 0.0, f])

func _sage(t: String) -> void:
	_antwort = t
	_antwort_t = 2.6

# --- Hand ------------------------------------------------------------------------------

func _wer_nimmt() -> Dictionary:
	var aus := {}
	var tier: String = hand.art if not hand.is_empty() and Raster.ist_tier(hand.art) else ""
	if hand.is_empty() and _drin():
		var i := l.raster.bei(Vector2i(((_maus - bild.position) / Ware.Z).floor()))
		if i != 0 and Raster.ist_tier(l.raster.dinge[i].art):
			tier = l.raster.dinge[i].art
	if tier != "":      # Worauf wirkt dieses Tier?
		var w: Array = Raster.art(tier).wirkt
		for t: Dictionary in l.raster.dinge.values():
			if t.has("arbeit") and Raster.art(t.art).has("kammer") and (w[0] in ["nah", "doppelt"] or (w[0] == "guete" and w[1] == t.art) or (w[0] == "feuer" and t.art == "ofen")):
				aus[t.id] = Stil.GOLD
		return aus
	if hand.is_empty() or Raster.ist_geraet(hand.art):
		return aus
	for t: Dictionary in l.raster.dinge.values():
		if t.has("arbeit") and Raster.art(t.art).has("kammer") and l.raster.braucht(t.id, hand.art):
			aus[t.id] = Stil.GOLD
	return aus

func _drin() -> bool:
	return Rect2(bild.position - Vector2(8, 8), bild.masse() + Vector2(16, 16)).has_point(_maus)

## Wohin fällt das, was in der Hand ist? Sucht um die Maus herum die nächste passende Stelle.
func _ziel() -> Array:
	if hand.is_empty() or not _drin():
		return []
	var a: String = hand.art
	var d: int = hand.d
	var ohne: Array = []
	if hand.von == "wagen":
		ohne = [hand.id] + (l.raster.inhalt(hand.id) if l.raster.dinge[hand.id].has("arbeit") else [])
	var p: Vector2 = (_maus - bild.position + hand.get("griff", Vector2.ZERO) - Ware.groesse(a, d) / 2.0) / Ware.Z
	var kammer := l.raster.kammer_bei(Vector2i(((_maus - bild.position) / Ware.Z).floor()))
	if kammer == hand.get("id", -1):
		kammer = 0
	var best: Array = []
	var weit := 2.3 if kammer == 0 else 9.0
	for e: int in ([d, (d + 1) % 4] if kammer != 0 and Raster.dreht(a) and not Raster.ist_geraet(a) else [d]):
		var g := Raster.mass(a, e)
		var q: Vector2 = (_maus - bild.position + hand.get("griff", Vector2.ZERO) - Ware.groesse(a, e) / 2.0) / Ware.Z
		for y in range(maxi(0, floori(q.y - weit)), mini(l.raster.h - g.y, ceili(q.y + weit)) + 1):
			for x in range(maxi(0, floori(q.x - weit)), mini(l.raster.b - g.x, ceili(q.x + weit)) + 1):
				var ab := Vector2(x, y).distance_to(q) + (0.0 if e == d else 1.5)
				if ab < weit and l.raster.passt(a, x, y, e, ohne):
					if kammer != 0 and l.raster.kammer_bei(Vector2i(x, y) + Raster.form(a, e)[0]) != kammer:
						continue
					weit = ab
					best = [x, y, e]
		if not best.is_empty() and kammer == 0:
			break
	return best

func platz_stand(i: int) -> Rect2:
	return Rect2(X0 + 4 + (i % 8) * 26.2, STAND_Y + 8 + (i / 8) * 41, 25, 38)

func stand_liste() -> Array:
	if l.phase != "ort":
		return []
	var aus: Array = l.ort.stand.keys().filter(func(a: String) -> bool: return l.vorrat(a) > 0)
	aus.sort_custom(func(x: String, y: String) -> bool: return Raster.wert(x) < Raster.wert(y))
	aus.append_array(l.ort.geraete.keys())
	if not l.naechster_ausbau().is_empty() and not l.lehre:
		aus.append("+")
	return aus

func reiter(i: int) -> Rect2:
	var schritt_x := minf(23.5, (399.0 - X0 - 24.0) / maxf(1.0, l.leute.size() - 1))      # rechts sitzt die Kasse
	return Rect2(X0 + 2 + i * schritt_x, 3, 22, 22)

func ziel_knopf(i: int) -> Rect2:
	return Rect2(PLAN.position + Vector2(5, 19 + i * 15), Vector2(PLAN.size.x - 10, 14))

func zettel_ware() -> Rect2:
	return Rect2(ZETTEL.position + Vector2(8, 54), Vector2(66, 36))

func _input(e: InputEvent) -> void:
	if not aktiv or l == null or not l.passagiere.is_empty():
		return
	if e is InputEventMouse:
		_maus = e.position
	if e is InputEventMouseButton:
		_ruhe = 0.0
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				if hand.is_empty():
					_greife()
				else:
					_lass_los()
			elif not hand.is_empty() and (_t - hand.seit > 0.22 or _maus.distance_to(hand.start) > 7.0):
				_lass_los()
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			if hand.is_empty():
				_naheliegend()
			else:
				_drehe()
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and not hand.is_empty():
			_drehe()
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_R:
				_drehe()
			KEY_SPACE:
				if not _feierabend() and modus != "zahltag":
					pause = not pause
					ton.spiel("klick")
			KEY_TAB:
				schnell = not schnell

func _drehe() -> void:
	if not hand.is_empty() and Raster.dreht(hand.art):
		hand.d = (hand.d + 1) % 4
		hand["griff"] = Vector2.ZERO
		ton.spiel("dreh", -6)

func _nimm(d: Dictionary) -> void:
	d.merge({"seit": _t, "start": _maus, "d": 0})
	hand = d
	hinweis.weg()
	ton.spiel("nimm", -4)

func _greife() -> void:
	if Rect2(8, UNTEN, 26, 25).has_point(_maus):
		if not _feierabend() and modus != "zahltag":
			pause = not pause
			ton.spiel("klick")
		return
	if Rect2(34, UNTEN, 24, 25).has_point(_maus) and l.phase == "fahrt":
		schnell = not schnell
		ton.spiel("klick")
		return
	if modus == "leute" and l.phase == "ort":
		for i in l.leute.size():
			if reiter(i).has_point(_maus) and not l.leute[i].weg and i != wer:
				wer = i
				_auftritt = 0.0
				_antwort = ""
				ton.spiel("klick")
				return
	if modus == "plan" and l.phase == "ort":
		for i in l.ziele.size():
			if ziel_knopf(i).has_point(_maus):
				l.waehle(i)
				ton.spiel("klick")
				return
	var q: Dictionary = person()
	if not q.is_empty() and q.typ in ["fracht", "gabe"] and zettel_ware().grow(4).has_point(_maus):
		_nimm({"art": q.art, "von": "person"})
		return
	var li := stand_liste()
	for i in li.size():
		if platz_stand(i).has_point(_maus):
			if li[i] == "+":
				_baue_aus()
			elif l.gold < l.preis(li[i]):
				_sage_text("Zu teuer", _maus, Stil.ROT)
				ton.spiel("nein")
			else:
				_nimm({"art": li[i], "von": "stand"})
			return
	if _drin():
		var f := Vector2i(((_maus - bild.position) / Ware.Z).floor())
		var id := l.raster.bei(f)
		if id == 0:      # Krumme Dinge: auch der leere Winkel einer Axt gehört zur Axt
			for t: Dictionary in l.raster.dinge.values():
				if not t.has("arbeit") and Rect2(bild.feld_ecke(t.id), Ware.groesse(t.art, t.d)).has_point(_maus - bild.position):
					id = t.id
		if id != 0:
			var t: Dictionary = l.raster.dinge[id]
			_nimm({"art": t.art, "von": "wagen", "id": id, "d": t.d, "griff": bild.position + bild.mitte(id) - _maus})

func _baue_aus() -> void:
	var a := l.naechster_ausbau()
	if l.gold < int(a[2]):
		_sage_text("Zu teuer", _maus, Stil.ROT)
		ton.spiel("nein")
		return
	l.baue_aus()
	_stelle_wagen()
	bild.beben(4)
	ton.spiel("rumpel")
	Probe.notiere("ausbau", {"b": l.raster.b, "h": l.raster.h})

func _lege_zurueck() -> void:
	hand = {}

## Über wem wird losgelassen? -1 niemand.
func _person_unter_maus() -> int:
	if modus != "leute":
		return -1
	if l.phase == "ort":
		for i in l.leute.size():
			if reiter(i).has_point(_maus) and not l.leute[i].weg:
				return i
	if not person().is_empty() and _maus.x > X0 and _maus.y > 28 and _maus.y < STAND_Y:
		var a: String = hand.get("art", "")
		if a != "" and not l.will(l.leute[wer], a):      # Will es jemand anders in der Reihe, bekommt es der
			for i in l.leute.size():
				if l.leute[i].typ == "kauf" and l.will(l.leute[i], a):
					return i
		return wer
	return -1

func _lass_los() -> void:
	var h := hand
	var p := _person_unter_maus()
	hand = {}
	bild.verdeckt = 0
	if _drin():
		hand = h
		var z := _ziel()
		hand = {}
		if z.is_empty():
			if h.von != "wagen":
				_sage_text("Kein Platz", _maus, Stil.ROT)
			ton.spiel("nein", -4)
			return
		var id: int = h.get("id", 0)
		match h.von:
			"wagen":
				var alt: Dictionary = l.raster.dinge[id].duplicate()
				if not l.raster.bewege(id, z[0], z[1], z[2]):
					return
				if l.raster.dinge[id].has("arbeit"):
					for i: int in l.raster.inhalt(id):
						bild.setze_ort(i, bild.feld_ecke(i))
				if alt.x != z[0] or alt.y != z[1]:
					Probe.notiere("lege", {"art": h.art, "in": _kammer_name(id)})
			"stand":
				id = l.kaufe(h.art, z[0], z[1], z[2])
				if id == 0:
					return
				ton.spiel("muenze", -8)
				Probe.notiere("kaufe", {"art": h.art, "in": _kammer_name(id), "gold": l.gold})
			"person":
				id = l.nimm_an(wer, z[0], z[1], z[2])
				if id == 0:
					return
				_nach_person()
		bild.setze_ort(id, bild.feld_ecke(id))
		bild.pop(id, 0.22)
		ton.spiel("lege", -2)
	elif p >= 0 and h.von == "wagen":
		_gib(h.id, p)
	elif h.von == "wagen" and l.phase == "ort" and _maus.x > X0 and _maus.y > STAND_Y - 4:
		var w := l.gib_zurueck(h.id)
		if w < 0:
			ton.spiel("nein")
			_sage_text("Erst leer räumen" if Raster.ist_geraet(h.art) else "Nein", _maus, Stil.ROT)
		else:
			ton.spiel("muenze", -4)
			_sage_text("+%d" % w, _maus, Stil.GOLD)
			Probe.notiere("ramsch", {"art": h.art, "gold": w})

func _kammer_name(id: int) -> String:
	var g := l.raster.geraet_von(id) if l.raster.dinge.has(id) else 0
	return l.raster.dinge[g].art if g != 0 else ""

func _gib(id: int, p: int) -> void:
	var a: String = l.raster.dinge[id].art
	var q: Dictionary = l.leute[p]
	var w := l.gib(id, p)
	if w < 0:
		_schuettel = 1.0
		_sage("Nein. Das hilft mir nicht." if q.typ == "kauf" else "Willst du mich beleidigen?")
		ton.spiel("nein")
		return
	if p != wer:      # wer kauft, tritt nach vorn
		wer = p
		_auftritt = 0.65
		_antwort = ""
	if w > 0:
		_kassen.append({"r": l.letzte_rechnung.duplicate(), "i": 0, "t": 0.0, "gold": w, "ort": PERSON.position + Vector2(50, 74 - 19 * (_kassen.size() % 3))})
		_feuer = 1.0
		ton.spiel("muenze", 0, pow(1.0595, mini(12, (l.kette - 1) * 2)))
		for z: Dictionary in l.nachklang:
			_ereignis(z)
	else:
		ton.spiel("muenze")
	Probe.notiere("verkauft", {"art": a, "gold": w, "wer": q.wer, "kette": l.kette})
	if p == wer:
		_nach_person()

func _nach_person() -> void:
	var q: Dictionary = l.leute[wer]
	if q.weg:
		_abgang.append([q.wer, 0.0])
		if l.phase == "fahrt":
			modus = "plan"
			return
		_naechste_person()
	else:
		_sage("Eins noch." if q.n - q.da == 1 else "Mehr.")

## Rechtsklick: das, was man hier am ehesten will.
func _naheliegend() -> void:
	var li := stand_liste()
	for i in li.size():
		if platz_stand(i).has_point(_maus) and li[i] != "+":
			var p: Array = l.raster.platz_fuer(li[i])
			if p.is_empty() or l.gold < l.preis(li[i]):
				ton.spiel("nein")
				return
			var id := l.kaufe(li[i], p[0], p[1], p[2])
			bild.setze_ort(id, _maus - bild.position)
			ton.spiel("muenze", -8)
			Probe.notiere("kaufe", {"art": li[i], "in": "", "gold": l.gold})
			return
	if not _drin():
		return
	var id := l.raster.bei(Vector2i(((_maus - bild.position) / Ware.Z).floor()))
	if id == 0 or l.raster.dinge[id].has("arbeit"):
		return
	var a: String = l.raster.dinge[id].art
	if modus == "leute":
		for i in range(l.leute.size()):
			var j := (wer + i) % l.leute.size()
			if l.will(l.leute[j], a) and l.leute[j].typ == "kauf":
				_gib(id, j)
				return
	var g := l.raster.geraet_von(id)
	if g == 0:
		for t: Dictionary in l.raster.dinge.values():
			if t.has("arbeit") and Raster.art(t.art).has("kammer") and l.raster.braucht(t.id, a):
				var p := l.raster._platz_in(t.id, a, Vector2i(-1, -1), 0)
				if not p.is_empty():
					l.raster.bewege(id, p[0], p[1], p[2])
					ton.spiel("lege", -2)
					return
	else:
		var p := l.raster.platz_fuer(a)
		if not p.is_empty():
			l.raster.bewege(id, p[0], p[1], p[2])
			ton.spiel("lege", -2)

# --- Zettel an der Maus ------------------------------------------------------------------

func _unter_maus() -> Array:
	if not hand.is_empty():
		return []
	var li := stand_liste()
	for i in li.size():
		if platz_stand(i).has_point(_maus):
			if li[i] == "+":
				var a := l.naechster_ausbau()
				return ["", "Größerer Wagen", "%d mal %d Felder." % [int(a[0]) * 3, int(a[1]) * 3]]
			if Raster.ist_tier(li[i]):
				return ["", Raster.art(li[i]).name, Raster.tiersatz(li[i], 1)]
			return [li[i], ""]
	if _drin():
		var f := Vector2i(((_maus - bild.position) / Ware.Z).floor())
		var id := l.raster.bei(f)
		if id == 0:
			id = l.raster.kammer_bei(f)
		if id != 0 and Raster.ist_tier(l.raster.dinge[id].art):
			var t: Dictionary = l.raster.dinge[id]
			var st := int(t.get("stufe", 1))
			return ["", Raster.art(t.art).name + ["", " II", " III"][st - 1], Raster.tiersatz(t.art, st)]
		if id != 0:
			var w := l.rueckgabe(id)
			return [l.raster.dinge[id].art, "" if w < 0 or l.phase != "ort" else ""]
		return []
	var q: Dictionary = person()
	if not q.is_empty() and q.art != "" and zettel_ware().has_point(_maus):
		return [q.art, ""]
	if modus == "plan" and l.phase == "ort":
		for i in l.ziele.size():
			if ziel_knopf(i).has_point(_maus) and l.ziele[i].get("lage", "") != "":
				var la := Laden.lage_von(l.ziele[i])
				return ["", la.name, la.text]
	if modus == "plan" and l.wahl >= 0 and l.wahl < l.ziele.size():
		for i in l.ziele[l.wahl].leute.size():
			if _zeile(i).has_point(_maus) and l.ziele[l.wahl].leute[i].art != "":
				return [l.ziele[l.wahl].leute[i].art, ""]
	if modus == "leute" and l.phase == "ort":
		for i in l.leute.size():
			if reiter(i).has_point(_maus) and not l.leute[i].weg and l.leute[i].art != "":
				return [l.leute[i].art, ""]
	if Rect2(400, 2, 78, 36).has_point(_maus):
		return ["", "Schulden", "Nach vier Halten kommt der Eintreiber und will %d Gold." % l.schuld()]
	if Rect2(60, UNTEN, 100, 25).has_point(_maus) and l.phase == "ort" and not l.lehre:
		return ["", "Bis zum Abend", "Dann gehen alle heim."]
	return []

func _suche_hinweis(dt: float) -> void:
	var u := _unter_maus()
	var s := str(u)
	if s != _drueber:
		_drueber = s
		_seit = 0.0
		hinweis.weg()
	elif not u.is_empty() and not hinweis.visible:
		_seit += dt
		if _seit > (0.35 if _maus.x > X0 else 1.4 if u[0] != "" and Raster.ist_geraet(u[0]) else 0.7):
			hinweis.geraete = l.geraete()
			if u[0] == "":
				hinweis.zeige_text(u[1], u[2], _maus)
			else:
				hinweis.zeige(u[0], _maus if _maus.x > X0 else Vector2(bild.position.x + bild.masse().x + 14, _maus.y), u[1])

# --- Hilfe am Anfang: die Hand zeigt den nächsten Griff --------------------------------------

func _hilfe() -> Array:
	var q: Dictionary = person()
	if not l.lehre or not hand.is_empty() or q.is_empty() or (wer == 2 and _ruhe < 14.0) or _ruhe < 1.2:
		return []
	for id: int in l.raster.dinge:
		if l.raster.dinge[id].art == q.art:
			return [bild.position + bild.mitte(id), PERSON.get_center() + Vector2(0, 20), q.art]
	var r := Raster.rezept_von(q.art)
	for t: Dictionary in l.raster.dinge.values():
		if t.art == r[0] and t.has("arbeit"):
			if t.arbeit.any(func(j: Dictionary) -> bool: return j.rez == r) or l.raster.inhalt(t.id).any(func(i: int) -> bool: return l.raster.dinge[i].art == r[1][0]):
				return []
			var nach := bild.position + bild.kammer_rechteck(t.id).get_center()
			for id: int in l.raster.dinge:
				if l.raster.dinge[id].art == r[1][0]:
					return [bild.position + bild.mitte(id), nach, r[1][0]]
			var i := stand_liste().find(r[1][0])
			if i >= 0:
				return [platz_stand(i).get_center(), nach, r[1][0]]
	return []

# --- Zeichnen ------------------------------------------------------------------------------------

func _male_person(k: String, u: float, weg := false) -> void:
	var t := Stil.bild("g_" + k)
	var g := t.get_size() * 0.80
	var e := 1.0 - pow(1.0 - u, 3.0)
	var x := PERSON.position.x + (1.0 - e) * 130.0 + sin(_schuettel * 26.0) * _schuettel * 3.0
	var a := e
	if weg:
		x = PERSON.position.x + u * u * 130.0
		a = 1.0 - u
	var o := Vector2(x, STAND_Y + 2 - g.y + sin(_t * 1.6) * 0.8)
	_vorn.draw_texture_rect(t, Rect2(o + Vector2(3, 2), g), false, Color(0, 0, 0, 0.35 * a))
	_vorn.draw_texture_rect(t, Rect2(o, g), false, Color(0.96, 0.92, 0.90, a))

func _zeile(i: int) -> Rect2:
	var oben := PLAN.position.y + 21 + (l.ziele.size() * 15 if l.phase == "ort" else 0)
	var n: int = l.ziele[clampi(l.wahl, 0, l.ziele.size() - 1)].leute.size() if not l.ziele.is_empty() else 1
	var h := minf(21.0, (STAND_Y - 5 - oben) / maxf(1.0, n)) if l.phase == "ort" else 21.0
	return Rect2(PLAN.position.x + 5, oben + i * h, PLAN.size.x - 10, h - 1)

func _male_seite() -> void:
	if l == null:
		return
	for q: Array in _abgang:
		_male_person(q[0], q[1], true)
	var c := _vorn
	if modus == "zahltag":
		_male_person("ansgar", _auftritt)
		_zettel("Vier Halte sind um. %d Gold. Jetzt." % l.schuld(), {})
	elif modus == "leute":
		var q: Dictionary = person()
		if not q.is_empty():
			_male_person(q.wer, _auftritt)
			_zettel(_antwort if _antwort_t > 0.0 else q.satz, q)
		if l.phase == "ort":
			for i in l.leute.size():
				_reiter(i)
	else:
		_male_plan()
	if l.phase == "ort":
		_male_stand()
	elif modus == "leute" or not _abgang.is_empty():
		for x in 2:
			c.draw_texture_rect_region(Stil.bild("u_theke"), Rect2(X0 - 8 + x * 64, STAND_Y - 2, 64, 13), Rect2(0, 0, 64, 13))
	_male_kasse()
	_male_leiste()
	_male_andrang()
	_male_kassen()
	if _schild > 0.0 and l.phase == "ort" and l.passagiere.is_empty():
		_male_schild()
	for z: Array in _texte:
		var u: float = z[2] / 1.7
		if str(z[0]).begins_with("*"):
			Stil.sterne(c, z[1] + Vector2(0, -26.0 * (1.0 - pow(1.0 - u, 3.0))), str(z[0]).length(), 5.0 * minf(1.0, (1.0 - u) * 4.0))
			continue
		Stil.schreibe(c, z[0], z[1] + Vector2(0, -26.0 * (1.0 - pow(1.0 - u, 3.0))), 27 if str(z[0]).begins_with("+") or str(z[0]).begins_with("x") else 19, Color(z[3], 1.0 - pow(u, 4.0)), true)
	var h := _hilfe()
	if not h.is_empty():
		var u := fposmod(_t, 2.4) / 2.4
		var p: Vector2 = (h[0] as Vector2).lerp(h[1], smoothstep(0.15, 0.72, u))
		var a := smoothstep(0.0, 0.12, u) * smoothstep(1.0, 0.86, u)
		Ware.klein(c, h[2], p, Vector2(30, 30), Color(1, 1, 1, 0.8 * a))
		Stil.zeichne(c, "z_hand", p + Vector2(5, 9), Color(1, 1, 1, a))

## Der Andrang: Faktor und eine Leiste, die abläuft.
func _male_andrang() -> void:
	if l.kette < 1 or l.phase != "ort" or modus != "leute":
		return
	var c := _vorn
	var m := Vector2(296, 163)
	var g := 1.0 + 0.35 * _feuer * _feuer + 0.03 * mini(l.kette, 8)
	Stil.kasten(c, Rect2(m - Vector2(30, 11), Vector2(60, 22)), Color("c23a1a") if l.kette > 3 else Color("f08a2a"), Stil.TINTE, 1.5, 0.75)
	c.draw_rect(Rect2(m + Vector2(-27, 6.5), Vector2(54.0 * clampf(l.kette_t / l.kette_dauer(), 0, 1), 2)), Stil.BEIN)
	Stil.gross(c, "x" + ("%.2f" % l.kette_mal()).replace(".", ","), m + Vector2(0, -2.5), 0.72 * g, Stil.BEIN, sin(_t * 30.0) * 0.06 * _feuer)

func _male_kassen() -> void:
	var c := _vorn
	for k: Dictionary in _kassen:
		var z: Dictionary = k.r[k.i]
		var g: float = 1.0 + 0.10 * k.i + 0.5 * maxf(0.0, 1.0 - k.t * 8.0)
		Stil.gross(c, "+%d" % z.gold, k.ort, minf(2.2, g), Stil.GOLD if k.i < 3 else Color("ff9a3a"))
		if z.id == 0 and z.text != "":
			if str(z.text).begins_with("*"):
				Stil.sterne(c, k.ort + Vector2(0, -17), str(z.text).length(), 4.0)
			else:
				Stil.schreibe(c, z.text, k.ort + Vector2(0, -18), 19, Stil.BEIN, true)
	for m: Array in _muenzen:
		if m[1] <= 0.0:
			continue
		var u: float = m[1]
		var p := (m[0] as Vector2).lerp(Vector2(415, 12), u * u * (3.0 - 2.0 * u)) + Vector2(m[3], -26) * sin(u * PI)
		var b := 9.0 * absf(cos(u * 11.0 + m[3])) + 1.5
		c.draw_texture_rect(Stil.bild("z_muenze"), Rect2(p - Vector2(b / 2.0, 5), Vector2(b, 10)), false)

## Ankunft: Name des Orts und was hier los ist.
func _male_schild() -> void:
	var la := Laden.lage_von(l.ort)
	var u := smoothstep(3.2, 2.9, _schild) * smoothstep(0.0, 0.3, _schild)
	var c := _vorn
	var r := Rect2(48, 4 - (1.0 - u) * 70.0, 170, 32 if la.is_empty() else 46)
	c.draw_style_box(Stil.flaeche("u_tafel", 6), r)
	Stil.gross(c, l.ort.name, r.position + Vector2(r.size.x / 2, 15), 1.0, Stil.GOLD)
	if not la.is_empty():
		Stil.schreibe(c, la.name, r.position + Vector2(r.size.x / 2, 34), 19, Color("f08a2a"))

func _reiter(i: int) -> void:
	var q: Dictionary = l.leute[i]
	var r := reiter(i)
	var an: bool = i == wer and not q.weg
	var nimmt: bool = not hand.is_empty() and hand.von == "wagen" and l.will(q, hand.art)
	_vorn.draw_texture_rect(Stil.bild("q_" + q.wer), r.grow(-1), false, Color(0.35, 0.32, 0.36) if q.weg else Color.WHITE if an or nimmt else Color(0.72, 0.66, 0.68))
	Stil.kasten(_vorn, r, Color.TRANSPARENT, Color("ffe08a") if nimmt else Color("f08a2a") if an else Stil.TINTE, 1.75 if an or nimmt else 1.0, 0.75)
	if q.weg:
		if q.da >= q.n:
			Stil.zeichne(_vorn, "u_siegel", r.get_center())
	elif not an:
		Stil.kasten(_vorn, Rect2(r.end - Vector2(12, 11), Vector2(13, 12)), Stil.BEIN, Stil.TINTE, 0.75, 0.75)
		Ware.wunsch(_vorn, q, r.end - Vector2(5.5, 5), Vector2(10, 9))

## Der Zettel neben der Person: Satz, Ware in wahrer Form, Preis, und wie man sie macht.
func _zettel(satz: String, q: Dictionary) -> void:
	var c := _vorn
	var u := smoothstep(0.35, 1.0, _auftritt)
	if u <= 0.0:
		return
	var r := ZETTEL
	r.position.y += (1.0 - u) * 14.0
	var braun := Color("3a2018")
	var hoch := r.size.y if not q.is_empty() and q.typ != "raub" else 62.0
	c.draw_style_box(Stil.flaeche("u_papier", 10, Color(1, 1, 1, u)), Rect2(r.position, Vector2(r.size.x, hoch)))
	Stil.absatz(c, satz.substr(0, int(maxf(0.0, _auftritt * 2.0 - 0.7) * 90.0)) if _antwort_t <= 0.0 else satz, r.position + Vector2(10, 14), r.size.x - 18, 19, Color("140e10"))
	if q.is_empty() or q.typ == "raub":
		return
	var nimmt: bool = not hand.is_empty() and l.will(q, hand.art)
	var w := zettel_ware()
	w.position.y += r.position.y - ZETTEL.position.y
	Stil.kasten(c, w, Stil.FACH, Color("f08a2a") if nimmt else Stil.TINTE, 2.0 if nimmt else 1.25, 0.75)
	Ware.wunsch(c, q, w.get_center(), w.size - Vector2(8, 6))
	var rechts := w.end.x + 16
	if q.n > 1:
		Stil.schreibe(c, "%d/%d" % [q.da, q.n], Vector2(rechts, w.position.y + 9), 19, Color("140e10"))
	if q.preis > 0:
		Stil.schreibe(c, "+%d" % int(q.preis), Vector2(rechts, w.position.y + (26 if q.n > 1 else 18)), 19, Color("2f6a3a"))
	var y := w.end.y + 7
	if q.typ != "kauf":
		Stil.schreibe(c, "In den Wagen ziehen", Vector2(r.position.x + r.size.x / 2, y + 6), 8, braun)
		return
	Stil.schreibe_links(c, Ware.wunsch_name(q), Vector2(r.position.x + 10, y), 8, Color("a63a1c"))
	if q.art == "":
		Stil.schreibe(c, "x" + str(q.faktor).replace(".", ","), Vector2(rechts, w.position.y + 18), 19, Color("2f6a3a"))
		Stil.schreibe_links(c, "Je wertvoller, desto besser.", Vector2(r.position.x + 10, y + 14), 8, braun)
		return
	var rez := Raster.rezept_von(q.art)
	if not rez.is_empty():
		Ware.rezept(c, rez, Vector2(r.position.x + 10, y + 14), 15, false, l.geraete())

func _male_plan() -> void:
	var c := _vorn
	if l.wahl < 0 or l.wahl >= l.ziele.size():
		return
	var z: Dictionary = l.ziele[l.wahl]
	var fahrt := l.phase == "fahrt"
	var oben := (l.ziele.size() * 15.0 if not fahrt else 0.0)
	c.draw_style_box(Stil.flaeche("u_papier", 10), Rect2(PLAN.position, Vector2(PLAN.size.x, 27 + oben + z.leute.size() * 21)))
	Stil.schreibe_links(c, "%s wartet" % z.name if fahrt else "Wohin als Nächstes?", PLAN.position + Vector2(10, 12), 19, Color("140e10"))
	if not fahrt:
		for i in l.ziele.size():
			var r := ziel_knopf(i)
			var an := i == l.wahl
			Stil.kasten(c, r, Color("f08a2a") if an else Color("e2c68e"), Stil.TINTE, 1.0, 0.5)
			Stil.schreibe_links(c, l.ziele[i].name, r.position + Vector2(6, 7), 19, Color("fff2d0") if an else Color("3a2018"))
			var s := 0
			for q: Dictionary in l.ziele[i].leute:
				s += int(q.preis) * int(q.n)
			var la := Laden.lage_von(l.ziele[i])
			if not la.is_empty():
				Stil.schreibe_links(c, la.name, r.position + Vector2(9 + Stil.breite(l.ziele[i].name, 19), 7.5), 8, Color("5e1210") if an else Color("a63a1c"))
			Stil.schreibe(c, str(s), Vector2(r.end.x - 10, r.position.y + 7), 8, Color("fff2d0") if an else Color("3a2018"))
	for i in z.leute.size():
		var q: Dictionary = z.leute[i]
		var r := _zeile(i)
		if i > 0:
			c.draw_rect(Rect2(r.position + Vector2(3, -0.5), Vector2(r.size.x - 6, 0.4)), Color("a4703c"))
		c.draw_texture_rect(Stil.bild("q_" + q.wer), Rect2(r.position + Vector2(3, 1.5), Vector2.ONE * (r.size.y - 3)), false)
		Ware.wunsch(c, q, r.position + Vector2(33, r.size.y / 2), Vector2(22, r.size.y - 4))
		if q.art == "":
			Stil.schreibe_links(c, Ware.wunsch_name(q), r.position + Vector2(50, r.size.y / 2), 8, Color("a63a1c"))
			Stil.schreibe(c, "x" + str(q.faktor).replace(".", ","), Vector2(r.end.x - 9, r.get_center().y), 8, Color("2f6a3a"))
			continue
		if q.n > 1:
			Stil.schreibe(c, "x%d" % q.n, r.position + Vector2(48, r.size.y - 5), 8, Color("140e10"))
		var rez := Raster.rezept_von(q.art)
		if l.raster.zaehle(q.art) >= int(q.n):
			Stil.zeichne(c, "u_siegel", r.position + Vector2(78, r.size.y / 2))      # liegt schon im Wagen
		elif not rez.is_empty():
			Ware.rezept(c, rez, r.position + Vector2(54, r.size.y / 2), 8.2, false, l.geraete())
		Stil.schreibe(c, "%d" % (int(q.preis) * int(q.n)), Vector2(r.end.x - 9, r.get_center().y), 8, Color("2f6a3a"))

func _male_stand() -> void:
	var c := _vorn
	c.draw_set_transform(Vector2(X0 - 4, STAND_Y - 2))
	for x in 4:
		c.draw_texture_rect(Stil.bild("u_theke"), Rect2(x * 64, 0, 64, 96), false)
	c.draw_set_transform(Vector2.ZERO)
	var zurueck: bool = hand.get("von", "") == "wagen" and _maus.x > X0 and _maus.y > STAND_Y
	var li := stand_liste()
	for i in li.size():
		var a: String = li[i]
		var r := platz_stand(i)
		var an := r.has_point(_maus) and hand.is_empty()
		var preis := int(l.naechster_ausbau()[2]) if a == "+" else l.preis(a)
		var kann := l.gold >= preis
		Stil.kasten(c, Rect2(r.position, Vector2(25, 28)), Color("2f8a80") if an and kann else Stil.FACH, Stil.GOLD if an and kann else Stil.TINTE, 1.25, 0.75)
		var f := Color.WHITE if kann else Color(0.55, 0.45, 0.45)
		if a == "+":
			c.draw_texture_rect(Stil.bild("wr_%d_%d" % [int(l.naechster_ausbau()[0]), int(l.naechster_ausbau()[1])]), Rect2(r.position + Vector2(3, 6), Vector2(19, 14)), false, f)
			Stil.schreibe(c, "+", r.position + Vector2(12.5, 13), 27, Stil.GOLD, true)
		else:
			Ware.klein(c, a, r.position + Vector2(12.5, 14.5), Vector2(21, 23) * (1.08 if an else 1.0), f)
			if not Raster.ist_geraet(a):
				Stil.schreibe(c, str(l.vorrat(a)), r.position + Vector2(5, 6), 8, Stil.BEIN, true)
		Stil.kasten(c, Rect2(r.position + Vector2(4, 26), Vector2(17, 10)), Color("f2dcae") if kann else Color("8a2a1a"), Stil.TINTE, 0.75, 0.5)
		Stil.schreibe(c, str(preis) if preis > 0 else "frei", r.position + Vector2(12.5, 31), 8, Color("140e10") if kann else Color("e79a94"))
	if zurueck:
		var w := l.rueckgabe(hand.id)
		if w >= 0:
			Stil.kasten(c, Rect2(X0, STAND_Y + 2, Stil.b - X0 - 2, 88), Color(1, 0.8, 0.4, 0.10), Stil.GOLD, 1.0, 3)
			Stil.schreibe(c, "+%d" % w, _maus + Vector2(0, -20), 27, Stil.GOLD, true)

func _male_kasse() -> void:
	var c := _vorn
	c.draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(402, 1, 77, 36))
	Stil.zeichne(c, "z_muenze", Vector2(415, 12))
	Stil.schreibe(c, str(roundi(gold_gezeigt)), Vector2(447, 12), 27, Stil.GOLD, true)
	for i in Laden.HALTE:
		var p := Vector2(412 + i * 9.0, 27)
		Stil.kreis(c, p, 3.0, Color("120a08"))
		Stil.kreis(c, p, 2.3, Stil.GOLD if i < l.halt else Color("54301f"))
	Stil.schreibe(c, str(l.schuld()), Vector2(461, 27.5), 19, Color("9fce7a") if l.gold >= l.schuld() else Color("e08070"))

func _male_leiste() -> void:
	var c := _vorn
	if l.lehre and modus == "leute":
		return
	c.draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(4, UNTEN - 3, 254, 31))
	var still := steht()
	var p := Vector2(21, UNTEN + 12.5)
	Stil.zeichne(c, "u_marke_hell" if still else "u_marke", p)
	if still:
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-3, -5), p + Vector2(5, 0), p + Vector2(-3, 5)]), Color("5c1f12"))
	else:
		c.draw_rect(Rect2(p + Vector2(-4, -4.5), Vector2(3, 9)), Stil.GOLD)
		c.draw_rect(Rect2(p + Vector2(1, -4.5), Vector2(3, 9)), Stil.GOLD)
	var u := 1.0 - l.uhr / l.dauer
	if l.phase == "fahrt":
		var q := Vector2(46, UNTEN + 12.5)
		Stil.zeichne(c, "u_marke_hell" if schnell else "u_marke", q)
		for i in 2:
			c.draw_colored_polygon(PackedVector2Array([q + Vector2(-5 + i * 5, -4), q + Vector2(0 + i * 5, 0), q + Vector2(-5 + i * 5, 4)]), Color("5c1f12") if schnell else Stil.GOLD)
		var a := 66.0
		var z := 234.0
		Stil.strich(c, Vector2(a, q.y), Vector2(z, q.y), Color("5a3a20"), 2.0)
		Stil.strich(c, Vector2(a, q.y), Vector2(lerpf(a, z, u), q.y), Color("f29a35"), 2.0)
		Stil.kreis(c, Vector2(z, q.y), 4, Stil.GOLD)
		Stil.zeichne(c, "laterne", Vector2(lerpf(a, z, u), q.y - 1))
	elif modus == "leute":
		var a := 42.0
		var z := 154.0
		Stil.strich(c, Vector2(a, p.y), Vector2(z, p.y), Color("5a3a20"), 2.0)
		Stil.strich(c, Vector2(lerpf(a, z, u), p.y), Vector2(z, p.y), Color("f2b035") if u < 0.75 else Color("d8431c"), 2.0)
		Stil.zeichne(c, "z_sonne" if u < 0.75 else "z_zeit", Vector2(lerpf(a, z, u), p.y))
	else:
		Stil.schreibe(c, "Pause" if not _feierabend() and modus != "zahltag" else "Abend", Vector2(52, p.y), 19, Stil.BEIN)

func _male_hand() -> void:
	if hand.is_empty() or l == null:
		return
	var c := _handbild
	var z := _ziel()
	var g := Ware.groesse(hand.art, hand.d)
	if _drin():
		var fx := z if not z.is_empty() else []
		if not fx.is_empty():
			var in_kammer := l.raster.kammer_bei(Vector2i(fx[0], fx[1]) + Raster.form(hand.art, fx[2])[0])
			var gut := in_kammer != 0 and l.raster.braucht(in_kammer, hand.art)
			for q: Vector2i in Raster.form(hand.art, fx[2]):
				c.draw_rect(Rect2(bild.position + Vector2(q + Vector2i(fx[0], fx[1])) * Ware.Z + Vector2(0.3, 0.3), Vector2(1, 1) * (Ware.Z - 0.6)), Color(1.0, 0.82, 0.35, 0.42) if gut else Color(0.65, 0.85, 0.5, 0.32))
		else:
			c.draw_rect(Rect2(_maus - g / 2.0 + hand.get("griff", Vector2.ZERO), g), Color(0.9, 0.25, 0.15, 0.28))
	var e: Vector2 = _maus - g / 2.0 + hand.get("griff", Vector2.ZERO)
	if hand.von == "wagen" and l.raster.dinge.has(hand.id) and l.raster.dinge[hand.id].has("arbeit"):
		var t: Dictionary = l.raster.dinge[hand.id]
		if Raster.art(t.art).has("kammer"):
			var k: Array = Raster.art(t.art).kammer
			c.draw_rect(Rect2(e + Vector2(k[0], k[1]) * Ware.Z, Vector2(k[2], k[3]) * Ware.Z), Color(Stil.TINTE, 0.9))
		Ware.male(c, hand.art, e, hand.d, Color(1, 1, 1, 0.92), false, 1.0, true)
		for i: int in l.raster.inhalt(hand.id):
			var q: Dictionary = l.raster.dinge[i]
			Ware.male(c, q.art, e + Vector2(q.x - t.x, q.y - t.y) * Ware.Z, q.d, Color.WHITE, false, 1.0, true)
	else:
		Ware.male(c, hand.art, e + Vector2(0, -1.5), hand.d, Color(1, 1, 1, 0.95), true, 1.05, true)
	# Über einer Person: was sie dafür zahlt, mit allem Drum und Dran
	var wp := _person_unter_maus() if hand.von == "wagen" else -1
	if wp >= 0 and l.leute[wp].typ == "kauf" and l.will(l.leute[wp], hand.art):
		Stil.gross(c, "+%d" % l.rechnung(hand.id, wp)[-1].gold, _maus + Vector2(0, -26), 1.15)
	# Was wird daraus?
	var kg := l.raster.kammer_bei(Vector2i(((_maus - bild.position) / Ware.Z).floor())) if _drin() else 0
	if kg != 0 and kg != hand.get("id", 0) and not Raster.ist_geraet(hand.art) and l.raster.dinge.has(kg):
		var da: Array = l.raster.inhalt(kg).filter(func(i: int) -> bool: return i != hand.get("id", 0)).map(func(i: int) -> String: return l.raster.dinge[i].art)
		da.append(hand.art)
		var best: Array = []
		for r: Array in Raster.rezepte_fuer(l.raster.dinge[kg].art):
			if r[1].has(hand.art) and r[1].all(func(x: String) -> bool: return da.count(x) >= r[1].count(x)) and (best.is_empty() or r[1].size() > best[1].size()):
				best = r
		if not best.is_empty():
			var p := _maus + Vector2(16, -16)
			Stil.kasten(c, Rect2(p - Vector2(12, 11), Vector2(34, 22)), Stil.FACH, Stil.GOLD, 1.0, 0.75)
			Ware.pfeil(c, p - Vector2(9, 0), Stil.GOLD)
			Ware.klein(c, Raster.ergebnis(best)[0], p + Vector2(10, 0), Vector2(18, 17))
