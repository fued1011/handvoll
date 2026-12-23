class_name Fahrt
extends Node2D
## Der Wagen am Halt und unterwegs: verkaufen, Ziel wählen, einkaufen, packen, fahren, retten, ankommen.
## Alle Regeln kommen aus Lauf und Ladung, hier wird nur gezeigt und bedient.
signal weiter
signal zahlen                    # Zahltag: Spieler drückt "Zahlen"
signal pleite
signal angekommen
signal groesse_neu               # Wagen ausgebaut: Bild neu aufstellen
signal entdeckt(art: String)
signal gelernt

var ton: Ton
var szene: Szene
var wagen := Wagen.new()
var zeit := Zeitleiste.new()
var seiten := Seiten.new()
var hinweis := Hinweis.new()
var hand: Ding = null
var knopf_los := Stil.knopf("Losfahren", true)
var knopf_halt := Stil.knopf("Halt")
var knopf_verkauf := Stil.knopf("Verkaufen")
var blase := Blase.new()

var lauf: Lauf
var f: Dictionary = {}           # gewähltes Ziel
var plan: Ladung
var phase := "zu"                # packen, fahren, halt, ende, zu
var ausgang := ""
var haende := 3
var verlauf := {}
var griff := {}                  # gehaltenes Ding: {art, d, id (0 = von der Theke), versatz}
var mitgebracht := {}            # Ware, die eben angekommen ist: der Verkaufsknopf nimmt sie alle
var kennt := {}                  # schon einmal hergestellt
var _druck := Vector2.ZERO
var _druckzeit := 0
var _maus := Vector2.ZERO
var _alt: Array = []             # Rückgängig: ganze Spielstände
var _halt_will := false
var _letzte_zelle := Vector3i(-99, 0, 0)
var _drueber := 0
var _seit := 0.0
var _beginn := 0
var _zuege := 0
var schnell := 1.0
var _blick := 0.0
var lehre := Lehre.new()
var _laeuft := false

func _ready() -> void:
	for n: Node in [wagen, seiten, zeit, knopf_los, knopf_halt, knopf_verkauf, blase, hinweis, lehre]:
		add_child(n)
	lehre.fahrt = self
	seiten.lehre = lehre
	for q: Array in [[seiten, 4], [zeit, 5], [knopf_los, 6], [knopf_halt, 6], [knopf_verkauf, 6], [blase, 7], [hinweis, 21], [lehre, 20]]:
		q[0].z_index = q[1]
	hinweis.visible = false
	for q: Button in [knopf_los, knopf_halt, knopf_verkauf]:
		q.custom_minimum_size = Vector2(86, 26)
	knopf_los.pressed.connect(_los)
	knopf_halt.pressed.connect(func() -> void: _halt_will = true; ton.spiel("klick"))
	knopf_verkauf.pressed.connect(verkaufe_alles)
	zeit.gewaehlt.connect(_zeit_gewaehlt)
	zeit.fall_gewaehlt.connect(_fall_gewaehlt)
	visible = false

func faelle() -> Array:
	if not f.has("ereignis"):
		return ["a"]
	if zeit.bekannt != "":
		return [zeit.bekannt]
	return ["a", "b"]

## Der Wagen steht am Ort. Alles, was der Ort hat, liegt auf der Theke.
func halte_markt(neuer_ort := true) -> void:
	plan = lauf.ladung
	seiten.lauf = lauf
	seiten.unterwegs = false
	phase = "packen"
	visible = true
	griff = {}
	if neuer_ort:
		_alt.clear()
		_zuege = 0
		_beginn = Time.get_ticks_msec()
	schnell = 1.0
	_halt_will = false
	haende = 6 if lauf.umbauten.has("hand") else 3
	seiten.haende = haende
	szene.gegend = lauf.ort.gegend
	szene.wetter = ""
	szene.tempo = 0
	if wagen.b != plan.b or wagen.h != plan.h or wagen.knoten.is_empty() or neuer_ort:
		szene.richte()
		if wagen.b != plan.b or wagen.h != plan.h or wagen._grund == Vector2.ZERO:
			wagen.richte(plan.b, plan.h)
	wagen.faehrt = false
	ton.musik("musik_packen")
	waehle(lauf.wahl)
	if neuer_ort:
		lehre.beginne()

func waehle(i: int) -> void:
	if lauf.zahltag():
		f = {"name": "", "std": 1, "will": {}, "fest": {}}
	else:
		lauf.wahl = i
		f = lauf.ziel()
	zeit.std = int(f.std)
	zeit.zeige = 0
	zeit.jetzt = 0
	zeit.ereignis = f.get("ereignis", {})
	zeit.fest = f.fest
	zeit.fall = "a"
	zeit.bekannt = ""
	zeit.frei = true
	zeit.visible = not lauf.zahltag() and lehre.zeigt("zeit")
	_neu_rechnen()

func _theke() -> void:
	var w: Array = []
	if not lauf.zahltag() and lehre.zeigt("theke" if lauf.fahrt > 0 else "erz"):
		if f.has("boss") and plan.zaehle(f.boss) == 0:
			w.append([f.boss, 0 if not griff.is_empty() and griff.art == f.boss else 1, 0])
		for quelle: Dictionary in [lauf.ort.angebot, lauf.ort.geraete]:
			for a: String in quelle:
				if lauf.fahrt > 0 or lehre.zeigt("ware_" + a):
					w.append([a, quelle[a][0], quelle[a][1]])
		if not lauf.naechster_ausbau().is_empty() and lehre.zeigt("ausbau"):
			w.append(["ausbau", 1, int(lauf.naechster_ausbau()[2])])
	seiten.waren = w

func _bestand(art: String) -> Array:
	for w: Array in seiten.waren:
		if w[0] == art:
			return w
	return ["", 0, 0]

func _knoepfe() -> void:
	knopf_halt.visible = phase == "fahren" and not lehre.aktiv()
	knopf_halt.disabled = haende <= 0
	knopf_los.visible = (phase == "packen" and lehre.zeigt("losfahren") and lehre.schritt != "verkauf") or phase == "halt"
	knopf_los.disabled = false
	if phase == "halt":
		knopf_los.text = "Weiter"
	elif lauf and lauf.zahltag():
		var reicht: bool = lauf.gold + _rest() >= lauf.schuld()
		knopf_los.text = "Zahlen" if reicht else "Aufgeben"
		knopf_los.disabled = reicht and lauf.gold < lauf.schuld()
	else:
		knopf_los.text = "Losfahren"
		knopf_los.disabled = f.has("boss") and plan.zaehle(f.boss) == 0
	var w := _wert_mitgebracht()
	knopf_verkauf.visible = phase == "packen" and w > 0 and griff.is_empty()
	knopf_verkauf.text = "Alles +%d" % w

## Ware, die der Knopf auf einmal verkauft. Rohstoffe und Geräte bleiben, außer am Zahltag die Rohstoffe.
func _verkaeuflich() -> Array:
	var ids: Array = []
	if plan == null:
		return ids
	for id: int in plan.dinge:
		var s := Ladung.stoff(plan.dinge[id].art)
		if not s.get("geraet", false) and not s.get("boss", false) and not lauf.gekauft.has(id) and Ladung.wert(plan.dinge[id].art) > 0:
			if (mitgebracht.has(id) and not s.get("roh", false)) or lauf.zahltag():
				ids.append(id)
	ids.sort_custom(func(a: int, c: int) -> bool: return Ladung.wert(plan.dinge[a].art) < Ladung.wert(plan.dinge[c].art))
	return ids

func _wert_mitgebracht() -> int:
	var n := {}
	var s := 0
	for id: int in _verkaeuflich():
		var a: String = plan.dinge[id].art
		s += lauf.preis(a, lauf.ort, n.get(a, 0))
		n[a] = n.get(a, 0) + 1
	return s

## Was sich am Zahltag noch zu Geld machen lässt, Geräte eingeschlossen.
func _rest() -> int:
	var s := 0
	for id: int in plan.dinge:
		s += lauf.rueckgabe(id)
	return s

func verkaufe_alles() -> void:
	var ids := _verkaeuflich()
	if ids.is_empty() or _laeuft:
		return
	_merke()
	_laeuft = true
	_auf_stunde_null()
	for i in ids.size():
		_fliege_zur_kasse(ids[i], i)
		await get_tree().create_timer(0.07, false).timeout
	mitgebracht.clear()
	_laeuft = false
	await get_tree().create_timer(0.35, false).timeout
	if phase == "packen":
		_neu_rechnen()

func _fliege_zur_kasse(id: int, i := 0) -> void:
	var k := wagen.ding(id)
	var p := lauf.verkaufe(id)
	plan = lauf.ladung
	if k == null:
		return
	wagen.knoten.erase(id)
	k.marke = false
	k.queue_redraw()
	k.z_index = 8
	wagen.zahl(k.position + k.groesse() / 2.0, p)
	var tw := k.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(k, "global_position", Vector2(Stil.b - 76, 14), 0.38)
	tw.tween_property(k, "scale", Vector2(0.5, 0.5), 0.38)
	tw.chain().tween_callback(func() -> void:
		ton.spiel("muenze", -2, 1.0 + i * 0.03)
		k.queue_free())

# --- Vorschau ------------------------------------------------------------

func rechne(l: Ladung, fall: String) -> Dictionary:
	var k := l.kopie()
	var staende: Array = [k.kopie()]
	var logs: Array = []
	while k.stunde < int(f.std):
		logs.append(k.schritt(lauf.ereignis(f, k.stunde + 1, fall)))
		staende.append(k.kopie())
	return {"staende": staende, "logs": logs}

func _neu_rechnen(l: Ladung = plan) -> void:
	verlauf.clear()
	for fall: String in faelle():
		verlauf[fall] = rechne(l, fall)
	_zeige_auftrag()
	_zeige()

func _zeige_auftrag() -> void:
	seiten.enden = faelle().map(func(x: String) -> Ladung: return verlauf[x].staende.back())
	seiten.erloes = seiten.enden.map(func(e: Ladung) -> int: return lauf.erloes(e, f)) if not lauf.zahltag() else []
	_theke()
	_knoepfe()

func _zeige() -> void:
	var fall: String = zeit.fall if verlauf.has(zeit.fall) else faelle()[0]
	var v: Dictionary = verlauf[fall]
	var i: int = zeit.zeige - v.staende[0].stunde
	var l: Ladung = v.staende[clampi(i, 0, v.staende.size() - 1)]
	var s := {}
	for id: int in l.dinge:
		s[id] = _schicksal(id, l.dinge[id].art, v, clampi(i, 0, v.staende.size() - 1))
	wagen.marken = phase != "fahren" and lehre.zeigt("marken")
	wagen.zeige(l, s)
	wagen.warnfelder = []
	wagen.warnzeichen = ""
	var std := l.stunde + 1            # das nächste Ereignis der Strecke, mit den Feldern, die es trifft
	while std <= int(f.std) and lauf.ereignis(f, std, fall) == "":
		std += 1
	if std <= int(f.std) and (phase == "packen" or std == l.stunde + 1):
		var e := lauf.ereignis(f, std, fall)
		wagen.warnzeichen = e
		if e in ["regen", "sonne", "frost"]:
			for x in l.b:
				wagen.warnfelder.append(Vector2i(x, l.h - 1 if e == "frost" else 0))
		elif e == "raeuber" and not lauf.umbauten.has("geheimfach"):
			for y in l.h:
				wagen.warnfelder.append(Vector2i(0, y))
	if not lehre.zeigt("zeit"):
		wagen.warnfelder = []
	_greifer_pfeile(l)

func _schicksal(id: int, art: String, v: Dictionary, ab: int) -> String:
	var start := art
	for i in range(ab, v.logs.size()):
		for e: Dictionary in v.logs[i]:
			if e.t == "wandel" and e.id == id:
				if e.neu.is_empty():
					return "" if Ladung.wert(start) < 4 else "weg"
				id = e.neu[0]
				art = e.dinge[0].art
			elif e.t == "bau" and (e.a.id == id or e.b.id == id):
				id = e.ding.id
				art = e.ding.art
			elif e.t == "frass" and e.id == id:
				return "weg"
			elif (e.t == "knall" and e.weg.has(id)) or (e.t == "raub" and e.id == id):
				return "weg"
	return "" if art == start or Ladung.stoff(start).get("lose", false) else art

func _greifer_pfeile(l: Ladung) -> void:
	wagen.greifer_zeigen = []
	if griff.is_empty() and _drueber != 0 and l.dinge.has(_drueber) and l.dinge[_drueber].art == "greifer":
		var t: Dictionary = l.dinge[_drueber]
		var r: Vector2i = Ladung.RICHTUNG[t.d % 4]
		wagen.greifer_zeigen = [[Vector2i(t.x, t.y) + r, Vector2i(t.x, t.y) - r]]

func _zeit_gewaehlt(s: int) -> void:
	zeit.zeige = s
	ton.spiel("tick", 0, 0.8 + s * 0.06)
	_zeige()
	Probe.notiere("vorschau", {"std": s})

func _fall_gewaehlt(x: String) -> void:
	zeit.fall = x
	ton.spiel("klick")
	_zeige()

# --- Bedienung -------------------------------------------------------------

func _darf() -> bool:
	return (phase == "packen" and not _laeuft) or (phase == "halt" and haende > 0)

func _input(e: InputEvent) -> void:
	if not visible or phase == "ende" or phase == "zu":
		return
	if e is InputEventMouse:
		_maus = e.position
	if griff.is_empty() and phase != "fahren" and zeit.visible and zeit.eingabe(e):
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed and phase == "fahren":
				schnell = 2.5
			elif not e.pressed and phase == "fahren":
				schnell = 1.0
			elif e.pressed and griff.is_empty():
				_greife()
			elif e.pressed:
				_ablegen()
			elif not griff.is_empty() and (_maus.distance_to(_druck) > 4 or Time.get_ticks_msec() - _druckzeit > 260):
				_ablegen()
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			if not griff.is_empty():
				_drehe()
			elif phase == "packen" and not _laeuft:
				_verkaufe_bei(_maus)
		elif (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN) and e.pressed and griff.is_empty() and phase != "fahren" and zeit.visible:
			var s := clampi(zeit.zeige + (1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1), zeit.jetzt, zeit.std)
			if s != zeit.zeige:
				_zeit_gewaehlt(s)
	elif e is InputEventMouseMotion:
		_bewegt()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_R:
			if not griff.is_empty():
				_drehe()
			else:
				_drehe_liegendes()
		elif e.keycode == KEY_Z and e.ctrl_pressed:
			_rueckgaengig()
		elif e.keycode == KEY_SPACE:
			if phase == "fahren" and haende > 0:
				_halt_will = true
			elif phase == "halt":
				_los()

func _auf_stunde_null() -> void:
	if zeit.zeige != zeit.jetzt:
		zeit.zeige = zeit.jetzt
		_zeige()

func _greife() -> void:
	if phase == "packen" and not _laeuft:
		var z := seiten.ziel_bei(_maus)
		if z >= 0:
			ton.spiel("klick")
			waehle(z)
			lehre.gewaehlt()
			Probe.notiere("ziel", {"name": f.name})
			return
	if not _darf():
		return
	var a := seiten.art_bei(_maus) if phase == "packen" else ""
	var p := wagen.feld_bei(_maus)
	_auf_stunde_null()
	if a != "":
		var w := _bestand(a)
		if w[1] <= 0:
			return
		if lauf.gold < int(w[2]):
			seiten.zu_teuer()
			ton.spiel("nein")
			return
		if a == "ausbau":
			_merke()
			lauf.baue_aus()
			ton.spiel("greifer")
			ton.spiel("medaille", -4)
			Probe.notiere("ausbau", {"b": lauf.ladung.b, "h": lauf.ladung.h})
			groesse_neu.emit()
			return
		var fo := Ladung.form(a, 0)
		griff = {"art": a, "d": 0, "id": 0, "versatz": Vector2(fo) * wagen.zelle / 2.0}
	elif plan.bei(p) != 0:
		var t: Dictionary = plan.dinge[plan.bei(p)]
		if (phase == "halt" and Ladung.stoff(t.art).get("lose", false)) or (lehre.aktiv() and Ladung.stoff(t.art).get("geraet", false)):
			ton.spiel("nein")
			return
		griff = {"art": t.art, "d": t.d, "id": t.id, "versatz": _maus - wagen.position - Vector2(t.x, t.y) * wagen.zelle}
		wagen.ding(t.id).blass = true
		wagen.ding(t.id).queue_redraw()
	else:
		return
	_druck = _maus
	_druckzeit = Time.get_ticks_msec()
	_letzte_zelle = Vector3i(-99, 0, 0)
	hinweis.zeige("", _maus)
	hand = Ding.neu(griff.art, griff.d, wagen.zelle)
	hand.gehalten = true
	hand.z_index = 10
	add_child(hand)
	ton.spiel("nimm")
	_knoepfe()
	_bewegt()

func _ziel() -> Vector2i:
	var fo := Vector2(Ladung.form(griff.art, griff.d)) * wagen.zelle
	var ecke: Vector2 = _maus - griff.versatz + Vector2(wagen.zelle, wagen.zelle) / 2.0
	var p := wagen.feld_bei(ecke)
	var im := Rect2(wagen._basis - Vector2(12, 12), Vector2(plan.b, plan.h) * wagen.zelle + Vector2(24, 24))
	if not im.has_point(_maus):
		return Vector2i(-99, -99)
	return Vector2i(clampi(p.x, 0, plan.b - int(fo.x / wagen.zelle + 0.5)), clampi(p.y, 0, plan.h - int(fo.y / wagen.zelle + 0.5)))

func _ueber_theke() -> bool:
	return phase == "packen" and _maus.y > Stil.h - 60

func _verkaufbar(id: int) -> bool:
	var s := Ladung.stoff(plan.dinge[id].art)
	return not s.get("boss", false) and (lauf.gekauft.has(id) or s.get("geraet", false) or Ladung.wert(plan.dinge[id].art) > 0)

## Führt das Ablegen auf einer Kopie aus. Gibt null, wenn es nicht geht. Außerhalb: am Halt hinauswerfen.
func _probe_ablage(z: Vector2i) -> Variant:
	var k := plan.kopie()
	if z.x == -99:
		if griff.id == 0 or (phase == "halt" and (Ladung.stoff(griff.art).get("geraet", false) or Ladung.stoff(griff.art).get("boss", false))):
			return null
		if phase == "packen" and not _ueber_theke():
			return null
		k.nimm(griff.id)
		return k
	if griff.id == 0:
		return k if k.lege(griff.art, z.x, z.y, griff.d) != 0 else null
	return k if k.bewege(griff.id, z.x, z.y, griff.d) else null

func _bewegt() -> void:
	if griff.is_empty():
		seiten.drueber = seiten.art_bei(_maus) if phase == "packen" else ""
		return
	hand.position = _maus - griff.versatz
	hand.d = griff.d
	hand.queue_redraw()
	var z := _ziel()
	var s := Vector3i(z.x, z.y, griff.d)
	if s == _letzte_zelle:
		return
	_letzte_zelle = s
	var k: Variant = _probe_ablage(z)
	if z.x == -99:
		wagen.hervor = {}
	else:
		var felder: Array = Ladung.felder_von(griff.art, z.x, z.y, griff.d)
		var belegt := felder.any(func(p: Vector2i) -> bool: return plan.bei(p) != 0 and plan.bei(p) != griff.id)
		wagen.hervor = {"felder": felder, "farbe": Stil.ROT if k == null else Stil.GOLD if belegt else Stil.GRUEN}
	# Vorschau mit der probeweisen Ablage: Auftrag, Erlös und Einflüsse rechnen sofort mit.
	var l: Ladung = k if k != null else plan
	verlauf.clear()
	for x: String in faelle():
		verlauf[x] = rechne(l, x)
	seiten.enden = faelle().map(func(x: String) -> Ladung: return verlauf[x].staende.back())
	seiten.erloes = seiten.enden.map(func(q: Ladung) -> int: return lauf.erloes(q, f)) if not lauf.zahltag() else []
	wagen.einfluss = l.einfluesse()
	wagen.greifer_zeigen = []
	if griff.art == "greifer" and z.x != -99:
		var r: Vector2i = Ladung.RICHTUNG[griff.d % 4]
		wagen.greifer_zeigen = [[z + r, z - r]]

func _drehe() -> void:
	var fo := Ladung.form(griff.art, 0)
	if fo.x == fo.y and griff.art != "greifer":
		return
	griff.d = (griff.d + 1) % (4 if griff.art == "greifer" else 2)
	griff.versatz = Vector2(Ladung.form(griff.art, griff.d)) * wagen.zelle / 2.0
	ton.spiel("dreh")
	_letzte_zelle = Vector3i(-99, 0, 0)
	_bewegt()

func _drehe_liegendes() -> void:
	if not _darf():
		return
	var id := plan.bei(wagen.feld_bei(_maus))
	if id == 0:
		return
	_auf_stunde_null()
	var t: Dictionary = plan.dinge[id]
	var fo := Ladung.form(t.art, 0)
	if fo.x == fo.y and t.art != "greifer":
		return
	var k := plan.kopie()
	if k.bewege(id, t.x, t.y, (t.d + 1) % (4 if t.art == "greifer" else 2)):
		_uebernimm(k)
		ton.spiel("dreh")
	else:
		ton.spiel("nein")

func _loslassen() -> void:
	if hand:
		hand.queue_free()
		hand = null
	griff = {}
	wagen.hervor = {}
	for k: Ding in wagen.knoten.values():
		if k.blass:
			k.blass = false
			k.queue_redraw()

func _ablegen() -> void:
	var z := _ziel()
	var k: Variant = _probe_ablage(z)
	var g := griff
	var theke := z.x == -99 and _ueber_theke()
	var unveraendert: bool = g.id != 0 and z.x != -99 and k != null and str(k.dinge) == str(plan.dinge)
	_loslassen()
	if theke and g.id != 0:                      # über der Theke losgelassen: verkaufen
		if _verkaufbar(g.id):
			_merke()
			var p := lauf.verkaufe(g.id)
			plan = lauf.ladung
			mitgebracht.erase(g.id)
			ton.spiel("muenze")
			wagen.entferne(g.id)
			wagen.zahl(_maus - wagen.position - Vector2(0, 12), p)
			Probe.notiere("verkauf", {"art": g.art, "p": p})
		elif Ladung.wert(g.art) == 0 and not Ladung.stoff(g.art).get("boss", false):
			_merke()
			lauf.ladung.nimm(g.id)               # Abfall: weg damit
			ton.spiel("nimm")
		else:
			ton.spiel("nein")
		_neu_rechnen()
		return
	if k == null or unveraendert:
		if k == null and z.x != -99:
			ton.spiel("nein")
		_neu_rechnen()
		return
	_uebernimm(k)
	if g.id == 0:
		var neu: int = lauf.ladung.naechste_id - 1
		if g.art != f.get("boss", ""):
			lauf.kaufe(g.art, neu)
			ton.spiel("muenze", -8, 0.8)
			Probe.notiere("kauf", {"art": g.art})
		_zeige_auftrag()
	ton.spiel("lege" if z.x != -99 else "nimm", 0, 0.85 if Ladung.form(g.art, 0) != Vector2i.ONE else 1.0)
	if z.x != -99:
		for id: int in plan.dinge:
			if plan.dinge[id].x == z.x and plan.dinge[id].y == z.y:
				wagen.aufgesetzt(id)
				break

func _merke() -> void:
	_alt.append(lauf.sichere() if phase == "packen" else plan)
	if _alt.size() > 60:
		_alt.pop_front()

func _uebernimm(k: Ladung) -> void:
	_merke()
	plan = k
	lauf.ladung = k
	_zuege += 1
	if phase == "halt":
		haende -= 1
		seiten.haende = haende
		Probe.notiere("handgriff", {"std": plan.stunde})
	_neu_rechnen()

func _rueckgaengig() -> void:
	if _alt.is_empty() or not griff.is_empty() or phase == "fahren" or _laeuft:
		return
	var a: Variant = _alt.pop_back()
	ton.spiel("nimm")
	if a is Ladung:
		plan = a
		lauf.ladung = a
		haende += 1
		seiten.haende = haende
	else:
		var wahl := lauf.wahl
		var gross := lauf.ausbau
		var l := Lauf.lade(a)
		for q: String in ["gold", "satt", "ort", "gekauft", "bilanz", "ladung", "ausbau"]:
			lauf.set(q, l.get(q))
		lauf.wahl = wahl
		lauf.ladung.umbauten = lauf.umbauten
		plan = lauf.ladung
		if gross != lauf.ausbau:
			groesse_neu.emit()
			return
	_auf_stunde_null()
	_neu_rechnen()

## Rechtsklick: verkaufen, oder frisch Gekauftes zurückgeben.
func _verkaufe_bei(p: Vector2) -> void:
	var id := plan.bei(wagen.feld_bei(p))
	if id == 0 or not _verkaufbar(id) or (lehre.aktiv() and Ladung.stoff(plan.dinge[id].art).get("geraet", false)):
		return
	_auf_stunde_null()
	_merke()
	mitgebracht.erase(id)
	_fliege_zur_kasse(id)
	_neu_rechnen()

func _process(dt: float) -> void:
	if visible and lauf:
		var weit := smoothstep(0.0, 1.0, _blick)
		_blick = move_toward(_blick, 0.0 if phase == "packen" else 1.0, dt * 1.1)
		wagen.blick = weit
		szene.blick = weit
		szene.strasse = wagen.strassenhoehe()
		szene.glut = 0.35 + 0.5 * wagen.hitze
		szene.licht_ort = Vector2(wagen._basis.x + plan.b * 16.0, 26)
		zeit.weit = weit
		for q: Button in [knopf_los, knopf_halt]:
			q.position = Vector2(Stil.b - 90, Stil.h - 32 + roundf(1.0 * weit))
		knopf_verkauf.position = Vector2(Stil.b - 90, Stil.h - 90)
		if phase in ["fahren", "halt"]:
			szene.zeit_ziel = float(zeit.zeige) / maxf(1.0, zeit.std)
		elif phase == "packen":
			szene.zeit_ziel = float(zeit.zeige) / maxf(1.0, zeit.std) if zeit.zeige > 0 else 0.0
	if not visible or not griff.is_empty() or phase == "ende" or phase == "zu" or lauf == null:
		return
	var a := seiten.art_bei(_maus) if phase == "packen" else ""
	var u := seiten.umbau_bei(_maus)
	var id := 0
	var p := wagen.feld_bei(_maus)
	if a == "" and p.x >= 0 and p.y >= 0 and p.x < plan.b and p.y < plan.h:
		for i: int in wagen.knoten:
			var k: Ding = wagen.knoten[i]
			if Rect2(k.position, k.groesse()).has_point(_maus - wagen.position):
				id = i
				a = k.art
	var will := seiten.will_bei(_maus) if a == "" and lehre.zeigt("links") else ""
	var erkl: Array = _erklaere(_maus) if a == "" and will == "" and u == "" else []
	seiten.weg_zu = Hinweis.rohstoffe(will) if will != "" else []
	var schluessel: int = id if id != 0 else -(a + u + will + ("" if erkl.is_empty() else String(erkl[0]))).hash()
	if schluessel != _drueber:
		_drueber = schluessel
		_seit = 0
		hinweis.zeige("", _maus)
		if phase != "fahren":
			_zeige()
	elif phase != "fahren" and (a != "" or u != "" or will != "" or not erkl.is_empty()):
		_seit += dt
		if _seit > (0.25 if will == "" else 0.1) and hinweis.art == "":
			if u != "":
				hinweis.zeige_text(Lauf.daten().umbauten[u][0], Lauf.daten().umbauten[u][1], _maus + Vector2(-160, 60))
			elif will != "":
				hinweis.zeige_rezept(will, Vector2(92, 170), lauf.preis(will, f))
			elif not erkl.is_empty():
				hinweis.zeige_text(erkl[0], erkl[1], _maus)
			elif a == "ausbau":
				hinweis.zeige_text("Anbau", "%d mal %d Felder. Der neue Platz ist sofort da." % [int(lauf.naechster_ausbau()[0]), int(lauf.naechster_ausbau()[1])], _maus)
			else:
				var ware: bool = not Ladung.stoff(a).get("geraet", false) and Ladung.wert(a) > 0
				var hier := -1
				if ware and phase == "packen" and id != 0 and plan.dinge.has(id):
					hier = lauf.rueckgabe(id)
				hinweis.zeige(a, _maus if id == 0 else Vector2(wagen._basis.x + plan.b * wagen.zelle + 6, wagen._basis.y + 92), hier, lauf.preis(a, f) if ware and not lauf.zahltag() else -1)

## Jedes Stück der Oberfläche sagt auf Nachfrage, was es ist.
func _erklaere(p: Vector2) -> Array:
	if phase == "packen" and knopf_verkauf.visible and Rect2(knopf_verkauf.position, knopf_verkauf.size).has_point(p):
		return ["Verkaufen", "Verkauft alles Fertige aus dem Wagen auf einmal. Geräte und Rohstoffe behältst du."]
	if zeit.visible and absf(p.y - zeit.y()) < 11:
		for std: Variant in zeit.fest:
			if absf(p.x - zeit.x_von(int(std) - 0.5)) < 11:
				return Lehre.EREIGNIS[zeit.fest[std]]
		if not zeit.ereignis.is_empty():
			for x: String in ["a", "b"]:
				if p.distance_to(zeit.icon_platz(x)) < 11 and (zeit.bekannt == "" or zeit.bekannt == x):
					return [Lehre.EREIGNIS[zeit.ereignis[x]][0] + ("?" if zeit.bekannt == "" else ""), Lehre.EREIGNIS[zeit.ereignis[x]][1]]
		if p.x < zeit.x_von(zeit.std) + 8:
			return ["Die Strecke", "Jeder Punkt ist eine Stunde. Zieh daran, dann siehst du die Ladung zu dieser Zeit."]
	return seiten.erklaere(p)

# --- Fahren ------------------------------------------------------------------

func _los() -> void:
	if not griff.is_empty() or _laeuft:
		return
	hinweis.zeige("", _maus)
	if phase == "halt":
		weiter.emit()
		return
	if phase != "packen":
		return
	if lauf.zahltag():
		if lauf.gold >= lauf.schuld():
			zahlen.emit()
		else:
			pleite.emit()
		return
	Probe.notiere("abfahrt", {"ziel": f.name, "packzeit": snappedf((Time.get_ticks_msec() - _beginn) / 1000.0, 0.1), "zuege": _zuege, "gold": lauf.gold, "erloes": seiten.erloes, "packung": Probe.packung(plan)})
	_fahre()

func _warte(s: float) -> void:
	await get_tree().create_timer(s / schnell, false).timeout

func _fahre() -> void:
	phase = "fahren"
	ausgang = "a" if randf() < 0.5 else "b"
	_alt.clear()
	_auf_stunde_null()
	lauf.abfahrt()
	mitgebracht.clear()
	blase.weg()
	zeit.frei = false
	seiten.unterwegs = true
	_knoepfe()
	_zeige()
	ton.spiel("pfiff")
	ton.musik("musik_fahrt")
	wagen.faehrt = true
	create_tween().tween_property(szene, "tempo", 70.0, 1.0)
	await _warte(0.8)
	szene.gegend = f.gegend
	while plan.stunde < int(f.std):
		if f.has("ereignis") and zeit.bekannt == "" and plan.stunde >= int(f.ereignis.std) - 2:
			zeit.bekannt = ausgang
			zeit.fall = ausgang
			_neu_rechnen()
			ton.spiel("ausguck")
			wagen.melde("z_" + f.ereignis[ausgang])
			await _warte(0.5)
			if haende > 0:
				_halt_will = true
		if _halt_will and haende > 0:
			await _halte()
		_halt_will = false
		await _stunde()
	await _ankunft()

func _halte() -> void:
	phase = "halt"
	ton.spiel("halt")
	wagen.faehrt = false
	zeit.frei = true
	_drueber = 0
	_alt.clear()
	create_tween().tween_property(szene, "tempo", 0.0, 0.35)
	_knoepfe()
	_neu_rechnen()
	await weiter
	_alt.clear()
	_auf_stunde_null()
	phase = "fahren"
	zeit.frei = false
	wagen.faehrt = true
	ton.spiel("klick")
	create_tween().tween_property(szene, "tempo", 70.0, 0.5)
	_knoepfe()

const KLANG := {"glut": "glut", "stahl": "stahl", "wasser": "schmelz", "kohle": "knister", "brand": "glut", "rauchfleisch": "lecker", "braten": "lecker", "trockenpilz": "pilz", "roheisen": "lege", "faul": "bah", "schlamm": "bah", "asche": "puff", "glas": "stahl", "glutstein": "glut", "froststein": "stahl", "eis": "schmelz"}

func _stunde() -> void:
	var e := lauf.ereignis(f, plan.stunde + 1, ausgang)
	ton.spiel("stunde")
	if e != "":
		szene.wetter = e if e == "regen" or e == "sonne" else ""
		ton.spiel({"regen": "regen", "sonne": "sonne", "schlagloch": "rumpel", "raeuber": "raeuber", "frost": "stahl"}[e])
		if e == "schlagloch":
			wagen.beben(6)
		await _warte(0.35)
	elif szene.wetter != "":
		szene.wetter = ""
		szene.queue_redraw()
	if e == "frost":
		for i in 90:
			wagen.koerner.neu(Koerner.SCHNEE, Vector2(randf() * plan.b * 32, (plan.h - 1) * 32 + randf() * 30), Vector2(randf_range(-20, 20), -8), randf_range(0.6, 1.6), Color("bcd7e2") if i % 2 else Color("ece8e6"))
	if plan.zaehle("sturm") > 0 and plan.stunde % 2 == 1:
		ton.spiel("raeuber", -4, 1.4)
		wagen.beben(4)
	var log := plan.schritt(e)
	zeit.jetzt = plan.stunde
	zeit.zeige = plan.stunde
	wagen.warnfelder = []
	for z: Dictionary in log:      # Luft holen
		if z.t == "wandel" and wagen.ding(z.id):
			wagen.ding(z.id).spanne()
	await _warte(0.26)
	var n := 0
	for z: Dictionary in log:
		var w := _spiele(z, n)
		if w > 0:
			n += 1
			await _warte(maxf(0.05, w - n * 0.006))
	_neu_rechnen()
	await _warte(maxf(0.18, 0.62 - n * 0.07))

## Ein Ereignis aus dem Protokoll sichtbar machen. Rückgabe: Pause danach.
func _spiele(z: Dictionary, n: int) -> float:
	match z.t:
		"wandel":
			wagen.verwandle(z)
			if z.dinge.is_empty():
				ton.spiel("puff", -8)
				return 0.12
			var neu: String = z.dinge[0].art
			_lerne(neu)
			ton.spiel(KLANG.get(neu, "klick"), 0, 1.0 + minf(n, 8) * 0.045)
			if neu == "stahl":
				ton.spiel("zisch", -6)
			if neu == "stahl" or neu == "rauchfleisch":
				_stocke(0.07)
				return 0.30
			return 0.17
		"neu":
			wagen.erscheine({"id": z.id, "art": z.art, "x": z.x, "y": z.y, "d": 0})
			ton.spiel("puff" if z.art == "rauch" else "pilz", -3)
			return 0.12
		"griff":
			ton.spiel("greifer")
			wagen.schwinge(z)
			return 0.44
		"bau":
			ton.spiel("greifer")
			get_tree().create_timer(0.44, false).timeout.connect(func() -> void: ton.spiel("medaille", -6, 1.2))
			wagen.baue(z)
			_lerne(z.ding.art)
			return 0.85
		"frass":
			ton.spiel("bah", 0, 0.6)
			wagen.friss(z)
			return 0.5
		"strom":
			wagen.stroeme(z.id, Vector2i(z.x, z.y))
			return 0.06
		"rutsch":
			_schiebe(z.id, Vector2(z.x, z.y), 0.16)
			return 0.03
		"raub":
			var k := wagen.ding(z.id)
			if k:
				wagen.knoten.erase(z.id)
				wagen.raube(k)
			return 0.75
		"knall":
			wagen.knall(z)
			_stocke(0.11)
			ton.spiel("knall", 3)
			return 0.45
	return 0.0

## Kurzer Stillstand, damit ein großer Moment sitzt.
func _stocke(s: float) -> void:
	Engine.time_scale = 0.06
	await get_tree().create_timer(s, true, false, true).timeout
	Engine.time_scale = 1.0

func _schiebe(id: int, feld: Vector2, dauer: float) -> void:
	var k := wagen.ding(id)
	if k:
		k.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(k, "position", feld * wagen.zelle, dauer)

## Zum ersten Mal hergestellt: kommt ins Frachtbuch.
func _lerne(art: String) -> void:
	if Ladung.wert(art) > 0 and not kennt.has(art):
		kennt[art] = true
		entdeckt.emit(art)
		wagen.lerne(Ladung.stoff(art).name)

func _ankunft() -> void:
	phase = "ende"
	schnell = 1.0
	_knoepfe()
	wagen.einfluss = []
	create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(szene, "tempo", 0.0, 2.6)
	szene.stadt(f.bau, true)
	await _warte(2.0)
	ton.spiel("halt")
	wagen.faehrt = false
	await _warte(0.6)
	var boss_art: String = f.get("boss", "")
	var a := lauf.ankunft()
	lauf.ladung = plan
	for id: int in wagen.knoten.keys():
		var k: Ding = wagen.knoten[id]
		if not plan.dinge.has(id):
			if k.art == boss_art:
				k.create_tween().tween_property(k, "position:y", k.position.y - 150, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
				wagen.knoten.erase(id)
				get_tree().create_timer(0.75, false).timeout.connect(k.queue_free)
			else:
				wagen.koerner.dampf(k.position + Vector2(16, 20), 20, 12.0)
				wagen.entferne(id)
	for q: Array in [["Auftrag", a.auftrag], ["Lohn", a.lohn]]:
		if q[1] > 0:
			ton.spiel("medaille")
			wagen.lerne("%s  +%d" % q, false)
			await _warte(0.9)
	if a.boss_tot:
		ton.spiel("geplatzt")
	mitgebracht.clear()
	for id: int in plan.dinge:
		mitgebracht[id] = true
	Probe.notiere("ankunft", {"ort": lauf.ort.name, "gold": lauf.gold, "auftrag": a.auftrag, "lohn": a.lohn, "haende_uebrig": haende, "ereignis": ausgang if f.has("ereignis") else ""})
	blase.sage(lauf.ort.kunde, lauf.ort.spruch if not a.boss_tot else "Das sollte noch leben. Dafür zahle ich nichts.")
	halte_markt()
	angekommen.emit()

func schliesse() -> void:
	phase = "zu"
	visible = false

## Sprechblase der Leute am Halt.
class Blase extends Node2D:
	var kunde := ""
	var text := ""
	var t := 0.0
	func sage(k: String, x: String) -> void:
		kunde = k
		text = x
		t = 0.0
		visible = true
	func weg() -> void:
		visible = false
	func _process(dt: float) -> void:
		t += dt
		if t > 7.0:
			visible = false
		queue_redraw()
	func _draw() -> void:
		if text == "":
			return
		var w := 150.0
		var n := Stil.absatz(self, text, Vector2.ZERO, w - 44, 19, Color.WHITE, false, true)
		var g := Vector2(w, maxf(34, n * 14 + 12))
		var o := Vector2(Stil.b - 116 - w, 6 - roundf(maxf(0.0, 0.25 - t) * 160.0))
		draw_style_box(Stil.flaeche("u_papier", 10), Rect2(o, g))
		draw_rect(Rect2(o + Vector2(7, 5), Vector2(26, 26)), Stil.TINTE)
		draw_texture(Stil.bild("q_" + kunde), o + Vector2(8, 6))
		var da := text.substr(0, int(t * 38.0))
		Stil.absatz(self, da, o + Vector2(38, 12), w - 44, 19, Color("34101a"))
