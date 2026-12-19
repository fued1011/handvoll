extends RefCounted
## Schichtwechsel: Ausdauer, Abtreten, Erbe für den Nachfolger. `k` ist der Kampf.
## Wer abtritt, ist nicht gefallen: keine Wunde, die Karte geht auf die Ablage (oder die Hand).

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Stapel := preload("res://core/kampf_stapel.gd")


## Ein Mensch tritt ab. grund: "ausdauer", "abgeloest", "befehl".
static func abtritt(k: Variant, m: Dictionary, grund: String) -> void:
	abtritt_gruppe(k, [m], grund)


## Mehrere treten zugleich ab (Rundenende, Feierabend). Jeder Abtritt zählt für alle, die vorher
## standen, auch für die Mitgehenden: Die Bahnreihenfolge spielt keine Rolle.
static func abtritt_gruppe(k: Variant, leute: Array, grund: String) -> void:
	var gehen: Array = leute.filter(func(m: Dictionary) -> bool: return not m["weg"] and m["seite"] == "eigen")
	if gehen.is_empty():
		return
	var zeugen: Array = Regeln.menschen(k)
	for m: Dictionary in gehen:
		var bahn: int = int(m["bahn"])
		m["weg"] = true
		k.bahnen[bahn]["mensch"] = null
		k.ablage.append(m["karte"])
		k.e.append({"art": "abtritt", "uid": m["uid"], "bahn": bahn, "grund": grund, "karte": Inhalt.ansicht_von(m["karte"])})
		k.abtritte += 1
	for m: Dictionary in gehen:
		k.ausloesen(m, "abtritt")
	for m: Dictionary in gehen:
		for o: Dictionary in zeugen:
			if o != m:
				k.ausloesen(o, "freund_abtritt", m)
		if k.bonus_wert("abtritt_ziehen") > 0 and k.abtritte_runde == 0 and k.ausgang_ == "":
			k.e.append({"art": "haus", "id": "kate"})
			Stapel.ziehen(k, k.bonus_wert("abtritt_ziehen"))
		k.abtritte_runde += 1


## Rückzug: zurück auf die Hand, ohne Abtritts-Wirkung. Die Karte ist bis zur nächsten Runde erschöpft.
static func zurueck(k: Variant, m: Dictionary) -> void:
	if m["weg"] or m["seite"] != "eigen":
		return
	var bahn: int = int(m["bahn"])
	m["weg"] = true
	k.bahnen[bahn]["mensch"] = null
	k.hand.append(m["karte"])
	if not k.angetreten.has(int(m["uid"])):
		k.angetreten.append(int(m["uid"]))
	k.e.append({"art": "zurueck", "uid": m["uid"], "bahn": bahn, "karte": Inhalt.ansicht_von(m["karte"])})


## Rundenende: Ausdauer sinkt, wer bei 0 ist, tritt ab (alle zugleich).
static func rundenende(k: Variant) -> void:
	var gehen: Array = []
	for m: Dictionary in Regeln.menschen(k):
		m["ausdauer"] = int(m["ausdauer"]) - 1
		k.e.append({"art": "ausdauer", "uid": m["uid"], "ausdauer": m["ausdauer"]})
		if int(m["ausdauer"]) <= 0:
			gehen.append(m)
	if k.ausgang_ == "":
		abtritt_gruppe(k, gehen, "ausdauer")


## Ausdauer, mit der diese Karte jetzt antreten würde (Häuser und Stufen eingerechnet).
static func geltende_ausdauer(k: Variant, w: Dictionary) -> int:
	var grund: int = int(w.get("ausdauer", Inhalt.zahl_int("ausdauer_standard")))
	var mehr: int = (k.bonus_wert("raufbolde_ausdauer") if w.get("familie", "") == "raufbolde" else 0) - k.bonus_wert("ausdauer_minus")
	return maxi(1, grund + mehr)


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
