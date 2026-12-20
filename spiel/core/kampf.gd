extends RefCounted
## Ein Kampf (Überfall). Schnittstelle siehe API.md, Abschnitt 2.

const DORF := 0
const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Runde := preload("res://core/kampf_runde.gd")
const Wirkungen := preload("res://core/wirkungen.gd")
const Ansicht := preload("res://core/kampf_ansicht.gd")
const Ziele := preload("res://core/kampf_ziele.gd")
const Schicht := preload("res://core/kampf_schicht.gd")

const FELDER: Array[String] = ["runde", "kraft", "kraft_max", "kraft_naechste", "dorf_leben", "dorf_leben_max",
	"essen", "stapel", "hand", "ablage", "bahnen", "wartende", "bonus", "begegnung_id", "verwundet", "tot",
	"gefallen", "dorfschaden", "menschen_gespielt", "menschen_runde", "ausgang_", "ende_gemeldet",
	"naechste_uid", "hand_groesse", "hand_max", "wartende_max", "begonnen", "verbraucht", "im_feindzug", "abschnitt", "abtritte", "abtritte_runde", "angetreten", "ausgeloest"]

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
var abschnitt: int = 1          # Abschnitt des Wegs, stellt die Stärke der Angreifer
var verbraucht: Array = []      # Karten, die für diesen Kampf weg sind
var abtritte: int = 0            # Abtritte in diesem Kampf
var abtritte_runde: int = 0      # Abtritte in dieser Runde
var ausgeloest: Dictionary = {}  # "kartenid:fähigkeit" -> wie oft in dieser Runde ausgelöst (Deckel je Kartenart)
var angetreten: Array = []       # uids der Karten, die in dieser Runde schon angetreten sind (erschöpft)
var im_feindzug: bool = false   # die Angreifer sind in dieser Runde schon dran
var e: Array = []


## karten: Karten des Laufs ({uid, id, plus, wund}), werden kopiert. bonus_: Summe der Häuser.
func richte_ein(karten: Array, begegnung: String, leben: int, leben_max: int, essen_: int, bonus_: Dictionary, startwert: int, abschnitt_: int = -1) -> void:
	rng.seed = startwert
	abschnitt = abschnitt_ if abschnitt_ >= 0 else int(Inhalt.begegnung(begegnung)["abschnitt"])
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
		bahnen.append({"mensch": null, "angreifer": null, "erbe": []})


func bonus_wert(schluessel: String) -> int:
	return int(bonus.get(schluessel, 0))


func ausloesen(u: Dictionary, wenn: String, anlass: Dictionary = {}) -> void:
	Wirkungen.ausloesen(self, u, wenn, anlass)


func wirke(w: Dictionary, quelle: Dictionary, ziel: Dictionary) -> void:
	Wirkungen.wirke(self, w, quelle, ziel)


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
	return {"sieg": ausgang_ == "sieg", "runden": runde, "dorf_leben": dorf_leben, "dorf_leben_max": dorf_leben_max, "essen": essen,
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
	return Ziele.gueltige(self, karte)


func kann_spielen(karten_uid: int) -> bool:
	for z: Dictionary in gueltige_ziele(karten_uid):
		if int(z["kosten"]) <= kraft:
			return true
	return false


func spiele(karten_uid: int, ziel: Dictionary = {}) -> Array:
	if ausgang_ != "" or not begonnen:
		return [{"art": "ungueltig", "grund": "vorbei"}]
	var karte: Variant = _handkarte(karten_uid)
	if karte == null:
		return [{"art": "ungueltig", "grund": "karte"}]
	var w: Dictionary = Inhalt.werte(karte["id"], karte["plus"])
	var z: Dictionary = Ziele.passend(self, karte, ziel)
	if z.is_empty():
		return [{"art": "ungueltig", "grund": "ziel"}]
	if kraft < int(z["kosten"]):
		return [{"art": "ungueltig", "grund": "kraft"}]
	e = []
	kraft -= int(z["kosten"])
	hand.erase(karte)
	e.append({"art": "karte_gespielt", "karte": Inhalt.ansicht_von(karte), "ziel": z})
	e.append({"art": "kraft", "kraft": kraft, "kraft_max": kraft_max})
	if w["art"] == "mensch":
		_spiele_mensch(karte, w, z)
	else:
		for wi: Dictionary in w["wirkungen"]:
			if ausgang_ != "":
				break
			Wirkungen.wirke(self, wi, {}, z)
		if w.get("einmalig", false):
			verbraucht.append(karte)
			e.append({"art": "verbraucht", "karte": karte["uid"]})
		else:
			ablage.append(karte)
		for m: Dictionary in Regeln.menschen(self):
			ausloesen(m, "befehl_gespielt")
	Runde.abschluss(self)
	return e


func _spiele_mensch(karte: Dictionary, w: Dictionary, z: Dictionary) -> void:
	var bahn: int = int(z["bahn"])
	match str(z["art"]):
		"hilfe":
			var stehender: Dictionary = bahnen[bahn]["mensch"]
			for wi: Dictionary in w["hilfe"]["wirkungen"]:
				if ausgang_ == "":
					Wirkungen.wirke(self, wi, stehender, z)
			ablage.append(karte)
		"abloesen":
			Schicht.abtritt(self, bahnen[bahn]["mensch"], "abgeloest")
			if ausgang_ == "" and bahnen[bahn]["mensch"] == null:
				_setze_mensch(karte, bahn)
			else:
				ablage.append(karte)
		_:
			_setze_mensch(karte, bahn)


func _setze_mensch(karte: Dictionary, bahn: int) -> void:
	var m: Dictionary = Regeln.neuer_mensch(karte, bahn)
	bahnen[bahn]["mensch"] = m
	menschen_gespielt += 1
	menschen_runde += 1
	m["ausdauer"] = Schicht.geltende_ausdauer(self, Inhalt.werte(karte["id"], karte["plus"]))
	m["ausdauer_max"] = m["ausdauer"]
	angetreten.append(int(m["uid"]))
	e.append({"art": "mensch_gesetzt", "uid": m["uid"], "bahn": bahn, "einheit": einheit_ansicht(m)})
	if m["familie"] == "schmiede" and bonus_wert("schmiede_schild") > 0:
		m["schild"] = int(m["schild"]) + bonus_wert("schmiede_schild")
		e.append({"art": "haus", "id": "esse"})
		e.append({"art": "schild", "auf": m["uid"], "wert": bonus_wert("schmiede_schild"), "schild": m["schild"]})
	if bonus_wert("ausspiel_schild") > 0:
		m["schild"] = int(m["schild"]) + bonus_wert("ausspiel_schild")
		e.append({"art": "haus", "id": "wall"})
		e.append({"art": "schild", "auf": m["uid"], "wert": bonus_wert("ausspiel_schild"), "schild": m["schild"]})
	if menschen_gespielt == 1 and bonus_wert("erster_mensch_angriff") > 0:
		e.append({"art": "haus", "id": "esse"})
		Regeln.staerken(self, m, bonus_wert("erster_mensch_angriff"), 0)
	Schicht.erbe_antreten(self, m)
	ausloesen(m, "antritt")
	if menschen_gespielt == 1 and bonus_wert("erster_eilig") > 0 and not m["weg"]:
		e.append({"art": "haus", "id": "uebungsplatz"})
		Regeln.schlag_mensch(self, m)
	for o: Dictionary in Regeln.menschen(self):
		if o != m:
			ausloesen(o, "freund_antritt", m)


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
	var aus: Dictionary = _zusammenfassung(ev, c)
	aus["ok"] = not (ev.size() == 1 and ev[0]["art"] == "ungueltig")
	return aus


func vorschau_runde() -> Dictionary:
	var c: RefCounted = kopie()
	c.e = []
	if ausgang_ == "" and begonnen:
		Runde.beenden(c, true)
	return _zusammenfassung(c.e, c)


## c: die Kopie, auf der gespielt wurde (für Niederlage und den Stand des Dorfs).
func _zusammenfassung(ev: Array, c: RefCounted) -> Dictionary:
	var tote: Array = []
	var schaden: Dictionary = {}
	var faellt: Array = []
	var besiegt: Array = []
	var abtritte: Array = []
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
			"abtritt":
				abtritte.append(x["uid"])
			"tod":
				tote.append(x["uid"])
			"dorf_max":
				dorf -= int(x["wert"])   # ein Tod kostet Dorfleben: gehört zum Schaden dieser Runde
			"dorfschaden":
				dorf += int(x["wert"])
			"essen":
				if int(x["wert"]) < 0:
					essen_weg -= int(x["wert"])
	var verloren: bool = c.ausgang_ == "niederlage"
	if verloren:
		dorf = maxi(dorf, dorf_leben)
	return {"ereignisse": ev, "schaden": schaden, "faellt": faellt, "tote": tote, "niederlage": verloren, "besiegt": besiegt, "abtritte": abtritte, "dorfschaden": dorf, "essen_verlust": essen_weg}
