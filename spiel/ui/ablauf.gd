extends Node
## Spielt eine Ereignisliste des Kerns der Reihe nach als Bewegung ab. Ein Klick während des Ablaufs beschleunigt ihn stark.

const Stil := preload("res://ui/stil.gd")
const Ton := preload("res://ui/ton.gd")
const Schlaege := preload("res://ui/ablauf_schlaege.gd")
const Karte := preload("res://ui/karte.gd")

const LEISE: Array[String] = ["zaehler", "schild_weg", "absicht", "kraft", "ausdauer"]   # laufen gebündelt, ohne Pause dazwischen

var s: Control                        # Kampfbildschirm: feld, hand, wirkung, kraft, stoesse, kopf
var laeuft := false
var eilig := false
var gegner_soll := 0.0                # Summe der vorgesehenen Pausen der letzten Gegnerrunde (unabhängig von der Bildrate)
var gegner_sek := 0.0                 # Dauer der letzten Gegnerrunde (erster Zähler bis Abwerfen), nur ohne Überspringen gültig
var _schlaege: RefCounted

func _init(schirm: Control) -> void:
	s = schirm
	_schlaege = Schlaege.new(schirm, self)

func d(sek: float) -> float:
	return sek / (7.0 if eilig else 1.0)

func warte(sek: float) -> void:
	if sek > 0.0:
		await get_tree().create_timer(d(sek)).timeout

func spiele(ereignisse: Array) -> void:
	laeuft = true
	eilig = false
	s.wirkung.tempo = 1.0
	var gegner_ab := -1
	for i in ereignisse.size():
		if not is_inside_tree():
			return
		var e: Dictionary = ereignisse[i]
		var art: String = e.get("art", "")
		if art == "zaehler" and gegner_ab < 0:
			gegner_ab = Time.get_ticks_msec()
			gegner_soll = 0.0
		elif art in ["nachruecken", "schild_weg", "abwerfen", "runde", "sieg", "niederlage"] and gegner_ab > 0:
			gegner_sek = (Time.get_ticks_msec() - gegner_ab) / 1000.0 if not eilig else 0.0
			gegner_ab = 0
		var dauer: float = _eines(e)
		if art in LEISE and i + 1 < ereignisse.size() and ereignisse[i + 1].get("art", "") in LEISE:
			dauer = 0.0
		s.wirkung.tempo = 7.0 if eilig else 1.0
		if gegner_ab > 0:
			gegner_soll += dauer
		await warte(dauer)
	laeuft = false
	eilig = false
	s.wirkung.tempo = 1.0

func _eines(e: Dictionary) -> float:
	var f: Control = s.feld
	match e.get("art", ""):
		"runde":
			s.runde = int(e.runde)
			s.zeige_runde()
			Ton.spiel("runde", 1.0, -12.0)
			return 0.06
		"kraft":
			if int(e.kraft) < s.kraft.kraft:
				Ton.spiel("kraft", 1.0, -10.0)
			s.kraft.setze(int(e.kraft), int(e.kraft_max))
			return 0.0
		"kraft_naechste":
			s.kraft.naechste = int(e.get("kraft_naechste", 0))
			s.kraft.queue_redraw()
			s.wirkung.zahl(s.kraft.position + Vector2(150, 0), "+%d" % int(e.get("wert", 0)), Stil.GOLD, 40, "blitz")
			return 0.12
		"ziehen":
			var n := 0
			for k: Dictionary in e.karten:
				s.hand_ansichten.append(k)
				get_tree().create_timer(d(0.05 * n)).timeout.connect(_zieh_eine.bind(s.hand_ansichten.duplicate(), int(e.stapel) + e.karten.size() - n - 1))
				n += 1
			s.ablage.setze(int(e.ablage))
			return 0.05 * n + 0.06
		"mischen":
			s.ablage.setze(0)
			s.stapel.setze(int(e.stapel))
			s.stapel.hupf()
			Ton.spiel("karteab", 0.7, -4.0)
			return 0.18
		"abwerfen":
			for uid: Variant in e.karten:
				_fliege_weg(s.hand.nimm(int(uid)), s.ablage.mitte())
				_aus_hand(int(uid))
			s.ablage.setze(int(e.ablage))
			if not e.karten.is_empty():
				Ton.spiel("karteab", 1.0, -6.0)
			return 0.1 if not e.karten.is_empty() else 0.0
		"karte_gespielt":
			var k: Dictionary = e.karte
			var c: Control = s.hand.nimm(int(k.uid))
			_aus_hand(int(k.uid))
			Ton.spiel("kartespiel")
			if c != null:
				s.wirkung.ring(c.position + c.size / 2.0, Stil.GOLD, 110.0)
			if k.get("art", "") == "mensch":
				var z: Dictionary = e.get("ziel", {})
				if z.get("art", "bahn") == "hilfe":               # alte Regel: die Karte geht in den Stehenden über
					_fliege_weg(c, f.platz_eigen(int(z.get("bahn", 1))) + Vector2(88, 88), 0.2)
					var steht: Control = f.einheit(int(z.get("uid", 0)))
					if steht != null:
						steht.ruf = 1.0
						steht.create_tween().tween_property(steht, "ruf", 0.0, d(0.4))
					return 0.2
				_fliege_weg(c, f.platz_eigen(int(z.get("bahn", 1))) + Vector2(88, 88), 0.1)
				return 0.07
			_befehl_zeigen(c)
			return 0.22
		"mensch_gesetzt":
			var n: Control = f.neue_einheit(e.einheit, false, f.platz_eigen(int(e.bahn)))
			_plopp(n)
			Ton.spiel("treffer1", 1.2, -9.0)
			s.wirkung.ring(f.platz_eigen(int(e.bahn)) + Vector2(88, 150), Stil.BEIN, 110.0)
			return 0.12
		"angreifer_erscheint":
			var n: Control = f.neue_einheit(e.einheit, true, f.platz_feind(int(e.bahn)) + Vector2(420, 0))
			n.modulate.a = 0.0
			n.heim = f.platz_feind(int(e.bahn))
			var tw := n.create_tween().set_parallel()
			tw.tween_property(n, "position", f.platz_feind(int(e.bahn)), d(0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(n, "modulate:a", 1.0, d(0.15))
			Ton.spiel("gegner", 1.0, -8.0)
			return 0.14
		"wartet":
			var platz := int(e.get("platz", s.warteliste.size()))
			s.warteliste.insert(clampi(platz, 0, s.warteliste.size()), int(e.uid))
			var ziel: Vector2 = f.platz_wartend(mini(platz, 5))
			var n: Control = f.neue_einheit(e.einheit, true, ziel + Vector2(300, 0), f.WARTE_MASS)
			n.modulate.a = 0.0
			n.heim = ziel
			n.visible = platz < 6
			var tw := n.create_tween().set_parallel()
			tw.tween_property(n, "position", ziel, d(0.25)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(n, "modulate:a", 1.0, d(0.15))
			_reihe_ordnen()
			return 0.06
		"nachruecken":
			s.warteliste.erase(int(e.uid))
			var n: Control = f.einheit(int(e.uid))
			if n == null:
				n = f.neue_einheit(e.einheit, true, f.platz_wartend(0), f.WARTE_MASS)
			n.visible = true
			n.setze(e.einheit)
			n.heim = f.platz_feind(int(e.bahn))
			var tw := n.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(n, "position", f.platz_feind(int(e.bahn)), d(0.24))
			tw.tween_property(n, "scale", Vector2.ONE, d(0.24))
			_reihe_ordnen()
			Ton.spiel("gegner", 1.15, -12.0)
			return 0.24
		"tausch":
			var a := _eigener_in(int(e.bahn_a))
			var b := _eigener_in(int(e.bahn_b))
			if a != null:
				a.heim = f.platz_eigen(int(e.bahn_b))
				a.create_tween().tween_property(a, "position", f.platz_eigen(int(e.bahn_b)), d(0.2)).set_trans(Tween.TRANS_CUBIC)
			if b != null:
				b.heim = f.platz_eigen(int(e.bahn_a))
				b.create_tween().tween_property(b, "position", f.platz_eigen(int(e.bahn_a)), d(0.2)).set_trans(Tween.TRANS_CUBIC)
			Ton.spiel("hieb", 0.8)
			return 0.2
		"zurueck":
			var n: Control = f.einheit(int(e.uid))
			var von: Vector2 = f.mitte(int(e.uid))
			f.entferne(int(e.uid))
			if n != null:
				s.hand_ansichten.append(e.karte)
				s.hand.setze(s.hand_ansichten, s.kraft.kraft, von)
			return 0.2
		"abtritt":                                               # der Mensch geht zurück ins Dorf, seine Karte fliegt zur Ablage
			var n: Control = f.einheit(int(e.uid))
			var ort: Vector2 = f.mitte(int(e.uid))
			if n != null:
				n.set_meta("starr", true)
				n.rotation = 0.0
				var tw := n.create_tween().set_parallel()
				tw.tween_property(n, "position", n.position + Vector2(-190, 0), d(0.24)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				tw.tween_property(n, "modulate:a", 0.0, d(0.24)).set_delay(d(0.06))
				tw.tween_property(n, "scale", n.scale * 0.8, d(0.24))
				get_tree().create_timer(d(0.26)).timeout.connect(f.entferne.bind(int(e.uid)))
			if e.get("karte") is Dictionary and e.get("grund", "") != "befehl":
				var c: Control = Karte.neu(e.karte)
				c.scale = Vector2(0.5, 0.5)
				c.position = ort - c.size / 2.0
				c.mouse_filter = Control.MOUSE_FILTER_IGNORE
				s.hand.add_child(c)
				var tw := c.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				tw.tween_property(c, "position", s.ablage.mitte() - c.size / 2.0, d(0.32))
				tw.tween_property(c, "scale", Vector2(0.25, 0.25), d(0.32))
				tw.tween_property(c, "rotation", 0.5, d(0.32))
				tw.chain().tween_callback(c.queue_free)
				tw.chain().tween_callback(s.ablage.hupf)
			s.wirkung.zahl(ort + Vector2(0, -96), "", Stil.STAHL, 48, "abtritt")
			Ton.spiel("karteab", 0.8, -4.0)
			return 0.2
		"ausdauer":
			var n: Control = f.einheit(int(e.uid))
			if n != null:
				n.aendere({"ausdauer": int(e.ausdauer), "tritt_ab": int(e.ausdauer) <= 1})
			return 0.1
		"erbe":                                                  # die Bahn merkt sich etwas für den Nächsten, oder gibt es ihm gerade
			var bahn := int(e.get("bahn", 0))
			var neu: Array = e.get("erbe", [])
			f.setze_erbe(bahn, neu)
			var ort: Vector2 = f.erbe_marken[bahn].position + Vector2(60, 20)
			s.wirkung.ring(ort, Stil.GOLD, 70.0)
			if not neu.is_empty() and str(e.get("text", "")) != "":
				s.wirkung.zahl(ort + Vector2(40, -30), str(e.text), Stil.GOLD, 30)
			Ton.spiel("stark", 1.2 if neu.is_empty() else 0.9, -10.0)
			return 0.12
		"verbraucht":
			s.ablage.verbraucht += 1
			s.ablage.queue_redraw()
			s.wirkung.splitter(s.ablage.mitte(), Stil.GLUT, 12, 260.0)
			Ton.spiel("brand", 1.2, -8.0)
			return 0.1
		"essen":
			s.melde_essen(int(e.wert), int(e.essen))
			Ton.spiel("essen" if int(e.wert) > 0 else "kauf", 1.0 if int(e.wert) > 0 else 0.7)
			return 0.2
		"haus":
			s.melde_haus(str(e.id))
			return 0.1
		"sieg":
			Ton.spiel("sieg")
			s.wirkung.blende(Color(Stil.GOLD, 0.25), 0.6)
			s.wirkung.moment("SIEG", Stil.GOLD, "", 0.5)
			return 0.85
		"niederlage":
			Ton.spiel("niederlage")
			f.dorf.blitz = 1.0
			s.wirkung.blende(Color(Stil.ROT, 0.55), 1.2)
			s.wirkung.beben(s, 34.0)
			s.wirkung.splitter(f.dorf.position + f.dorf.size / 2.0, Stil.BEIN_MATT, 40, 700.0)
			s.wirkung.moment("DAS DORF FÄLLT", Stil.ROT, "", 1.1)
			return 1.5
		"ungueltig":
			Ton.spiel("nein")
			return 0.0
	return _schlaege.eines(e)

func _zieh_eine(ansichten: Array, stapel_rest: int) -> void:
	if not is_inside_tree():
		return
	s.hand.setze(ansichten, s.kraft.kraft, s.stapel.mitte())
	s.stapel.setze(stapel_rest)
	Ton.spiel("kartezieh", 1.0, -6.0)

func _aus_hand(uid: int) -> void:
	s.hand_ansichten = s.hand_ansichten.filter(func(k: Dictionary) -> bool: return int(k.get("uid", 0)) != uid)

func _fliege_weg(c: Control, ziel: Vector2, dauer: float = 0.18) -> void:
	if c == null:
		return
	c.blitz = 0.9
	c.create_tween().tween_property(c, "blitz", 0.0, d(dauer))
	c.z_index = 30
	var tw := c.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(c, "position", ziel - c.size / 2.0, d(dauer))
	tw.tween_property(c, "scale", Vector2(0.25, 0.25), d(dauer))
	tw.tween_property(c, "modulate:a", 0.2, d(dauer))
	tw.chain().tween_callback(c.queue_free)

## Ein Befehl leuchtet kurz groß auf, bevor er zur Ablage geht.
func _befehl_zeigen(c: Control) -> void:
	if c == null:
		return
	c.z_index = 30
	c.matt = false
	c.setze_glanz(1.0)
	c.blitz = 1.0
	c.create_tween().tween_property(c, "blitz", 0.0, d(0.2))
	var tw := c.create_tween()
	tw.tween_property(c, "scale", Vector2(1.05, 1.05), d(0.1)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(c, "rotation", 0.0, d(0.1))
	tw.tween_interval(d(0.12))
	tw.tween_callback(_fliege_weg.bind(c, s.ablage.mitte(), 0.2))

func _plopp(n: Control) -> void:
	n.scale = Vector2(0.55, 0.55)
	n.create_tween().tween_property(n, "scale", Vector2.ONE, d(0.2)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	n.ruf = 0.8
	n.create_tween().tween_property(n, "ruf", 0.0, d(0.3))

func _eigener_in(bahn: int) -> Control:
	var p: Vector2 = s.feld.platz_eigen(bahn)
	for n: Control in s.feld.einheiten.values():
		if is_instance_valid(n) and not n.feind and n.heim.distance_to(p) < 30.0:
			return n
	return null

func _reihe_ordnen() -> void:
	for i in s.warteliste.size():
		var n: Control = s.feld.einheit(int(s.warteliste[i]))
		if n == null:
			continue
		n.visible = i < 6
		n.heim = s.feld.platz_wartend(mini(i, 5))
		n.create_tween().tween_property(n, "position", s.feld.platz_wartend(mini(i, 5)), d(0.22)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	s.feld.mehr_wartende = maxi(0, s.warteliste.size() - 6)
	s.feld.queue_redraw()
