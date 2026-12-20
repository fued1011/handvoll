extends RefCounted
## Stationen des Wegs außer dem Kampf selbst. `l` ist der Lauf.

const Inhalt := preload("res://core/inhalt.gd")
const Folgen := preload("res://core/folgen.gd")
const Markt := preload("res://core/markt.gd")


static func _weiter(l: Variant, folgen: Array = []) -> Dictionary:
	l.offen = {}
	l.phase_ = "ende" if l.dorf_leben <= 0 else "weg"
	return l.antwort(folgen)


static func verlasse(l: Variant, phase: String) -> Dictionary:
	if l.phase_ != phase:
		return l.nein("phase")
	return _weiter(l)


static func oeffne(l: Variant, art: String) -> void:
	l.phase_ = art
	match art:
		"zuzug":
			var angebot: Array = []
			for id: String in Folgen.ziehe_karten(l, 3, "mensch", Inhalt.zahl("zuzug_gewicht")):
				angebot.append({"id": id, "preis": Folgen.preis_karte(l, id)})
			l.offen = {"angebot": angebot}
		"ereignis":
			Markt.oeffne_ereignis(l)
		"haendler":
			Markt.oeffne_haendler(l)


static func ansicht(l: Variant, art: String) -> Dictionary:
	var o: Dictionary = l.offen
	match art:
		"beute":
			var k: Array = []
			for x: Dictionary in o.get("karten", []):
				k.append(Inhalt.karten_ansicht(x["id"], x["plus"]))
			return {"essen": o.get("essen", 0), "essen_gesamt": l.essen, "karten": k, "mahlzeit": mahlzeit_vorab(l)}
		"haus":
			var h: Array = []
			for id: String in o.get("haeuser", []):
				h.append(Inhalt.haus(id))
			return {"haeuser": h}
		"zuzug":
			var a: Array = []
			for x: Dictionary in o.get("angebot", []):
				a.append({"karte": Inhalt.karten_ansicht(x["id"]), "preis": x["preis"], "bezahlbar": l.essen >= int(x["preis"])})
			return {"essen": l.essen, "angebot": a, "mahlzeit": mahlzeit_vorab(l)}
	return {}


static func _ansichten(ids: Array) -> Array:
	var aus: Array = []
	for id: String in ids:
		aus.append(Inhalt.karten_ansicht(id))
	return aus


# ---------- nach dem Kampf ----------

static func nach_kampf(l: Variant) -> Dictionary:
	var r: Dictionary = l.kampf.ergebnis()
	var folgen: Array = []
	l.dorf_leben_max = int(r.get("dorf_leben_max", l.dorf_leben_max))
	l.dorf_leben = int(r["dorf_leben"])
	l.essen = int(r["essen"])
	l.kaempfe += 1
	l.runden += int(r["runden"])
	for uid: int in r["verwundet"]:
		var k: Dictionary = l.finde_karte(uid)
		k["wund"] = true
		folgen.append({"art": "verwundet", "karte": Inhalt.ansicht_von(k)})
	for uid: int in r["tot"]:
		var t: Dictionary = l.finde_karte(uid)
		l.karten.erase(t)
		l.tote.append(t)
		folgen.append({"art": "tod", "karte": Inhalt.ansicht_von(t)})
	var kn: Dictionary = l.aktueller_knoten()
	l.verlauf.append({"reihe": kn["reihe"], "art": l.kampf_stufe, "gegner": l.letzter_gegner, "sieg": r["sieg"],
		"runden": r["runden"], "dorf_leben": l.dorf_leben, "dorfschaden": r["dorfschaden"],
		"verwundet": (r["verwundet"] as Array).size(), "tot": (r["tot"] as Array).size()})
	if not r["sieg"]:
		l.phase_ = "ende"
		return l.antwort(folgen)
	if l.kampf_stufe == "haupt":
		l.sieg = true
		l.phase_ = "ende"
		return l.antwort(folgen)
	Folgen.dorf(l, l.bonus_wert("kampf_dorfheilung"), folgen)
	Folgen.pflegen(l, l.bonus_wert("kampf_pflegt"), folgen)
	var spanne: Array = Inhalt.zahl("beute_essen")[str(l.kampf_abschnitt)]
	var beute: int = maxi(0, l.rng.randi_range(int(spanne[0]), int(spanne[1])) + l.bonus_wert("beute_essen"))
	if l.kampf_stufe == "hart":
		beute += Inhalt.zahl_int("hart_essen")
	l.essen += beute
	var hart: bool = l.kampf_stufe == "hart"
	var gewicht: Dictionary = Inhalt.zahl("hart_gewicht") if hart else Inhalt.zahl("gewicht_abschnitt")[str(l.kampf_abschnitt)]
	var ids: Array = Folgen.ziehe_karten(l, 1, "mensch", gewicht)
	ids += Folgen.ziehe_karten(l, 1, "befehl", gewicht, ids)
	ids += Folgen.ziehe_karten(l, 1, "", gewicht, ids)
	var chance: int = int(Inhalt.zahl("beute_plus_chance")[str(l.kampf_abschnitt)])
	var karten: Array = []
	for id: String in ids:
		karten.append({"id": id, "plus": l.rng.randi_range(1, 100) <= chance})
	l.offen = {"essen": beute, "karten": karten, "hart": hart}
	l.phase_ = "beute"
	return l.antwort(folgen)


static func beute_waehle(l: Variant, index: int) -> Dictionary:
	if l.phase_ != "beute":
		return l.nein("phase")
	var karten: Array = l.offen["karten"]
	if index < -1 or index >= karten.size():
		return l.nein("wahl")
	var folgen: Array = []
	if index >= 0:
		Folgen.karte_neu(l, karten[index]["id"], folgen, karten[index]["plus"])
	var haeuser: Array = Folgen.freie_haeuser(l, 3) if l.offen["hart"] else []
	l.offen = {"haeuser": haeuser}
	l.phase_ = "mahlzeit" if haeuser.is_empty() else "haus"
	return l.antwort(folgen)


static func haus_waehle(l: Variant, index: int) -> Dictionary:
	if l.phase_ != "haus":
		return l.nein("phase")
	var haeuser: Array = l.offen["haeuser"]
	if index < 0 or index >= haeuser.size():
		return l.nein("wahl")
	var folgen: Array = []
	Folgen.haus(l, haeuser[index], folgen)
	l.offen = {}
	l.phase_ = "mahlzeit"
	return l.antwort(folgen)


static func portionen(l: Variant) -> int:
	var summe: int = 0
	for k: Dictionary in l.menschen():
		summe += int(Inhalt.karte(k["id"]).get("portionen", 1))
	return maxi(0, summe - l.bonus_wert("portionen_minus"))


## Wer bei dieser Mahlzeit hungert. Steht fest, sobald danach gefragt wird (solange sich
## Essen und Portionen nicht ändern), damit die Ansicht zeigt, wen es wirklich trifft.
static func hungernde(l: Variant) -> Array:
	var p: int = portionen(l)
	var fehlt: int = maxi(0, p - l.essen)
	var merk: Dictionary = l.offen.get("hunger", {})
	if merk.get("essen", -1) == l.essen and merk.get("portionen", -1) == p:
		return merk["uids"]
	var heil: Array = l.menschen().filter(func(k: Dictionary) -> bool: return not k["wund"])
	var uids: Array = []
	while uids.size() < fehlt and not heil.is_empty():
		uids.append(int(heil.pop_at(l.rng.randi_range(0, heil.size() - 1))["uid"]))
	l.offen["hunger"] = {"essen": l.essen, "portionen": p, "uids": uids}
	return uids


## Für Beute, Zuzug und Händler: was die nächste Mahlzeit kostet, jetzt und mit einem Menschen mehr.
static func mahlzeit_vorab(l: Variant) -> Dictionary:
	var p: int = portionen(l)
	return {"essen": l.essen, "portionen": p, "portionen_mit": p + 1}


static func mahlzeit_ansicht(l: Variant) -> Dictionary:
	var p: int = portionen(l)
	return {"essen": l.essen, "portionen": p, "menschen": l.menschen().size(), "fehlt": maxi(0, p - l.essen),
		"hungern": hungernde(l).duplicate()}


static func mahlzeit_essen(l: Variant) -> Dictionary:
	if l.phase_ != "mahlzeit":
		return l.nein("phase")
	var p: int = portionen(l)
	var fehlt: int = maxi(0, p - l.essen)
	var uids: Array = hungernde(l)
	var folgen: Array = []
	Folgen.essen(l, -(p - fehlt), folgen)
	for uid: int in uids:
		var k: Dictionary = l.finde_karte(uid)
		k["wund"] = true
		folgen.append({"art": "verwundet", "karte": Inhalt.ansicht_von(k)})
	# Hunger trifft immer auch das Dorf: Jede fehlende Portion kostet Dorfleben.
	Folgen.dorf(l, -fehlt * Inhalt.zahl_int("hunger_dorf"), folgen)
	return _weiter(l, folgen)


# ---------- Zuzug, Schmiede, Rast ----------

static func zuzug_waehle(l: Variant, index: int) -> Dictionary:
	if l.phase_ != "zuzug":
		return l.nein("phase")
	var angebot: Array = l.offen["angebot"]
	if index < -1 or index >= angebot.size():
		return l.nein("wahl")
	var folgen: Array = []
	if index >= 0:
		var x: Dictionary = angebot[index]
		if l.essen < int(x["preis"]):
			return l.nein("essen")
		Folgen.essen(l, -int(x["preis"]), folgen)
		Folgen.karte_neu(l, x["id"], folgen)
	return _weiter(l, folgen)


static func schmiede_ansicht(l: Variant) -> Dictionary:
	var aus: Array = []
	for a: Dictionary in l.stapel_ansicht():
		if not a["aufgewertet"]:
			var danach: Dictionary = Inhalt.karten_ansicht(a["id"], true, a["verwundet"])
			danach["uid"] = a["uid"]
			aus.append({"karte": a, "danach": danach})
	return {"karten": aus}


static func schmiede_waehle(l: Variant, uid: int) -> Dictionary:
	if l.phase_ != "schmiede":
		return l.nein("phase")
	var folgen: Array = []
	if uid != 0:
		var k: Variant = l.finde_karte(uid)
		if k == null or k["plus"]:
			return l.nein("wahl")
		k["plus"] = true
		folgen.append({"art": "aufgewertet", "karte": Inhalt.ansicht_von(k)})
	return _weiter(l, folgen)


static func rast_ansicht(l: Variant) -> Dictionary:
	var wunde: Array = []
	for a: Dictionary in l.stapel_ansicht():
		if a["verwundet"]:
			wunde.append(a)
	return {"moeglich": [
		{"id": "dorf", "name": "Ausbessern", "wert": Inhalt.zahl_int("rast_dorf"), "zeichen": "hammer",
			"moeglich": l.dorf_leben < l.dorf_leben_max and l.bonus_wert("rast_dorf_aus") == 0},
		{"id": "wunden", "name": "Pflegen", "wert": Inhalt.zahl_int("rast_wunden"), "zeichen": "herz",
			"moeglich": not wunde.is_empty(), "karten": wunde},
		{"id": "vorrat", "name": "Sammeln", "wert": Inhalt.zahl_int("rast_vorrat"), "zeichen": "brot", "moeglich": true},
	]}


static func rast_waehle(l: Variant, id: String) -> Dictionary:
	if l.phase_ != "rast":
		return l.nein("phase")
	var folgen: Array = []
	match id:
		"dorf":
			if l.bonus_wert("rast_dorf_aus") > 0:
				return l.nein("wahl")
			Folgen.dorf(l, Inhalt.zahl_int("rast_dorf"), folgen)
		"wunden":
			Folgen.pflegen(l, Inhalt.zahl_int("rast_wunden"), folgen)
		"vorrat":
			Folgen.essen(l, Inhalt.zahl_int("rast_vorrat"), folgen)
		_:
			return l.nein("wahl")
	return _weiter(l, folgen)


# ---------- Ereignis und Händler (Regeln in markt.gd) ----------

static func ereignis_ansicht(l: Variant) -> Dictionary: return Markt.ereignis_ansicht(l)
static func haendler_ansicht(l: Variant) -> Dictionary: return Markt.haendler_ansicht(l)
static func haendler_kaufe(l: Variant, art: String, index: int) -> Dictionary: return Markt.haendler_kaufe(l, art, index)
static func haendler_entferne(l: Variant, uid: int) -> Dictionary: return Markt.haendler_entferne(l, uid)


static func ereignis_waehle(l: Variant, index: int) -> Dictionary:
	if l.phase_ != "ereignis":
		return l.nein("phase")
	var e: Dictionary = Inhalt.ereignis(l.offen["id"])
	var antworten: Array = e["antworten"]
	if index < 0 or index >= antworten.size():
		return l.nein("wahl")
	var a: Dictionary = antworten[index]
	var kostet: int = Folgen.preis(l, int(a["kostet"])) if a.has("kostet") else 0
	if l.essen < kostet:
		return l.nein("essen")
	var folgen: Array = [{"art": "text", "text": a.get("ergebnis", "")}]
	if kostet > 0:
		Folgen.essen(l, -kostet, folgen)
	for f: Dictionary in a["folgen"]:
		Folgen.wende_an(l, f, folgen)
	if l.phase_ == "kampf":
		l.offen = {}
		return l.antwort(folgen)
	return _weiter(l, folgen)
