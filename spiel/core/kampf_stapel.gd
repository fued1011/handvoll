extends RefCounted
## Stapel und Zustände: mischen, ziehen, Zustände erhöhen, Angreifer aufhalten. `k` ist der Kampf.

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")


## Zustand erhöhen. Brand ist gedeckelt.
static func zustand_plus(k: Variant, u: Dictionary, name: String, wert: int) -> void:
	var z: Dictionary = u["zustaende"]
	var neu: int = int(z.get(name, 0)) + wert
	if name == "brand":
		neu = mini(neu, Inhalt.zahl_int("brand_max"))
	if name == "markiert" and wert > 0:
		neu = mini(neu + k.bonus_wert("markiert_plus"), Inhalt.zahl_int("markiert_max"))
	z[name] = neu
	k.e.append({"art": "zustand", "auf": u["uid"], "zustand": name, "wert": neu})


## Aufhalten: wert 0 = betäuben (Zähler läuft diese Runde nicht), sonst Zähler +wert.
## Wer schon gehemmt ist, lässt sich nicht noch einmal aufhalten, bis er gehandelt hat.
## Standhafte werden nicht betäubt und nur um 1 verzögert.
static func halte_auf(k: Variant, a: Dictionary, wert: int) -> void:
	var z: Dictionary = a["zustaende"]
	if a["weg"] or a["seite"] != "feind" or int(z.get("gehemmt", 0)) > 0:
		return
	if wert <= 0:
		if Regeln.hat(a, "standhaft"):
			return
		z["betaeubt"] = 1
		k.e.append({"art": "zustand", "auf": a["uid"], "zustand": "betaeubt", "wert": 1})
	else:
		a["zaehler"] = int(a["zaehler"]) + (1 if Regeln.hat(a, "standhaft") else wert)
		k.e.append({"art": "zaehler", "uid": a["uid"], "zaehler": a["zaehler"]})
	z["gehemmt"] = 1
	k.e.append({"art": "zustand", "auf": a["uid"], "zustand": "gehemmt", "wert": 1})


static func mische(k: Variant, liste: Array) -> void:
	for i: int in range(liste.size() - 1, 0, -1):
		var j: int = k.rng.randi_range(0, i)
		var t: Variant = liste[i]
		liste[i] = liste[j]
		liste[j] = t


static func ziehen(k: Variant, anzahl: int) -> void:
	var gezogen: Array = []
	for i: int in anzahl:
		if k.hand.size() >= k.hand_max:
			break
		if k.stapel.is_empty():
			if k.ablage.is_empty():
				break
			_melde_ziehen(k, gezogen)
			gezogen = []
			k.stapel = k.ablage
			k.ablage = []
			mische(k, k.stapel)
			k.e.append({"art": "mischen", "stapel": k.stapel.size()})
		var karte: Dictionary = k.stapel.pop_back()
		k.hand.append(karte)
		gezogen.append(karte)
	_melde_ziehen(k, gezogen)


static func _melde_ziehen(k: Variant, gezogen: Array) -> void:
	if gezogen.is_empty():
		return
	var karten: Array = []
	for karte: Dictionary in gezogen:
		karten.append(Inhalt.ansicht_von(karte))
	k.e.append({"art": "ziehen", "karten": karten, "stapel": k.stapel.size(), "ablage": k.ablage.size()})
