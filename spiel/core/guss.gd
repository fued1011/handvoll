class_name Guss
extends RefCounted
## Probe "Die Lücke ist die Form": Metall läuft in den Hohlraum zwischen der Ladung und wird zu dem, was der Hohlraum ist.
## Reine Regeln. Ding: {id, art, z (Felder relativ), x, y, d, um (gespiegelt), eig (Eigenschaften), stein}
const B := 10
const H := 8
const WARE := {   # Umriss, was abfärbt
	"holz": ["XXXX"], "leder": ["XXX", "XXX"], "erz": ["XX", "XX"], "mehl": ["XX", "XX"], "kristall": ["X", "X"], "kraut": ["X", "X"],
	"kohle": ["X"], "pilz": ["X"], "honig": ["X"], "stein": ["X"], "eisen": ["XXX"]}
const FAERBT := {"kohle": "hart", "kristall": "magisch", "pilz": "giftig", "kraut": "heilend", "honig": "klebrig"}
const EIG := {"hart": "Gehärtet", "magisch": "Magisch", "giftig": "Giftig", "heilend": "Heilend", "klebrig": "Klebrig"}
const FORM := {   # Name, Wert, Umriss
	"messer": ["Messer", 6, ["X", "X"]], "dolch": ["Dolch", 10, ["X", "X", "X"]], "schwert": ["Schwert", 18, ["X", "X", "X", "X"]], "speer": ["Speer", 27, ["X", "X", "X", "X", "X"]],
	"haken": ["Haken", 11, ["X.", "XX"]], "barren": ["Barren", 9, ["XX", "XX"]], "axt": ["Axt", 20, ["XX", "X.", "X."]], "hammer": ["Hammer", 20, ["XXX", ".X."]], "blitz": ["Blitz", 24, [".XX", "XX."]],
	"hufeisen": ["Hufeisen", 30, ["XXX", "X.X"]], "stern": ["Stern", 36, [".X.", "XXX", ".X."]], "sense": ["Sense", 33, ["XXX", "X..", "X.."]], "schild": ["Schild", 28, ["XX", "XX", "XX"]],
	"ring": ["Ring", 48, ["XXX", "X.X", "XXX"]], "tor": ["Großer Schild", 46, ["XXX", "XXX", "XXX"]]}
static var _schluessel := {}
var r := RandomNumberGenerator.new()
var dinge := {}
var feld := {}                       # Vector2i -> id
var nummer := 1
var metall := 24
var gold := 0
var halt := 0
var kunden: Array = []               # {wer, form, eig, preis, weg}
var guss: Array = []                 # Felder des laufenden Gusses, in der Reihenfolge des Füllens
var quelle := Vector2i(5, 0)         # hier hält man die Kelle hin; höher als sie steigt das Metall nicht

static func felder(z: Array) -> Array:
	var aus: Array = []
	for y in z.size():
		for x in (z[y] as String).length():
			if z[y][x] == "X":
				aus.append(Vector2i(x, y))
	return aus

static func norm(f: Array) -> Array:
	var a := Vector2i(99, 99)
	for q: Vector2i in f:
		a = Vector2i(mini(a.x, q.x), mini(a.y, q.y))
	var aus := f.map(func(q: Vector2i) -> Vector2i: return q - a)
	aus.sort()
	return aus

static func dreh(f: Array, d: int, um := false) -> Array:
	var aus := f.map(func(q: Vector2i) -> Vector2i: return Vector2i(-q.x, q.y) if um else q)
	for i in d:
		aus = aus.map(func(q: Vector2i) -> Vector2i: return Vector2i(-q.y, q.x))
	return norm(aus)

## Was ist diese Form? [Art, Drehung, gespiegelt] oder leer.
static func erkenne(f: Array) -> Array:
	if _schluessel.is_empty():
		for a: String in FORM:
			for um in [false, true]:
				for d in 4:
					var s := str(dreh(felder(FORM[a][2]), d, um))
					if not _schluessel.has(s):
						_schluessel[s] = [a, d, um]
	return _schluessel.get(str(norm(f)), []) if not f.is_empty() else []

static func mass(f: Array) -> Vector2i:
	var m := Vector2i.ZERO
	for q: Vector2i in f:
		m = Vector2i(maxi(m.x, q.x + 1), maxi(m.y, q.y + 1))
	return m

func passt(z: Array, x: int, y: int, ohne := 0) -> bool:
	for q: Vector2i in z:
		var p := q + Vector2i(x, y)
		if p.x < 0 or p.y < 0 or p.x >= B or p.y >= H or not feld.get(p, 0) in [0, ohne]:
			return false
	return true

func trage(t: Dictionary, da: bool) -> void:
	for q: Vector2i in t.z:
		if da:
			feld[q + Vector2i(t.x, t.y)] = t.id
		else:
			feld.erase(q + Vector2i(t.x, t.y))

func lege(a: String, x: int, y: int, d := 0) -> int:
	var z := dreh(felder(WARE[a]), d)
	if not passt(z, x, y):
		return 0
	var t := {"id": nummer, "art": a, "z": z, "x": x, "y": y, "d": d, "um": false, "eig": [], "stein": ""}
	nummer += 1
	dinge[t.id] = t
	trage(t, true)
	return t.id

func nimm(id: int) -> void:
	trage(dinge[id], false)
	dinge.erase(id)

func bewege(id: int, x: int, y: int, d: int) -> bool:
	var t: Dictionary = dinge[id]
	var z := dreh(t.z, posmod(d - t.d, 4))
	if not passt(z, x, y, id):
		return false
	trage(t, false)
	t.merge({"x": x, "y": y, "d": d, "z": z}, true)
	trage(t, true)
	return true

# --- Gießen ------------------------------------------------------------------------

## Wohin rinnt der nächste Tropfen? Er fällt, bis etwas im Weg ist, läuft zur Seite und sucht die tiefste freie Stelle.
## Durch flüssiges Metall drückt er sich hindurch, auch nach oben: So füllen sich verbundene Schächte gleich hoch.
func naechster(nass: Array) -> Vector2i:
	var anfang := quelle
	if feld.has(anfang) and not nass.has(anfang):
		return Vector2i(-1, -1)
	var weite := {anfang: 0}
	var reihe: Array = [anfang]
	var best := Vector2i(-1, -1)
	while not reihe.is_empty():
		var p: Vector2i = reihe.pop_front()
		var unter := p + Vector2i(0, 1)
		var faellt := unter.y < H and not feld.has(unter)
		var fluessig := nass.has(p)
		if not fluessig and (not faellt or nass.has(unter)):
			if best.x < 0 or p.y > best.y or (p.y == best.y and weite[p] < weite[best]):
				best = p
		var weiter: Array = []
		if faellt:
			weiter.append(unter)
		if not faellt or nass.has(unter) or fluessig:
			weiter.append_array([p + Vector2i(1, 0), p + Vector2i(-1, 0)])
		if fluessig and p.y > quelle.y:
			weiter.append(p + Vector2i(0, -1))
		for q: Vector2i in weiter:
			if q.x >= 0 and q.x < B and q.y >= 0 and q.y < H and not feld.has(q) and not weite.has(q):
				weite[q] = weite[p] + 1
				reihe.append(q)
	return best

func vorschau(n: int) -> Array:
	var nass := guss.duplicate()
	for i in n:
		var p := naechster(nass)
		if p.x < 0:
			break
		nass.append(p)
	return nass

func tropfen() -> bool:
	if metall <= 0:
		return false
	var p := naechster(guss)
	if p.x < 0:
		return false
	guss.append(p)
	metall -= 1
	return true

func beruehrt(f: Array) -> Array:
	var aus: Array = []
	for q: Vector2i in f:
		for n: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var i: int = feld.get(q + n, 0)
			if i != 0 and not f.has(q + n) and not aus.has(i):
				aus.append(i)
	return aus

func faerbt(f: Array) -> Array:
	var aus: Array = []
	for i: int in beruehrt(f):
		var e: String = FAERBT.get(dinge[i].art, "")
		if e != "" and not aus.has(e):
			aus.append(e)
	return aus

## Das Metall erstarrt. Holz an der heißen Wand verbrennt zu Kohle, Erz schmilzt mit.
func erstarre() -> Array:
	var log: Array = []
	if guss.is_empty():
		return log
	var f := guss.duplicate()
	guss = []
	var a := Vector2i(99, 99)
	for q: Vector2i in f:
		a = Vector2i(mini(a.x, q.x), mini(a.y, q.y))
	var was := erkenne(f)
	var t := {"id": nummer, "art": was[0] if not was.is_empty() else "klumpen", "z": norm(f), "x": a.x, "y": a.y, "d": was[1] if not was.is_empty() else 0, "um": was[2] if not was.is_empty() else false, "eig": faerbt(f), "stein": ""}
	nummer += 1
	var an := beruehrt(f)
	if t.art == "ring":      # was in der Mitte liegt, ist jetzt gefasst
		var m: int = feld.get(a + Vector2i(1, 1), 0)
		if m != 0 and dinge[m].z.size() == 1:
			t.stein = dinge[m].art
			an.erase(m)
			nimm(m)
	dinge[t.id] = t
	trage(t, true)
	log.append({"t": "guss", "id": t.id})
	for i: int in an:
		var g: Dictionary = dinge[i]
		if g.art == "holz":
			nimm(i)
			for q: Vector2i in g.z:
				lege("kohle", g.x + q.x, g.y + q.y)
			log.append({"t": "verbrannt", "x": g.x, "y": g.y, "z": g.z})
		elif g.art == "erz":
			nimm(i)
			metall += 5
			log.append({"t": "geschmolzen", "x": g.x, "y": g.y, "z": g.z})
	return log

func ist_guss(id: int) -> bool:
	return not WARE.has(dinge[id].art)

func wert(t: Dictionary) -> int:
	var w := float(FORM[t.art][1]) if FORM.has(t.art) else 0.0
	w *= 1.0 + 0.5 * t.eig.size()
	if t.stein != "":
		w *= 2.0 if t.stein == "stein" else 1.5
	return roundi(w)

func schmilz(id: int) -> int:
	var n: int = dinge[id].z.size() if ist_guss(id) else 5 if dinge[id].art == "erz" else 3 if dinge[id].art == "eisen" else 0
	if n > 0:
		nimm(id)
		metall += n
	return n

# --- Leute -------------------------------------------------------------------------

func will(k: Dictionary, t: Dictionary) -> bool:
	return not k.weg and FORM.has(t.art) and (k.form == "" or k.form == t.art) and (k.eig == "" or t.eig.has(k.eig)) and (not k.get("gefasst", false) or t.stein != "")

func lohn(k: Dictionary, t: Dictionary) -> int:
	return roundi(wert(t) * float(k.faktor))

func gib(id: int, k: int) -> int:
	var q: Dictionary = kunden[k]
	if not will(q, dinge[id]):
		return -1
	var p := lohn(q, dinge[id])
	nimm(id)
	gold += p
	q.weg = true
	return p

const LEUTE := ["berta", "bolko", "tam", "hedda", "kuno", "yrsa", "gret", "lene", "falk", "rik", "runa", "ilse", "oswin", "jorn"]
const STUFEN := [["messer", "dolch", "schwert", "barren", "haken"], ["schwert", "axt", "hammer", "haken"], ["axt", "hammer", "blitz", "speer", "schild"], ["hufeisen", "stern", "sense", "speer", "blitz"], ["ring", "stern", "hufeisen", "sense", "tor"]]

func naechster_halt() -> void:
	halt += 1
	metall += 14 + 3 * halt
	kunden = []
	var wer := LEUTE.duplicate()
	var topf: Array = STUFEN[mini(halt - 1, STUFEN.size() - 1)].duplicate()
	var kann: Array = []
	for t: Dictionary in dinge.values():
		var e: String = FAERBT.get(t.art, "hart" if t.art == "holz" else "")
		if e != "" and not kann.has(e):
			kann.append(e)
	for i in mini(5, 3 + halt / 2):
		var w: String = wer[r.randi() % wer.size()]
		wer.erase(w)
		var k := {"wer": w, "form": "", "eig": "", "faktor": snappedf(r.randf_range(1.0, 1.5), 0.1), "weg": false}
		if halt > 1 and i == 2 and not kann.is_empty():      # Dem ist die Form egal
			k.eig = kann[r.randi() % kann.size()]
			k.faktor = 1.5
		else:
			k.form = topf[r.randi() % topf.size()]
			topf.erase(k.form)
			if halt > 1 and not kann.is_empty() and r.randf() < 0.45:
				k.eig = kann[r.randi() % kann.size()]
			if k.form == "ring" and dinge.values().any(func(t: Dictionary) -> bool: return t.art == "stein"):
				k["gefasst"] = true
		kunden.append(k)

static func neu(wurf: int) -> Guss:
	var g := Guss.new()
	g.r.seed = wurf
	g.metall = 4
	for z: Array in [["leder", 0, 6, 0], ["leder", 7, 6, 0], ["mehl", 0, 4, 0], ["mehl", 8, 4, 0], ["holz", 0, 0, 0], ["kohle", 0, 3, 0], ["pilz", 9, 3, 0], ["erz", 8, 0, 0]]:
		g.lege(z[0], z[1], z[2], z[3])
	g.naechster_halt()
	return g

## Drei Dinge zur Wahl, eins kommt in den Wagen.
func auswahl() -> Array:
	var topf := ["holz", "kristall", "kraut", "honig", "stein", "pilz", "erz", "mehl", "eisen"]
	var aus: Array = []
	if halt == 3:
		aus.append("stein")
		topf.erase("stein")
	while aus.size() < 3:
		var a: String = topf[r.randi() % topf.size()]
		topf.erase(a)
		aus.append(a)
	return aus

func platz(a: String) -> Array:
	for d in 2:
		var z := dreh(felder(WARE[a]), d)
		for y in H:
			for x in B:
				if passt(z, x, y):
					return [x, y, d]
	return []
