class_name Lauf
extends RefCounted
## Eine ganze Reise: Geld, Schulden, Orte, Preise, Umbauten. Reine Regeln, keine Knoten. Alles aus einem Startwert.
const FAHRTEN := 4                 # je Region, die vierte bringt die Sonderfracht
static var _d := {}
var r := RandomNumberGenerator.new()
var gold := 0
var region := 0
var fahrt := 0                     # 0..3
var stufe := 0                     # Zollstufe
var ladung := Ladung.new(4, 3)
var ausbau := 0
var umbauten := {}
var satt := {}                     # Art -> 0..0.6
var ort := {}                      # wo der Wagen steht
var ziele: Array = []
var wahl := 0
var gekauft := {}                  # id -> Preis, solange der Wagen noch steht: Rückgabe zum vollen Preis
var bilanz := {"verkauft": 0, "fahrten": 0, "bestes": "", "wert": 0}

static func daten() -> Dictionary:
	if _d.is_empty():
		_d = JSON.parse_string(FileAccess.get_file_as_string("res://daten/lauf.json"))
	return _d

func reg() -> Dictionary:
	return daten().regionen[region]

func schuld() -> int:
	return roundi(int(reg().schuld) * (1.0 + 0.15 * stufe))

static func neu(start: int, zoll: int, wurf: int) -> Lauf:
	var l := Lauf.new()
	var s: Dictionary = daten().starts[start]
	l.r.seed = wurf
	l.stufe = zoll
	l.gold = int(s.gold)
	for u: String in s.umbauten:
		l.umbauten[u] = true
	l.ladung.umbauten = l.umbauten
	for t: Array in s.dinge:
		l.ladung.lege(t[0], int(t[1]), int(t[2]), int(t[3]))
	l.ort = l._ort({})
	l.ort.angebot = {"erz": [4, 3], "eis": [4, 2]} if start == 0 else {"fleisch": [3, 6], "holz": [3, 4], "eis": [3, 2]} if start == 1 else {"erz": [5, 3], "eis": [3, 2], "pilz": [2, 3]}
	l.ort.geraete = {}
	l._wuerfle_ziele()
	var w: String = ["stahl", "rauchfleisch", "stahl"][start]
	if not l.ziele[0].will.has(w):       # das erste Ziel will, was der Startwagen kann
		l.ziele[0].will.erase(l.ziele[0].will.keys()[0])
	l.ziele[0].will[w] = 1.5
	l.ziele[0].auftrag = [w, 1 if start == 1 else 2, 12]
	l.ziele[0].fest = {}
	l.ziele[0].erase("ereignis")
	return l

func _zieh(a: Array) -> Variant:
	return a[r.randi() % a.size()]

func _ort(weg: Dictionary) -> Dictionary:
	var o: Array = _zieh(daten().orte)
	for i in 30:
		if not weg.has(o[0]) and o[0] != ort.get("name", ""):
			break
		o = _zieh(daten().orte)
	var g := reg()
	var a := {}
	var roh: Array = g.rohstoffe.duplicate()
	for i in 4 + int(region > 0):
		var art: String = _zieh(roh)
		roh.erase(art)
		a[art] = [r.randi_range(3, 5) + region, maxi(1, roundi(Ladung.wert(art) * r.randf_range(0.8, 1.25)))]
	if not a.has("eis"):
		a["eis"] = [3 + region, 2]
	var ge := {}
	for i in 2:
		var x: String = _zieh(g.geraete)
		ge[x] = [1, int(Ladung.stoff(x).preis)]
	return {"name": o[0], "kunde": o[1], "bau": o[2], "spruch": o[3], "gegend": _zieh(g.gegenden), "angebot": a, "geraete": ge, "will": {}, "preis": {}}

## Zwei oder drei nächste Orte. Jeder will anderes, jede Strecke tut etwas anderes. Vor der Sonderfracht gibt es nur einen.
func _wuerfle_ziele() -> void:
	ziele = []
	wahl = 0
	var g := reg()
	var weg := {}
	var boss := fahrt == FAHRTEN - 1
	for i in (1 if boss else 3 if fahrt > 0 or region > 0 else 2):
		var z := _ort(weg)
		weg[z.name] = true
		z["std"] = r.randi_range(int(g.std[0]), int(g.std[1]))
		var waren: Array = g.waren.duplicate()
		for k in 3 + int(region > 0):
			var art: String = _zieh(waren)
			waren.erase(art)
			z.will[art] = snappedf(r.randf_range(1.25, 1.8), 0.05)
		if boss:
			for art: String in z.will:
				z.will[art] = 1.6
			z["boss"] = g.boss
			z["lohn"] = int(g.lohn)
			z.std = 8
		else:
			var art: String = z.will.keys()[0]
			var n := 1 if Ladung.wert(art) > 30 else r.randi_range(1, 2 + int(region > 0))
			z["auftrag"] = [art, n, roundi(Ladung.wert(art) * n * r.randf_range(0.35, 0.6)) + 4]
		z["fest"] = {}
		var e: Array = {"wiese": ["regen", "sonne"], "wald": ["raeuber", "regen"], "wueste": ["sonne", "schlagloch"], "pass": ["frost", "schlagloch"]}[z.gegend]
		if z.gegend != "wiese":        # das kommt sicher
			z.fest[r.randi_range(3, 5)] = e[0]
			if z.gegend in ["wueste", "pass"]:
				z.fest[7 if z.std >= 7 else 6] = e[0]
		var alle: Array = ["regen", "sonne", "schlagloch", "raeuber"]
		var x: String = _zieh(alle)
		alle.erase(x)
		var std := r.randi_range(3, z.std - 1)
		if not z.fest.has(std) and (region > 0 or fahrt > 0):
			z["ereignis"] = {"std": std, "a": x, "b": _zieh(alle)}
		ziele.append(z)

func ziel() -> Dictionary:
	return ziele[wahl]

# --- Handel -----------------------------------------------------------------

func preis(art: String, wo: Dictionary, schon := 0) -> int:
	var w := Ladung.wert(art)
	if w == 0:
		return 0
	var s := Ladung.stoff(art)
	var f: float = wo.will.get(art, 0.5 if s.get("roh", false) else 1.0)
	var fall := 0.09 * (0.5 if umbauten.has("zunge") else 1.0)
	return maxi(1, roundi(w * f * (1.0 - minf(0.6, satt.get(art, 0.0) + fall * schon))))

## Was die Ladung an einem Ort einbringt: fallende Preise eingerechnet, dazu der Auftrag.
func erloes(l: Ladung, wo: Dictionary) -> int:
	var n := {}
	var s := 0
	for id: int in l.dinge:
		var art: String = l.dinge[id].art
		if Ladung.stoff(art).get("geraet", false):
			continue
		s += preis(art, wo, n.get(art, 0))
		n[art] = n.get(art, 0) + 1
	return s + bonus(l, wo)

func bonus(l: Ladung, wo: Dictionary) -> int:
	var s := 0
	if wo.has("auftrag") and l.zaehle(wo.auftrag[0]) >= int(wo.auftrag[1]):
		s += int(wo.auftrag[2])
	if wo.has("boss") and l.zaehle(wo.boss) > 0:
		s += int(wo.lohn)
	return s

func bestand(art: String) -> Array:
	return ort.angebot.get(art, ort.geraete.get(art, [0, 0]))

func kaufe(art: String, id: int) -> void:
	var b := bestand(art)
	b[0] -= 1
	gold -= int(b[1])
	gekauft[id] = int(b[1])

func rueckgabe(id: int) -> int:
	var t: Dictionary = ladung.dinge[id]
	if gekauft.has(id):
		return gekauft[id]
	var s := Ladung.stoff(t.art)
	return int(s.preis) / 2 if s.get("geraet", false) else preis(t.art, ort)

## Verkauft (oder gibt zurück). Das Ding ist danach nicht mehr im Wagen.
func verkaufe(id: int) -> int:
	var t: Dictionary = ladung.dinge[id]
	var p := rueckgabe(id)
	if gekauft.has(id):
		bestand(t.art)[0] += 1
		gekauft.erase(id)
	else:
		satt[t.art] = minf(0.6, satt.get(t.art, 0.0) + 0.09 * (0.5 if umbauten.has("zunge") else 1.0))
		bilanz.verkauft += p
		if p > bilanz.wert:
			bilanz.wert = p
			bilanz.bestes = t.art
	gold += p
	ladung.nimm(id)
	return p

func naechster_ausbau() -> Array:
	return daten().ausbau[ausbau] if ausbau < daten().ausbau.size() else []

func baue_aus() -> void:
	var a := naechster_ausbau()
	gold -= int(a[2])
	ausbau += 1
	var n := Ladung.new(int(a[0]), int(a[1]))
	n.umbauten = umbauten
	n.dinge = ladung.dinge
	n.naechste_id = ladung.naechste_id
	for id: int in n.dinge:            # der neue Platz entsteht oben und vorn, alles bleibt am Boden stehen
		n.dinge[id].y += int(a[1]) - ladung.h
		n._setze_feld(n.dinge[id], id)
	ladung = n

# --- Fahrt ------------------------------------------------------------------

func ereignis(wo: Dictionary, std: int, fall: String) -> String:
	for s: Variant in wo.fest:
		if int(s) == std:
			return wo.fest[s]
	return wo.ereignis[fall] if wo.has("ereignis") and int(wo.ereignis.std) == std else ""

## Der Wagen ist losgefahren: Sonderfracht liegt schon drin, Zähler stehen auf null.
func abfahrt() -> void:
	gekauft.clear()
	ladung.stunde = 0
	for id: int in ladung.dinge:
		ladung.dinge[id].neu = 0
		ladung.dinge[id]["los"] = 0

## Angekommen. Rückgabe: {auftrag, lohn} für die Anzeige.
func ankunft() -> Dictionary:
	var z := ziel()
	var aus := {"auftrag": 0, "lohn": 0, "boss_tot": false}
	if z.has("auftrag") and ladung.zaehle(z.auftrag[0]) >= int(z.auftrag[1]):
		aus.auftrag = int(z.auftrag[2])
	if z.has("boss"):
		if ladung.zaehle(z.boss) > 0:
			aus.lohn = int(z.lohn)
		else:
			aus.boss_tot = true
		for id: int in ladung.dinge.keys():
			if ladung.dinge[id].art in [z.boss, "totes_ei"]:
				ladung.nimm(id)
	for id: int in ladung.dinge.keys():     # Wasser läuft aus, Rauch zieht ab, Feuer geht aus
		if Ladung.stoff(ladung.dinge[id].art).get("lose", false):
			ladung.nimm(id)
	gold += aus.auftrag + aus.lohn
	for a: String in satt.keys():
		satt[a] = maxf(0.0, satt[a] * 0.55 - 0.02)
	ladung.stunde = 0
	bilanz.fahrten += 1
	ort = z
	fahrt += 1
	if fahrt < FAHRTEN:
		_wuerfle_ziele()
	return aus

func zahltag() -> bool:
	return fahrt >= FAHRTEN

func zahle() -> bool:
	if gold < schuld():
		return false
	gold -= schuld()
	return true

func letzte_region() -> bool:
	return region == daten().regionen.size() - 1

func naechste_region() -> void:
	region += 1
	fahrt = 0
	var alt := ort
	ort = _ort({})
	for q: String in ["name", "kunde", "bau", "spruch", "gegend"]:
		ort[q] = alt[q]
	ort.will = alt.will
	_wuerfle_ziele()

func drei_umbauten() -> Array:
	var a: Array = daten().umbauten.keys().filter(func(u: String) -> bool: return not umbauten.has(u))
	var aus: Array = []
	for i in 3:
		var u: String = _zieh(a)
		a.erase(u)
		aus.append(u)
	return aus

# --- Speichern -----------------------------------------------------------------

func sichere() -> String:
	return var_to_str({"r": [r.seed, r.state], "gold": gold, "region": region, "fahrt": fahrt, "stufe": stufe, "ausbau": ausbau, "umbauten": umbauten, "satt": satt, "ort": ort, "ziele": ziele, "wahl": wahl, "gekauft": gekauft, "bilanz": bilanz, "b": ladung.b, "h": ladung.h, "dinge": ladung.dinge, "id": ladung.naechste_id})

static func lade(t: String) -> Lauf:
	var d: Variant = str_to_var(t)
	if not d is Dictionary or not d.has("ziele"):
		return null
	var l := Lauf.new()
	l.r.seed = d.r[0]
	l.r.state = d.r[1]
	for q: String in ["gold", "region", "fahrt", "stufe", "ausbau", "umbauten", "satt", "ort", "ziele", "wahl", "gekauft", "bilanz"]:
		l.set(q, d[q])
	l.ladung = Ladung.new(d.b, d.h)
	l.ladung.umbauten = l.umbauten
	l.ladung.dinge = d.dinge
	l.ladung.naechste_id = d.id
	for id: int in d.dinge:
		l.ladung._setze_feld(d.dinge[id], id)
	return l
