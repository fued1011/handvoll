extends RefCounted
## Kartenwahl des starken Bots: nach Bauweise. Er hält sich an die Familie seines Anführers,
## nimmt Seltenes lieber, lehnt ab, was den Stapel verwässert oder das Dorf nicht ernähren kann.

const Inhalt := preload("res://core/inhalt.gd")
## Reihenfolge, in der der starke Bot Anführer nimmt (der letzte Treffer gewinnt), aus den Messungen je Familie.
const LIEBSTE_ANFUEHRER: Array[String] = ["falk", "ilse", "berta", "hedda"]
## Häuser, die er immer nimmt, wenn sie zur Wahl stehen.
const IMMER_GUTE_HAEUSER: Array[String] = ["wachturm"]


static func hauptfamilie(l: RefCounted) -> String:
	return l.hauptfamilie()


## Wie gern der Bot diese Karte (Kartenansicht) nähme. Bis 1,6 lehnt er ab.
static func wunsch(l: RefCounted, karte: Dictionary, reserve: int, preis: int = 0) -> float:
	var kopf: Dictionary = l.kopf()
	var roh: Dictionary = Inhalt.karte(karte["id"])
	var w: float = 2.0 + (2.0 if ["selten", "anfuehrer"].has(karte["seltenheit"]) else 0.0) + (0.7 if karte["aufgewertet"] else 0.0)
	var haupt: String = hauptfamilie(l)
	var fam: String = karte.get("familie", "")
	var passt: Array = roh.get("passt", [])
	if fam != "" and fam == haupt:
		w += 2.5
	elif fam != "":
		w -= 1.0
	if passt.has(haupt):
		w += 2.0
	elif not passt.is_empty():
		w -= 1.5
	if karte["art"] == "mensch":
		w -= maxf(0.0, int(kopf["menschen"]) - 10) * 1.5
		if int(kopf["essen"]) - preis < reserve + int(roh.get("portionen", 1)):
			w -= 4.0
	else:
		w -= maxf(0.0, int(kopf["befehle"]) - 6) * 1.2
	return w


static func beste(l: RefCounted, karten: Array, reserve: int, preise: Array = []) -> int:
	var best: int = -1
	var wert: float = 1.6
	for i: int in karten.size():
		var preis: int = int(preise[i]) if i < preise.size() else 0
		if preis > int(l.essen) - reserve:
			continue
		var w: float = wunsch(l, karten[i], reserve, preis)
		if w > wert:
			wert = w
			best = i
	return best
