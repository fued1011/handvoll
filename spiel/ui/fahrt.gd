class_name Fahrt
extends Node2D
## Eine Fahrt: packen, losfahren, retten, ankommen. Alle Regeln kommen aus Ladung, hier wird nur gezeigt und bedient.
signal fertig(ergebnis: Dictionary)

var ton: Ton
var szene: Szene
var wagen := Wagen.new()
var zeit := Zeitleiste.new()
var seiten := Seiten.new()
var hinweis := Hinweis.new()
var hand: Ding = null
var knopf_los := Stil.knopf("Losfahren", true)
var knopf_halt := Stil.knopf("Halt")

var f: Dictionary = {}
var plan: Ladung            # Stand beim Packen (Stunde 0) oder jetzige Ladung unterwegs
var rampe := {}
var phase := "zu"           # packen, fahren, halt, ende, zu
var ausgang := ""           # welcher Ereignisfall wirklich eintritt
var haende := 3
var verlauf := {}           # Fall -> {staende: [Ladung], logs: [Array]}
var griff := {}             # gehaltenes Ding: {art, d, id (0 = von der Rampe), versatz}
var _druck := Vector2.ZERO
var _druckzeit := 0
var _maus := Vector2.ZERO
var _alt: Array = []        # Rückgängig: [[plan, rampe]]
var _halt_will := false
var _letzte_zelle := Vector3i(-99, 0, 0)
var _drueber := 0
var _seit := 0.0
var _beginn := 0
var _zuege := 0
var schnell := 1.0
var _blick := 0.0
var letzte_packung: Ladung = null
var geste := Geste.new()
signal weiter

func _ready() -> void:
	for n: Node in [wagen, seiten, zeit]:
		add_child(n)
	add_child(knopf_los)
	add_child(knopf_halt)
	add_child(hinweis)
	add_child(geste)
	geste.fahrt = self
	# Der Vordergrund der Landschaft liegt auf Ebene 3: Wagen darunter, Bedienung darüber.
	for q: Array in [[seiten, 4], [zeit, 5], [knopf_los, 6], [knopf_halt, 6], [hinweis, 12], [geste, 20]]:
		q[0].z_index = q[1]
	hinweis.visible = false
	knopf_los.position = Vector2(1586, 742)
	knopf_los.custom_minimum_size = Vector2(310, 104)
	knopf_halt.position = Vector2(1586, 742)
	knopf_halt.custom_minimum_size = Vector2(310, 104)
	knopf_los.pressed.connect(_los)
	knopf_halt.pressed.connect(func() -> void: _halt_will = true; ton.spiel("klick"))
	zeit.gewaehlt.connect(_zeit_gewaehlt)
	zeit.fall_gewaehlt.connect(_fall_gewaehlt)
	visible = false

func faelle() -> Array:
	if not f.has("ereignis"):
		return ["a"]
	if zeit.bekannt != "":
		return [zeit.bekannt]
	return ["a", "b"]

func ereignis_um(std: int, fall: String) -> String:
	return f.ereignis[fall] if f.has("ereignis") and int(f.ereignis.std) == std else ""

func beginne(fahrt: Dictionary, titel := "", packung: Ladung = null) -> void:
	f = fahrt
	plan = Ladung.new(int(f.b), int(f.h))
	rampe = {}
	for a: String in f.rampe:
		rampe[a] = int(f.rampe[a])
	if packung != null:   # "Nochmal" beginnt mit der letzten Packung
		plan = packung.kopie()
		for a: String in rampe:
			rampe[a] -= plan.zaehle(a)
	ausgang = "a" if randf() < 0.5 else "b"
	haende = 3
	griff = {}
	_alt.clear()
	_zuege = 0
	_beginn = Time.get_ticks_msec()
	schnell = 1.0
	_halt_will = false
	zeit.std = int(f.std)
	zeit.zeige = 0
	zeit.jetzt = 0
	zeit.ereignis = f.get("ereignis", {})
	zeit.fall = "a"
	zeit.bekannt = ""
	zeit.frei = true
	szene.gegend = f.gegend
	szene.wetter = ""
	szene.tempo = 0
	szene.queue_redraw()
	wagen.richte(plan.b, plan.h)
	wagen.faehrt = false
	seiten.f = f
	seiten.titel = titel
	seiten.rampe = rampe
	seiten.rampe_an = true
	seiten.haende_sichtbar = false
	phase = "packen"
	visible = true
	ton.musik("musik_packen")
	_knoepfe()
	_neu_rechnen()
	Probe.notiere("packen", {"fahrt": f.name, "b": f.b, "h": f.h})

func _knoepfe() -> void:
	knopf_los.visible = phase == "packen" or phase == "halt"
	knopf_los.text = "Losfahren" if phase == "packen" else "Weiter"
	knopf_halt.visible = phase == "fahren"
	knopf_halt.disabled = haende <= 0

# --- Vorschau ------------------------------------------------------------

func rechne(l: Ladung, fall: String) -> Dictionary:
	var k := l.kopie()
	var staende: Array = [k.kopie()]
	var logs: Array = []
	while k.stunde < int(f.std):
		logs.append(k.schritt(ereignis_um(k.stunde + 1, fall)))
		staende.append(k.kopie())
	return {"staende": staende, "logs": logs}

func _neu_rechnen(l: Ladung = plan) -> void:
	verlauf.clear()
	for fall: String in faelle():
		verlauf[fall] = rechne(l, fall)
	_zeige_auftrag()
	_zeige()

func _zeige_auftrag() -> void:
	var enden: Array = faelle().map(func(x: String) -> Ladung: return verlauf[x].staende.back())
	seiten.erloes = enden.map(func(e: Ladung) -> int: return e.gesamtwert())
	seiten.auftrag = []
	for a: String in f.auftrag:
		seiten.auftrag.append([a, int(f.auftrag[a]), enden[0].zaehle(a), enden[-1].zaehle(a)])

func _zeige() -> void:
	var fall: String = zeit.fall if verlauf.has(zeit.fall) else faelle()[0]
	var v: Dictionary = verlauf[fall]
	var i: int = zeit.zeige - v.staende[0].stunde
	var l: Ladung = v.staende[clampi(i, 0, v.staende.size() - 1)]
	var s := {}
	for id: int in l.dinge:
		s[id] = _schicksal(id, l.dinge[id].art, v, clampi(i, 0, v.staende.size() - 1))
	wagen.zeige(l, s)
	wagen.warnfelder = []
	wagen.warnzeichen = ""
	if f.has("ereignis") and l.stunde < int(f.ereignis.std):
		var e: String = f.ereignis[fall]
		wagen.warnzeichen = e
		if (e == "regen" or e == "sonne") and l.stunde == int(f.ereignis.std) - 1 or phase == "packen" and (e == "regen" or e == "sonne"):
			for x in l.b:
				wagen.warnfelder.append(Vector2i(x, 0))
		elif e == "raeuber":
			for y in l.h:
				wagen.warnfelder.append(Vector2i(0, y))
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
	return phase == "packen" or (phase == "halt" and haende > 0)

func _input(e: InputEvent) -> void:
	if not visible or phase == "ende" or phase == "zu":
		return
	if e is InputEventMouse:
		_maus = e.position
	if griff.is_empty() and phase != "fahren" and zeit.eingabe(e):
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
			elif not griff.is_empty() and (_maus.distance_to(_druck) > 14 or Time.get_ticks_msec() - _druckzeit > 260):
				_ablegen()
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			if not griff.is_empty():
				_drehe()
			elif phase == "packen":
				_zurueck_auf_rampe()
		elif (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN) and e.pressed and griff.is_empty() and phase != "fahren":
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
	if not _darf():
		return
	var a := seiten.art_bei(_maus) if phase == "packen" else ""
	var p := wagen.feld_bei(_maus)
	_auf_stunde_null()
	if a != "" and rampe[a] > 0:
		var fo := Ladung.form(a, 0)
		griff = {"art": a, "d": 0, "id": 0, "versatz": Vector2(fo) * wagen.zelle / 2.0}
	elif plan.bei(p) != 0:
		var t: Dictionary = plan.dinge[plan.bei(p)]
		if phase == "halt" and Ladung.stoff(t.art).get("lose", false):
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
	_bewegt()

func _ziel() -> Vector2i:
	var fo := Vector2(Ladung.form(griff.art, griff.d)) * wagen.zelle
	var ecke: Vector2 = _maus - griff.versatz + Vector2(wagen.zelle, wagen.zelle) / 2.0
	var p := wagen.feld_bei(ecke)
	var im := Rect2(wagen._basis - Vector2(50, 50), Vector2(plan.b, plan.h) * wagen.zelle + Vector2(100, 100))
	if not im.has_point(_maus):
		return Vector2i(-99, -99)
	return Vector2i(clampi(p.x, 0, plan.b - int(fo.x / wagen.zelle + 0.5)), clampi(p.y, 0, plan.h - int(fo.y / wagen.zelle + 0.5)))

## Führt das Ablegen auf einer Kopie aus. Gibt null, wenn es nicht geht.
func _probe_ablage(z: Vector2i) -> Variant:
	var k := plan.kopie()
	if z.x == -99:
		if griff.id == 0:
			return null
		if phase == "halt" and Ladung.stoff(griff.art).get("geraet", false):
			return null
		k.nimm(griff.id)
		return k
	if griff.id == 0:
		if k.lege(griff.art, z.x, z.y, griff.d) != 0:
			return k
		var andere := {}
		for p in Ladung.felder_von(griff.art, z.x, z.y, griff.d):
			if k.bei(p) != 0:
				andere[k.bei(p)] = true
		if andere.size() == 1:
			k.nimm(andere.keys()[0])
			k.lege(griff.art, z.x, z.y, griff.d)
			return k
		return null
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
	_zeige_auftrag()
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
		_uebernimm(k, rampe.duplicate())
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
		k.blass = false

func _ablegen() -> void:
	var z := _ziel()
	var k: Variant = _probe_ablage(z)
	var g := griff
	var unveraendert: bool = g.id != 0 and z.x != -99 and k != null and str(k.dinge) == str(plan.dinge)
	_loslassen()
	if k == null or unveraendert:
		if k == null and z.x != -99:
			ton.spiel("nein")
		_neu_rechnen()
		return
	var r := rampe.duplicate()
	if phase == "packen":
		for a: String in f.rampe:
			r[a] = int(f.rampe[a]) - k.zaehle(a)
	_uebernimm(k, r)
	ton.spiel("lege" if z.x != -99 else "nimm", 0, 0.85 if Ladung.form(g.art, 0) != Vector2i.ONE else 1.0)
	if z.x != -99:
		for id: int in plan.dinge:
			if plan.dinge[id].x == z.x and plan.dinge[id].y == z.y:
				wagen._ploppe(wagen.ding(id))
				break

func _uebernimm(k: Ladung, r: Dictionary) -> void:
	_alt.append([plan, rampe, haende])
	plan = k
	rampe = r
	seiten.rampe = r
	_zuege += 1
	if phase == "halt":
		haende -= 1
		seiten.haende = haende
		Probe.notiere("handgriff", {"std": plan.stunde})
	_neu_rechnen()

func _rueckgaengig() -> void:
	if _alt.is_empty() or not griff.is_empty() or phase == "fahren":
		return
	var a: Array = _alt.pop_back()
	plan = a[0]
	rampe = a[1]
	haende = a[2]
	seiten.rampe = rampe
	seiten.haende = haende
	ton.spiel("nimm")
	_auf_stunde_null()
	_neu_rechnen()

func _zurueck_auf_rampe() -> void:
	var id := plan.bei(wagen.feld_bei(_maus))
	if id == 0:
		return
	_auf_stunde_null()
	var k := plan.kopie()
	var r := rampe.duplicate()
	r[k.dinge[id].art] += 1
	k.nimm(id)
	_uebernimm(k, r)
	ton.spiel("nimm")

func _process(dt: float) -> void:
	if visible:
		var weit := smoothstep(0.0, 1.0, _blick)
		_blick = move_toward(_blick, 0.0 if phase == "packen" else 1.0, dt * 1.1)
		wagen.blick = weit
		szene.blick = weit
		zeit.position.y = 178.0 * weit
		knopf_halt.position.y = 742 + 172 * weit
		knopf_los.position.y = 742 + 172 * weit
	if visible and phase != "ende":   # Der Himmel folgt der Stunde, auch in der Vorschau
		szene.zeit_ziel = float(zeit.zeige) / maxf(1.0, zeit.std)
	if not visible or not griff.is_empty() or phase == "ende" or phase == "zu":
		return
	var a := seiten.art_bei(_maus) if phase == "packen" else ""
	var id := 0
	var p := wagen.feld_bei(_maus)
	if a == "" and p.x >= 0 and p.y >= 0 and p.x < plan.b and p.y < plan.h:
		for i: int in wagen.knoten:
			var k: Ding = wagen.knoten[i]
			if Rect2(k.position, k.groesse()).has_point(_maus - wagen.position):
				id = i
				a = k.art
	var schluessel := id if id != 0 else -a.hash()
	if schluessel != _drueber:
		_drueber = schluessel
		_seit = 0
		hinweis.zeige("", _maus)
		if phase != "fahren":
			_zeige()
	elif a != "" and phase != "fahren":
		_seit += dt
		if _seit > 0.35 and hinweis.art == "":
			hinweis.zeige(a, _maus if id == 0 else Vector2(wagen._basis.x + plan.b * wagen.zelle + 10, 520))

# --- Fahren ------------------------------------------------------------------

func _los() -> void:
	if not griff.is_empty():
		return
	hinweis.zeige("", _maus)
	if phase == "halt":
		weiter.emit()
		return
	if phase != "packen":
		return
	if plan.dinge.is_empty():
		ton.spiel("nein")
		return
	letzte_packung = plan.kopie()
	Probe.notiere("abfahrt", {"fahrt": f.name, "packzeit": snappedf((Time.get_ticks_msec() - _beginn) / 1000.0, 0.1), "zuege": _zuege, "erloes": seiten.erloes, "packung": Probe.packung(plan)})
	_fahre()

func _warte(s: float) -> void:
	await get_tree().create_timer(s / schnell).timeout

func _fahre() -> void:
	phase = "fahren"
	_alt.clear()
	_auf_stunde_null()
	zeit.frei = false
	seiten.rampe_an = false
	seiten.haende_sichtbar = true
	seiten.haende = haende
	_knoepfe()
	ton.spiel("pfiff")
	ton.musik("musik_fahrt")
	wagen.faehrt = true
	create_tween().tween_property(szene, "tempo", 420.0, 1.0)
	await _warte(0.8)
	while plan.stunde < int(f.std):
		if f.has("ereignis") and zeit.bekannt == "" and plan.stunde >= int(f.ereignis.std) - 2:
			zeit.bekannt = ausgang
			zeit.fall = ausgang
			_neu_rechnen()
			ton.spiel("ausguck")
			wagen.blitz("z_" + f.ereignis[ausgang], Vector2(plan.b * wagen.zelle / 2.0, -110), 150)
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
	create_tween().tween_property(szene, "tempo", 420.0, 0.5)
	_knoepfe()

const KLANG := {"glut": "glut", "stahl": "stahl", "wasser": "schmelz", "kohle": "knister", "brand": "glut", "rauchfleisch": "lecker", "braten": "lecker", "trockenpilz": "pilz", "roheisen": "lege", "faul": "bah", "schlamm": "bah", "asche": "puff"}

func _stunde() -> void:
	var e := ereignis_um(plan.stunde + 1, ausgang)
	ton.spiel("stunde")
	if e != "":
		szene.wetter = e if e == "regen" or e == "sonne" else ""
		ton.spiel({"regen": "regen", "sonne": "sonne", "schlagloch": "rumpel", "raeuber": "raeuber"}[e])
		if e == "schlagloch":
			wagen.beben(16)
		await _warte(0.35)
	elif szene.wetter != "":
		szene.wetter = ""
		szene.queue_redraw()
	var log := plan.schritt(e)
	zeit.jetzt = plan.stunde
	zeit.zeige = plan.stunde
	wagen.warnfelder = []
	await _warte(0.22)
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
	var c := wagen.zelle
	match z.t:
		"wandel":
			wagen.entferne(z.id)
			var m := Vector2.ZERO
			for t: Dictionary in z.dinge:
				var k := wagen.setze_ding(t, true)
				m = k.position + k.groesse() / 2.0
			if z.dinge.is_empty():
				var p := (Vector2(z.x, z.y) + Vector2(0.5, 0.5)) * c
				wagen.stoss(p, Color(0.95, 0.97, 1, 0.7), 8, true, 14)
				ton.spiel("puff", -8)
				return 0.06
			var neu: String = z.dinge[0].art
			ton.spiel(KLANG.get(neu, "klick"), 0, 1.0 + minf(n, 8) * 0.045)
			match neu:
				"stahl":
					ton.spiel("zisch", -6)
					wagen.stoss(m, Color(1, 1, 1, 0.8), 12, true, 15)
					wagen.stoss(m, Color("cfeeff"), 14, false, 8)
				"glut", "brand", "kohle":
					wagen.stoss(m, Color("ffb03a"), 14, false, 8)
				"rauchfleisch", "braten", "trockenpilz":
					wagen.stoss(m, Stil.GOLD, 12, false, 8)
				"wasser":
					wagen.stoss(m, Color("8fd0f0"), 10, false, 8)
				"faul", "schlamm":
					wagen.stoss(m, Color("8a9a4a"), 8, true, 11)
			return 0.17
		"neu":
			wagen.setze_ding({"id": z.id, "art": z.art, "x": z.x, "y": z.y, "d": 0}, true)
			ton.spiel("puff" if z.art == "rauch" else "pilz", -3)
			return 0.1
		"griff":
			ton.spiel("greifer")
			_schiebe(z.id, Vector2(z.x, z.y), 0.2)
			if z.mit != 0:
				_schiebe(z.mit, Vector2(z.vx, z.vy), 0.2)
			return 0.22
		"strom", "rutsch":
			_schiebe(z.id, Vector2(z.x, z.y), 0.16)
			return 0.03
		"raub":
			var k := wagen.ding(z.id)
			if k:
				wagen.knoten.erase(z.id)
				var tw := k.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				tw.tween_property(k, "position", Vector2(-700, k.position.y - 160), 0.6)
				tw.tween_property(k, "rotation", -2.0, 0.6)
				tw.chain().tween_callback(k.queue_free)
			wagen.blitz("z_raeuber", Vector2(-90, (z.y + 0.5) * c), 170)
			return 0.5
		"knall":
			var p := (Vector2(z.x, z.y) + Vector2(0.5, 0.5)) * c
			for i: int in z.weg:
				wagen.entferne(i)
			wagen.blitz("knall", p, c * 3.4)
			wagen.stoss(p, Color("ff8a2a"), 40, false, 16)
			wagen.stoss(p, Color(0.2, 0.18, 0.17, 0.8), 18, true, 26)
			wagen.beben(24)
			ton.spiel("knall", 3)
			return 0.45
	return 0.0

func _schiebe(id: int, feld: Vector2, dauer: float) -> void:
	var k := wagen.ding(id)
	if k:
		k.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(k, "position", feld * wagen.zelle, dauer)

func _ankunft() -> void:
	phase = "ende"
	schnell = 1.0
	knopf_halt.visible = false
	wagen.einfluss = []
	ton.spiel("halt")
	create_tween().tween_property(szene, "tempo", 0.0, 0.6)
	await _warte(0.6)
	wagen.faehrt = false
	var ok: bool = seiten.auftrag.all(func(a: Array) -> bool: return a[2] >= a[1])
	var w := plan.gesamtwert()
	seiten.erloes = [0]
	var summe := 0
	var ids: Array = plan.dinge.keys().filter(func(i: int) -> bool: return Ladung.wert(plan.dinge[i].art) > 0)
	ids.sort_custom(func(a: int, b: int) -> bool: return Ladung.wert(plan.dinge[a].art) < Ladung.wert(plan.dinge[b].art))
	for i in ids.size():
		var k := wagen.ding(ids[i])
		k.schicksal = ""
		k.z_index = 8
		var tw := k.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(k, "global_position", Vector2(1715, 130), 0.42)
		tw.tween_property(k, "scale", Vector2(0.35, 0.35), 0.42)
		tw.chain().tween_callback(k.hide)
		await _warte(0.09)
		summe += Ladung.wert(plan.dinge[ids[i]].art)
		var stand := summe
		get_tree().create_timer(0.36).timeout.connect(func() -> void:
			seiten.erloes = [stand]
			ton.spiel("muenze", -2, 1.0 + i * 0.02))
	await _warte(0.8)
	var m := 0
	if ok:
		m = 1 + int(w >= int(f.medaillen[0])) + int(w >= int(f.medaillen[1]))
	ton.spiel("medaille" if ok else "geplatzt")
	Probe.notiere("ankunft", {"fahrt": f.name, "ok": ok, "wert": w, "medaille": m, "haende_uebrig": haende, "ereignis": ausgang if f.has("ereignis") else ""})
	fertig.emit({"ok": ok, "wert": w, "medaille": m})

func schliesse() -> void:
	phase = "zu"
	visible = false
