extends Control
## Kampfbildschirm: Schlachtfeld, Hand, Kraft, Stöße, "Runde beenden". Karten werden mit der Maus aufs Feld gezogen.

const Stil := preload("res://ui/stil.gd")
const Ton := preload("res://ui/ton.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Feld := preload("res://ui/feld.gd")
const Hand := preload("res://ui/hand.gd")
const Karte := preload("res://ui/karte.gd")
const Kraft := preload("res://ui/kraft.gd")
const Stoss := preload("res://ui/stoss.gd")
const Wirkung := preload("res://ui/wirkung.gd")
const Ablauf := preload("res://ui/ablauf.gd")

signal fertig                               # Kampf vorbei, Schlussmoment gezeigt
signal gespielt(karte: Dictionary, ziel: Dictionary)
signal runde_beendet(ansicht: Dictionary)
signal stoss_gewuenscht(titel: String, karten: Array)

var kampf: RefCounted
var kopf: Control = null
var feld: Control
var hand: Control
var kraft: Control
var stapel: Control
var ablage: Control
var wirkung: Control
var ablauf: Node
var knopf: Button
var zeile: Label
var runde := 0
var hand_ansichten: Array = []
var warteliste: Array = []
var gesperrt := true
var erster_kampf := false
var zieht: Control = null                   # Karte an der Maus
var zweit := {}                             # zweite Wahl bei "eigener_bahn": {uid, bahn}
var fenster_offen := false                  # Stapelansicht oder Meldung liegt darüber: keine Eingaben ans Feld
var gefahr_niederlage := false              # "Runde beenden" würde jetzt den Lauf beenden
var _knopf_schaedel: Array[Control] = []
var _zeit := 0.0
var _vorschau_ziel := {}
var _zieh_ort := Vector2.ZERO
var _zieh_mass := 1.0

func _init() -> void:
	size = Vector2(1920, 1080)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	feld = Feld.new()
	add_child(feld)
	kraft = Kraft.new()
	kraft.position = Vector2(40, 770)
	add_child(kraft)
	stapel = Stoss.new()
	stapel.position = Vector2(56, 920)
	stapel.tooltip_text = "Stapel|Von hier ziehst du."
	stapel.geklickt.connect(func() -> void: stoss_gewuenscht.emit("Stapel", kampf.ansicht().get("stapel_karten", [])))
	add_child(stapel)
	ablage = Stoss.new()
	ablage.ablage = true
	ablage.position = Vector2(1774, 920)
	ablage.tooltip_text = "Ablage|Ist der Stapel leer, wird sie gemischt."
	ablage.geklickt.connect(func() -> void: stoss_gewuenscht.emit("Ablage", kampf.ansicht().get("ablage_karten", [])))
	add_child(ablage)
	knopf = Stil.knopf("Runde beenden", true, 28)
	knopf.position = Vector2(1604, 806)
	knopf.size = Vector2(270, 78)
	knopf.pressed.connect(_runde_beenden)
	knopf.mouse_entered.connect(_knopf_vorschau.bind(true))
	knopf.mouse_exited.connect(_knopf_vorschau.bind(false))
	knopf.pivot_offset = knopf.size / 2.0
	add_child(knopf)
	for x: float in [58.0, 168.0]:                           # Schädel links und rechts am Knopf, nur wenn die Runde den Lauf beendet
		var z := Zeichen.neu("schaedel", 44, Stil.BEIN)
		z.position = Vector2(x, -52)                               # über dem Knopf, frei von Handkarten
		z.visible = false
		knopf.add_child(z)
		_knopf_schaedel.append(z)
	zeile = Stil.text("", 24, Stil.BEIN, 700)
	zeile.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	zeile.position = Vector2(460, 100)
	zeile.size = Vector2(1000, 34)
	add_child(zeile)
	hand = Hand.new()
	add_child(hand)
	wirkung = Wirkung.new()
	add_child(wirkung)
	ablauf = Ablauf.new(self)
	add_child(ablauf)

## Beginnt den Kampf: Auftakt des Kerns abspielen.
func starte(k: RefCounted, kopfleiste: Control = null, erster: bool = false) -> void:
	kampf = k
	kopf = kopfleiste
	erster_kampf = erster
	var ereignisse: Array = kampf.beginne()
	var a: Dictionary = kampf.ansicht()
	feld.setze_ort(a.get("hintergrund", ""), a.get("stufe", "kampf"), a.get("stimmung", ""))
	feld.dorf.setze(int(a.dorf_leben), int(a.dorf_leben_max))
	kraft.setze(0, int(a.kraft_max))
	stapel.setze(int(a.stapel) + a.hand.size())
	zeige_runde()
	if a.get("stufe", "kampf") != "kampf":
		wirkung.moment(str(a.get("name", "")).to_upper(), Stil.ROT if a.stufe == "haupt" else Stil.GOLD, "", 0.7)
		Ton.spiel("meister" if a.stufe == "haupt" else "gegner", 0.8)
		await get_tree().create_timer(0.9).timeout
	await _spiele_ab(ereignisse)

func zeige_runde() -> void:
	if kopf != null:
		kopf.titel.text = "%s  ·  Runde %d" % [kampf.ansicht().get("name", ""), maxi(1, runde)]

func melde_essen(wert: int, neu: int) -> void:
	if kopf != null:
		kopf.setze_essen(neu)
	wirkung.zahl(Vector2(250, 96), "%+d" % wert, Stil.ROT.lightened(0.2) if wert < 0 else Stil.GOLD, 44, "brot")

func melde_dorf(neu: int) -> void:
	if kopf != null:
		kopf.setze_dorf(neu, feld.dorf.leben_max)

func melde_haus(id: String) -> void:
	if kopf != null:
		kopf.blitz_haus(id)

## Feld, Hand und Anzeigen ohne Bewegung auf den Stand des Kerns bringen.
func gleiche_ab() -> void:
	var a: Dictionary = kampf.ansicht()
	runde = int(a.runde)
	feld.baue(a)
	hand_ansichten = a.hand.duplicate()
	hand.setze(a.hand, int(a.kraft))
	kraft.naechste = int(a.get("kraft_naechste", 0))
	kraft.setze(int(a.kraft), int(a.kraft_max))
	kraft.queue_redraw()
	stapel.setze(int(a.stapel))
	ablage.setze(int(a.ablage))
	ablage.verbraucht = int(a.get("verbraucht", 0))
	ablage.queue_redraw()
	warteliste = a.wartende.map(func(w: Dictionary) -> int: return int(w.uid))
	zeige_runde()
	if kopf != null:
		kopf.setze_essen(int(a.essen))
		kopf.setze_dorf(int(a.dorf_leben), int(a.dorf_leben_max))
	_warnungen(a)

## Was "Runde beenden" jetzt kosten würde: wer fällt, was das Dorf abbekommt.
func _warnungen(a: Dictionary) -> void:
	zeige_gefahr({} if a.get("vorbei", false) else kampf.vorschau_runde())
	feld.dorf.zermuerbung = int(a.get("zermuerbung", 0))
	feld.dorf.tooltip_text = "Dorf|Fällt es auf 0, ist der Lauf verloren." + ("\nZermürbung|Der Kampf dauert zu lange. Jedes Rundenende kostet das Dorf mehr Leben." if feld.dorf.zermuerbung > 0 else "")
	var kann := false
	for k: Dictionary in a.hand:
		kann = kann or k.get("spielbar", false)
	knopf.modulate = Color.WHITE if not kann else Color(0.82, 0.82, 0.86)
	zeile.text = "Zieh eine Karte aufs Feld" if erster_kampf and runde <= 1 and kann and feld.einheiten.values().all(func(n: Control) -> bool: return n.feind) else ""

## Dauerhafte Warnzeichen aus vorschau_runde(): wer fällt, wer stirbt, was das Dorf abbekommt, ob der Lauf endet.
func zeige_gefahr(v: Dictionary) -> void:
	feld.dorf.drohung = int(v.get("dorfschaden", 0))
	feld.dorf.niederlage = v.get("niederlage", false)
	feld.dorf.queue_redraw()
	gefahr_niederlage = v.get("niederlage", false)
	for z in _knopf_schaedel:
		z.visible = gefahr_niederlage
	if not gefahr_niederlage:
		knopf.self_modulate = Color.WHITE
		knopf.scale = Vector2.ONE
	var faellt: Array = v.get("faellt", []).map(func(u: Variant) -> int: return int(u))
	var tote: Array = v.get("tote", []).map(func(u: Variant) -> int: return int(u))
	for n: Control in feld.einheiten.values():
		if is_instance_valid(n):
			n.warnung_tod = not n.feind and tote.has(n.uid)
			n.warnung = not n.feind and faellt.has(n.uid) and not n.warnung_tod
			n.queue_redraw()

func _spiele_ab(ereignisse: Array) -> void:
	gesperrt = true
	hand.gesperrt = true
	knopf.disabled = true
	await ablauf.spiele(ereignisse)
	if not is_inside_tree():
		return
	gleiche_ab()
	if kampf.vorbei():
		await get_tree().create_timer(0.1).timeout
		fertig.emit()
		return
	gesperrt = false
	hand.gesperrt = false
	knopf.disabled = false

func _runde_beenden() -> void:
	if gesperrt or zieht != null or fenster_offen:
		return
	_abbrechen()
	Ton.spiel("klick")
	feld.loesche_vorschau()
	var ereignisse: Array = kampf.runde_beenden()
	runde_beendet.emit(kampf.ansicht())
	await _spiele_ab(ereignisse)

func _knopf_vorschau(an: bool) -> void:
	if gesperrt or zieht != null:
		return
	if an:
		feld.zeige_vorschau(kampf.vorschau_runde())
	else:
		feld.loesche_vorschau()

func _input(ev: InputEvent) -> void:
	if not (ev is InputEventMouse) or kampf == null or not is_visible_in_tree():
		return
	if fenster_offen:
		if zieht != null or not zweit.is_empty():
			_abbrechen()
		return
	if ablauf.laeuft:
		if ev is InputEventMouseButton and ev.pressed:
			ablauf.eilig = true
		return
	if gesperrt:
		return
	var p: Vector2 = ev.position
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
			_abbrechen()
		elif ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			if not zweit.is_empty():
				var z: Dictionary = feld.ziel_bei(p)
				var uid := int(zweit.uid)
				_abbrechen()
				if not z.is_empty():
					_spiele(uid, z)
				get_viewport().set_input_as_handled()
			else:
				_greife(hand.karte_bei(p), p)
		elif ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and zieht != null:
			_lasse_los(p)
	elif ev is InputEventMouseMotion:
		if zieht != null:
			_fuehre(p)
		elif not zweit.is_empty():
			feld.waehle(feld.ziel_bei(p))

func _greife(c: Control, p: Vector2) -> void:
	if c == null:
		return
	get_viewport().set_input_as_handled()
	if not c.k.get("spielbar", false) or not kampf.kann_spielen(int(c.k.uid)):
		Ton.spiel("nein")
		var tw := c.create_tween()
		tw.tween_property(c, "rotation", 0.08, 0.04)
		tw.tween_property(c, "rotation", -0.08, 0.07)
		tw.tween_property(c, "rotation", 0.0, 0.05)
		return
	zieht = c
	hand.gezogen = c
	c.setze_eng(false)
	hand.ordne()
	c.z_index = 40
	c.setze_glanz(1.0)
	Ton.spiel("kartezieh", 1.2, -6.0)
	feld.setze_ziele(_bezahlbar(kampf.gueltige_ziele(int(c.k.uid))), 0, c.k.get("bild", "") if c.k.get("art", "") == "mensch" else "")
	_fuehre(p)

## Nur Ziele, deren Kosten die Kraft deckt (jedes Ziel nennt seine Kosten; fehlt die Angabe, gilt das Ziel).
func _bezahlbar(ziele: Array) -> Array:
	var k: int = int(kampf.ansicht().kraft)
	return ziele.filter(func(z: Dictionary) -> bool: return int(z.get("kosten", 0)) <= k)

## Wohin die gehaltene Karte will: zur Maus, über einem gültigen Ziel rastet sie neben dem Ziel ein.
func _fuehre(p: Vector2) -> void:
	var z: Dictionary = feld.ziel_bei(p)
	var im_feld := p.y < Feld.FELD_ENDE + 20.0
	_zieh_mass = 0.62 if im_feld else 1.0
	_zieh_ort = p - Karte.MASS / 2.0 + (Vector2(120, 60) if im_feld else Vector2(0, -40))
	if z.has("bahn") and not z.has("nach"):
		var x := Feld.FEIND_X - 250.0 if z.get("art", "") == "angreifer" else Feld.EIGEN_X + 190.0
		_zieh_ort = Vector2(x, Feld.BAHN_Y[int(z.bahn)] - 30.0) - Karte.MASS / 2.0
		_zieh_mass = 0.5
		if z.hash() != _vorschau_ziel.hash():
			Ton.spiel("pip", 1.3, -12.0)
	feld.waehle(z)
	if z.hash() == _vorschau_ziel.hash():
		return
	_vorschau_ziel = z
	feld.geist_werte = {}
	if z.is_empty() or z.get("art", "") == "eigener_bahn":
		feld.loesche_vorschau()
	else:
		var v: Dictionary = kampf.vorschau(int(zieht.k.uid), z)
		feld.zeige_vorschau(v)
		if zieht.k.get("art", "") == "mensch":
			feld.geist_werte = _geist(v, int(z.get("bahn", 0)))

## Werte des Menschen, wie er nach dem Ausspielen in der Bahn stünde: aus den Ereignissen der Vorschau (Antritt, Erbe, Häuser).
func _geist(v: Dictionary, bahn: int) -> Dictionary:
	var uid := int(zieht.k.uid)
	var aus := {}
	for e: Dictionary in v.get("ereignisse", []):
		match e.get("art", ""):
			"mensch_gesetzt":
				if int(e.uid) == uid:
					aus = {"bahn": bahn, "angriff": int(e.einheit.angriff), "leben": int(e.einheit.leben), "schild": int(e.einheit.get("schild", 0)), "mehr": false}
			"staerkung":
				if int(e.auf) == uid and not aus.is_empty():
					aus.angriff = int(e.angriff_neu)
					aus.leben = int(e.leben_neu)
					aus.mehr = true
			"schild":
				if int(e.auf) == uid and not aus.is_empty():
					aus.schild = int(e.schild)
					aus.mehr = true
	if not aus.is_empty() and (int(aus.angriff) != int(zieht.k.get("angriff", 0)) or int(aus.leben) != int(zieht.k.get("leben", 0))):
		aus.mehr = true
	return aus

## Die gehaltene Karte zieht weich nach und neigt sich in Zugrichtung.
func _process(delta: float) -> void:
	_zeit += delta
	if gefahr_niederlage:                                     # Knopf glüht rot und pocht, die Bildränder pochen mit
		var puls := 0.5 + 0.5 * sin(_zeit * 7.0)
		knopf.self_modulate = Color(1.0, 0.42 - 0.2 * puls, 0.32 - 0.14 * puls)
		knopf.scale = Vector2.ONE * (1.0 + 0.05 * puls)
		wirkung.rand_blitz(Stil.ROT, 0.3 + 0.25 * puls)
	if zieht == null or not is_instance_valid(zieht):
		return
	var k := 1.0 - exp(-delta * 24.0)
	var vorher := zieht.position
	zieht.position = zieht.position.lerp(_zieh_ort, k)
	zieht.scale = zieht.scale.lerp(Vector2(_zieh_mass, _zieh_mass), k)
	var tempo_x := (zieht.position.x - vorher.x) / maxf(delta, 0.001)
	zieht.rotation = lerpf(zieht.rotation, clampf(tempo_x * 0.00035, -0.3, 0.3), 1.0 - exp(-delta * 14.0))

func _lasse_los(p: Vector2) -> void:
	var c := zieht
	var z: Dictionary = feld.ziel_bei(p)
	zieht = null
	_vorschau_ziel = {}
	feld.loesche_vorschau()
	if z.is_empty():
		_abbrechen()
		return
	if z.get("art", "") == "eigener_bahn":                    # zweiter Schritt: wohin?
		zweit = {"uid": int(c.k.uid), "bahn": int(z.bahn)}
		c.scale = Vector2(0.5, 0.5)
		c.position = feld.platz_eigen(int(z.bahn)) + Vector2(-150, -70)
		feld.setze_ziele(_bezahlbar(kampf.gueltige_ziele(int(c.k.uid))).filter(func(e: Dictionary) -> bool: return int(e.bahn) == int(z.bahn)), 1)
		return
	_spiele(int(c.k.uid), z)

func _abbrechen() -> void:
	feld.geist_werte = {}
	zieht = null
	zweit = {}
	_vorschau_ziel = {}
	hand.gezogen = null
	hand.ordne()
	feld.setze_ziele([])
	feld.loesche_vorschau()

func _spiele(uid: int, z: Dictionary) -> void:
	feld.geist_werte = {}
	feld.setze_ziele([])
	feld.loesche_vorschau()
	zweit = {}
	var c: Control = hand.knoten(uid)
	var ereignisse: Array = kampf.spiele(uid, z)
	if ereignisse.is_empty() or ereignisse[0].get("art", "") == "ungueltig":
		Ton.spiel("nein")
		_abbrechen()
		return
	hand.gezogen = null
	gespielt.emit(c.k if c != null else {}, z)
	await _spiele_ab(ereignisse)
