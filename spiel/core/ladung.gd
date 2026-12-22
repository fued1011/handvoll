class_name Ladung
extends RefCounted
## Die Regeln: ein Wagen mit Dingen, die eine Stunde lang aufeinander wirken. Kein Zufall, keine Knoten.
## Ein Ding: {id, art, x, y, d (gedreht / Richtung), hitze, naesse, rauch, kalt, alter, neu}

const NACHBARN := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const RICHTUNG := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
static var _stoffe := {}

var b := 6
var h := 5
var dinge := {}          # id -> Ding
var feld: PackedInt32Array   # Feld -> id oder 0
var stunde := 0
var naechste_id := 1
var log: Array = []

static func stoffe() -> Dictionary:
	if _stoffe.is_empty():
		_stoffe = JSON.parse_string(FileAccess.get_file_as_string("res://daten/stoffe.json"))
	return _stoffe

static func stoff(art: String) -> Dictionary:
	return stoffe()[art]

static func wert(art: String) -> int:
	return int(stoff(art).get("wert", 0))

func _init(breite := 6, hoehe := 5) -> void:
	b = breite
	h = hoehe
	feld.resize(b * h)

func kopie() -> Ladung:
	var l := Ladung.new(b, h)
	l.dinge = dinge.duplicate(true)
	l.feld = feld.duplicate()
	l.stunde = stunde
	l.naechste_id = naechste_id
	return l

static func form(art: String, d: int) -> Vector2i:
	var f: Array = stoff(art).get("form", [1, 1])
	var v := Vector2i(int(f[0]), int(f[1]))
	return Vector2i(v.y, v.x) if d % 2 == 1 and art != "greifer" else v

static func felder_von(art: String, x: int, y: int, d: int) -> Array[Vector2i]:
	var aus: Array[Vector2i] = []
	var f := form(art, d)
	for j in f.y:
		for i in f.x:
			aus.append(Vector2i(x + i, y + j))
	return aus

func felder(t: Dictionary) -> Array[Vector2i]:
	return felder_von(t.art, t.x, t.y, t.d)

func drin(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < b and p.y < h

func bei(p: Vector2i) -> int:
	return feld[p.y * b + p.x] if drin(p) else 0

func passt(art: String, x: int, y: int, d: int, ohne: Array = []) -> bool:
	for p in felder_von(art, x, y, d):
		if not drin(p):
			return false
		var i := bei(p)
		if i != 0 and not ohne.has(i):
			return false
	return true

func _setze_feld(t: Dictionary, wert_: int) -> void:
	for p in felder(t):
		feld[p.y * b + p.x] = wert_

func lege(art: String, x: int, y: int, d := 0) -> int:
	if not passt(art, x, y, d):
		return 0
	var t := {"id": naechste_id, "art": art, "x": x, "y": y, "d": d, "hitze": 0, "naesse": 0, "rauch": 0, "kalt": 0, "alter": 0, "neu": stunde}
	naechste_id += 1
	dinge[t.id] = t
	_setze_feld(t, t.id)
	return t.id

func nimm(id: int) -> void:
	_setze_feld(dinge[id], 0)
	dinge.erase(id)

## Wen müsste man anheben, damit "id" dort liegen kann? null = geht nicht. Tausch nur mit genau einem Ding, das auf den alten Platz passt.
func tausch_mit(id: int, x: int, y: int, d: int) -> Variant:
	var t: Dictionary = dinge[id]
	var andere: Array = []
	for p in felder_von(t.art, x, y, d):
		if not drin(p):
			return null
		var i := bei(p)
		if i != 0 and i != id and not andere.has(i):
			andere.append(i)
	if andere.is_empty():
		return 0
	if andere.size() > 1:
		return null
	var a: Dictionary = dinge[andere[0]]
	var neu := felder_von(t.art, x, y, d)
	for p in felder_von(a.art, t.x, t.y, a.d):
		if not drin(p) or neu.has(p) or (bei(p) != 0 and bei(p) != id and bei(p) != a.id):
			return null
	return a.id

func bewege(id: int, x: int, y: int, d: int) -> bool:
	var w: Variant = tausch_mit(id, x, y, d)
	if w == null:
		return false
	var t: Dictionary = dinge[id]
	_setze_feld(t, 0)
	if w != 0:
		var a: Dictionary = dinge[w]
		_setze_feld(a, 0)
		a.x = t.x
		a.y = t.y
		_setze_feld(a, a.id)
	t.x = x
	t.y = y
	t.d = d
	_setze_feld(t, id)
	return true

## Welche Kräfte liegen an einem Ding an?
func kraefte(t: Dictionary) -> Dictionary:
	var k := {}
	for p in felder(t):
		for n: Vector2i in NACHBARN:
			var i := bei(p + n)
			if i != 0 and i != t.id:
				var s: String = stoff(dinge[i].art).get("strahlt", "")
				if s != "":
					k[s] = true
	return k

func ereignis_kraft(ereignis: String, t: Dictionary) -> String:
	if t.y != 0:
		return ""
	return {"regen": "naesse", "sonne": "hitze"}.get(ereignis, "")

## Eine Stunde fahren. "ereignis" ist das, was in dieser Stunde wirklich passiert ("" = nichts).
func schritt(ereignis := "") -> Array:
	log = []
	stunde += 1
	if ereignis == "schlagloch":
		_rutschen()
	elif ereignis == "raeuber":
		_raub()
	var kr := {}
	for id: int in dinge:
		kr[id] = kraefte(dinge[id])
		var e := ereignis_kraft(ereignis, dinge[id])
		if e != "":
			kr[id][e] = true
	var wandel: Array = []
	for id: int in dinge:
		var t: Dictionary = dinge[id]
		var s := stoff(t.art)
		var k: Dictionary = kr[id]
		if k.has("glut") and s.get("leicht", false):   # schwache Glut reicht nur für Eis und Pulver
			k["hitze"] = true
		t.alter += 0 if s.has("frisch") and k.has(s.frisch) else 1
		var fertig := false
		for kraft: String in ["naesse", "rauch", "hitze"]:
			if fertig or not s.has(kraft) or not k.has(kraft):
				continue
			t[kraft] += 1
			if t[kraft] >= int(s[kraft][0]):
				wandel.append([id, kraft])
				fertig = true
		if not fertig and s.has("kalt"):
			t.kalt = 0 if k.has("hitze") else t.kalt + 1
			if t.kalt >= int(s.kalt[0]):
				wandel.append([id, "kalt"])
				fertig = true
		if not fertig and s.has("zeit") and t.alter >= int(s.zeit[0]):
			wandel.append([id, "zeit"])
	var knall: Array = []
	for w: Array in wandel:
		_wandle(w[0], w[1], knall)
	for p: Vector2i in knall:
		_knall(p)
	var frisch := {}
	for e: Dictionary in log:
		if e.t == "wandel":
			for i: int in e.neu:
				if dinge.has(i):
					frisch[i] = true
	_greifen(frisch)
	_stroemen()
	return log

func _wandle(id: int, grund: String, knall: Array) -> void:
	if not dinge.has(id):
		return
	var t: Dictionary = dinge[id]
	var s := stoff(t.art)
	var wird: Array = s[grund][1]
	if grund == "naesse" and s.has("dazu_naesse"):
		t.naesse = 0
		_dazu(t, s.dazu_naesse)
		return
	if wird == ["knall"]:
		knall.append(Vector2i(t.x, t.y))
		return
	var plaetze := felder(t)
	var alt := t.duplicate()
	nimm(id)
	var ids: Array = []
	if wird.size() == 1:
		ids.append(lege(wird[0], alt.x, alt.y, alt.d))
	else:
		for i in wird.size():
			ids.append(lege(wird[i], plaetze[i].x, plaetze[i].y, 0))
	log.append({"t": "wandel", "id": id, "art": alt.art, "x": alt.x, "y": alt.y, "grund": grund, "neu": ids, "dinge": ids.map(func(i: int) -> Dictionary: return dinge[i].duplicate())})
	if s.has("dazu") and grund == "hitze":
		_dazu(alt, s.dazu)

func _dazu(t: Dictionary, art: String) -> void:
	var reihe: Array = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]
	for n: Vector2i in reihe:
		for p in felder(t):
			var q: Vector2i = p + n
			if drin(q) and bei(q) == 0:
				var id := lege(art, q.x, q.y)
				log.append({"t": "neu", "id": id, "art": art, "x": q.x, "y": q.y, "vx": p.x, "vy": p.y})
				return

func _knall(p: Vector2i) -> void:
	var weg: Array = []
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var i := bei(p + Vector2i(dx, dy))
			if i != 0 and not weg.has(i) and not stoff(dinge[i].art).get("geraet", false):
				weg.append(i)
	for i: int in weg:
		nimm(i)
	log.append({"t": "knall", "x": p.x, "y": p.y, "weg": weg})

## Greifer: Verwandelt sich vor ihm etwas, tauscht er es mit dem, was hinter ihm liegt (oder mit dem leeren Feld).
func _greifen(frisch: Dictionary) -> void:
	var bewegt := {}
	var greifer: Array = dinge.keys().filter(func(id: int) -> bool: return dinge[id].art == "greifer")
	greifer.sort()
	for g: int in greifer:
		var t: Dictionary = dinge[g]
		var r: Vector2i = RICHTUNG[t.d % 4]
		var vorn: Vector2i = Vector2i(t.x, t.y) + r
		var hinten: Vector2i = Vector2i(t.x, t.y) - r
		var i := bei(vorn)
		if i == 0 or not frisch.has(i) or bewegt.has(i) or not drin(hinten) or not _klein(i):
			continue
		var j := bei(hinten)
		if j != 0 and (bewegt.has(j) or not _klein(j)):
			continue
		feld[vorn.y * b + vorn.x] = j
		feld[hinten.y * b + hinten.x] = i
		dinge[i].x = hinten.x
		dinge[i].y = hinten.y
		bewegt[i] = true
		if j != 0:
			dinge[j].x = vorn.x
			dinge[j].y = vorn.y
			bewegt[j] = true
		log.append({"t": "griff", "greifer": g, "id": i, "mit": j, "x": hinten.x, "y": hinten.y, "vx": vorn.x, "vy": vorn.y})

func _klein(i: int) -> bool:
	var s := stoff(dinge[i].art)
	return not s.get("geraet", false) and not s.get("lose", false) and form(dinge[i].art, 0) == Vector2i.ONE

func _stroemen() -> void:
	for richtung: int in [1, -1]:
		var liste: Array = []
		for id: int in dinge:
			if stoff(dinge[id].art).get("faellt" if richtung == 1 else "steigt", false):
				liste.append(id)
		liste.sort_custom(func(p: int, q: int) -> bool: return dinge[p].y * richtung > dinge[q].y * richtung)
		for id: int in liste:
			var t: Dictionary = dinge[id]
			var y: int = t.y
			while drin(Vector2i(t.x, y + richtung)) and bei(Vector2i(t.x, y + richtung)) == 0:
				y += richtung
			if y != t.y:
				log.append({"t": "strom", "id": id, "x": t.x, "vy": t.y, "y": y})
				_setze_feld(t, 0)
				t.y = y
				_setze_feld(t, id)

## Schlagloch: alles Lose rutscht ein Feld nach hinten (links).
func _rutschen() -> void:
	var liste: Array = dinge.keys()
	liste.sort_custom(func(p: int, q: int) -> bool: return dinge[p].x < dinge[q].x)
	for id: int in liste:
		var t: Dictionary = dinge[id]
		if not stoff(t.art).get("geraet", false) and passt(t.art, t.x - 1, t.y, t.d, [id]):
			log.append({"t": "rutsch", "id": id, "vx": t.x, "x": t.x - 1, "y": t.y})
			_setze_feld(t, 0)
			t.x -= 1
			_setze_feld(t, id)

## Räuber: greifen sich hinten das Wertvollste.
func raub_ziel() -> int:
	var best := 0
	for y in h:
		var i := bei(Vector2i(0, y))
		if i != 0 and not stoff(dinge[i].art).get("geraet", false) and (best == 0 or wert(dinge[i].art) > wert(dinge[best].art)):
			best = i
	return best

func _raub() -> void:
	var i := raub_ziel()
	if i != 0:
		log.append({"t": "raub", "id": i, "art": dinge[i].art, "x": dinge[i].x, "y": dinge[i].y})
		nimm(i)

## Wer wirkt gerade auf wen? Liste von {von, auf, kraft, p (Feld des Empfängers), n (Richtung zum Sender)}, nur wenn der Empfänger darauf reagiert.
func einfluesse() -> Array:
	var aus: Array = []
	for id: int in dinge:
		var t: Dictionary = dinge[id]
		var s := stoff(t.art)
		var schon := {}
		for p in felder(t):
			for n: Vector2i in NACHBARN:
				var i := bei(p + n)
				if i == 0 or i == id or schon.has(i):
					continue
				var kraft: String = stoff(dinge[i].art).get("strahlt", "")
				if kraft == "" or not (s.has(kraft) or s.get("frisch", "") == kraft or (kraft == "glut" and s.get("leicht", false))):
					continue
				schon[i] = true
				aus.append({"von": i, "auf": id, "kraft": kraft, "p": p, "n": n})
	return aus

func gesamtwert() -> int:
	var w := 0
	for id: int in dinge:
		w += wert(dinge[id].art)
	return w

func zaehle(art: String) -> int:
	var n := 0
	for id: int in dinge:
		n += 1 if dinge[id].art == art else 0
	return n
