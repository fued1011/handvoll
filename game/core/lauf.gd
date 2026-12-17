extends RefCounted
# Ein Lauf: das Dorf und sein Weg durch ein Kapitel. Reine Regeln, keine Darstellung.
# Maßgeblich ist das Rechenmodell in docs/kapitelsim/sim.c. tests/tests.gd spielt dessen Vergleichsläufe nach.

const TagK = preload("res://core/tag.gd")
const ZIELE := ["G", "A", "B", "Z"]

var inhalt: Dictionary
var kap: Dictionary
var tag := 0                  # 1 bis 8, 0 vor dem ersten Morgen
var essen := 0
var weg := 0
var typ: Array = []           # je Mensch sein Buchstabe
var wund: Array = []          # 0 gesund, 1 verwundet, 2 tot
var stapel: Array = []        # Menschen, oben zuerst
var ablage: Array = []
var feuer := -1               # Mensch am Feuer, kommt morgen zuerst auf die Hand
var gehalten := -1            # Mensch in der Scheune
var hat := {}                 # Dinge, die das Dorf gerade besitzt
var haeuser := {}
var hof := ""
var brunnen_leer := false
var verloren := false
var rng := RandomNumberGenerator.new()
var misch_vorgabe: Array = [] # nur für Vergleichsläufe: Reihenfolge des nächsten Mischens

static func neu(inh: Dictionary, hof_: String, p1: String, p2: String, startwert: int) -> RefCounted:
	var l = load("res://core/lauf.gd").new()
	l.inhalt = inh
	l.kap = inh.kapitel
	l.hof = hof_
	l.rng.seed = startwert
	l.essen = int(l.kap.start_essen)
	for z in l.kap.start:
		l.typ.append(p1 if z == "1" else (p2 if z == "2" else z))
		l.wund.append(0)
	l.haeuser[hof_] = true
	if hof_ == "speicher":
		l.essen += 2
	for p in l.typ.size():
		l.ablage.append(p)
	l._mischen()
	return l

func mensch(p: int) -> Dictionary:
	return inhalt.menschen[typ[p]]

func einfach(p: int) -> bool:
	return mensch(p).get("einfach", false)

func lebt(p: int) -> bool:
	return wund[p] < 2

func lebend() -> int:
	var k := 0
	for p in typ.size():
		k += 1 if wund[p] < 2 else 0
	return k

func gesund() -> int:
	var k := 0
	for p in typ.size():
		k += 1 if wund[p] == 0 else 0
	return k

func verwundet() -> int:
	return lebend() - gesund()

# So viele Gesunde braucht das Dorf nach dem Abend. Tote zählen in die Grundmenge.
func noetig() -> int:
	return (typ.size() + 1) / 2

# Portionen einer Mahlzeit: die ersten drei Besonderen essen normal, jeder weitere für zwei.
func portionen() -> int:
	var k := 0
	var b := 0
	for p in typ.size():
		if not lebt(p):
			continue
		if einfach(p):
			k += 1
		else:
			b += 1
			k += 2 if b > 3 else 1
	return k

func ist_mahlzeit(nr: int) -> bool:
	for m in kap.mahlzeiten:
		if int(m) == nr:
			return true
	return false

# Tage bis zur nächsten Mahlzeit, 0 = heute Abend, -1 = keine mehr in diesem Kapitel.
func tage_bis_mahlzeit() -> int:
	for m in kap.mahlzeiten:
		if int(m) >= tag:
			return int(m) - tag
	return -1

# Die Daten eines Tages, mit dem gewählten Weg eingesetzt.
func tagdaten(nr: int) -> Dictionary:
	var t: Dictionary = kap.tage[nr - 1]
	if weg == 1 and t.has("weg"):
		var w: Dictionary = t.weg
		var o := t.duplicate()
		o.name = w.name
		o.ziele = w.ziele
		o.abend = w.get("abend", [])
		if w.has("frist"):
			o.frist = w.frist
		return o
	return t

# Die Anfangswerte der vier Ziele eines Tages, mit allem, was sie heute verändert.
func zeile(nr: int) -> Dictionary:
	var t := tagdaten(nr)
	var r := {"G": 0, "A": 0, "B": 0, "Z": 0}
	for z in t.ziele:
		r[z] = int(t.ziele[z].wert)
	for m in t.get("morgen", []):
		if m.has("fehlt") and not hat.has(m.fehlt):
			r[m.ziel] += int(m.plus)
	return r

func _mischen() -> void:
	var neu_: Array = ablage.duplicate()
	if misch_vorgabe.size() > 0:
		neu_ = misch_vorgabe.duplicate()
		misch_vorgabe = []
	else:
		for i in range(neu_.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var t = neu_[i]
			neu_[i] = neu_[j]
			neu_[j] = t
	stapel.append_array(neu_)
	ablage = []

func morgen() -> RefCounted:
	tag += 1
	var d = TagK.new()
	d.lauf = self
	d.daten = tagdaten(tag)
	var z := zeile(tag)
	for k in ZIELE:
		d.rest[k] = z[k]
		d.anfang[k] = z[k]
	d.handlungen = int(kap.handlungen)
	d.essen = essen
	d.hat = hat.duplicate()
	if feuer >= 0 and lebt(feuer):
		d.hand.append(feuer)
	if gehalten >= 0 and lebt(gehalten):
		d.hand.append(gehalten)
	while d.hand.size() < 5:
		if stapel.is_empty():
			if ablage.is_empty():
				break
			_mischen()
		d.hand.append(stapel.pop_front())
	for i in d.hand.size():
		d.in_hand.append(true)
		d.gespielt.append(false)
	feuer = -1
	gehalten = -1
	if d.daten.has("frist"):
		d.frist = d.daten.frist
	return d

# Halt: ein Neuer kommt dazu und liegt oben auf dem Stapel.
func zuzug(buchstabe: String) -> int:
	typ.append(buchstabe)
	wund.append(0)
	var p := typ.size() - 1
	stapel.push_front(p)
	return p

# Wer am Halt anklopfen kann: Besondere, die noch nicht im Dorf sind.
func zuzug_kandidaten() -> Array:
	var r: Array = []
	for b in inhalt.menschen:
		var m: Dictionary = inhalt.menschen[b]
		if m.get("einfach", false) or typ.has(b):
			continue
		r.append(b)
	return r

# Wer am Halt anklopft: einer der Kandidaten, die die Darstellung zeigen kann. "" wenn niemand.
func klopft_an(erlaubt: Array) -> String:
	var k: Array = zuzug_kandidaten().filter(func(b): return erlaubt.has(b))
	if k.is_empty():
		return ""
	return k[rng.randi_range(0, k.size() - 1)]

func halt_faellig() -> bool:
	return kap.has("halt") and int(kap.halt.nach) == tag and not verloren

func kapitel_vorbei() -> bool:
	return tag >= kap.tage.size()

# Unabhängige Kopie, um einen Abend vorab durchzurechnen.
func kopie() -> RefCounted:
	var l = get_script().new()
	l.inhalt = inhalt
	l.kap = kap
	l.tag = tag
	l.essen = essen
	l.weg = weg
	l.typ = typ.duplicate()
	l.wund = wund.duplicate()
	l.stapel = stapel.duplicate()
	l.ablage = ablage.duplicate()
	l.feuer = feuer
	l.gehalten = gehalten
	l.hat = hat.duplicate()
	l.haeuser = haeuser.duplicate()
	l.hof = hof
	l.brunnen_leer = brunnen_leer
	l.verloren = verloren
	return l
