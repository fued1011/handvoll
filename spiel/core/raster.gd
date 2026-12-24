class_name Raster
extends RefCounted
## Der Laderaum: kleine Felder, Dinge mit Formen, Geräte mit einer Kammer, in die man Dinge legt. Reine Regeln, keine Knoten.
## Ding: {id, art, x, y, d}. Gerät zusätzlich: arbeit [{rez, ids, t, dauer}], warte, uhr.
static var _dinge := {}
static var _spiel := {}
static var _formen := {}
const NACHBARN := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
var b := 15
var h := 9
var dinge := {}
var feld := PackedInt32Array()      # wer liegt hier (Ding oder Wand eines Geräts)
var kammer := PackedInt32Array()    # zu welchem Gerät gehört dieses Feld als Kammer
var naechste_id := 1
var hast := 0.0                     # so viel schneller arbeitet gerade alles (Laden setzt es)

static func art(a: String) -> Dictionary:
	if _dinge.is_empty():
		_dinge = JSON.parse_string(FileAccess.get_file_as_string("res://daten/dinge.json"))
	return _dinge[a]

static func alle() -> Dictionary:
	art("erz")
	return _dinge

static func spiel() -> Dictionary:
	if _spiel.is_empty():
		_spiel = JSON.parse_string(FileAccess.get_file_as_string("res://daten/spiel.json"))
	return _spiel

static func ist_geraet(a: String) -> bool:
	return art(a).get("geraet", false)

static func ist_tier(a: String) -> bool:
	return art(a).get("tier", false)

## Was ein Tier auf dieser Stufe bewirkt.
static func kraft(t: Dictionary) -> float:
	return float(art(t.art).st[int(t.get("stufe", 1)) - 1])

static func wirkt(a: String) -> String:
	return art(a).wirkt[0] if ist_tier(a) else ""

## Der Satz zu einem Tier, mit der Zahl seiner Stufe.
static func tiersatz(a: String, stufe: int) -> String:
	var k: float = art(a).st[stufe - 1]
	var z := str(int(k)) if is_equal_approx(k, roundf(k)) else ("%.1f" % k).replace(".", ",")
	if wirkt(a) in ["guete", "reift"]:
		z = ["einen Stern", "zwei Sterne", "drei Sterne"][stufe - 1]
	return (art(a).text as String) % z

func tiere(wirkung := "") -> Array:
	return dinge.values().filter(func(t: Dictionary) -> bool: return ist_tier(t.art) and (wirkung == "" or wirkt(t.art) == wirkung))

static func wert(a: String) -> int:
	return int(art(a).wert)

## Felder relativ zur linken oberen Ecke, nach "d" Vierteldrehungen. Geräte drehen sich nicht (der Greifer nur im Bild).
static func form(a: String, d := 0) -> Array:
	if ist_geraet(a) or art(a).get("fracht", false):
		d = 0
	var s := "%s%d" % [a, d % 4]
	if not _formen.has(s):
		var z: Array = art(a).form
		var p: Array[Vector2i] = []
		for y in z.size():
			for x in (z[y] as String).length():
				if z[y][x] == "X":
					p.append(Vector2i(x, y))
		for i in d % 4:
			var hoch := 0
			for q in p:
				hoch = maxi(hoch, q.y)
			for j in p.size():
				p[j] = Vector2i(hoch - p[j].y, p[j].x)
		_formen[s] = p
	return _formen[s]

static func mass(a: String, d := 0) -> Vector2i:
	var z: Array = art(a).form
	var m := Vector2i((z[0] as String).length(), z.size())
	return Vector2i(m.y, m.x) if d % 2 == 1 and not ist_geraet(a) and not art(a).get("fracht", false) else m

static func dreht(a: String) -> bool:
	if art(a).get("dreht", false):
		return true
	return not ist_geraet(a) and not art(a).get("fracht", false) and (mass(a).x != mass(a).y or form(a).size() != mass(a).x * mass(a).y)

func _init(breite := 15, hoehe := 9) -> void:
	b = breite
	h = hoehe
	feld.resize(b * h)
	kammer.resize(b * h)

func drin(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < b and p.y < h

func bei(p: Vector2i) -> int:
	return feld[p.y * b + p.x] if drin(p) else 0

func kammer_bei(p: Vector2i) -> int:
	return kammer[p.y * b + p.x] if drin(p) else 0

static func _in_kammer(a: String, q: Vector2i) -> bool:
	if not art(a).has("kammer"):
		return false
	var k: Array = art(a).kammer
	return q.x >= int(k[0]) and q.y >= int(k[1]) and q.x < int(k[0]) + int(k[2]) and q.y < int(k[1]) + int(k[3])

func passt(a: String, x: int, y: int, d: int, ohne: Array = []) -> bool:
	var g: bool = ist_geraet(a) or art(a).get("fracht", false)
	var wo := -1
	for q: Vector2i in form(a, d):
		var p := q + Vector2i(x, y)
		if not drin(p):
			return false
		var i := feld[p.y * b + p.x]
		if i != 0 and not ohne.has(i):
			return false
		var k := kammer[p.y * b + p.x]
		if ohne.has(k):
			k = 0
		if wo == -1:
			wo = k
		if k != wo or (g and k != 0):       # nichts liegt halb in einer Kammer, Geräte nie ganz
			return false
	return true

func _trage_ein(t: Dictionary, da: bool) -> void:
	for q: Vector2i in form(t.art, t.d):
		var i: int = (q.y + t.y) * b + q.x + t.x
		if _in_kammer(t.art, q):
			kammer[i] = t.id if da else 0
		else:
			feld[i] = t.id if da else 0

func lege(a: String, x: int, y: int, d := 0) -> int:
	if not passt(a, x, y, d):
		return 0
	var t := {"id": naechste_id, "art": a, "x": x, "y": y, "d": d}
	if ist_geraet(a):
		t.merge({"arbeit": [], "warte": 0.0, "uhr": 0.0})
	naechste_id += 1
	dinge[t.id] = t
	_trage_ein(t, true)
	return t.id

func nimm(id: int) -> void:
	var t: Dictionary = dinge[id]
	_unterbrich(id)
	_trage_ein(t, false)
	dinge.erase(id)

func inhalt(geraet: int) -> Array:
	var aus: Array = []
	for i in kammer.size():
		if kammer[i] == geraet and feld[i] != 0 and not aus.has(feld[i]):
			aus.append(feld[i])
	return aus

func geraet_von(id: int) -> int:
	var t: Dictionary = dinge[id]
	if t.has("arbeit"):
		return 0
	var q: Vector2i = form(t.art, t.d)[0]
	return kammer[(q.y + t.y) * b + q.x + t.x]

## Geräte wandern mit allem, was in ihnen liegt.
func kann_bewegen(id: int, x: int, y: int, d: int) -> bool:
	var t: Dictionary = dinge[id]
	return passt(t.art, x, y, d, [id] + (inhalt(id) if t.has("arbeit") else []))

func bewege(id: int, x: int, y: int, d: int) -> bool:
	if not kann_bewegen(id, x, y, d):
		return false
	var t: Dictionary = dinge[id]
	var mit := inhalt(id) if t.has("arbeit") else []
	var v := Vector2i(x - t.x, y - t.y)
	if not t.has("arbeit") and (v != Vector2i.ZERO or t.d != d):
		_unterbrich(id)
	for i: int in mit:
		_trage_ein(dinge[i], false)
	_trage_ein(t, false)
	t.x = x
	t.y = y
	t.d = d
	_trage_ein(t, true)
	for i: int in mit:
		dinge[i].x += v.x
		dinge[i].y += v.y
		_trage_ein(dinge[i], true)
	return true

func platz_fuer(a: String, wo := 0) -> Array:
	for d in ([0, 1] if dreht(a) and not ist_geraet(a) else [0]):
		for y in range(h - 1, -1, -1):
			for x in b:
				if passt(a, x, y, d):
					var q: Vector2i = form(a, d)[0]
					if kammer[(q.y + y) * b + q.x + x] == wo:
						return [x, y, d]
	return []

func zaehle(a: String) -> int:
	var n := 0
	for t: Dictionary in dinge.values():
		n += int(t.art == a)
	return n

func beruehrt(id: int) -> Array:
	var aus: Array = []
	var t: Dictionary = dinge[id]
	for q: Vector2i in form(t.art, t.d):
		for n: Vector2i in NACHBARN:
			var i := bei(q + Vector2i(t.x, t.y) + n)
			if i != 0 and i != id and not aus.has(i):
				aus.append(i)
	return aus

# --- Arbeit -------------------------------------------------------------------

static func rezepte_fuer(geraet: String) -> Array:
	return spiel().rezepte.filter(func(r: Array) -> bool: return r[0] == geraet)

static func rezept_von(ware: String) -> Array:
	for r: Array in spiel().rezepte:
		if ergebnis(r).has(ware):
			return r
	return []

static func ergebnis(r: Array) -> Array:
	return r[2] if r[2] is Array else [r[2]]

func _unterbrich(id: int) -> void:
	for t: Dictionary in dinge.values():
		if t.has("arbeit"):
			t.arbeit = t.arbeit.filter(func(j: Dictionary) -> bool: return not j.ids.has(id))

## Bester Platz für ein Tier: neben dem, worauf es wirkt, sonst in eine Ecke, damit wenig Raum zerfällt.
func platz_fuer_tier(a: String) -> Array:
	var best: Array = []
	var gut := -1.0
	for y in h:
		for x in b:
			if not passt(a, x, y, 0) or kammer[y * b + x] != 0:
				continue
			var s := 0.0
			var bei_ := {}
			for q: Vector2i in form(a):
				for n: Vector2i in NACHBARN:
					var p := q + n
					if p.x >= 0 and p.y >= 0 and p.x < mass(a).x and p.y < mass(a).y:
						continue
					p += Vector2i(x, y)
					var i := bei(p)
					if not drin(p) or i != 0:
						s += 1.0
					if i != 0:
						bei_[i] = true
			for i: int in bei_:
				var g: Dictionary = dinge[i]
				var w: Array = art(a).wirkt
				if (w[0] == "guete" and g.art == w[1]) or (w[0] in ["nah", "doppelt"] and g.has("arbeit") and art(g.art).has("kammer")):
					s += 40.0
			if w_frei(a, x, y):
				s -= 6.0
			if s > gut:
				gut = s
				best = [x, y, 0]
	return best

## Steht das Tier mitten im Raum?
func w_frei(a: String, x: int, y: int) -> bool:
	return x > 0 and y > 0 and x + mass(a).x < b and y + mass(a).y < h

## Welche Dinge aus "ids" ergeben das Rezept? Leer, wenn etwas fehlt.
func _treffer(r: Array, ids: Array) -> Array:
	var rest := ids.duplicate()
	var aus: Array = []
	for a: String in r[1]:
		var da := -1
		for i: int in rest:
			if dinge[i].art == a:
				da = i
				break
		if da < 0:
			return []
		rest.erase(da)
		aus.append(da)
	return aus

func tempo(id: int) -> float:
	var f := 1.0 + hast
	for i: int in beruehrt(id):
		if dinge[i].art == "blasebalg":
			f += 0.6
		elif wirkt(dinge[i].art) == "nah" or (wirkt(dinge[i].art) == "feuer" and dinge[id].art == "ofen"):
			f += kraft(dinge[i]) / 100.0
	return f

## Zeit vergeht. Gibt zurück, was geschehen ist: [{t: fertig|los|voll|neu|griff, ...}]
func schritt(dt: float) -> Array:
	var aus: Array = []
	for id: int in dinge.keys():
		var t: Dictionary = dinge.get(id, {})
		if t.is_empty() or not t.has("arbeit"):
			continue
		if art(t.art).has("kammer"):
			_arbeite(t, dt, aus)
		elif art(t.art).has("macht") or wirkt(t.art) == "macht":
			_wachse(t, dt, aus)
		elif t.art == "greifer":
			_greife(t, dt, aus)
	return aus

func _arbeite(t: Dictionary, dt: float, aus: Array) -> void:
	var f := tempo(t.id)
	for j: Dictionary in t.arbeit.duplicate():
		j.t = minf(j.dauer, j.t + dt * f)
		if j.t >= j.dauer:
			_vollende(t, j, aus)
	# Nach jeder Änderung kurz warten: Vielleicht kommt noch etwas dazu.
	var ids := inhalt(t.id)
	var stand := hash(ids)
	if t.get("stand", 0) != stand:
		t.stand = stand
		t.warte = 0.9
	t.warte -= dt
	if t.warte > 0.0:
		return
	var parallel: bool = t.art == "ofen"
	var rez := rezepte_fuer(t.art)
	rez.sort_custom(func(x: Array, y: Array) -> bool: return x[1].size() > y[1].size())
	for r: Array in rez:
		while true:
			var frei := ids.filter(func(i: int) -> bool: return not t.arbeit.any(func(j: Dictionary) -> bool: return j.ids.has(i) and (j.rez[1].size() >= r[1].size())))
			var m := _treffer(r, frei)
			if m.is_empty() or (not parallel and t.arbeit.any(func(j: Dictionary) -> bool: return j.rez[1].size() >= r[1].size())):
				break
			t.arbeit = t.arbeit.filter(func(j: Dictionary) -> bool: return not j.ids.any(func(i: int) -> bool: return m.has(i)))
			t.arbeit.append({"rez": r, "ids": m, "t": 0.0, "dauer": float(r[3])})
			aus.append({"t": "los", "geraet": t.id, "rez": r})

func _vollende(t: Dictionary, j: Dictionary, aus: Array) -> void:
	var weg: Array = j.ids.map(func(i: int) -> Dictionary: return dinge[i].duplicate())
	for i: int in j.ids:
		_trage_ein(dinge[i], false)
	var neu: Array = []
	for a: String in ergebnis(j.rez):
		var p := _platz_in(t.id, a, Vector2i(weg[0].x, weg[0].y), weg[0].d)
		if p.is_empty():
			break
		var id := naechste_id
		naechste_id += 1
		dinge[id] = {"id": id, "art": a, "x": p[0], "y": p[1], "d": p[2]}
		_trage_ein(dinge[id], true)
		neu.append(id)
	if neu.size() < ergebnis(j.rez).size():      # kein Platz: alles zurück, wartet
		for i: int in neu:
			_trage_ein(dinge[i], false)
			dinge.erase(i)
		for i: int in j.ids:
			_trage_ein(dinge[i], true)
		if not j.get("voll", false):
			j["voll"] = true
			aus.append({"t": "voll", "geraet": t.id})
		return
	for i: int in j.ids:
		dinge.erase(i)
	t.arbeit.erase(j)
	var g := 0.0
	for w: Dictionary in weg:
		g += float(w.get("g", 0)) / weg.size()
	for i: int in beruehrt(t.id):
		var n: Dictionary = dinge[i]
		if wirkt(n.art) == "guete" and art(n.art).wirkt[1] == t.art:
			g += kraft(n)
			aus.append({"t": "tier", "id": i, "text": "*"})
	for i: int in neu:
		dinge[i]["g"] = clampi(roundi(g), 0, 3)
	for i: int in beruehrt(t.id):
		var n: Dictionary = dinge[i]
		if wirkt(n.art) == "doppelt":
			n["zahl"] = n.get("zahl", 0) + 1
			if n.zahl >= int(kraft(n)):
				var a: String = dinge[neu[0]].art
				var p := _platz_in(t.id, a, Vector2i(-1, -1), 0)
				if p.is_empty():
					p = platz_fuer(a)
				if not p.is_empty():
					n.zahl = 0
					var id := lege(a, p[0], p[1], p[2])
					dinge[id]["g"] = dinge[neu[0]].g
					neu.append(id)
					aus.append({"t": "tier", "id": i, "text": "x2"})
	aus.append({"t": "fertig", "geraet": t.id, "weg": weg, "neu": neu, "art": ergebnis(j.rez)[0]})

func _platz_in(geraet: int, a: String, wunsch: Vector2i, d0: int) -> Array:
	for d: int in [d0 % 2, 1 - d0 % 2] if dreht(a) else [0]:
		if passt(a, wunsch.x, wunsch.y, d) and _ganz_in(geraet, a, wunsch, d):
			return [wunsch.x, wunsch.y, d]
	for d: int in [0, 1] if dreht(a) else [0]:
		for y in range(h - 1, -1, -1):
			for x in b:
				if passt(a, x, y, d) and _ganz_in(geraet, a, Vector2i(x, y), d):
					return [x, y, d]
	return []

func _ganz_in(geraet: int, a: String, p: Vector2i, d: int) -> bool:
	return kammer_bei(p + form(a, d)[0]) == geraet

## [Ware, Sekunden] für alles, was von selbst etwas hervorbringt.
static func macht(t: Dictionary) -> Array:
	if ist_tier(t.art):
		return [art(t.art).wirkt[1], kraft(t)] if wirkt(t.art) == "macht" else []
	return art(t.art).get("macht", [])

func _wachse(t: Dictionary, dt: float, aus: Array) -> void:
	var m := macht(t)
	t.uhr = minf(float(m[1]), t.uhr + dt * tempo(t.id))
	if t.uhr < float(m[1]):
		return
	var g := mass(t.art)
	for d: int in [0, 1] if dreht(m[0]) else [0]:
		var q := mass(m[0], d)
		for y in range(t.y + g.y, t.y - q.y - 1, -1):
			for x in range(t.x - q.x, t.x + g.x + 1):
				if (x == t.x - q.x or x == t.x + g.x) and (y == t.y - q.y or y == t.y + g.y):
					continue
				if passt(m[0], x, y, d):
					t.uhr = 0.0
					aus.append({"t": "neu", "geraet": t.id, "id": lege(m[0], x, y, d)})
					return

## Der Greifer schaut in Richtung d (0 rechts, 1 unten, 2 links, 3 oben).
func _greife(t: Dictionary, dt: float, aus: Array) -> void:
	t.uhr += dt
	if t.uhr < 1.6:
		return
	var r: Vector2i = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)][t.d % 4]
	var hinten := _reicht(t, -r)
	var vorn := _reicht(t, r)
	for i: int in hinten.dinge:
		var a: String = dinge[i].art
		if art(a).get("roh", false) and hinten.geraet != 0:
			continue
		if hinten.geraet != 0 and dinge[hinten.geraet].arbeit.any(func(j: Dictionary) -> bool: return j.ids.has(i)):
			continue
		var ziel := _ablage(a, vorn, r)
		if ziel.is_empty():
			continue
		t.uhr = 0.0
		var alt := Vector2i(dinge[i].x, dinge[i].y)
		if bewege(i, ziel[0], ziel[1], ziel[2]):
			aus.append({"t": "griff", "geraet": t.id, "id": i, "von": alt})
			return

func _reicht(t: Dictionary, r: Vector2i) -> Dictionary:
	var aus := {"dinge": [], "geraet": 0, "felder": []}
	for k in 2:
		var p := Vector2i(t.x, t.y) + (Vector2i(2 if r.x > 0 else -1, k) if r.x != 0 else Vector2i(k, 2 if r.y > 0 else -1))
		if not drin(p):
			continue
		aus.felder.append(p)
		var i := bei(p)
		var g := kammer_bei(p)
		if i != 0 and dinge[i].has("arbeit") and art(dinge[i].art).has("kammer"):
			g = i
		if g != 0:
			aus.geraet = g
		elif i != 0 and not dinge[i].has("arbeit") and not art(dinge[i].art).get("fracht", false) and not aus.dinge.has(i):
			aus.dinge.append(i)
	if aus.geraet != 0:
		aus.dinge = inhalt(aus.geraet)
	return aus

func _ablage(a: String, vorn: Dictionary, r: Vector2i) -> Array:
	if vorn.geraet != 0:
		if not braucht(vorn.geraet, a):
			return []
		return _platz_in(vorn.geraet, a, Vector2i(-1, -1), 0)
	for d: int in [0, 1] if dreht(a) else [0]:
		var g := mass(a, d)
		for p: Vector2i in vorn.felder:
			var o := Vector2i(p.x if r.x > 0 else p.x - g.x + 1 if r.x < 0 else p.x, p.y if r.y > 0 else p.y - g.y + 1 if r.y < 0 else p.y)
			if passt(a, o.x, o.y, d) and kammer_bei(o + form(a, d)[0]) == 0:
				return [o.x, o.y, d]
	return []

## Kann dieses Gerät mit dieser Ware noch etwas anfangen?
func braucht(geraet: int, a: String) -> bool:
	var da: Array = inhalt(geraet).map(func(i: int) -> String: return dinge[i].art)
	for r: Array in rezepte_fuer(dinge[geraet].art):
		if r[1].has(a) and (da.count(a) < r[1].count(a) or dinge[geraet].art == "ofen"):
			return true
	return false
