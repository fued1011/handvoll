class_name Gussbild
extends Node2D
## Der Wagen als Gussform. Ware ziehen, rechte Maustaste dreht. Auf freiem Feld die Maustaste halten: Metall läuft. Loslassen: Es erstarrt.
const Z := 16.0
const O := Vector2(32, 72)
const TIEGEL_Y := 50.0
const ZETTEL := Rect2(362, 40, 114, 132)
const BUCH := Rect2(258, 178, 222, 92)
const HALTE := 5
const WEN := {"messer": "Ein Messer", "dolch": "Einen Dolch", "schwert": "Ein Schwert", "speer": "Einen Speer", "haken": "Einen Haken", "barren": "Einen Barren", "axt": "Eine Axt", "hammer": "Einen Hammer", "blitz": "Einen Blitz", "hufeisen": "Ein Hufeisen", "stern": "Einen Stern", "sense": "Eine Sense", "schild": "Einen Schild", "ring": "Einen Ring", "tor": "Einen großen Schild"}
const EGAL := {"hart": "Etwas Gehärtetes", "magisch": "Etwas Magisches", "giftig": "Etwas Giftiges", "heilend": "Etwas Heilendes", "klebrig": "Etwas Klebriges"}
const BILD := {"hart": "kohle", "magisch": "kristall", "giftig": "pilz", "heilend": "kraut", "klebrig": "honig"}
const TON_ := {"hart": Color(0.72, 0.78, 0.92), "magisch": Color(0.86, 0.74, 1.0), "giftig": Color(0.72, 1.0, 0.62), "heilend": Color(1.0, 0.82, 0.86), "klebrig": Color(1.0, 0.86, 0.5)}
const WARENNAME := {"holz": "Balken", "leder": "Lederrolle", "erz": "Erz", "mehl": "Mehlsack", "kristall": "Kristall", "kraut": "Heilkraut", "kohle": "Kohle", "pilz": "Pilz", "honig": "Honig", "stein": "Edelstein", "eisen": "Eisenbarren"}
const TUT := {"holz": "Verbrennt an heißem Metall zu Kohle.", "erz": "Schmilzt mit und gibt Metall.", "kohle": "Macht hart, was es berührt.", "kristall": "Macht magisch, was er berührt.", "kraut": "Macht heilend, was es berührt.", "pilz": "Macht giftig, was er berührt.", "honig": "Macht klebrig, was er berührt.", "stein": "Gieß einen Ring darum.", "eisen": "In den Tiegel damit.", "mehl": "Stört sich an nichts.", "leder": "Stört sich an nichts."}
var g: Guss
var ton := Ton.new()
var szene: Szene
var koerner := Koerner.new()
var hand := {}                       # {id, d, griff}
var wahl: Array = []                 # Dinge zur Wahl zwischen den Halten
var ende := false
var bestes := {}
var _maus := Vector2(200, 100)
var _t := 0.0
var _giesst := false
var _naechster := 0.0
var _wer := 0
var _auftritt := 0.0
var _ort := {}
var _pop := {}
var _heiss := {}                     # Gussstück -> Resthitze
var _text: Array = []
var _beben := 0.0
var _tiegel := 0.0
var _gold := 0.0
var _hint := Node2D.new()
var _vorn := Node2D.new()
var _gegossen := false
var knopf := Stil.knopf("Weiterziehen", true)

func _ready() -> void:
	for n: Node in [_hint, koerner, _vorn]:
		add_child(n)
	koerner.position = O
	koerner.richte(5, 4)
	_vorn.z_index = 5
	_hint.draw.connect(_male_wagen)
	_vorn.draw.connect(_male_vorn)
	knopf.custom_minimum_size = Vector2(92, 25)
	knopf.position = Vector2(160, 239)
	knopf.z_index = 6
	knopf.pressed.connect(_weiter)
	add_child(knopf)

func neu(wurf: int) -> void:
	g = Guss.neu(wurf)
	hand = {}
	wahl = []
	ende = false
	bestes = {}
	_gold = 0.0
	_ort.clear()
	szene.strasse = 220.0
	szene.zeit = 0.0
	_halt()

func _halt() -> void:
	szene.gegend = ["wiese", "wald", "wueste", "pass", "wiese"][(g.halt - 1) % 5]
	szene.stadt(["schmiede", "gasthaus", "muehle", "burg", "kapelle"][(g.halt - 1) % 5], true)
	szene.zeit = 0.7
	szene.zeit_ziel = 0.0 if g.halt < 5 else 0.5
	ton.musik("musik_packen")
	_wer = 0
	_auftritt = 0.0

func _weiter() -> void:
	ton.spiel("klick")
	if ende:
		neu(randi())
		return
	if not wahl.is_empty():
		return
	if g.halt >= HALTE:
		ende = true
		ton.spiel("medaille")
		return
	wahl = g.auswahl()
	ton.spiel("pfiff")

func feld_an(p: Vector2) -> Vector2i:
	return Vector2i(((p - O) / Z).floor())

func im_wagen(p: Vector2) -> bool:
	return Rect2(O, Vector2(Guss.B, Guss.H) * Z).has_point(p)

func ueber_wagen(p: Vector2) -> bool:
	return p.x >= O.x and p.x < O.x + Guss.B * Z and p.y > 14 and p.y < O.y + Guss.H * Z

func reiter(i: int) -> Rect2:
	return Rect2(264 + i * 26.0, 3, 24, 24)

func karte(i: int) -> Rect2:
	return Rect2(69 + i * 118.0, 70, 106, 130)

func ware_auf_zettel() -> Rect2:
	return Rect2(ZETTEL.position + Vector2(8, 42), Vector2(98, 56))

# --- Eingabe ------------------------------------------------------------------------

func _input(e: InputEvent) -> void:
	if e is InputEventMouse:
		_maus = e.position
	if ende:
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_druck()
			else:
				_los()
		elif e.pressed and not hand.is_empty() and e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
			_drehe()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_R and not hand.is_empty():
		_drehe()

func _drehe() -> void:
	hand.d = (hand.d + 1) % 4
	hand.griff = Vector2(-hand.griff.y, hand.griff.x)
	ton.spiel("dreh", -6)

func _druck() -> void:
	if not wahl.is_empty():
		for i in wahl.size():
			if karte(i).has_point(_maus):
				_nimm_karte(i)
		return
	for i in g.kunden.size():
		if reiter(i).has_point(_maus) and not g.kunden[i].weg:
			_wer = i
			_auftritt = 0.0
			ton.spiel("klick")
			return
	if not im_wagen(_maus):
		return
	var id: int = g.feld.get(feld_an(_maus), 0)
	if id != 0:
		var t: Dictionary = g.dinge[id]
		hand = {"id": id, "d": t.d, "griff": O + Vector2(t.x, t.y) * Z + Vector2(Guss.mass(t.z)) * Z / 2.0 - _maus}
		ton.spiel("nimm", -4)
	elif g.metall > 0:
		_giesst = true
		_naechster = 0.0
	else:
		_sage("Der Tiegel ist leer", _maus, Stil.ROT)
		ton.spiel("nein", -6)

func ziel() -> Array:
	if hand.is_empty():
		return []
	var t: Dictionary = g.dinge[hand.id]
	var z := Guss.dreh(t.z, posmod(hand.d - t.d, 4))
	var ecke: Vector2 = (_maus + hand.griff - Vector2(Guss.mass(z)) * Z / 2.0 - O) / Z
	var best: Array = []
	var weit := 1.6
	for y in Guss.H:
		for x in Guss.B:
			var ab := Vector2(x, y).distance_to(ecke)
			if ab < weit and g.passt(z, x, y, hand.id):
				weit = ab
				best = [x, y, z]
	return best

func ueber_tiegel(p: Vector2) -> bool:
	return Rect2(O.x - 10, 14, Guss.B * Z + 20, 54).has_point(p)

func _los() -> void:
	if _giesst:
		_giesst = false
		_erstarre()
		return
	if hand.is_empty():
		return
	var h := hand
	var t: Dictionary = g.dinge[h.id]
	if ueber_tiegel(_maus):
		var n := g.schmilz(h.id)
		hand = {}
		if n > 0:
			_tiegel = 1.0
			_sage("+%d Metall" % n, Vector2(_tx(), 40), Stil.GOLD)
			ton.spiel("schmelz")
		else:
			ton.spiel("nein", -4)
		return
	if _maus.x > 262 and _maus.y < 178:
		var k := _wer
		for i in g.kunden.size():
			if reiter(i).has_point(_maus):
				k = i
		if not g.will(g.kunden[k], t):
			for i in g.kunden.size():
				if g.will(g.kunden[i], t):
					k = i
		var wert := g.wert(t)
		var p := g.gib(h.id, k)
		hand = {}
		if p < 0:
			_sage("Nein.", Vector2(312, 90), Stil.ROT)
			ton.spiel("nein")
			return
		if p > bestes.get("gold", 0):
			bestes = {"art": t.art, "d": t.d, "um": t.um, "eig": t.eig, "stein": t.stein, "z": t.z, "gold": p}
		_wer = k
		_sage("+%d" % p, Vector2(312, 90), Stil.GOLD, 1.0 + minf(1.2, wert / 60.0))
		_beben = minf(5.0, p / 14.0)
		ton.spiel("muenze")
		if p >= 40:
			ton.spiel("medaille", -6)
		for i in g.kunden.size():
			if not g.kunden[i].weg:
				_wer = i
				_auftritt = 0.0
				break
		return
	var z := ziel()
	hand = {}
	if z.is_empty():
		ton.spiel("nein", -8)
		return
	g.bewege(h.id, z[0], z[1], h.d)
	_ort[h.id] = O + Vector2(z[0], z[1]) * Z
	_pop[h.id] = 0.15
	ton.spiel("lege", -2)

func _erstarre() -> void:
	_gegossen = _gegossen or g.guss.size() > 1
	var n := g.guss.size()
	var log := g.erstarre()
	for q: Dictionary in log:
		match q.t:
			"guss":
				var t: Dictionary = g.dinge[q.id]
				var m := _mitte(t)
				_heiss[t.id] = 1.0
				_pop[t.id] = 0.35
				koerner.dampf(m - O, 26, 14)
				ton.spiel("zisch", -4)
				if t.art == "klumpen":
					_sage("Klumpen", m, Stil.BEIN)
				else:
					koerner.funken(m - O, 14 + 4 * n, 90)
					koerner.glitzer(m - O, 14, 20)
					_beben = 2.5
					ton.spiel("stahl", -3)
					_sage(name_von(t), m - Vector2(0, 14), Stil.GOLD, 1.0 + 0.04 * n)
			"verbrannt":
				for c: Vector2i in q.z:
					koerner.funken(Vector2(q.x + c.x + 0.5, q.y + c.y + 0.5) * Z, 8, 60)
				ton.spiel("glut", -4)
			"geschmolzen":
				_sage("+5 Metall", O + Vector2(q.x + 1, q.y + 1) * Z, Stil.GOLD)
				ton.spiel("schmelz", -4)

func name_von(t: Dictionary) -> String:
	var n: String = Guss.FORM[t.art][0]
	if not t.eig.is_empty():
		n += ", " + ", ".join(t.eig.map(func(e: String) -> String: return (Guss.EIG[e] as String).to_lower()))
	return n

func _nimm_karte(i: int) -> void:
	var a: String = wahl[i]
	var p := g.platz(a)
	if p.is_empty():
		_sage("Kein Platz im Wagen", _maus, Stil.ROT)
		ton.spiel("nein")
		return
	var id := g.lege(a, p[0], p[1], p[2])
	_pop[id] = 0.6
	wahl = []
	ton.spiel("lege")
	g.naechster_halt()
	_halt()

func _sage(t: String, p: Vector2, f: Color, mal := 0.7) -> void:
	_text.append([t, p, 0.0, f, mal])

# --- Zeit ---------------------------------------------------------------------------

func _tx() -> float:
	return O.x + Guss.B * Z / 2.0

func _process(dt: float) -> void:
	if g == null:
		return
	_t += dt
	_auftritt = minf(1.0, _auftritt + dt * 2.6)
	_beben = move_toward(_beben, 0.0, dt * 12)
	_tiegel = move_toward(_tiegel, 0.0, dt * 2)
	_gold = lerpf(_gold, g.gold, 1.0 - exp(-dt * 9.0))
	for id: int in _heiss.keys():
		_heiss[id] -= dt * 0.8
		if _heiss[id] <= 0.0 or not g.dinge.has(id):
			_heiss.erase(id)
	for id: int in _pop.keys():
		_pop[id] = lerpf(_pop[id], 0.0, 1.0 - exp(-dt * 9.0))
	for q: Array in _text:
		q[2] += dt
	_text = _text.filter(func(q: Array) -> bool: return q[2] < 1.8)
	if not _giesst and im_wagen(_maus) and hand.is_empty():
		g.quelle = feld_an(_maus)
	if _giesst:
		_naechster -= dt
		if _naechster <= 0.0:
			_naechster = 0.27
			if g.tropfen():
				var p: Vector2i = g.guss[-1]
				koerner.funken((Vector2(p) + Vector2(0.5, 0.5)) * Z, 5, 40)
				ton.spiel("puff", -8, 0.8 + 0.07 * g.guss.size())
				var w := Guss.erkenne(g.guss)
				if not w.is_empty():
					ton.spiel("tick", -4, 1.0 + 0.08 * g.guss.size())
			else:
				ton.spiel("nein", -10)
				_giesst = false
				_erstarre()
	knopf.visible = wahl.is_empty()
	knopf.text = "Noch mal" if ende else "Weiterziehen" if g.halt < HALTE else "Abrechnen"
	knopf.position = Vector2(194, 205) if ende else Vector2(160, 239)
	_hint.position = Vector2(sin(_t * 47.0), cos(_t * 39.0)) * _beben * 0.4
	_hint.queue_redraw()
	_vorn.queue_redraw()

# --- Zeichnen ------------------------------------------------------------------------

func _mitte(t: Dictionary) -> Vector2:
	return O + (Vector2(t.x, t.y) + Vector2(Guss.mass(t.z)) / 2.0) * Z

## Ein Feld Metall, das mit seinen Nachbarn zusammenläuft.
static func fliess(c: CanvasItem, alle: Array, q: Vector2i, o: Vector2, k: float, rand: float, farbe: Color) -> void:
	var r := Rect2(o + Vector2(q) * k, Vector2(k, k)).grow(-rand)
	Stil.kasten(c, r, farbe, Color.TRANSPARENT, 0.0, 3.0)
	if alle.has(q + Vector2i(1, 0)):
		c.draw_rect(Rect2(r.position + Vector2(k / 2.0, 0), Vector2(k, r.size.y)), farbe)
	if alle.has(q + Vector2i(0, 1)):
		c.draw_rect(Rect2(r.position + Vector2(0, k / 2.0), Vector2(r.size.x, k)), farbe)
	if alle.has(q + Vector2i(1, 0)) and alle.has(q + Vector2i(0, 1)) and alle.has(q + Vector2i(1, 1)):
		c.draw_rect(Rect2(r.get_center(), Vector2(k, k)), farbe)

static func male(c: CanvasItem, t: Dictionary, m: Vector2, k: float, farbe := Color.WHITE, marken := true) -> void:
	var d := int(t.d)
	if t.art == "klumpen":
		var o := m - Vector2(Guss.mass(t.z)) * k / 2.0
		for lage in 2:
			for q: Vector2i in t.z:
				fliess(c, t.z, q, o, k, 0.4 + 1.1 * lage, (Stil.TINTE if lage == 0 else Color("8b8f9c")) * farbe)
		return
	var guss: bool = Guss.FORM.has(t.art)
	var f: Array = Guss.felder(Guss.FORM[t.art][2] if guss else Guss.WARE[t.art])
	var g_ := Vector2(Guss.mass(f)) * k
	if guss and not t.eig.is_empty():
		farbe *= Color.WHITE.lerp(TON_[t.eig[0]], 0.6)
	c.draw_set_transform(m, d * PI / 2.0, Vector2(-1 if t.um else 1, 1))
	c.draw_texture_rect(Stil.bild(("n_" if guss or t.art == "stein" else "i_") + t.art), Rect2(-g_ / 2.0, g_), false, farbe)
	c.draw_set_transform(Vector2.ZERO)
	if t.stein != "":
		c.draw_texture_rect(Stil.bild(("n_" if t.stein == "stein" else "i_") + t.stein), Rect2(m - Vector2(k, k) * 0.55, Vector2(k, k) * 1.1), false)
	if guss and marken:
		for i in t.eig.size():
			var p := m + Vector2((i - (t.eig.size() - 1) / 2.0) * k * 0.62, g_[1 if d % 2 == 0 else 0] / 2.0 - k * 0.22)
			Stil.kreis(c, p, k * 0.29, Stil.TINTE)
			Stil.kreis(c, p, k * 0.24, Stil.BEIN)
			c.draw_texture_rect(Stil.bild("i_" + BILD[t.eig[i]]), Rect2(p - Vector2(k, k) * 0.19, Vector2(k, k) * 0.38 * (Vector2(0.55, 1) if t.eig[i] in ["magisch", "heilend"] else Vector2.ONE)), false)

func _male_wagen() -> void:
	var c := _hint
	var gr := Vector2(Guss.B, Guss.H) * Z
	c.draw_texture_rect(Stil.bild("wr_5_4"), Rect2(O, gr), false)
	for x in Guss.B + 1:
		c.draw_line(O + Vector2(x * Z, 0), O + Vector2(x * Z, gr.y), Color(0.70, 0.24, 0.16, 0.30), 0.3)
	for y in Guss.H + 1:
		c.draw_line(O + Vector2(0, y * Z), O + Vector2(gr.x, y * Z), Color(0.70, 0.24, 0.16, 0.30), 0.3)
	var ueber := {}
	if hand.is_empty() and not _giesst and wahl.is_empty() and im_wagen(_maus):
		var i: int = g.feld.get(feld_an(_maus), 0)
		if i == 0 and g.metall > 0:
			ueber = {"an": true}
	# Vorschau: So liefe es
	var z := ziel()
	if _giesst or not ueber.is_empty() or not z.is_empty():
		var alt := {}
		if not z.is_empty():
			alt = g.dinge[hand.id].duplicate()
			g.bewege(hand.id, z[0], z[1], hand.d)
		var v := g.vorschau(mini(g.metall, 6 if g.guss.is_empty() else 3))
		var kuer: Array = []
		for i in v.size():
			kuer.append(v[i])
			if i < g.guss.size():
				continue
			var a := 0.62 - 0.075 * (i - g.guss.size())
			var r := Rect2(O + Vector2(v[i]) * Z, Vector2(Z, Z)).grow(-1.2)
			Stil.kasten(c, r, Color(0.93, 0.52, 0.14, a * (0.45 if _giesst else 0.75)), Color(0.76, 0.2, 0.1, a), 0.5, 2.0)
			Stil.schreibe(c, str(i + 1), r.get_center(), 8, Color(Stil.TINTE, a + 0.2))
		if not alt.is_empty():
			g.bewege(hand.id, alt.x, alt.y, alt.d)
	for id: int in g.dinge:
		if hand.get("id", 0) == id:
			continue
		var t: Dictionary = g.dinge[id]
		var ziel_ := O + Vector2(t.x, t.y) * Z
		_ort[id] = (_ort.get(id, ziel_) as Vector2).lerp(ziel_, 0.35)
		var m: Vector2 = _ort[id] + Vector2(Guss.mass(t.z)) * Z / 2.0
		var h: float = _heiss.get(id, 0.0)
		male(c, t, m, Z * (1.0 + _pop.get(id, 0.0) * 0.4), Color.WHITE.lerp(Color(2.0, 1.0, 0.35), h))
	# Flüssiges Metall
	if not g.guss.is_empty():
		for lage in 3:
			for p: Vector2i in g.guss:
				fliess(c, g.guss, p, O, Z, 0.3 + 1.3 * lage, [Color("a32a14"), Color("ee7a1e"), Color("ffc94a")][lage])
	c.draw_texture(Stil.bild("w_5_4"), O - Vector2(32, 72))
	for x: float in [26.0, gr.x - 26]:
		c.draw_texture(Stil.bild("rad_0"), Vector2(O.x + x, O.y + gr.y + 24) - Vector2(21, 21))
	for p: Vector2 in [Vector2(-22, 4), Vector2(gr.x + 25, 6)]:
		c.draw_texture(Stil.bild("laterne"), O + p - Vector2(8, 0))
	# Der große Tiegel: Vorrat, und was man hineinwirft, schmilzt wieder ein
	var tw := Vector2(34, 34) * (1.0 + 0.12 * _tiegel)
	var tm := Vector2(_tx(), TIEGEL_Y - 6)
	var schmelzbar: bool = not hand.is_empty() and (g.ist_guss(hand.id) or g.dinge[hand.id].art in ["erz", "eisen"])
	if schmelzbar:
		Stil.kreis(c, tm, 22 + sin(_t * 6.0), Color(1.0, 0.8, 0.35, 0.5))
	c.draw_texture_rect(Stil.bild("n_tiegel"), Rect2(tm - tw / 2.0, tw), false)
	Stil.gross(c, str(g.metall), tm + Vector2(0, 5), 0.75, Stil.BEIN)

func _wunsch_ding(k: Dictionary) -> Dictionary:
	return {"art": k.form, "z": [], "d": 0, "um": false, "eig": [k.eig] if k.eig != "" else [], "stein": "stein" if k.get("gefasst", false) else ""}

static func umriss(c: CanvasItem, f: Array, m: Vector2, k: float, farbe: Color, rand := Color.TRANSPARENT) -> void:
	var o := m - Vector2(Guss.mass(f)) * k / 2.0
	for q: Vector2i in f:
		Stil.kasten(c, Rect2(o + Vector2(q) * k, Vector2(k, k)).grow(-k * 0.05), farbe, rand, 0.4 if rand.a > 0 else 0.0, 0.5)

## Die Kelle hängt an der Maus und gießt genau dort.
func _male_kelle(c: CanvasItem) -> void:
	if not hand.is_empty() or not wahl.is_empty() or ende or g.metall <= 0 and not _giesst or not (im_wagen(_maus) or _giesst) or (not _giesst and g.feld.has(g.quelle)):
		return
	var m := O + (Vector2(g.quelle) + Vector2(0.5, 0.5)) * Z
	if _giesst:
		var ob := O.y + Guss.H * Z
		for y in range(g.quelle.y, Guss.H):
			var p := Vector2i(g.quelle.x, y)
			if g.feld.has(p) or g.guss.has(p):
				ob = O.y + y * Z + 4.0
				break
		var w := 2.0 + 0.7 * sin(_t * 23.0)
		if ob > m.y - 8:
			c.draw_rect(Rect2(m.x - w - 0.7, m.y - 10, w * 2 + 1.4, ob - m.y + 10), Color("a32a14"))
			c.draw_rect(Rect2(m.x - w, m.y - 10, w * 2, ob - m.y + 10), Color("ffb03a"))
	c.draw_set_transform(m + Vector2(0, -14 - (0.0 if _giesst else 1.5 * sin(_t * 3.0))), 0.0)
	c.draw_texture_rect(Stil.bild("n_tiegel"), Rect2(-10, -10, 20, 20), false)
	c.draw_set_transform(Vector2.ZERO)

func _male_vorn() -> void:
	var c := _vorn
	_male_kelle(c)
	# Kunde
	var offen := g.kunden.any(func(k: Dictionary) -> bool: return not k.weg)
	if offen and wahl.is_empty() and not ende:
		var k: Dictionary = g.kunden[_wer]
		var t := Stil.bild("g_" + k.wer)
		var gr := t.get_size() * 0.80
		var e := 1.0 - pow(1.0 - _auftritt, 3.0)
		c.draw_texture_rect(t, Rect2(Vector2(262 + (1.0 - e) * 130.0, 180 - gr.y + sin(_t * 1.6) * 0.8), gr), false, Color(1, 1, 1, e))
		c.draw_style_box(Stil.flaeche("u_papier", 10), ZETTEL)
		var satz: String = EGAL[k.eig] + "." if k.form == "" else WEN[k.form] + (" mit Stein" if k.get("gefasst", false) else "") + "."
		Stil.initiale(c, satz, ZETTEL.position + Vector2(9, 15), ZETTEL.size.x - 17)
		var w := ware_auf_zettel()
		var nimmt: bool = not hand.is_empty() and g.will(k, g.dinge[hand.id])
		Stil.kasten(c, w, Stil.FACH, Color("f28b36") if nimmt else Stil.TINTE, 2.0 if nimmt else 1.0, 2.0)
		if k.form != "":
			var d := _wunsch_ding(k)
			var f := Guss.felder(Guss.FORM[k.form][2])
			var kk := minf(10.0, 46.0 / Guss.mass(f).y)
			umriss(c, f, w.get_center() - Vector2(24, 0), kk, Color(0.93, 0.52, 0.14, 0.75), Color("a32a14"))
			male(c, d, w.get_center() + Vector2(23, 0), kk, Color.WHITE, false)
		if k.eig != "":
			var p := ZETTEL.position + Vector2(20, 114)
			c.draw_texture_rect(Stil.bild("i_" + BILD[k.eig]), Rect2(p - Vector2(7, 7) * (Vector2(0.55, 1) if k.eig in ["magisch", "heilend"] else Vector2.ONE), Vector2(14, 14) * (Vector2(0.55, 1) if k.eig in ["magisch", "heilend"] else Vector2.ONE)), false)
			Stil.schreibe_links(c, "muss es berühren", p + Vector2(11, 0), 8, Color("5a3a2a"))
		if k.form != "":
			Stil.schreibe(c, "+%d" % g.lohn(k, _wunsch_ding(k)), ZETTEL.position + Vector2(96 if k.eig == "" else 96, 114 if k.eig == "" else 104), 19, Color("2a7044"))
	for i in g.kunden.size():
		var k: Dictionary = g.kunden[i]
		var r := reiter(i)
		var an: bool = i == _wer and not k.weg
		c.draw_texture_rect(Stil.bild("q_" + k.wer), r.grow(-1), false, Color(0.35, 0.32, 0.36) if k.weg else Color.WHITE)
		Stil.kasten(c, r, Color.TRANSPARENT, Color("f28b36") if an else Stil.TINTE, 1.75 if an else 1.0, 0.75)
		if k.weg:
			Stil.zeichne(c, "u_siegel", r.get_center())
		elif k.form != "":
			Stil.kasten(c, Rect2(r.end - Vector2(13, 13), Vector2(14, 14)), Stil.BEIN, Stil.TINTE, 1.0, 1.5)
			var f := Guss.felder(Guss.FORM[k.form][2])
			umriss(c, f, r.end - Vector2(6, 6), minf(3.2, 10.0 / Guss.mass(f).y), Color("cf3a28"))
	# Formenbuch
	for x in 4:
		c.draw_texture_rect(Stil.bild("u_theke"), Rect2(258 + x * 64, 176, 64, 96), false)
	var i := 0
	var zeige := ""
	for a: String in Guss.FORM:
		var r := Rect2(264 + (i % 8) * 26.6, 189 + (i / 8) * 40.0, 24.5, 37)
		var gesucht := g.kunden.any(func(k: Dictionary) -> bool: return not k.weg and k.form == a)
		Stil.kasten(c, r, Color("fff6dc") if gesucht else Stil.FACH, Color("f28b36") if gesucht else Stil.TINTE, 1.5 if gesucht else 0.75, 2.0)
		var f := Guss.felder(Guss.FORM[a][2])
		umriss(c, f, r.position + Vector2(12.2, 14.5), minf(6.2, 25.0 / Guss.mass(f).y), Color("cf3a28") if gesucht else Color("b98d6a"))
		Stil.schreibe(c, str(Guss.FORM[a][1]), r.position + Vector2(12.2, 31.5), 8, Stil.TINTE)
		if r.has_point(_maus):
			zeige = a
		i += 1
	# Kasse und Leiste
	c.draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(402, 1, 77, 36))
	Stil.zeichne(c, "z_muenze", Vector2(415, 12))
	Stil.schreibe(c, str(roundi(_gold)), Vector2(447, 12), 27, Stil.GOLD, true)
	for h in HALTE:
		Stil.kreis(c, Vector2(420 + h * 10.0, 28), 2.6, Stil.GOLD if h < g.halt else Color("16285a"))
	c.draw_style_box(Stil.flaeche("u_tafel", 6), Rect2(4, 236, 254, 31))
	Stil.schreibe_links(c, "Metall", Vector2(14, 251.5), 19, Stil.BEIN)
	for n in mini(g.metall, 30):
		Stil.kasten(c, Rect2(56 + (n % 15) * 6.6, 243.5 + (n / 15) * 8.0, 5.6, 6.6), Color("ffb03a") if not _giesst else Color("ff8a2a"), Stil.TINTE, 0.5, 0.5)
	if not _gegossen and not _giesst and wahl.is_empty() and _t > 1.2:
		_schildchen(c, "Maustaste halten: gießen", "Loslassen, wenn die Form stimmt", Vector2(112, 104))
	# Name während des Gießens
	if _giesst and not g.guss.is_empty():
		var w := Guss.erkenne(g.guss)
		var s: String = Guss.FORM[w[0]][0] if not w.is_empty() else "..."
		var eig := g.faerbt(g.guss)
		var b := Stil.breite(s, 27) + 20 + eig.size() * 15
		var p := Vector2(_tx(), 18)
		Stil.kasten(c, Rect2(p - Vector2(b / 2, 11), Vector2(b, 22)), Stil.PAPIER, Stil.TINTE, 1.0, 2.0)
		Stil.schreibe(c, s, p - Vector2(eig.size() * 7.5, 0), 27, Color("b02c1c") if not w.is_empty() else Color("9a7a5c"))
		for n in eig.size():
			var q := p + Vector2(b / 2 - 11 - n * 15, 0)
			c.draw_texture_rect(Stil.bild("i_" + BILD[eig[n]]), Rect2(q - Vector2(6, 6), Vector2(12, 12) * (Vector2(0.55, 1) if eig[n] in ["magisch", "heilend"] else Vector2.ONE)), false)
	elif zeige != "":
		_schildchen(c, Guss.FORM[zeige][0], "", _maus - Vector2(0, 16))
	elif hand.is_empty() and wahl.is_empty() and not ende and im_wagen(_maus) and _text.is_empty():
		var id: int = g.feld.get(feld_an(_maus), 0)
		if id != 0:
			var t: Dictionary = g.dinge[id]
			if t.art == "klumpen":
				_schildchen(c, "Klumpen", "Zurück in den Tiegel damit.", _mitte(t) - Vector2(0, Guss.mass(t.z).y * Z / 2 + 16))
			elif g.ist_guss(id):
				_schildchen(c, name_von(t), "Wert %d" % g.wert(t), _mitte(t) - Vector2(0, Guss.mass(t.z).y * Z / 2 + 16))
			else:
				_schildchen(c, WARENNAME[t.art], TUT[t.art], _mitte(t) - Vector2(0, Guss.mass(t.z).y * Z / 2 + 16))
	if not wahl.is_empty():
		c.draw_rect(Rect2(0, 0, 480, 270), Color(0.10, 0.055, 0.04, 0.82))
		Stil.schreibe(c, "Eins kommt mit", Vector2(240, 44), 27, Stil.GOLD, true)
		for n in wahl.size():
			var r := karte(n)
			var an := r.has_point(_maus)
			r.position.y -= 4 if an else 0
			c.draw_style_box(Stil.flaeche("u_papier", 10), r)
			if an:
				c.draw_rect(r.grow(1), Stil.GOLD, false, 1)
			var a: String = wahl[n]
			male(c, {"art": a, "d": 0, "um": false, "eig": [], "stein": "", "z": []}, r.position + Vector2(53, 36), 17.0)
			Stil.schreibe(c, WARENNAME[a], r.position + Vector2(53, 70), 21, Stil.TINTE)
			Stil.absatz(c, TUT[a], r.position + Vector2(9, 88), 88, 17, Color("5a3a2a"), true)
	if ende:
		c.draw_rect(Rect2(0, 0, 480, 270), Color(0.10, 0.055, 0.04, 0.82))
		c.draw_style_box(Stil.flaeche("u_papier", 10), Rect2(120, 40, 240, 160))
		Stil.schreibe(c, "%d Gold" % g.gold, Vector2(240, 66), 27, Color("b02c1c"))
		if not bestes.is_empty():
			Stil.schreibe(c, "Dein bestes Stück", Vector2(240, 90), 17, Color("5a3a2a"))
			male(c, bestes, Vector2(240, 134), minf(18.0, 64.0 / Guss.mass(bestes.z).y))
			Stil.schreibe(c, "%s: %d" % [name_von(bestes), bestes.gold], Vector2(240, 184), 17, Stil.TINTE)
	if not hand.is_empty():
		var t: Dictionary = g.dinge[hand.id].duplicate()
		var z := ziel()
		t.z = Guss.dreh(t.z, posmod(hand.d - t.d, 4))
		t.d = hand.d
		if not z.is_empty():
			for q: Vector2i in z[2]:
				c.draw_rect(Rect2(O + Vector2(q + Vector2i(z[0], z[1])) * Z, Vector2(Z, Z)).grow(-0.6), Color(0.35, 0.6, 0.3, 0.35))
		male(c, t, _maus + hand.griff, Z * 1.05, Color(1, 1, 1, 0.92))
	for q: Array in _text:
		var u: float = q[2] / 1.8
		Stil.gross(c, q[0], q[1] + Vector2(0, -26.0 * (1.0 - pow(1.0 - u, 3.0))), q[4] * (1.0 + 0.5 * maxf(0.0, 1.0 - u * 9.0)), Color(q[3], 1.0 - pow(u, 4.0)))

func _schildchen(c: CanvasItem, a: String, b: String, p: Vector2) -> void:
	var w := maxf(Stil.breite(a, 17), Stil.breite(b, 8)) + 14
	var h := 24.0 if b != "" else 15.0
	p = Vector2(clampf(p.x, w / 2 + 4, 476 - w / 2), maxf(p.y, h / 2 + 4))
	Stil.kasten(c, Rect2(p - Vector2(w, h) / 2, Vector2(w, h)), Stil.PAPIER, Stil.TINTE, 0.75, 1.5)
	Stil.schreibe(c, a, p - Vector2(0, 5 if b != "" else 0), 17, Stil.TINTE)
	if b != "":
		Stil.schreibe(c, b, p + Vector2(0, 6), 8, Color("5a3a2a"))
