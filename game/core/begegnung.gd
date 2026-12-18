extends RefCounted
# Versuch vom 18.12.2026 (docs/ENTWURF_TAG.md): eine Begegnung als kleiner Kampf in Runden.
# Runde: ziehen, Handlungen spielen (angreifen, davorstellen, arbeiten), dann handelt die Gefahr nach ihrer offenen Absicht.
# Reine Regeln, keine Darstellung.

var inh: Dictionary               # menschen.json
var bg: Dictionary                # begegnungen.json
var typ: Array = []
var wund: Array = []
var stapel: Array = []
var ablage: Array = []
var hand: Array = []              # Menschen auf der Hand
var essen := 0
var besitz := {}                  # waffen, schmiede
var ziehen := 5
var rng := RandomNumberGenerator.new()
# die laufende Begegnung
var nr := -1
var g: Dictionary
var staerke := 0
var runde := 0
var ziele: Array = []             # {daten, rest}
var schutz := 0
var handlungen := 0
var angreifer: Array = []
var wachen: Array = []
var arbeiter := {}                # Ziel-Kennung -> Array
var block := 0
var hedda := false
var schmiede_frei := false
var vorbei := false
var verloren := false

static func neu(inh_: Dictionary, bg_: Dictionary, p1: String, p2: String, startwert: int) -> RefCounted:
	var b = load("res://core/begegnung.gd").new()
	b.inh = inh_
	b.bg = bg_
	b.rng.seed = startwert
	b.essen = int(bg_.start_essen)
	b.ziehen = int(bg_.hand)
	for z in bg_.start:
		b.typ.append(p1 if z == "1" else (p2 if z == "2" else z))
		b.wund.append(0)
	return b

func mensch(p: int) -> Dictionary:
	return inh[typ[p]]

func kampf(p: int) -> int:
	return int(mensch(p).kampf) + (1 if typ[p] == "K" and besitz.has("waffen") else 0)

func arbeit(p: int) -> int:
	return int(mensch(p).arbeit)

func gesund() -> int:
	return wund.count(0)

func lebend() -> int:
	return wund.size() - wund.count(2)

func noetig() -> int:
	return (typ.size() + 1) / 2

func portionen() -> int:
	return (lebend() + 1) / 2

func letzte() -> bool:
	return nr >= bg.folge.size() - 1

func _mische(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

# Beginnt die nächste Begegnung: alle Karten zurück in den Stapel, neu gemischt.
func naechste() -> void:
	nr += 1
	g = bg.begegnungen[bg.folge[nr]]
	staerke = int(g.staerke)
	runde = 0
	schutz = 0
	vorbei = false
	ziele = []
	for zd in g.ziele:
		ziele.append({"daten": zd, "rest": int(zd.wert)})
	stapel = []
	ablage = []
	hand = []
	for p in typ.size():
		if wund[p] < 2:
			stapel.append(p)
	_mische(stapel)
	runde_beginnen()

func _zieh() -> bool:
	if stapel.is_empty():
		if ablage.is_empty():
			return false
		stapel = ablage
		ablage = []
		_mische(stapel)
	hand.append(stapel.pop_front())
	return true

func runde_beginnen() -> void:
	runde += 1
	handlungen = int(bg.handlungen)
	angreifer = []
	wachen = []
	arbeiter = {}
	block = 0
	hedda = false
	schmiede_frei = besitz.has("schmiede")
	while hand.size() < ziehen and _zieh():
		pass

# Die Absicht der Gefahr für diese Runde. Nach der letzten Zeile wiederholt sich die letzte und wird jedes Mal stärker.
func absicht(r: int = -1) -> Dictionary:
	if r < 0:
		r = runde
	var liste: Array = g.absichten
	var a: Dictionary = liste[mini(r, liste.size()) - 1].duplicate()
	if r > liste.size():
		a["angriff"] = int(a.get("angriff", 0)) + int(g.steigt) * (r - liste.size())
	a["angriff"] = maxi(0, int(a.get("angriff", 0)) - schutz)
	return a

# Wie viele Wunden die Runde bringt, wenn sie jetzt endet: je volle 3 Punkte Angriff, die durchkommen, eine.
func durch() -> int:
	return maxi(0, int(absicht().angriff) - block)

func wunden_drohen() -> int:
	return durch() / 3

func ziel(kennung: String) -> Dictionary:
	for z in ziele:
		if z.daten.id == kennung:
			return z
	return {}

# wohin: "angriff", "wache" oder die Kennung eines Ziels. Liefert {ok, wert, frei}.
func vorschau(p: int, wohin: String) -> Dictionary:
	var r := {"ok": false, "wert": 0, "frei": false}
	if vorbei or not hand.has(p) or wund[p] != 0:
		return r
	var b: String = typ[p]
	var v := 0
	var schon := false
	if wohin == "angriff":
		v = kampf(p)
		schon = not angreifer.is_empty()
		if b == "F" and schon:
			v *= 2
		if schmiede_frei:
			v += 2
	elif wohin == "wache":
		v = kampf(p) * (2 if b == "U" else 1)
		schon = not wachen.is_empty()
		r.frei = b == "U"
	else:
		var z := ziel(wohin)
		if z.is_empty() or z.rest <= 0:
			return r
		v = maxi(kampf(p), arbeit(p)) if z.daten.art == "Z" else arbeit(p)
		schon = arbeiter.has(wohin)
	if v <= 0:
		return r
	if hedda:
		v *= 2
	if b == "O" and schon:
		r.frei = true
	if not r.frei and handlungen < 1:
		return r
	r.ok = true
	r.wert = v
	return r

func spiele(p: int, wohin: String) -> bool:
	var v := vorschau(p, wohin)
	if not v.ok:
		return false
	var b: String = typ[p]
	if not v.frei:
		handlungen -= 1
	hedda = b == "H"
	hand.erase(p)
	ablage.append(p)
	if wohin == "angriff":
		schmiede_frei = false
		angreifer.append(p)
		staerke = maxi(0, staerke - int(v.wert))
		if b == "I":
			essen += 1
		if staerke == 0:
			vorbei = true
			essen += int(g.beute)
	elif wohin == "wache":
		wachen.append(p)
		block += int(v.wert)
	else:
		var z := ziel(wohin)
		var getan := mini(int(v.wert), int(z.rest))
		z.rest -= getan
		if not arbeiter.has(wohin):
			arbeiter[wohin] = []
		arbeiter[wohin].append(p)
		if z.daten.art == "A":
			essen += getan
		if z.rest == 0:
			essen += int(z.daten.get("essen", 0))
			schutz += int(z.daten.get("schutz", 0))
			ziehen += int(z.daten.get("karte", 0))
	if b == "S":
		_zieh()
	return true

func _wunde(p: int, was: Array) -> void:
	wund[p] += 1
	was.append({"art": "wunde", "wer": p, "tot": wund[p] >= 2})
	if wund[p] >= 2:
		hand.erase(p)
		ablage.erase(p)
		stapel.erase(p)

# Die Gefahr handelt. feuer: ein Mensch auf der Hand, der geschützt ist und für die nächste Runde bleibt (-1 für keinen).
func runde_beenden(feuer: int) -> Array:
	var was: Array = []
	if feuer >= 0 and hand.has(feuer) and wund[feuer] == 1:
		wund[feuer] = 0
		was.append({"art": "heilung", "wer": feuer})
	if not vorbei:
		var a := absicht()
		var rest_angriff := durch()
		was.append({"art": "angriff", "wert": int(a.angriff), "block": block, "durch": rest_angriff})
		var n := rest_angriff / 3
		var reihe: Array = wachen + angreifer
		for p in hand:
			if p != feuer:
				reihe.append(p)
		for k in arbeiter:
			reihe.append_array(arbeiter[k])
		for p in reihe:
			if n <= 0:
				break
			if wund[p] == 0:
				_wunde(p, was)
				n -= 1
		for p in reihe:
			if n <= 0:
				break
			if wund[p] == 1 and not was.any(func(e): return e.art == "wunde" and e.wer == p):
				_wunde(p, was)
				n -= 1
		if a.has("raub") and rest_angriff > 0:
			var r := mini(int(a.raub), essen)
			essen -= r
			was.append({"art": "raub", "wert": r})
		if a.has("wachsen"):
			staerke += int(a.wachsen)
			was.append({"art": "wachsen", "wert": int(a.wachsen)})
	for p in hand.duplicate():
		if p != feuer:
			hand.erase(p)
			ablage.append(p)
	verloren = gesund() < noetig()
	if not vorbei and not verloren:
		runde_beginnen()
	return was

# Zwischen zwei Begegnungen: essen, dann rasten.
func mahlzeit() -> Array:
	var was: Array = []
	var need := portionen()
	var fehlt := maxi(0, need - essen)
	essen -= need - fehlt
	was.append({"art": "mahlzeit", "brauchte": need, "fehlte": fehlt})
	for p in typ.size():
		if fehlt <= 0:
			break
		if wund[p] == 0:
			_wunde(p, was)
			fehlt -= 1
	if was.size() == 1:                              # alle satt: Rast, zwei Verwundete erholen sich
		var k := 0
		for p in typ.size():
			if wund[p] == 1 and k < 2:
				wund[p] = 0
				k += 1
				was.append({"art": "heilung", "wer": p})
	verloren = gesund() < noetig()
	return was

func lohn_angebot() -> Array:
	var frei: Array = []
	for b in inh:
		if not inh[b].get("einfach", false) and not typ.has(b):
			frei.append(b)
	return [{"art": "mensch", "wer": frei[rng.randi_range(0, frei.size() - 1)]}, {"art": "besitz", "was": "waffen"}, {"art": "besitz", "was": "schmiede"}]

func nimm(l: Dictionary) -> void:
	if l.art == "mensch":
		typ.append(l.wer)
		wund.append(0)
	else:
		besitz[l.was] = true
