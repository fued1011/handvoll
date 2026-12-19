extends RefCounted
# Versuch vom 19.12.2026 (docs/ENTWURF_MASCHINE.md): Das Dorf ist die Maschine.
# Menschen werden auf die Plätze der Häuser gesetzt. Das Haus sagt, was geschieht, der Mensch, wie stark.
# Reine Regeln, keine Darstellung.

var inh: Dictionary               # menschen.json
var dd: Dictionary                # dorf.json
var typ: Array = []
var wund: Array = []
var stapel: Array = []
var ablage: Array = []
var hand: Array = []
var wachen: Array = []            # {p, wert}
var essen := 0
var holz := 0
var tag := 0
var haeuser: Array = []
var belegt := {}                  # Haus -> Mensch (heute)
var projekt := ""
var fortschritt := 0
var angebot: Array = []
var bonus := 0                    # Schmiede: der Nächste zählt mehr
var hedda := false
var welle := 0                    # Nummer des nächsten Überfalls
var verloren := false
var gewonnen := false
var rng := RandomNumberGenerator.new()

static func neu(inh_: Dictionary, dd_: Dictionary, p1: String, p2: String, startwert: int) -> RefCounted:
	var d = load("res://core/dorf.gd").new()
	d.inh = inh_
	d.dd = dd_
	d.rng.seed = startwert
	d.essen = int(dd_.start_essen)
	d.holz = int(dd_.start_holz)
	for z in dd_.start:
		d.typ.append(p1 if z == "1" else (p2 if z == "2" else z))
		d.wund.append(0)
		d.stapel.append(d.typ.size() - 1)
	d.haeuser = dd_.start_haeuser.duplicate()
	d._mische(d.stapel)
	return d

func mensch(p: int) -> Dictionary:
	return inh[typ[p]]

func haus(h: String) -> Dictionary:
	return dd.haeuser[h]

func einfach(p: int) -> bool:
	return mensch(p).get("einfach", false)

func gesund() -> int:
	return wund.count(0)

func lebend() -> int:
	return wund.size() - wund.count(2)

func noetig() -> int:
	return (typ.size() + 1) / 2

func portionen() -> int:
	return (lebend() + 1) / 2

func ueberfall() -> Dictionary:
	return dd.ueberfaelle[mini(welle, dd.ueberfaelle.size() - 1)]

func staerke() -> int:
	return maxi(0, int(ueberfall().staerke) - (3 if haeuser.has("palisade") else 0))

func tage_bis() -> int:
	return int(ueberfall().tag) - tag

func wache() -> int:
	var w := 2
	for e in wachen:
		w += int(e.wert)
	return w

func _mische(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func _zieh() -> bool:
	if stapel.is_empty():
		if ablage.is_empty():
			return false
		stapel = ablage
		ablage = []
		_mische(stapel)
	hand.append(stapel.pop_front())
	return true

func morgen() -> void:
	tag += 1
	belegt = {}
	bonus = 0
	hedda = false
	while hand.size() < int(dd.hand) and _zieh():
		pass
	if projekt == "" and angebot.is_empty():
		var frei: Array = []
		for h in dd.haeuser:
			if dd.haeuser[h].has("kosten") and not haeuser.has(h):
				frei.append(h)
		_mische(frei)
		angebot = frei.slice(0, 3)

func waehle_projekt(h: String) -> void:
	projekt = h
	fortschritt = 0
	angebot = []

# Zwei Besondere, zu denen die Schule ausbilden kann.
func schule_angebot() -> Array:
	var frei: Array = []
	for b in inh:
		if not inh[b].get("einfach", false) and not typ.has(b):
			frei.append(b)
	_mische(frei)
	return frei.slice(0, 2)

# Was ein Mensch auf einem Haus täte: {ok, wert}. wert ist 0 bei Häusern ohne Zahl.
func vorschau(p: int, h: String) -> Dictionary:
	var r := {"ok": false, "wert": 0}
	if not hand.has(p) or not haeuser.has(h) or belegt.has(h):
		return r
	var hd := haus(h)
	if hd.get("kein_platz", false) or wund[p] == 2:
		return r
	if wund[p] == 1 and h != "brunnen":
		return r
	var m := mensch(p)
	var v := 0
	var nutzt: String = hd.get("nutzt", "")
	if nutzt != "":
		v = int(m[nutzt])
		if v <= 0:
			return r
		if h == "wachturm" and typ[p] == "U":
			v *= 2
		if h == "bauplatz":
			if projekt == "" or holz < 1:
				return r
			v += 1
		if hedda:
			v *= 2
		v += bonus
	if h == "schule" and (not einfach(p) or schule_angebot().is_empty()):
		return r
	r.ok = true
	r.wert = v
	return r

# Setzt einen Menschen. wahl: bei der Schule der Buchstabe des neuen Berufs. Liefert, was geschah.
func setze(p: int, h: String, wahl: String = "") -> Array:
	var was: Array = []
	var v := vorschau(p, h)
	if not v.ok:
		return was
	var b: String = typ[p]
	var hd := haus(h)
	var wert: int = v.wert
	hand.erase(p)
	if b != "O":
		belegt[h] = p
	if hd.has("nutzt"):
		hedda = false
		bonus = 0
	var bleibt := false
	match h:
		"feld", "raeucherhaus":
			essen += wert
			was.append({"art": "essen", "wert": wert})
		"wald":
			holz += wert
			was.append({"art": "holz", "wert": wert})
		"bauplatz":
			holz -= 1
			fortschritt += wert
			was.append({"art": "bau", "wert": wert})
			if fortschritt >= int(haus(projekt).kosten):
				haeuser.append(projekt)
				was.append({"art": "haus", "was": projekt})
				projekt = ""
				fortschritt = 0
		"wachturm":
			wachen.append({"p": p, "wert": wert})
			bleibt = true
			was.append({"art": "wache", "wert": wert})
		"taverne":
			var n := 0
			for i in 2:
				n += 1 if _zieh() else 0
			was.append({"art": "zieh", "wert": n})
		"schmiede":
			bonus = 3
			was.append({"art": "bonus", "wert": 3})
		"schule":
			typ[p] = wahl
			was.append({"art": "beruf", "wer": p})
		"brunnen":
			if wund[p] == 1:
				wund[p] = 0
				was.append({"art": "heilung", "wer": p})
			for q in hand:
				if wund[q] == 1:
					wund[q] = 0
					was.append({"art": "heilung", "wer": q})
					break
	if b == "I" and hd.get("nutzt", "") == "kampf":
		essen += 1
		was.append({"art": "essen", "wert": 1})
	if b == "H":
		hedda = true
	if not bleibt:
		ablage.append(p)
	if b == "S" and _zieh():
		was.append({"art": "zieh", "wert": 1})
	return was

func _wunde(p: int, grund: String, was: Array) -> void:
	wund[p] += 1
	was.append({"art": "wunde", "wer": p, "grund": grund, "tot": wund[p] >= 2})
	if wund[p] >= 2:
		hand.erase(p)
		ablage.erase(p)
		stapel.erase(p)

func _entbehrlich(ausser: Array) -> int:
	var best := -1
	var bv := 1 << 30
	for p in typ.size():
		if wund[p] >= 2 or ausser.has(p):
			continue
		var v: int = int(mensch(p).wert) * 4 + (100 if wund[p] == 1 else 0)
		if v < bv:
			bv = v
			best = p
	return best

func ueberfall_heute() -> bool:
	return tage_bis() == 0

# Der Abend: Überfall (wenn er heute kommt), dann Essen. feuer: ein Mensch auf der Hand oder -1.
func abend(feuer: int) -> Array:
	var was: Array = []
	if feuer >= 0 and hand.has(feuer) and wund[feuer] == 1:
		wund[feuer] = 0
		was.append({"art": "heilung", "wer": feuer})
	if ueberfall_heute():
		var st := staerke()
		var w := wache()
		var fehlt := maxi(0, st - w)
		was.append({"art": "ueberfall", "staerke": st, "wache": w, "name": ueberfall().name})
		var n := fehlt / 3
		var traf: Array = [feuer]
		for e in wachen:
			if n > 0 and wund[e.p] < 2:
				_wunde(e.p, "ueberfall", was)
				traf.append(e.p)
				n -= 1
		while n > 0:
			var p := _entbehrlich(traf)
			if p < 0:
				break
			_wunde(p, "ueberfall", was)
			traf.append(p)
			n -= 1
		if fehlt > 0:
			var r := mini(int(dd.raub), essen)
			essen -= r
			was.append({"art": "raub", "wert": r})
		for e in wachen:
			if wund[e.p] < 2:
				ablage.append(e.p)
		wachen = []
		welle += 1
		if welle >= dd.ueberfaelle.size():
			gewonnen = true
	var need := portionen()
	var hunger := maxi(0, need - essen)
	essen -= need - hunger
	was.append({"art": "mahlzeit", "brauchte": need, "fehlte": hunger})
	var satt: Array = [feuer]
	while hunger > 0:
		var p := _entbehrlich(satt)
		if p < 0:
			break
		_wunde(p, "hunger", was)
		satt.append(p)
		hunger -= 1
	for p in hand.duplicate():
		if p != feuer:
			hand.erase(p)
			ablage.append(p)
	verloren = gesund() < noetig()
	if verloren:
		gewonnen = false
	return was

func beute_angebot() -> Array:
	var r: Array = [{"art": "essen"}, {"art": "holz"}]
	var frei := schule_angebot()
	if not frei.is_empty():
		r.push_front({"art": "mensch", "wer": frei[0]})
	return r

func nimm(l: Dictionary) -> void:
	if l.art == "essen":
		essen += 4
	elif l.art == "holz":
		holz += 4
	else:
		typ.append(l.wer)
		wund.append(0)
		ablage.append(typ.size() - 1)
