extends RefCounted
## Ein Kampf (Überfall). Schnittstelle siehe API.md, Abschnitt 2.

const DORF := 0
const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Runde := preload("res://core/kampf_runde.gd")
const Wirkungen := preload("res://core/wirkungen.gd")
const Ansicht := preload("res://core/kampf_ansicht.gd")

const FELDER: Array[String] = ["runde", "kraft", "kraft_max", "kraft_naechste", "dorf_leben", "dorf_leben_max",
	"essen", "stapel", "hand", "ablage", "bahnen", "wartende", "bonus", "begegnung_id", "verwundet", "tot",
	"gefallen", "dorfschaden", "menschen_gespielt", "menschen_runde", "ausgang_", "ende_gemeldet",
	"naechste_uid", "hand_groesse", "hand_max", "wartende_max", "begonnen"]

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var runde: int = 0
var kraft: int = 0
var kraft_max: int = 3
var kraft_naechste: int = 0
var dorf_leben: int = 0
var dorf_leben_max: int = 0
var essen: int = 0
var stapel: Array = []
var hand: Array = []
var ablage: Array = []
var bahnen: Array = []
var wartende: Array = []
var bonus: Dictionary = {}
var begegnung_id: String = ""
var verwundet: Array = []
var tot: Array = []
var gefallen: Array = []
var dorfschaden: int = 0
var menschen_gespielt: int = 0
var menschen_runde: int = 0
var ausgang_: String = ""
var ende_gemeldet: bool = false
var naechste_uid: int = 1001
var hand_groesse: int = 5
var hand_max: int = 10
var wartende_max: int = 6
var begonnen: bool = false
var e: Array = []


## karten: Karten des Laufs ({uid, id, plus, wund}), werden kopiert. bonus_: Summe der Häuser.
func richte_ein(karten: Array, begegnung: String, leben: int, leben_max: int, essen_: int, bonus_: Dictionary, startwert: int) -> void:
	rng.seed = startwert
	stapel = karten.duplicate(true)
	begegnung_id = begegnung
	dorf_leben = leben
	dorf_leben_max = leben_max
	essen = essen_
	bonus = bonus_.duplicate()
	kraft_max = Inhalt.zahl_int("kraft")
	hand_groesse = Inhalt.zahl_int("hand") + bonus_wert("hand_plus")
	hand_max = Inhalt.zahl_int("hand_max")
	wartende_max = Inhalt.zahl_int("wartende_max")
	bahnen = []
	for i: int in 3:
		bahnen.append({"mensch": null, "angreifer": null})


func bonus_wert(schluessel: String) -> int:
	return int(bonus.get(schluessel, 0))


func ausloesen(u: Dictionary, wenn: String) -> void:
	Wirkungen.ausloesen(self, u, wenn)


func einheit_ansicht(u: Dictionary) -> Dictionary:
	return Ansicht.einheit(self, u)


func zermuerbung() -> int:
	return Runde.zermuerbung(self)


func beginne() -> Array:
	e = []
	if begonnen:
		return [{"art": "ungueltig", "grund": "vorbei"}]
	begonnen = true
	Runde.auftakt(self)
	return e


func ansicht() -> Dictionary:
	return Ansicht.ansicht(self)


func vorbei() -> bool:
	return ausgang_ != ""


func ausgang() -> String:
	return ausgang_


func ergebnis() -> Dictionary:
	return {"sieg": ausgang_ == "sieg", "runden": runde, "dorf_leben": dorf_leben, "essen": essen,
		"verwundet": verwundet.duplicate(), "tot": tot.duplicate(), "dorfschaden": dorfschaden}


func _handkarte(uid: int) -> Variant:
	for karte: Dictionary in hand:
		if int(karte["uid"]) == uid:
			return karte
	return null


func gueltige_ziele(karten_uid: int) -> Array:
	var karte: Variant = _handkarte(karten_uid)
	if karte == null or ausgang_ != "":
		return []
	var w: Dictionary = Inhalt.werte(karte["id"], karte["plus"])
	var art: String = "bahn" if w["art"] == "mensch" else str(w.get("ziel_art", "keins"))
	var aus: Array = []
	if art == "keins":
		return [{"art": "keins"}]
	for i: int in 3:
		var m: Variant = bahnen[i]["mensch"]
		var a: Variant = bahnen[i]["angreifer"]
		match art:
			"bahn":
				if m == null:
					aus.append({"art": "bahn", "bahn": i})
			"eigener":
				if m != null and (not _ist_schlagbefehl(w) or (int(m["angriff"]) > 0 and Regeln.schlagziel(self, m) != null)):
					aus.append({"art": "eigener", "bahn": i, "uid": m["uid"]})
			"angreifer":
				if a != null:
					aus.append({"art": "angreifer", "bahn": i, "uid": a["uid"]})
			"eigener_bahn":
				if m != null:
					for j: int in 3:
						if j != i:
							aus.append({"art": "eigener_bahn", "bahn": i, "uid": m["uid"], "nach": j})
	return aus


## Befehle, die nur einen Schlag auslösen, brauchen einen Menschen mit Gegner.
func _ist_schlagbefehl(w: Dictionary) -> bool:
	var wirk: Array = w.get("wirkungen", [])
	return wirk.size() == 1 and wirk[0]["tu"] == "schlag" and wirk[0]["ziel"] == "ziel"


func kann_spielen(karten_uid: int) -> bool:
	var karte: Variant = _handkarte(karten_uid)
	if karte == null or ausgang_ != "":
		return false
	if kraft < int(Inhalt.werte(karte["id"], karte["plus"])["kosten"]):
		return false
	return not gueltige_ziele(karten_uid).is_empty()


func _passendes_ziel(karten_uid: int, ziel: Dictionary) -> Dictionary:
	for z: Dictionary in gueltige_ziele(karten_uid):
		if z["art"] == "keins":
			return z
		if int(z["bahn"]) == int(ziel.get("bahn", -1)) and int(z.get("nach", -1)) == int(ziel.get("nach", -1)):
			return z
	return {}


func spiele(karten_uid: int, ziel: Dictionary = {}) -> Array:
	if ausgang_ != "" or not begonnen:
		return [{"art": "ungueltig", "grund": "vorbei"}]
	var karte: Variant = _handkarte(karten_uid)
	if karte == null:
		return [{"art": "ungueltig", "grund": "karte"}]
	var w: Dictionary = Inhalt.werte(karte["id"], karte["plus"])
	if kraft < int(w["kosten"]):
		return [{"art": "ungueltig", "grund": "kraft"}]
	var z: Dictionary = _passendes_ziel(karten_uid, ziel)
	if z.is_empty():
		return [{"art": "ungueltig", "grund": "ziel"}]
	e = []
	kraft -= int(w["kosten"])
	hand.erase(karte)
	e.append({"art": "karte_gespielt", "karte": Inhalt.ansicht_von(karte), "ziel": z})
	e.append({"art": "kraft", "kraft": kraft, "kraft_max": kraft_max})
	if w["art"] == "mensch":
		_setze_mensch(karte, int(z["bahn"]))
	else:
		for wi: Dictionary in w["wirkungen"]:
			if ausgang_ != "":
				break
			Wirkungen.wirke(self, wi, {}, z)
		ablage.append(karte)
		for m: Dictionary in Regeln.menschen(self):
			ausloesen(m, "befehl_gespielt")
	Runde.abschluss(self)
	return e


func _setze_mensch(karte: Dictionary, bahn: int) -> void:
	var m: Dictionary = Regeln.neuer_mensch(karte, bahn)
	bahnen[bahn]["mensch"] = m
	menschen_gespielt += 1
	menschen_runde += 1
	if menschen_runde == 1 and bonus_wert("erster_eilig") > 0:
		m["frisch"] = false
	e.append({"art": "mensch_gesetzt", "uid": m["uid"], "bahn": bahn, "einheit": einheit_ansicht(m)})
	if bonus_wert("ausspiel_schild") > 0:
		m["schild"] = bonus_wert("ausspiel_schild")
		e.append({"art": "haus", "id": "wall"})
		e.append({"art": "schild", "auf": m["uid"], "wert": m["schild"], "schild": m["schild"]})
	if menschen_gespielt == 1 and bonus_wert("erster_mensch_angriff") > 0:
		e.append({"art": "haus", "id": "esse"})
		Regeln.staerken(self, m, bonus_wert("erster_mensch_angriff"), 0)
	ausloesen(m, "ausspielen")
	for o: Dictionary in Regeln.menschen(self):
		if o != m:
			ausloesen(o, "freund_gespielt")


func runde_beenden() -> Array:
	if ausgang_ != "" or not begonnen:
		return [{"art": "ungueltig", "grund": "vorbei"}]
	e = []
	Runde.beenden(self, false)
	return e


func kopie() -> RefCounted:
	var c: RefCounted = (get_script() as GDScript).new()
	c.rng.seed = rng.seed
	c.rng.state = rng.state
	for feld: String in FELDER:
		var wert: Variant = get(feld)
		if typeof(wert) == TYPE_ARRAY or typeof(wert) == TYPE_DICTIONARY:
			wert = wert.duplicate(true)
		c.set(feld, wert)
	return c


func vorschau(karten_uid: int, ziel: Dictionary = {}) -> Dictionary:
	var c: RefCounted = kopie()
	var ev: Array = c.spiele(karten_uid, ziel)
	var aus: Dictionary = _zusammenfassung(ev)
	aus["ok"] = not (ev.size() == 1 and ev[0]["art"] == "ungueltig")
	return aus


func vorschau_runde() -> Dictionary:
	var c: RefCounted = kopie()
	c.e = []
	if ausgang_ == "" and begonnen:
		Runde.beenden(c, true)
	return _zusammenfassung(c.e)


func _zusammenfassung(ev: Array) -> Dictionary:
	var schaden: Dictionary = {}
	var faellt: Array = []
	var besiegt: Array = []
	var dorf: int = 0
	var essen_weg: int = 0
	for x: Dictionary in ev:
		match str(x["art"]):
			"angriff", "schaden":
				if int(x["verlust"]) > 0:
					schaden[x["auf"]] = int(schaden.get(x["auf"], 0)) + int(x["verlust"])
			"fall":
				faellt.append(x["uid"])
			"besiegt":
				besiegt.append(x["uid"])
			"dorfschaden":
				dorf += int(x["wert"])
			"essen":
				if int(x["wert"]) < 0:
					essen_weg -= int(x["wert"])
	return {"ereignisse": ev, "schaden": schaden, "faellt": faellt, "besiegt": besiegt, "dorfschaden": dorf, "essen_verlust": essen_weg}
