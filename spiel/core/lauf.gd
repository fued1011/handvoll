extends RefCounted
## Ein ganzer Lauf: Stapel (das Dorf), Weg, Stationen. Schnittstelle siehe API.md, Abschnitt 3.

const Inhalt := preload("res://core/inhalt.gd")
const Kampf := preload("res://core/kampf.gd")
const Weg := preload("res://core/weg.gd")
const Stationen := preload("res://core/stationen.gd")

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var startwert: int = 0
var phase_: String = ""
var karten: Array = []          # {uid, id, plus, wund}
var naechste_uid: int = 1
var dorf_leben: int = 0
var dorf_leben_max: int = 0
var essen: int = 0
var haeuser: Array = []         # ids
var knoten: Array = []
var ort: int = -1
var kampf: RefCounted = null
var kampf_stufe: String = ""
var kampf_abschnitt: int = 1
var tote: Array = []
var offen: Dictionary = {}      # Daten der laufenden Station
var ereignisse_gesehen: Array = []
var sieg: bool = false
var kaempfe: int = 0
var runden: int = 0
var letzter_gegner: String = ""
var verlauf: Array = []         # je Kampf eine Zeile, für Bots und Auswertung
var gewaehlt: Array = []        # ids der Karten, die im Lauf dazukamen
var stufe: int = 0              # Schwierigkeitsstufe (content/stufen.json)
var anfuehrer_wahl: Array = []  # drei der vier Anführer


func beginne(startwert_: int, stufe_: int = 0) -> void:
	startwert = startwert_
	stufe = clampi(stufe_, 0, Inhalt.stufen().size() - 1)
	rng.seed = startwert_
	dorf_leben_max = Inhalt.zahl_int("dorf_leben") - int(Inhalt.stufen_bonus(stufe).get("dorf_leben_minus", 0))
	dorf_leben = dorf_leben_max
	essen = Inhalt.zahl_int("essen")
	for id: String in Inhalt.zahl("startstapel"):
		neue_karte(id)
	knoten = Weg.erzeuge(rng)
	anfuehrer_wahl = (Inhalt.zahl("anfuehrer") as Array).duplicate()
	while anfuehrer_wahl.size() > 3:
		anfuehrer_wahl.remove_at(rng.randi_range(0, anfuehrer_wahl.size() - 1))
	phase_ = "anfuehrer"


func phase() -> String:
	return phase_


func neue_karte(id: String, aufgewertet: bool = false) -> Dictionary:
	var k: Dictionary = Inhalt.neue_karte(naechste_uid, id, aufgewertet)
	naechste_uid += 1
	karten.append(k)
	return k


## Nur für Prüfläufe: Dorfleben, Essen setzen und Karten hinzufügen (jeder Schlüssel freiwillig).
func pruef_setze(werte: Dictionary) -> void:
	if werte.has("dorf_leben"):
		dorf_leben = clampi(int(werte["dorf_leben"]), 1, dorf_leben_max)
	if werte.has("essen"):
		essen = maxi(0, int(werte["essen"]))
	for id: String in werte.get("karten", []):
		neue_karte(id)


func finde_karte(uid: int) -> Variant:
	for k: Dictionary in karten:
		if int(k["uid"]) == uid:
			return k
	return null


func menschen() -> Array:
	return karten.filter(func(k: Dictionary) -> bool: return Inhalt.karte(k["id"])["art"] == "mensch")


## Die Familie, auf die der Stapel baut: die häufigste unter den Menschen (Anführer zählt doppelt).
func hauptfamilie() -> String:
	var zahl: Dictionary = familien_gewicht()
	var beste: String = ""
	for f: String in zahl:
		if beste == "" or int(zahl[f]) > int(zahl[beste]):
			beste = f
	return beste


func familien_gewicht() -> Dictionary:
	var zahl: Dictionary = {}
	for k: Dictionary in menschen():
		var karte: Dictionary = Inhalt.karte(k["id"])
		var f: String = karte.get("familie", "")
		if f != "":
			zahl[f] = int(zahl.get(f, 0)) + (2 if karte.get("seltenheit", "") == "anfuehrer" else 1)
	return zahl


func bonus() -> Dictionary:
	var aus: Dictionary = Inhalt.stufen_bonus(stufe)
	for h: String in haeuser:
		var b: Dictionary = Inhalt.haus_bonus(h)
		for s: String in b:
			aus[s] = int(aus.get(s, 0)) + int(b[s])
	return aus


func bonus_wert(schluessel: String) -> int:
	return int(bonus().get(schluessel, 0))


func antwort(folgen: Array = []) -> Dictionary:
	return {"ok": true, "grund": "", "phase": phase_, "folgen": folgen}


func nein(grund: String) -> Dictionary:
	return {"ok": false, "grund": grund, "phase": phase_, "folgen": []}


func aktueller_knoten() -> Dictionary:
	return knoten[ort] if ort >= 0 else {"reihe": -1, "art": ""}


# ---------- immer verfügbar ----------

func kopf() -> Dictionary:
	var leute: Array = menschen()
	return {"dorf_leben": dorf_leben, "dorf_leben_max": dorf_leben_max, "essen": essen,
		"menschen": leute.size(), "befehle": karten.size() - leute.size(),
		"verwundete": leute.filter(func(k: Dictionary) -> bool: return k["wund"]).size(), "tote": tote.size(),
		"reihe": int(aktueller_knoten()["reihe"]), "reihen": Inhalt.zahl("weg")["reihen"],
		"kaempfe": kaempfe, "startwert": startwert, "stufe": stufe, "familien": _familien(leute)}


func _familien(leute: Array) -> Dictionary:
	var aus: Dictionary = {}
	for f: String in Inhalt.familien():
		aus[f] = 0
	for k: Dictionary in leute:
		var f: String = Inhalt.karte(k["id"]).get("familie", "")
		if f != "":
			aus[f] = int(aus.get(f, 0)) + 1
	return aus


func stapel_ansicht() -> Array:
	var aus: Array = []
	for k: Dictionary in karten:
		aus.append(Inhalt.ansicht_von(k))
	aus.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["art"] != b["art"]:
			return a["art"] == "mensch"
		if a["name"] != b["name"]:
			return str(a["name"]) < str(b["name"])
		return int(a["uid"]) < int(b["uid"]))
	return aus


func haeuser_ansicht() -> Array:
	var aus: Array = []
	for h: String in haeuser:
		aus.append(Inhalt.haus(h))
	return aus


func tote_ansicht() -> Array:
	var aus: Array = []
	for k: Dictionary in tote:
		aus.append(Inhalt.ansicht_von(k))
	return aus


func zustand_text() -> String:
	return JSON.stringify([phase_, karten, dorf_leben, dorf_leben_max, essen, haeuser, ort, tote, offen, kaempfe, runden, rng.state])


# ---------- Anführer und Weg ----------

func anfuehrer_ansicht() -> Dictionary:
	var aus: Array = []
	for id: String in anfuehrer_wahl:
		aus.append(Inhalt.karten_ansicht(id))
	return {"karten": aus}


func waehle_anfuehrer(index: int) -> Dictionary:
	var wahl: Array = anfuehrer_wahl
	if phase_ != "anfuehrer":
		return nein("phase")
	if index < 0 or index >= wahl.size():
		return nein("wahl")
	var k: Dictionary = neue_karte(wahl[index])
	phase_ = "weg"
	return antwort([{"art": "karte_neu", "karte": Inhalt.ansicht_von(k)}])


func moegliche_knoten() -> Array:
	var aus: Array = []
	if phase_ != "weg":
		return aus
	if ort < 0:
		for k: Dictionary in knoten:
			if int(k["reihe"]) == 0:
				aus.append(int(k["id"]))
	else:
		for id: Variant in knoten[ort]["nach"]:
			aus.append(int(id))
	return aus


func weg_ansicht() -> Dictionary:
	var moeglich: Array = moegliche_knoten()
	var aus: Array = []
	for k: Dictionary in knoten:
		aus.append({"id": k["id"], "reihe": k["reihe"], "spalte": k["spalte"], "spalten": k["spalten"],
			"art": k["art"], "nach": (k["nach"] as Array).duplicate(), "besucht": k["besucht"],
			"moeglich": moeglich.has(int(k["id"]))})
	return {"reihen": Inhalt.zahl("weg")["reihen"], "ort": ort, "knoten": aus}


func knoten_vorschau(knoten_id: int) -> Dictionary:
	var k: Dictionary = knoten[knoten_id]
	var aus: Dictionary = {"art": k["art"], "name": "", "bild": ""}
	if k["begegnung"] != "" and (moegliche_knoten().has(knoten_id) or k["art"] == "haupt"):
		var b: Dictionary = Inhalt.begegnung(k["begegnung"])
		aus["name"] = b["name"]
		aus["bild"] = b["hintergrund"]
	return aus


func betrete(knoten_id: int) -> Dictionary:
	if phase_ != "weg":
		return nein("phase")
	if not moegliche_knoten().has(knoten_id):
		return nein("wahl")
	ort = knoten_id
	var k: Dictionary = knoten[ort]
	k["besucht"] = true
	offen = {}
	match str(k["art"]):
		"kampf", "hart", "haupt":
			starte_kampf(k["begegnung"], Weg.abschnitt(int(k["reihe"])))
		_:
			Stationen.oeffne(self, str(k["art"]))
	return antwort()


func starte_kampf(begegnung: String, abschnitt: int) -> void:
	var b: Dictionary = Inhalt.begegnung(begegnung)
	kampf_stufe = b["stufe"]
	kampf_abschnitt = abschnitt if int(b["abschnitt"]) > 0 else 0
	letzter_gegner = b["name"]
	kampf = Kampf.new()
	kampf.richte_ein(karten, begegnung, dorf_leben, dorf_leben_max, essen, bonus(), hash([startwert, ort, kaempfe]), int(b["abschnitt"]))
	phase_ = "kampf"


func kampf_abschliessen() -> Dictionary:
	if phase_ != "kampf" or kampf == null or not kampf.vorbei():
		return nein("phase")
	return Stationen.nach_kampf(self)


# ---------- Stationen (Regeln in stationen.gd) ----------

func beute_ansicht() -> Dictionary: return Stationen.ansicht(self, "beute")
func beute_waehle(index: int) -> Dictionary: return Stationen.beute_waehle(self, index)
func haus_ansicht() -> Dictionary: return Stationen.ansicht(self, "haus")
func haus_waehle(index: int) -> Dictionary: return Stationen.haus_waehle(self, index)
func mahlzeit_ansicht() -> Dictionary: return Stationen.mahlzeit_ansicht(self)
func mahlzeit_essen() -> Dictionary: return Stationen.mahlzeit_essen(self)
func zuzug_ansicht() -> Dictionary: return Stationen.ansicht(self, "zuzug")
func zuzug_waehle(index: int) -> Dictionary: return Stationen.zuzug_waehle(self, index)
func schmiede_ansicht() -> Dictionary: return Stationen.schmiede_ansicht(self)
func schmiede_waehle(uid: int) -> Dictionary: return Stationen.schmiede_waehle(self, uid)
func rast_ansicht() -> Dictionary: return Stationen.rast_ansicht(self)
func rast_waehle(id: String) -> Dictionary: return Stationen.rast_waehle(self, id)
func ereignis_ansicht() -> Dictionary: return Stationen.ereignis_ansicht(self)
func ereignis_waehle(index: int) -> Dictionary: return Stationen.ereignis_waehle(self, index)
func haendler_ansicht() -> Dictionary: return Stationen.haendler_ansicht(self)
func haendler_kaufe(art: String, index: int) -> Dictionary: return Stationen.haendler_kaufe(self, art, index)
func haendler_entferne(uid: int) -> Dictionary: return Stationen.haendler_entferne(self, uid)
func haendler_verlasse() -> Dictionary: return Stationen.verlasse(self, "haendler")


func ende_ansicht() -> Dictionary:
	var k: Dictionary = aktueller_knoten()
	return {"sieg": sieg, "grund": "sieg" if sieg else "dorf", "reihe": int(k["reihe"]),
		"reihen": Inhalt.zahl("weg")["reihen"], "knoten_art": k["art"], "gegner": letzter_gegner,
		"kaempfe": kaempfe, "runden": runden, "tote": tote_ansicht(), "verwundete": kopf()["verwundete"],
		"stapel": stapel_ansicht(), "haeuser": haeuser_ansicht(), "startwert": startwert,
		"stufe": stufe, "naechste_stufe": stufe + 1 if sieg and stufe + 1 < Inhalt.stufen().size() else -1}
