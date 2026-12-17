extends RefCounted
# Ein schlichter Bot: nimmt Zug um Zug den, der die Lage am meisten bessert. Für Hängertests und den Durchlauf am Bildschirm.
# Er ist nicht die Messlatte. Die steht im Rechenmodell (docs/kapitelsim).

static func wert(d: RefCounted) -> float:
	var s: float = -40.0 * d.wunden_bei_ende() + 6.0 * d.essen + 0.5 * d.handlungen
	for z in ["G", "A", "B", "Z"]:
		if d.anfang[z] > 0:
			s -= 2.0 * d.rest[z]
			if d.fertig(z) and d.daten.ziele[z].has("lohn"):
				s += 18.0
	return s

# Der nächste Zug oder {} zum Aufhören.
static func naechster(d: RefCounted) -> Dictionary:
	var best := {}
	var bw := wert(d) + 0.01
	var zuege: Array = [{"art": "rad"}, {"art": "saat"}]
	for platz in d.hand.size():
		for z in ["G", "A", "B", "Z"]:
			zuege.append({"art": "mensch", "platz": platz, "ziel": z})
	if d.daten.get("essen_zahlt", false):
		zuege.append({"art": "zahl"})
	for zg in zuege:
		var k: RefCounted = d.kopie()
		if not k.tu(zg):
			continue
		var w: float = wert(k) + (5.9 if zg.art == "zahl" else 0.0)
		if w > bw:
			bw = w
			best = zg
	return best

# Wer ans Feuer soll: ein Verwundeter, sonst der Wertvollste, der übrig ist. ausser: ein Handplatz, der schon vergeben ist.
static func feuer(d: RefCounted, ausser: int = -1) -> int:
	var best := -1
	var bv := -1.0
	for platz in d.hand.size():
		if platz == ausser or not d.feuer_moeglich(platz):
			continue
		var p: int = d.hand[platz]
		var v: float = float(d.lauf.mensch(p).wert) + (100.0 if d.lauf.wund[p] == 1 else 0.0)
		if v > bv:
			bv = v
			best = platz
	return best
