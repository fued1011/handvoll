extends RefCounted
## Schichtwechsel: Ausdauer, Abtreten, Erbe für den Nachfolger. `k` ist der Kampf.
## Wer abtritt, ist nicht gefallen: keine Wunde, die Karte geht auf die Ablage (oder die Hand).

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Stapel := preload("res://core/kampf_stapel.gd")


## Mensch verlässt die Bahn. grund: "ausdauer", "abgeloest", "befehl". auf_hand: Karte zurück auf die Hand.
static func abtritt(k: Variant, m: Dictionary, grund: String, auf_hand: bool = false) -> void:
	if m["weg"] or m["seite"] != "eigen":
		return
	var bahn: int = int(m["bahn"])
	m["weg"] = true
	k.bahnen[bahn]["mensch"] = null
	var karte: Dictionary = m["karte"]
	k.e.append({"art": "abtritt", "uid": m["uid"], "bahn": bahn, "grund": grund, "karte": Inhalt.ansicht_von(karte)})
	if auf_hand:
		k.hand.append(karte)
		k.e.append({"art": "zurueck", "uid": m["uid"], "bahn": bahn, "karte": Inhalt.ansicht_von(karte)})
	else:
		k.ablage.append(karte)
	k.abtritte += 1
	k.ausloesen(m, "abtritt")
	for o: Dictionary in Regeln.menschen(k):
		k.ausloesen(o, "freund_abtritt")
	if k.bonus_wert("abtritt_ziehen") > 0 and k.abtritte_runde == 0 and k.ausgang_ == "":
		k.e.append({"art": "haus", "id": "kate"})
		Stapel.ziehen(k, k.bonus_wert("abtritt_ziehen"))
	k.abtritte_runde += 1


## Rundenende: Ausdauer sinkt, wer bei 0 ist, tritt ab.
static func rundenende(k: Variant) -> void:
	var gehen: Array = []
	for m: Dictionary in Regeln.menschen(k):
		if str(Inhalt.zahl("ausdauer_modus")) == "tat" and not m.get("tat", false):
			continue
		m["tat"] = false
		m["ausdauer"] = int(m["ausdauer"]) - 1
		k.e.append({"art": "ausdauer", "uid": m["uid"], "ausdauer": m["ausdauer"]})
		if int(m["ausdauer"]) <= 0:
			gehen.append(m)
	for m: Dictionary in gehen:
		if k.ausgang_ == "":
			abtritt(k, m, "ausdauer")


static func ausdauer_plus(k: Variant, m: Dictionary, wert: int) -> void:
	if m["weg"] or m["seite"] != "eigen":
		return
	m["ausdauer"] = maxi(1, int(m["ausdauer"]) + wert)
	k.e.append({"art": "ausdauer", "uid": m["uid"], "ausdauer": m["ausdauer"]})


## Abtritts-Wirkung mit Ziel "nachfolger": wartet in der Bahn auf den Nächsten, der dort antritt.
static func vererbe(k: Variant, bahn: int, w: Dictionary) -> void:
	var erbe: Dictionary = w.duplicate(true)
	erbe["ziel"] = "selbst"
	k.bahnen[bahn]["erbe"].append(erbe)
	k.e.append({"art": "erbe", "bahn": bahn, "text": str(w.get("kurz", "")), "erbe": erbe_texte(k, bahn)})


static func erbe_texte(k: Variant, bahn: int) -> Array:
	var aus: Array = []
	for w: Dictionary in k.bahnen[bahn]["erbe"]:
		aus.append(str(w.get("kurz", "")))
	return aus


## Der Neue in der Bahn bekommt, was dort für ihn hinterlassen wurde.
static func erbe_antreten(k: Variant, m: Dictionary) -> void:
	var bahn: int = int(m["bahn"])
	var erbe: Array = k.bahnen[bahn]["erbe"]
	if erbe.is_empty():
		return
	k.bahnen[bahn]["erbe"] = []
	k.e.append({"art": "erbe", "bahn": bahn, "text": "", "erbe": []})
	for w: Dictionary in erbe:
		k.wirke(w, m, {})
