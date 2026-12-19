extends Control
## Führt durch das Spiel: Titel, Lauf, je Phase des Kerns ein Bildschirm, Ende. Zeigt die Folgen jeder Wahl.

const Stil := preload("res://ui/stil.gd")
const Ton := preload("res://ui/ton.gd")
const Probe := preload("res://ui/probe.gd")
const Lauf := preload("res://core/lauf.gd")
const Kopf := preload("res://ui/kopf.gd")
const Wirkung := preload("res://ui/wirkung.gd")
const Meldung := preload("res://ui/meldung.gd")
const Stapelschau := preload("res://ui/stapelschau.gd")
const Stationen := preload("res://ui/stationen.gd")
const Titel := preload("res://ui/titel.gd")
const Kampf := preload("res://ui/kampf.gd")
const Schalter := preload("res://ui/schalter.gd")
const Daten := preload("res://ui/daten.gd")

var lauf: RefCounted = null
var kopf: Control
var schirm: Control = null            # der Bildschirm der laufenden Phase
var phase := "titel"
var schau: Control = null             # offene Stapelansicht
var meldung: Control = null           # laufende Meldung der Folgen
var wirkung: Control
var beschaeftigt := false
var fester_startwert := -1
var laeufe := 0
var stufe := 0                        # gewählte Stufe des Laufs
var _frei_im_lauf := 0
var _ebene: Control
var _stationen: RefCounted

func _ready() -> void:
	theme = Stil.thema()
	add_child(Ton.new())
	_ebene = Control.new()
	_ebene.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ebene)
	kopf = Kopf.new()
	kopf.stapel_gewuenscht.connect(func() -> void: zeige_stapel("Dein Dorf", lauf.stapel_ansicht(), lauf.haeuser_ansicht()))
	add_child(kopf)
	wirkung = Wirkung.new()
	add_child(wirkung)
	add_child(Schalter.neu("klang", Vector2(1810, 14)))
	add_child(Schalter.neu("geraeusche", Vector2(1862, 14)))
	_stationen = Stationen.new(self)
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--startwert" and i + 1 < args.size():
			fester_startwert = int(args[i + 1])
		if args[i] == "--fotos" and i + 1 < args.size():
			Probe.aus = true
			fester_startwert = 4711
			var f: Node = load("res://tools/fotolauf.gd").new()
			f.haupt = self
			f.ordner = args[i + 1]
			add_child(f)
	zeige_titel()

func _wechsle(neu: Control, name_: String) -> void:
	if schirm != null and is_instance_valid(schirm):
		schirm.queue_free()
	schirm = neu
	phase = name_
	_ebene.add_child(neu)
	neu.modulate.a = 0.0
	neu.create_tween().tween_property(neu, "modulate:a", 1.0, 0.16)

func zeige_titel() -> void:
	Probe.ende()
	lauf = null
	kopf.visible = false
	var t: Control = Titel.new()
	t.beginnen.connect(neuer_lauf)
	t.beenden.connect(func() -> void: get_tree().quit())
	_wechsle(t, "titel")
	Ton.klang("weg")
	var vorlage: RefCounted = Lauf.new()
	vorlage.beginne(1)
	t.zeige_karten(vorlage.anfuehrer_ansicht().karten)
	t.zeige_stufen(stufen(), stufe_frei(), stufe)

## Stufen des Kerns (leer, wenn der Kern keine kennt).
func stufen() -> Array:
	var i: Variant = Daten.inhalt()
	return i.stufen() if i != null and i.has_method("stufen") else []

## Höchste freigeschaltete Stufe; der Bildschirm merkt sie sich, der Kern speichert nichts.
func stufe_frei() -> int:
	var cfg := ConfigFile.new()
	if Probe.aus or cfg.load(Ton.EINSTELLUNG) != OK:
		return _frei_im_lauf
	return maxi(_frei_im_lauf, int(cfg.get_value("lauf", "stufe_frei", 0)))

func schalte_stufe_frei(n: int) -> void:
	_frei_im_lauf = maxi(_frei_im_lauf, n)
	if Probe.aus:
		return
	var cfg := ConfigFile.new()
	cfg.load(Ton.EINSTELLUNG)
	cfg.set_value("lauf", "stufe_frei", maxi(n, int(cfg.get_value("lauf", "stufe_frei", 0))))
	cfg.save(Ton.EINSTELLUNG)

## Neuer Lauf auf der gewählten Stufe (-1 = dieselbe wie zuletzt).
func neuer_lauf(auf_stufe: int = -1) -> void:
	if auf_stufe >= 0:
		stufe = auf_stufe
	laeufe += 1
	lauf = Lauf.new()
	var startwert := fester_startwert if fester_startwert >= 0 else int(Time.get_unix_time_from_system()) % 1000000
	var mit_stufe := false                                   # nimmt der Kern die Stufe schon an?
	for m: Dictionary in lauf.get_method_list():
		if m.name == "beginne":
			mit_stufe = m.args.size() >= 2
	if mit_stufe:
		lauf.beginne(startwert, stufe)
	else:
		lauf.beginne(startwert)
	Probe.beginn({"startwert": lauf.kopf().startwert, "stufe": stufe})
	zeige()

## Baut den Bildschirm zur Phase des Kerns.
func zeige() -> void:
	var p: String = lauf.phase()
	kopf.visible = p != "ende"
	kopf.setze(lauf.kopf(), lauf.haeuser_ansicht())
	kopf.titel.text = ""
	if p == "kampf":
		var k: Control = Kampf.new()
		_wechsle(k, p)
		k.gespielt.connect(func(karte: Dictionary, ziel: Dictionary) -> void: Probe.notiz("karte", {"karte": karte.get("id", ""), "ziel": ziel}))
		k.runde_beendet.connect(func(a: Dictionary) -> void: Probe.notiz("runde", Probe.kampfstand(a)))
		k.stoss_gewuenscht.connect(func(titel: String, karten: Array) -> void: zeige_stapel(titel, karten))
		k.fertig.connect(_kampf_fertig)
		Probe.notiz("kampf", {"gegner": lauf.kampf.ansicht().get("name", "")}, lauf.kopf())
		Ton.klang("kampf" if lauf.kampf.ansicht().get("stufe", "kampf") == "kampf" else "hart")
		k.starte(lauf.kampf, kopf, laeufe <= 1 and int(lauf.kopf().kaempfe) == 0)
		return
	_wechsle(_stationen.baue(p), p)
	Ton.klang("weg" if p != "ende" else "")
	if p == "ende":
		var e: Dictionary = lauf.ende_ansicht()
		Probe.notiz("ende", {"sieg": e.sieg, "gegner": e.gegner, "kaempfe": e.kaempfe, "runden": e.runden, "tote": e.tote.size(), "dauer": Probe.dauer()}, lauf.kopf())
		Probe.ende()
		Ton.spiel("sieg" if e.sieg else "niederlage")
		if int(e.get("naechste_stufe", -1)) > 0:
			schalte_stufe_frei(int(e.naechste_stufe))

func _kampf_fertig() -> void:
	var r: Dictionary = lauf.kampf.ergebnis()
	Probe.notiz("kampfende", {"sieg": r.sieg, "runden": r.runden, "dorfschaden": r.dorfschaden, "verwundet": r.verwundet.size(), "tot": r.tot.size()})
	antworte(lauf.kampf_abschliessen())

## Nimmt die Antwort des Kerns auf eine Wahl: zeigt die Folgen, dann den nächsten Bildschirm.
func antworte(a: Dictionary, notiz: String = "", daten: Dictionary = {}) -> void:
	if beschaeftigt:
		return
	if not a.get("ok", false):
		Ton.spiel("nein")
		return
	beschaeftigt = true
	if notiz != "":
		Probe.notiz(notiz, daten, lauf.kopf())
	var zeigen := false
	for f: Dictionary in a.get("folgen", []):
		match f.get("art", ""):
			"essen":
				kopf.setze_essen(int(f.essen))
				wirkung.zahl(Vector2(270, 110), "%+d" % int(f.wert), Stil.GOLD if int(f.wert) > 0 else Stil.ROT.lightened(0.2), 44, "brot")
				Ton.spiel("essen" if int(f.wert) > 0 else "kauf", 1.0, -8.0)
			"dorf", "dorf_max":
				var k: Dictionary = lauf.kopf()
				kopf.setze_dorf(int(k.dorf_leben), int(k.dorf_leben_max))
				wirkung.zahl(Vector2(110, 110), "%+d" % int(f.wert), Stil.GRUEN if int(f.wert) > 0 else Stil.ROT.lightened(0.2), 44, "herz")
				if int(f.wert) < 0:
					wirkung.beben(_ebene, 14.0)
					Ton.spiel("wunde", 0.8)
			"text":
				zeigen = zeigen or str(f.get("text", "")) != ""
			_:
				zeigen = true
	if zeigen:
		meldung = Meldung.new()
		add_child(meldung)
		_fenster(true)
		await meldung.zeige(a.folgen, kopf.leute.global_position + kopf.leute.size / 2.0)
		meldung = null
	beschaeftigt = false
	if lauf.phase() == phase and phase == "haendler":
		kopf.setze(lauf.kopf(), lauf.haeuser_ansicht())
		schirm.setze(lauf.haendler_ansicht(), lauf.stapel_ansicht)
	else:
		zeige()

## Sagt dem Kampfbildschirm, ob ein Fenster über ihm liegt.
func _fenster(offen: bool) -> void:
	if schirm != null and is_instance_valid(schirm) and "fenster_offen" in schirm:
		schirm.fenster_offen = offen

func zeige_stapel(titel: String, karten: Array, haeuser: Array = []) -> void:
	if schau != null and is_instance_valid(schau):
		return
	Ton.spiel("kartezieh")
	schau = Stapelschau.new()
	add_child(schau)
	schau.setze(titel, karten, haeuser)
	_fenster(true)
	schau.geschlossen.connect(func() -> void:
		schau = null
		_fenster(false))
