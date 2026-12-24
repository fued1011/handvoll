class_name Laden
extends RefCounted
## Die Reise: Halte, Leute mit Bestellungen, Marktstand, Fahrt, Schulden. Reine Regeln, alles aus einem Startwert.
const HALTE := 4                     # je Gegend, danach kommt der Eintreiber
var r := RandomNumberGenerator.new()
var raster := Raster.new()
var gold := 20
var region := 0
var halt := 0                        # 0..3 in der Gegend
var phase := "ort"                   # ort, fahrt, zahltag, ende
var uhr := 0.0                       # Restzeit im Ort oder der Fahrt
var dauer := 75.0
var ort := {}
var ziele: Array = []
var wahl := -1
var leute: Array = []                # wer gerade am Fenster ansteht
var ausbau := 0
var aufpreis := 1.0
var bilanz := {"verdient": 0, "bedient": 0, "verpasst": 0, "bestes": "", "wert": 0}
var lehre := false                   # allererster Halt: die Zeit wartet
var _event_bei := -1.0
var kette := 0                       # Verkäufe im laufenden Andrang
var kette_t := 0.0                   # so lange hält er noch
var verkauft_hier := 0
var kraeht := 0.0                    # der Hahn: so lange geht alles schneller
var wuensche: Array = []             # was der nächste Umbau schon gebracht hat

static func neu(wurf: int, erste := false) -> Laden:
	var l := Laden.new()
	l.r.seed = wurf
	l.raster.lege("ofen", 1, 3)
	l.raster.lege("erz", 8, 7)
	l.raster.lege("erz", 10, 7)
	l.ort = {"name": "Marktplatz", "bau": "gasthaus", "gegend": "wiese", "stand": {"mehl": [4, 4], "erz": [4, 4], "holz": [3, 3]}, "geraete": {}, "leute": [
		l._bestellung("berta", "eisen", 1, 16), l._bestellung("bolko", "brot", 2, 14), l._bestellung("tam", "eisen", 1, 17)]}
	l.leute = l.ort.leute
	l.lehre = erste
	if erste:
		l.leute[0].satz = "Einen Barren Eisen. Dein Ofen brennt."
		l.leute[1].satz = "Zwei Brote. Mehl gibt es hier am Stand."
		l.leute[2].satz = "Für mich auch Eisen, bitte."
	l.dauer = float(Raster.spiel().offen)
	l.uhr = l.dauer
	l._wuerfle_ziele()
	return l

func reg() -> Dictionary:
	return Raster.spiel().regionen[mini(region, Raster.spiel().regionen.size() - 1)]

## Nach der letzten Gegend geht es ohne Ende weiter, die Raten wachsen.
func schuld() -> int:
	return roundi(int(reg().schuld) * pow(2.0, maxi(0, region - Raster.spiel().regionen.size() + 1)) / 10.0) * 10

func _zieh(a: Array) -> Variant:
	return a[r.randi() % a.size()]

func _bestellung(wer: String, a: String, n: int, preis: int) -> Dictionary:
	var s: Array = Raster.spiel().saetze.get(a, ["Das da brauche ich."])
	return {"wer": wer, "typ": "kauf", "art": a, "n": n, "da": 0, "preis": preis, "satz": s[r.randi() % s.size()], "weg": false}

## Jemand, der nur ungefähr weiß, was er will. Bezahlt wird nach Wert.
func _wunsch(wer: String, k: String) -> Dictionary:
	var s: Array = Raster.spiel().klassen[k].saetze
	return {"wer": wer, "typ": "kauf", "art": "", "klasse": k, "faktor": snappedf(r.randf_range(1.5, 1.9), 0.1), "n": 1, "da": 0, "preis": 0, "satz": s[r.randi() % s.size()], "weg": false}

static func passt_klasse(a: String, k: String) -> bool:
	return Raster.art(a).has("klasse") and (k == "egal" or Raster.art(a).klasse == k)

func geraete() -> Array:
	var aus: Array = []
	for t: Dictionary in raster.dinge.values():
		if t.has("arbeit") and not Raster.ist_tier(t.art) and not aus.has(t.art):
			aus.append(t.art)
	return aus

## Alles, was sich mit diesen Geräten herstellen lässt.
static func machbar(mit: Array) -> Array:
	var aus: Array = []
	for rez: Array in Raster.spiel().rezepte:
		if kann(Raster.ergebnis(rez)[0], mit):
			aus.append(Raster.ergebnis(rez)[0])
	return aus

static func kann(a: String, mit: Array) -> bool:
	if Raster.art(a).get("roh", false):
		return true
	var rez := Raster.rezept_von(a)
	return not rez.is_empty() and mit.has(rez[0]) and rez[1].all(func(z: String) -> bool: return kann(z, mit))

static func rohstoffe(a: String) -> Array:
	if Raster.art(a).get("roh", false):
		return [a]
	var aus: Array = []
	for z: String in Raster.rezept_von(a)[1]:
		aus.append_array(rohstoffe(z))
	return aus

func _wuerfle_ziele() -> void:
	ziele = []
	wahl = -1
	var haben := geraete()
	var g := reg()
	var weg := [ort.get("name", "")]
	var spaeter := halt + 1
	for i in (2 if halt == 0 and region == 0 else 3 if halt < HALTE - 1 else 1):
		var o: Array = _zieh(Raster.spiel().orte)
		while weg.has(o[0]):
			o = _zieh(Raster.spiel().orte)
		weg.append(o[0])
		var z := {"name": o[0], "bau": o[1], "gegend": _zieh(g.gegenden), "stand": {}, "geraete": {}, "leute": []}
		var gut := machbar(haben).filter(func(a: String) -> bool: return Raster.wert(a) <= int(g.max) and Raster.wert(a) >= [9, 14, 20][mini(region, 2)])
		var neu := machbar(haben + ort.geraete.keys()).filter(func(a: String) -> bool: return not kann(a, haben) and Raster.wert(a) <= int(g.max))
		var wer: Array = Raster.spiel().leute.keys()
		var arten: Array = []
		if region + halt > 0 and r.randf() < 0.65:
			var la: Array = Raster.spiel().lagen.keys().filter(func(x: String) -> bool:
				var kl: String = Raster.spiel().lagen[x].get("klasse", "")
				if x == "markt" and int(g.leute[mini(spaeter, HALTE - 1)]) > 4:
					return false
				return (kl == "" or gut.any(func(a: String) -> bool: return passt_klasse(a, kl))) and not ziele.any(func(q: Dictionary) -> bool: return q.get("lage", "") == x))
			if not la.is_empty():
				z["lage"] = _zieh(la)
		var lage := lage_von(z)
		if lage.has("klasse"):      # Hier wollen mehr Leute genau das
			gut = gut + gut.filter(func(a: String) -> bool: return passt_klasse(a, lage.klasse)) + gut.filter(func(a: String) -> bool: return passt_klasse(a, lage.klasse))
		for k in mini(6, int(g.leute[mini(spaeter, HALTE - 1)]) + int(lage.get("mehr", 0))):
			if k > 1 and region + halt > 0 and r.randf() < 0.36:
				var kl: Array = ["essen", "eisen", "trank"].filter(func(x: String) -> bool: return gut.any(func(a: String) -> bool: return passt_klasse(a, x)))
				kl.append("egal")
				var pw: String = _zieh(wer)
				wer.erase(pw)
				z.leute.append(_wunsch(pw, lage.klasse if lage.has("klasse") and r.randf() < 0.6 else _zieh(kl)))
				continue
			var topf: Array = neu if not neu.is_empty() and k == 1 else gut
			var a: String = _zieh(topf)
			for versuch in 4:
				if arten.count(a) == 0:
					break
				a = _zieh(topf)
			arten.append(a)
			var p: String = _zieh(wer)
			wer.erase(p)
			var n := 2 if Raster.wert(a) < 20 and r.randf() < 0.45 else 1
			z.leute.append(_bestellung(p, a, n, roundi(Raster.wert(a) * r.randf_range(1.25, 1.75))))
		ziele.append(z)
	# Der Stand im jetzigen Ort hat, was für die Bestellungen dort gebraucht wird, dazu etwas Zufall.
	for z: Dictionary in ziele:
		for q: Dictionary in z.leute:
			for roh: String in rohstoffe(q.art if q.art != "" else _beispiel(q.klasse)):
				if not ort.stand.has(roh) and roh != "honig":
					ort.stand[roh] = [0, maxi(1, roundi(Raster.wert(roh) * r.randf_range(0.8, 1.2)))]
				if roh != "honig":
					ort.stand[roh][0] = mini(9, ort.stand[roh][0] + int(q.n))

static func lage_von(z: Dictionary) -> Dictionary:
	return Raster.spiel().lagen[z.lage] if z.get("lage", "") != "" else {}

## Etwas Machbares, das zu einem offenen Wunsch passt; dafür liegt dann auch das Zeug am Stand.
func _beispiel(k: String) -> String:
	var t := machbar(geraete()).filter(func(a: String) -> bool: return passt_klasse(a, k) and Raster.wert(a) <= int(reg().max))
	t.sort_custom(func(x: String, y: String) -> bool: return Raster.wert(x) > Raster.wert(y))
	return t[r.randi() % mini(2, t.size())] if not t.is_empty() else "eisen"

## Was dieser Ort an Geräten verkauft. Die ersten Halte bringen Werkbank und Kessel.
func _geraete_im_angebot() -> void:
	var haben := geraete()
	var topf: Array = ["blasebalg", "greifer", "pilzkiste", "quelle", "bienen", "ofen", "werkbank", "kessel"]
	var a := {}
	if region == 0 and halt == 1:
		a["werkbank"] = 26
	elif region == 0 and halt == 2 and not haben.has("kessel"):
		a["kessel"] = 34
	for i in 2:
		var x: String = _zieh(topf)
		if (x != "bienen" or haben.has("kessel")) and halt + region > 0:
			a[x] = roundi(int(Raster.art(x).preis) * (1.0 + 0.25 * region))
	ort.geraete = a

func waehle(i: int) -> void:
	wahl = i

func fahr_los() -> void:
	for q: Dictionary in leute:
		if not q.weg:
			bilanz.verpasst += 1
	phase = "fahrt"
	kette = 0
	lehre = false
	dauer = float(Raster.spiel().fahrt)
	uhr = dauer
	leute = []
	_event_bei = -1.0 if halt == 0 and region == 0 else dauer * r.randf_range(0.55, 0.85)

func _begegnung() -> Dictionary:
	var w := r.randf()
	if halt == HALTE - 2 and region < 2:
		var a: String = ["drachenei", "nimmersatt"][region]
		return {"wer": "ottilie", "typ": "fracht", "art": a, "n": 1, "da": 0, "preis": int(Raster.art(a).lohn), "satz": ["Halt es warm, dicht am Ofen.", "Er beißt nur, was ihn berührt."][region], "weg": false}
	if w < 0.38:
		var f := 12 + 14 * region + 4 * halt
		return {"wer": "wenzel", "typ": "raub", "art": "", "n": 1, "da": 0, "preis": f, "satz": "Wegzoll. %d Gold oder etwas, das so viel wert ist." % f, "weg": false}
	if w < 0.72:
		return {"wer": "tageloehner", "typ": "fracht", "art": "kiste", "n": 1, "da": 0, "preis": int(Raster.art("kiste").lohn) + 12 * region, "satz": "Nimm sie mit. Frag nicht, was drin ist.", "weg": false}
	var roh: String = _zieh(["erz", "holz", "sand", "kraut", "leder", "kristall", "fleisch"] if region > 0 else ["erz", "holz", "mehl", "sand"])
	return {"wer": "lene", "typ": "gabe", "art": roh, "n": 2, "da": 0, "preis": 0, "satz": "Lag am Weg. Willst du es?", "weg": false}

func _komm_an() -> void:
	halt += 1
	ort = ziele[wahl]
	leute = ort.leute
	for id: int in raster.dinge.keys():
		var t: Dictionary = raster.dinge[id]
		if Raster.art(t.art).get("fracht", false):
			var lohn: int = 0 if t.get("kalt", 0.0) >= 1.0 else t.get("lohn", int(Raster.art(t.art).lohn))
			gold += lohn
			bilanz.verdient += lohn
			raster.nimm(id)
			_log.append({"t": "abgeholt", "art": t.art, "gold": lohn, "x": t.x, "y": t.y})
			if t.art == "drachenei" and t.get("kaeltest", 1.0) < 0.2 and stufe("drache") == 0:      # nie ausgekühlt: Es schlüpft
				_log.append({"t": "geschluepft", "id": raster.lege("drache", t.x, t.y, 0)})
	phase = "ort"
	dauer = float(lage_von(ort).get("offen", Raster.spiel().offen))
	uhr = dauer
	kette = 0
	kette_t = 0.0
	verkauft_hier = 0
	kraeht = 0.0
	for t: Dictionary in raster.tiere("ankunft"):
		kraeht = maxf(kraeht, Raster.kraft(t))
	for t: Dictionary in raster.tiere("reift"):
		for i: int in raster.beruehrt(t.id):
			if not raster.dinge[i].has("arbeit") and Raster.art(raster.dinge[i].art).has("klasse"):
				raster.dinge[i]["g"] = mini(3, int(raster.dinge[i].get("g", 0)) + int(Raster.kraft(t)))
				_log.append({"t": "tier", "id": t.id, "text": "*"})
	gewuerfelt = 0
	_wuerfle_passagiere()
	_geraete_im_angebot()
	for i in 2:
		var x: String = _zieh(["erz", "holz", "mehl", "sand", "pilz", "wasser"])
		ort.stand[x] = [ort.stand.get(x, [0, 0])[0] + 2, maxi(1, roundi(Raster.wert(x) * r.randf_range(0.7, 1.1)))]
	if halt < HALTE:
		_wuerfle_ziele()
	else:
		ziele = []
	_log.append({"t": "angekommen"})

var _log: Array = []

# --- Blinde Passagiere -------------------------------------------------------------

var passagiere: Array = []           # drei zur Wahl, leer, wenn gewählt

func stufe(a: String) -> int:
	for t: Dictionary in raster.tiere():
		if t.art == a:
			return int(t.get("stufe", 1))
	return 0

func _wuerfle_passagiere() -> void:
	var topf: Array = Raster.alle().keys().filter(func(a: String) -> bool: return Raster.ist_tier(a) and not Raster.art(a).get("selten", false) and stufe(a) < 3)
	var haben := geraete()
	topf = topf.filter(func(a: String) -> bool:      # nichts, was noch nirgends wirken kann
		var w: Array = Raster.art(a).wirkt
		if w[0] == "guete":
			return haben.has(w[1])
		return w[0] != "klasse" or machbar(haben).any(func(x: String) -> bool: return passt_klasse(x, w[1])))
	passagiere = []
	var eigene := topf.filter(func(a: String) -> bool: return stufe(a) > 0)
	if not eigene.is_empty() and r.randf() < 0.55:      # ein Bekannter kommt oft wieder
		passagiere.append(_zieh(eigene))
	while passagiere.size() < 3:
		var a: String = _zieh(topf)
		if not passagiere.has(a):
			passagiere.append(a)

var gewuerfelt := 0                  # wie oft schon andere gerufen wurden, an diesem Halt

func ruf_preis() -> int:
	return (10 + 30 * region) * (1 + gewuerfelt)

func rufe_andere() -> bool:
	if gold < ruf_preis() or passagiere.is_empty():
		return false
	gold -= ruf_preis()
	gewuerfelt += 1
	_wuerfle_passagiere()
	return true

## Eins darf bleiben. Gibt die Kennung im Wagen zurück, 0 heißt: Es wartet am Stand auf Platz.
func behalte(a: String) -> int:
	passagiere = []
	for t: Dictionary in raster.tiere():
		if t.art == a:
			t["stufe"] = mini(3, int(t.get("stufe", 1)) + 1)
			return t.id
	var p := raster.platz_fuer_tier(a)
	if p.is_empty():
		ort.geraete[a] = 0
		return 0
	return raster.lege(a, p[0], p[1], 0)

func schritt(dt: float) -> Array:
	raster.hast = 0.0
	if phase == "fahrt":
		for t: Dictionary in raster.tiere("fahrt"):
			raster.hast += Raster.kraft(t) / 100.0
	elif kraeht > 0.0:
		kraeht -= dt
		raster.hast += 2.0
	if kette > 0:
		kette_t -= dt
		if kette_t <= 0.0:
			kette = 0
	_log = raster.schritt(dt)
	if phase in ["ort", "fahrt"] and not lehre:
		uhr = maxf(0.0, uhr - dt)
	if phase == "fahrt":
		_ueberwache_fracht(dt)
		if _event_bei > 0.0 and uhr <= _event_bei:
			_event_bei = -1.0
			leute = [_begegnung()]
			_log.append({"t": "begegnung"})
		if uhr <= 0.0:
			_raub_einloesen()
			_komm_an()
	return _log

func _ueberwache_fracht(dt: float) -> void:
	for id: int in raster.dinge.keys():
		if not raster.dinge.has(id):
			continue
		var t: Dictionary = raster.dinge[id]
		var a := Raster.art(t.art)
		if a.get("warm", false):
			var warm := raster.beruehrt(id).any(func(i: int) -> bool: return raster.dinge[i].art == "ofen")
			var vor: float = t.get("kalt", 0.0)
			t["kalt"] = vor if vor >= 1.0 else maxf(0.0, vor + (-dt / 6.0 if warm else dt / 16.0))
			t["kaeltest"] = maxf(t.get("kaeltest", 0.0), t.kalt)
			if vor < 1.0 and t.kalt >= 1.0:
				_log.append({"t": "erfroren", "id": id})
		if a.has("frisst"):
			t["uhr2"] = t.get("uhr2", 0.0) + dt
			if t.uhr2 > float(a.frisst):
				for i: int in raster.beruehrt(id):
					if not raster.dinge[i].has("arbeit"):
						t.uhr2 = 0.0
						_log.append({"t": "gefressen", "id": i, "von": id, "x": raster.dinge[i].x, "y": raster.dinge[i].y, "art": raster.dinge[i].art, "d": raster.dinge[i].d})
						raster.nimm(i)
						break

## Wer den Wegelagerer stehen lässt, zahlt am Ende doch.
func _raub_einloesen() -> void:
	for q: Dictionary in leute:
		if q.typ == "raub" and not q.weg:
			zahle_zoll(q)

func zahle_zoll(q: Dictionary) -> void:
	var f := mini(gold, int(q.preis))
	gold -= f
	q.weg = true
	_log.append({"t": "zoll", "gold": f})

# --- Handel -----------------------------------------------------------------------

## Will diese Person das Ding haben?
func will(q: Dictionary, a: String) -> bool:
	if q.weg:
		return false
	if q.typ == "kauf":
		return passt_klasse(a, q.klasse) if q.has("klasse") else q.art == a
	return q.typ == "raub" and not Raster.ist_geraet(a) and not Raster.art(a).get("fracht", false) and Raster.wert(a) >= int(q.preis)

func kette_dauer() -> float:
	var s := 7.0
	for t: Dictionary in raster.tiere("dauer"):
		s += Raster.kraft(t)
	return s

func kette_mal(n := -1) -> float:
	var je := 0.15
	for t: Dictionary in raster.tiere("andrang"):
		je += Raster.kraft(t) / 100.0
	return 1.0 + je * (kette if n < 0 else n)

## Wie sich ein Preis zusammensetzt: [{gold: Summe bisher, id: Tier oder 0, text}]. Dieselbe Rechnung für Vorschau und Verkauf.
func rechnung(id: int, wer: int) -> Array:
	var q: Dictionary = leute[wer]
	var t: Dictionary = raster.dinge[id]
	var p := float(q.preis) if not q.has("klasse") else Raster.wert(t.art) * float(q.faktor)
	var aus: Array = [{"gold": roundi(p), "id": 0, "text": ""}]
	var g := int(t.get("g", 0))
	if g > 0:
		p *= 1.0 + 0.4 * g
		aus.append({"gold": roundi(p), "id": 0, "text": "*".repeat(g)})
	var la := lage_von(ort) if phase == "ort" else {}
	if la.has("mal") and (not la.has("klasse") or passt_klasse(t.art, la.klasse)):
		p *= float(la.mal)
		aus.append({"gold": roundi(p), "id": 0, "text": la.name})
	for n: Dictionary in raster.tiere():
		var k := Raster.kraft(n)
		var w: Array = Raster.art(n.art).wirkt
		var mal := 1.0
		match w[0]:
			"rudel":
				p += k * raster.tiere().size()
				aus.append({"gold": roundi(p), "id": n.id, "text": "+%d" % int(k * raster.tiere().size())})
				continue
			"klasse":
				mal = k if passt_klasse(t.art, w[1]) else 1.0
			"teuer":
				mal = k if p >= float(w[1]) else 1.0
			"erster":
				mal = k if verkauft_hier == 0 else 1.0
		if mal > 1.0:
			p *= mal
			aus.append({"gold": roundi(p), "id": n.id, "text": "x" + ("%.1f" % mal).replace(".", ",").trim_suffix(",0")})
	if kette > 0:
		p *= kette_mal()
		aus.append({"gold": roundi(p), "id": 0, "text": "Andrang"})
	return aus

var letzte_rechnung: Array = []

func gib(id: int, wer: int) -> int:
	var q: Dictionary = leute[wer]
	var a: String = raster.dinge[id].art
	if not will(q, a):
		return -1
	if q.typ == "raub":
		raster.nimm(id)
		q.weg = true
		return 0
	letzte_rechnung = rechnung(id, wer)
	raster.nimm(id)
	var p: int = letzte_rechnung[-1].gold
	gold += p
	bilanz.verdient += p
	if p > bilanz.wert:
		bilanz.wert = p
		bilanz.bestes = a
	kette += 1
	kette_t = kette_dauer()
	bilanz["andrang"] = maxi(bilanz.get("andrang", 0), kette)
	verkauft_hier += 1
	_nach_verkauf()
	q.da += 1
	if q.da >= q.n:
		q.weg = true
		bilanz.bedient += 1
	return p

var nachklang: Array = []            # was Tiere nach dem Verkauf getan haben

func _nach_verkauf() -> void:
	nachklang = []
	for t: Dictionary in raster.tiere():
		match Raster.wirkt(t.art):
			"sprung":
				for g: Dictionary in raster.dinge.values():
					if g.has("arbeit"):
						for j: Dictionary in g.arbeit:
							j.t = minf(j.dauer, j.t + Raster.kraft(t))
				nachklang.append({"t": "tier", "id": t.id, "text": ""})
			"fund":
				t["zahl"] = t.get("zahl", 0) + 1
				if t.zahl >= int(Raster.kraft(t)):
					var p := raster.platz_fuer(Raster.art(t.art).wirkt[1])
					if not p.is_empty():
						t.zahl = 0
						nachklang.append({"t": "tier", "id": t.id, "text": ""})
						nachklang.append({"t": "neu", "geraet": t.id, "id": raster.lege(Raster.art(t.art).wirkt[1], p[0], p[1], p[2])})

## Fracht oder Geschenk von der Person am Fenster annehmen.
func nimm_an(wer: int, x: int, y: int, d: int) -> int:
	var q: Dictionary = leute[wer]
	if q.weg or not q.typ in ["fracht", "gabe"]:
		return 0
	var id := raster.lege(q.art, x, y, d)
	if id != 0:
		if q.typ == "fracht":
			raster.dinge[id]["lohn"] = int(q.preis)
		q.da += 1
		if q.da >= q.n:
			q.weg = true
	return id

func preis(a: String) -> int:
	return int(ort.geraete[a]) if ort.geraete.has(a) else int(ort.stand[a][1]) if ort.stand.has(a) else 0

func vorrat(a: String) -> int:
	return 1 if ort.geraete.has(a) else int(ort.stand[a][0]) if ort.stand.has(a) else 0

func kaufe(a: String, x: int, y: int, d: int) -> int:
	if phase != "ort" or vorrat(a) <= 0 or gold < preis(a):
		return 0
	var id := raster.lege(a, x, y, d)
	if id == 0:
		return 0
	gold -= preis(a)
	raster.dinge[id]["bezahlt"] = preis(a)
	raster.dinge[id]["wo"] = ort.name
	if ort.geraete.has(a):
		ort.geraete.erase(a)
	else:
		ort.stand[a][0] -= 1
	return id

## Was der Marktstand dafür gibt. Gerade erst Gekauftes nimmt er zum selben Preis zurück.
func rueckgabe(id: int) -> int:
	var t: Dictionary = raster.dinge[id]
	if Raster.art(t.art).get("fracht", false) or (t.has("arbeit") and not raster.inhalt(id).is_empty()):
		return -1
	if t.get("wo", "") == ort.get("name", "") and t.has("bezahlt"):
		return int(t.bezahlt)
	if t.has("arbeit"):
		return int(Raster.art(t.art).preis) / 2 * int(t.get("stufe", 1))
	return maxi(1, int(Raster.wert(t.art) * 0.5 * (1.0 + 0.4 * int(t.get("g", 0)))))

func gib_zurueck(id: int) -> int:
	var p := rueckgabe(id)
	if phase != "ort" or p < 0:
		return -1
	var t: Dictionary = raster.dinge[id]
	if t.get("wo", "") == ort.name and t.has("bezahlt"):
		if t.has("arbeit"):
			ort.geraete[t.art] = p
		else:
			ort.stand[t.art][0] += 1
	gold += p
	raster.nimm(id)
	return p

func naechster_ausbau() -> Array:
	return Raster.spiel().ausbau[ausbau] if ausbau < Raster.spiel().ausbau.size() else []

func baue_aus() -> void:
	var a := naechster_ausbau()
	gold -= int(a[2])
	ausbau += 1
	var n := Raster.new(int(a[0]) * 3, int(a[1]) * 3)
	n.naechste_id = raster.naechste_id
	n.dinge = raster.dinge
	for id: int in n.dinge:
		n.dinge[id].y += n.h - raster.h
		n._trage_ein(n.dinge[id], true)
	raster = n

# --- Zahltag ------------------------------------------------------------------------

func letzte_region() -> bool:
	return region == Raster.spiel().regionen.size() - 1

func zahle() -> bool:
	if gold < schuld():
		return false
	gold -= schuld()
	return true

func drei_stuecke() -> Array:
	var topf: Array = ["blasebalg", "greifer", "bienen", "pilzkiste", "quelle", "ofen", "kessel", "werkbank"]
	var aus: Array = []
	while aus.size() < 3:
		var a: String = _zieh(topf)
		topf.erase(a)
		aus.append(a)
	return aus

func naechste_region() -> void:
	region += 1
	halt = 0
	_geraete_im_angebot()
	_wuerfle_ziele()

# --- Speichern ------------------------------------------------------------------------

const FELDER := ["gold", "region", "halt", "phase", "uhr", "dauer", "ort", "ziele", "wahl", "leute", "ausbau", "aufpreis", "bilanz", "lehre", "_event_bei", "kette", "kette_t", "verkauft_hier", "kraeht", "passagiere", "gewuerfelt"]

func sichere() -> String:
	var d := {"r": [r.seed, r.state], "b": raster.b, "h": raster.h, "dinge": raster.dinge, "id": raster.naechste_id}
	for f: String in FELDER:
		d[f] = get(f)
	return var_to_str(d)

static func lade(t: String) -> Laden:
	var d: Variant = str_to_var(t)
	if not d is Dictionary or not d.has("passagiere"):
		return null
	var l := Laden.new()
	l.r.seed = d.r[0]
	l.r.state = d.r[1]
	for f: String in FELDER:
		l.set(f, d[f])
	if l.phase == "ort":
		l.ort.leute = l.leute
	l.raster = Raster.new(d.b, d.h)
	l.raster.dinge = d.dinge
	l.raster.naechste_id = d.id
	for id: int in d.dinge:
		if d.dinge[id].has("arbeit"):
			l.raster._trage_ein(d.dinge[id], true)
	for id: int in d.dinge:
		if not d.dinge[id].has("arbeit"):
			l.raster._trage_ein(d.dinge[id], true)
	return l
