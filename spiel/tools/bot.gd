class_name Bot
extends RefCounted
## Spielt über die Regeln wie ein ordentlicher, nicht genialer Mensch: ein Handgriff alle "takt" Sekunden.
var l: Laden
var takt := 1.6
var _uhr := 0.0
var griffe := 0
var gewartet := 0

func _init(laden: Laden, t := 1.6) -> void:
	l = laden
	takt = t

func schritt(dt: float) -> void:
	_uhr += dt
	if _uhr >= takt:
		_uhr = 0.0
		if tu():
			griffe += 1
		else:
			gewartet += 1

func _frei(id: int) -> bool:
	var g := l.raster.geraet_von(id)
	return g == 0 or not l.raster.dinge[g].arbeit.any(func(j: Dictionary) -> bool: return j.ids.has(id))

func offen() -> Array:
	var aus: Array = []
	for q: Dictionary in l.leute:
		if q.typ == "kauf" and not q.weg:
			for i in q.n - q.da:
				aus.append([q.art, q.preis] if q.art != "" else _statt(q))
	return aus

## Offener Wunsch: das Wertvollste, was sich mit diesem Wagen machen lässt.
func _statt(q: Dictionary) -> Array:
	var t := Laden.machbar(l.geraete()).filter(func(a: String) -> bool: return Laden.passt_klasse(a, q.klasse) and Laden.rohstoffe(a).all(func(x: String) -> bool: return l.raster.zaehle(x) > 0 or l.vorrat(x) > 0))
	t.sort_custom(func(x: String, y: String) -> bool: return Raster.wert(x) > Raster.wert(y))
	return [t[0], Raster.wert(t[0]) * q.faktor] if not t.is_empty() else ["eisen", 10]

## Ein Tier wählen: Bekanntes stärken, sonst was zu den Geräten passt.
var gewaehlt := ""

func waehle_tier() -> void:
	waehle_tier_nur()
	if gewaehlt != "":
		l.behalte(gewaehlt)

func waehle_tier_nur() -> void:
	gewaehlt = ""
	if l.passagiere.is_empty():
		return
	var best: String = l.passagiere[0]
	for a: String in l.passagiere:
		if l.stufe(a) > l.stufe(best) or (l.stufe(best) == 0 and Raster.wirkt(a) in ["guete", "klasse", "teuer", "rudel"] and not Raster.wirkt(best) in ["guete", "klasse", "teuer", "rudel"]):
			best = a
	gewaehlt = best

func voraus() -> Array:
	var aus: Array = []
	if l.wahl >= 0 and l.wahl < l.ziele.size() and l.phase in ["ort", "fahrt"]:
		for q: Dictionary in l.ziele[l.wahl].leute:
			for i in q.n:
				aus.append([q.art, q.preis] if q.art != "" else _statt(q))
	return aus

func tu() -> bool:
	for w in l.leute.size():
		var q: Dictionary = l.leute[w]
		if q.weg:
			continue
		if q.typ in ["fracht", "gabe"]:
			var p := l.raster.platz_fuer(q.art)
			if not p.is_empty() and q.art != "nimmersatt":
				if q.art == "drachenei":
					p = _am_ofen(q.art)
				if not p.is_empty() and l.nimm_an(w, p[0], p[1], p[2]) != 0:
					return true
		elif q.typ == "kauf":
			for id: int in l.raster.dinge:
				if (l.raster.dinge[id].art == q.art if q.art != "" else l.will(q, l.raster.dinge[id].art) and (Raster.wert(l.raster.dinge[id].art) >= 0.8 * Raster.wert(_statt(q)[0]) or l.uhr < 15.0)) and _frei(id):
					l.gib(id, w)
					return true
	var plan := offen() + voraus()
	plan.sort_custom(func(x: Array, y: Array) -> bool: return x[1] > y[1])
	var belegt: Array = []
	for z: Array in plan:
		if _beschaffe(z[0], belegt, 0):
			return true
	# Aufräumen: Fertiges aus den Geräten holen
	for g: Dictionary in l.raster.dinge.values():
		if g.has("arbeit") and Raster.art(g.art).has("kammer"):
			for id: int in l.raster.inhalt(g.id):
				if _frei(id) and not Raster.art(l.raster.dinge[id].art).get("roh", false) and not l.raster.braucht(g.id, l.raster.dinge[id].art):
					var p := l.raster.platz_fuer(l.raster.dinge[id].art)
					if not p.is_empty():
						return l.raster.bewege(id, p[0], p[1], p[2])
	return false

func _am_ofen(a: String) -> Array:
	for y in l.raster.h:
		for x in l.raster.b:
			if l.raster.passt(a, x, y, 0) and l.raster.kammer_bei(Vector2i(x, y)) == 0:
				for q: Vector2i in Raster.form(a):
					for n: Vector2i in Raster.NACHBARN:
						var i := l.raster.bei(q + Vector2i(x, y) + n)
						if i != 0 and l.raster.dinge[i].art == "ofen":
							return [x, y, 0]
	return []

## Einen Schritt tun, der "a" näher bringt. "belegt" merkt sich, was schon für anderes gebraucht wird.
func _beschaffe(a: String, belegt: Array, tiefe: int) -> bool:
	for id: int in l.raster.dinge:
		if l.raster.dinge[id].art == a and not belegt.has(id):
			belegt.append(id)
			return false
	if Raster.art(a).get("roh", false):
		if l.phase == "ort" and l.vorrat(a) > 0 and l.gold >= l.preis(a):
			var p := l.raster.platz_fuer(a)
			if not p.is_empty():
				return l.kaufe(a, p[0], p[1], p[2]) != 0
		return false
	var rez := Raster.rezept_von(a)
	var g := 0
	for t: Dictionary in l.raster.dinge.values():
		if t.art == rez[0] and t.has("arbeit"):
			for j: Dictionary in t.arbeit:
				if j.rez == rez and not j.ids.any(func(i: int) -> bool: return belegt.has(i)):
					belegt.append_array(j.ids)          # läuft schon
					return false
			g = t.id
	if g == 0:
		return false
	var teile: Array = []
	var vor := belegt.duplicate()
	var alles := true
	for z: String in rez[1]:
		var n := belegt.size()
		if _beschaffe(z, belegt, tiefe + 1):
			return true
		if belegt.size() > n and l.raster.dinge.has(belegt[-1]) and l.raster.dinge[belegt[-1]].art == z and _frei(belegt[-1]):
			teile.append(belegt[-1])
		else:
			alles = false
	if not alles:
		return false
	if rez[0] != "ofen" and not l.raster.dinge[g].arbeit.is_empty():
		return false
	for id: int in teile:
		if l.raster.geraet_von(id) != g:
			var p := l.raster._platz_in(g, l.raster.dinge[id].art, Vector2i(-1, -1), 0)
			if not p.is_empty():
				return l.raster.bewege(id, p[0], p[1], p[2])
			for x: int in l.raster.inhalt(g):          # im Weg: hinauslegen
				if not teile.has(x) and _frei(x):
					var o := l.raster.platz_fuer(l.raster.dinge[x].art)
					if not o.is_empty():
						return l.raster.bewege(x, o[0], o[1], o[2])
	return false

## Vor der Abfahrt: Ziel mit dem meisten machbaren Geld, Geräte und Anbau kaufen, wenn es reicht.
func plane() -> void:
	var best := -1.0
	for i in l.ziele.size():
		var s := 0.0
		for q: Dictionary in l.ziele[i].leute:
			if q.art == "":
				s += _statt(q)[1]
			elif Laden.kann(q.art, l.geraete()):
				s += q.preis * q.n
		if s > best:
			best = s
			l.waehle(i)

func kaufe_geraet() -> void:
	for a: String in l.ort.geraete.keys():
		var schon := l.geraete().has(a)
		if l.gold >= l.preis(a) + 14 and not schon and l.halt < 3:
			var p := l.raster.platz_fuer(a)
			if not p.is_empty():
				l.kaufe(a, p[0], p[1], 0)
	var u := l.naechster_ausbau()
	if not u.is_empty() and l.gold >= int(u[2]) + 30 and l.halt < 2:
		l.baue_aus()
