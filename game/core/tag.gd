extends RefCounted
# Ein Tag am Tisch: Hand, vier Ziele, Züge. Der Abend steht in abend.gd.
# Züge sind Dictionaries: {art="mensch", platz, ziel, faehre}, {art="schieben", von, nach}, {art="rad"}, {art="saat"}, {art="zahl"}.

const ZIELE := ["G", "A", "B", "Z"]

var lauf: RefCounted
var daten: Dictionary
var rest := {"G": 0, "A": 0, "B": 0, "Z": 0}
var anfang := {"G": 0, "A": 0, "B": 0, "Z": 0}
var verdorben := {"G": false, "A": false, "B": false, "Z": false}
var helfer := {"G": [], "A": [], "B": [], "Z": []}       # Handplätze in Einsatzfolge, je Ziel
var besucht := {"G": false, "A": false, "B": false, "Z": false}
var handlungen := 0
var essen := 0
var hat := {}
var hand: Array = []          # Menschen
var in_hand: Array = []
var gespielt: Array = []
var a_essen := 0              # schon geerntetes Essen auf A
var hedda := false            # der nächste Einsatz zählt doppelt
var faehre_weg := false       # Fährhaus heute schon ausgelöst
var geschoben := false
var senta_darf := false       # direkt nach Sentas Einsatz
var frist := {}
var einsaetze := 0
var frist_vorbei := false
var begonnen := false

func kopie() -> RefCounted:
	var k = get_script().new()
	k.lauf = lauf
	k.daten = daten
	k.rest = rest.duplicate()
	k.anfang = anfang
	k.verdorben = verdorben.duplicate()
	k.helfer = helfer.duplicate(true)
	k.besucht = besucht.duplicate()
	k.handlungen = handlungen
	k.essen = essen
	k.hat = hat.duplicate()
	k.hand = hand
	k.in_hand = in_hand.duplicate()
	k.gespielt = gespielt.duplicate()
	k.a_essen = a_essen
	k.hedda = hedda
	k.faehre_weg = faehre_weg
	k.geschoben = geschoben
	k.senta_darf = senta_darf
	k.frist = frist
	k.einsaetze = einsaetze
	k.frist_vorbei = frist_vorbei
	k.begonnen = begonnen
	return k

func fertig(z: String) -> bool:
	return anfang[z] > 0 and rest[z] == 0 and not verdorben[z]

func offen(z: String) -> bool:
	return rest[z] > 0

# Was der Einsatz eines Handplatzes auf ein Ziel wäre, ohne etwas zu ändern.
# Liefert {ok, grund, wert, frei, schliesst, genau}.
func vorschau(platz: int, z: String) -> Dictionary:
	var r := {"ok": false, "grund": "", "wert": 0, "frei": false, "schliesst": false, "genau": false}
	if platz < 0 or platz >= hand.size() or not in_hand[platz]:
		r.grund = "nicht auf der Hand"
		return r
	var p: int = hand[platz]
	if lauf.wund[p] != 0:
		r.grund = "verwundet"
		return r
	if rest[z] <= 0:
		r.grund = "kein offenes Ziel"
		return r
	var m: Dictionary = lauf.mensch(p)
	var ka := int(m.kampf)
	var ar := int(m.arbeit)
	var v := ka if z == "G" else (maxi(ka, ar) if z == "Z" else ar)
	if v == 0:
		r.grund = "kann hier nichts tun"
		return r
	var b: String = lauf.typ[p]
	r.frei = (b == "U" and z == "G") or (b == "O" and besucht[z])
	if not r.frei and handlungen < 1:
		r.grund = "keine Handlung mehr"
		return r
	if hedda:
		v *= 2
	if b == "F" and z == "G" and helfer[z].size() > 0:
		v *= 2
	r.wert = v
	r.schliesst = v >= rest[z]
	r.genau = v == rest[z]
	r.ok = true
	return r

func _ernte(punkte: int) -> void:
	var g := mini(anfang["A"] - a_essen, punkte)
	if g > 0:
		essen += g
		a_essen += g

# Das zweite offene Arbeitsziel, auf das das Fährhaus weitergeben könnte ("" wenn keines).
func faehre_ziel(z: String) -> String:
	for o in ["A", "B"]:
		if o != z and rest[o] > 0:
			return o
	return ""

# Ob das Fährhaus bei diesem Einsatz etwas weitergeben könnte.
func faehre_moeglich(platz: int, z: String) -> bool:
	if not lauf.haeuser.has("faehrhaus") or faehre_weg or not (z == "A" or z == "B"):
		return false
	var v := vorschau(platz, z)
	if not v.ok or not v.schliesst:
		return false
	return faehre_ziel(z) != "" and int(lauf.mensch(hand[platz]).arbeit) > 0

func kann(zug: Dictionary) -> bool:
	return kopie().tu(zug)

# Führt einen Zug aus. Liefert false und ändert nichts Wesentliches, wenn er nicht erlaubt ist.
func tu(zug: Dictionary) -> bool:
	var durfte := senta_darf
	var ok := _tu(zug)
	if not ok:
		senta_darf = durfte
	return ok

func _tu(zug: Dictionary) -> bool:
	var art: String = zug.art
	if art != "schieben":
		senta_darf = false
	if art == "rad" or art == "saat":
		if art == "saat" and not daten.get("hilfen", []).has("saat"):
			return false
		if not hat.has(art) or rest["B"] <= 0:
			return false
		rest["B"] -= mini(rest["B"], 2)
		hat.erase(art)
		return true
	if art == "zahl":
		if not daten.get("essen_zahlt", false) or rest["G"] <= 0 or essen <= 0:
			return false
		essen -= 1
		rest["G"] -= 1
		return true
	if art == "schieben":
		var von: String = zug.von
		var nach: String = zug.nach
		if not senta_darf or geschoben or von == nach or rest[von] <= 0 or rest[nach] <= 0:
			return false
		var m := mini(rest[von] - 1, 3)
		if m <= 0:
			return false
		rest[von] -= m
		rest[nach] += m
		geschoben = true
		senta_darf = false
		return true
	# ein Mensch
	var platz: int = zug.platz
	var z: String = zug.ziel
	var will_faehre: bool = zug.get("faehre", false)
	var vs := vorschau(platz, z)
	if not vs.ok:
		return false
	if will_faehre and not faehre_moeglich(platz, z):
		return false
	var p: int = hand[platz]
	var b: String = lauf.typ[p]
	var ar := int(lauf.mensch(p).arbeit)
	if not vs.frei:
		handlungen -= 1
	hedda = false
	var vorher: int = rest[z]
	var getan := mini(vs.wert, vorher)
	rest[z] -= getan
	if z == "A":
		_ernte(getan)
	if z == "G" and not helfer[z].has(platz):
		helfer[z].append(platz)
	var zu: bool = rest[z] == 0
	if z == "G" and zu:
		essen += 1
		if b == "I":
			essen += 2
	besucht[z] = true
	if b == "H":
		hedda = true
	if (z == "A" or z == "B") and zu and not faehre_weg and lauf.haeuser.has("faehrhaus"):
		faehre_weg = true
		var o := faehre_ziel(z)
		if will_faehre and o != "" and ar > 0:
			var w := mini(ar, rest[o])
			rest[o] -= w
			if o == "A":
				_ernte(w)
	in_hand[platz] = false
	gespielt[platz] = true
	begonnen = true
	if not frist.is_empty() and not frist_vorbei:
		einsaetze += 1
		if einsaetze == int(frist.nach):
			frist_vorbei = true
			var v: String = frist.verdirbt
			if rest["G"] > 0 and rest[v] > 0:
				rest[v] = 0
				verdorben[v] = true
	senta_darf = b == "S" and not geschoben
	return true

# Was am Abend droht, wenn der Tag jetzt endet: Wunden durch die offene Gefahr.
func wunden_bei_ende() -> int:
	if rest["G"] <= 0:
		return 0
	var w := 1
	for r in daten.get("abend", []):
		if r.get("wenn", "") == "G_offen" and r.has("wunden"):
			w = int(r.wunden)
	return w + rest["G"] / 4

# Welche Handplätze heute Abend ans Feuer dürfen.
func feuer_moeglich(platz: int) -> bool:
	return platz >= 0 and platz < hand.size() and in_hand[platz] and not gespielt[platz]
