extends RefCounted
## Kartenwahl des starken Bots: nach Bauweise. Er hält sich an die Familie seines Anführers,
## nimmt Seltenes lieber, lehnt ab, was den Stapel verwässert oder das Dorf nicht ernähren kann.

const Inhalt := preload("res://core/inhalt.gd")


## Die Familie, auf die der Stapel baut: die häufigste unter den Menschen (bei Gleichstand die des Anführers).
static func hauptfamilie(l: RefCounted) -> String:
	var zahl: Dictionary = {}
	for k: Dictionary in l.menschen():
		var karte: Dictionary = Inhalt.karte(k["id"])
		var f: String = karte.get("familie", "")
		if f != "":
			zahl[f] = int(zahl.get(f, 0)) + (2 if karte.get("seltenheit", "") == "anfuehrer" else 1)
	var beste: String = ""
	for f: String in zahl:
		if beste == "" or int(zahl[f]) > int(zahl[beste]):
			beste = f
	return beste


## Wie gern der Bot diese Karte (Kartenansicht) nähme. Bis 1,9 lehnt er ab.
static func wunsch(l: RefCounted, karte: Dictionary, reserve: int, preis: int = 0) -> float:
	var kopf: Dictionary = l.kopf()
	var roh: Dictionary = Inhalt.karte(karte["id"])
	var w: float = 2.0 + (1.5 if ["selten", "anfuehrer"].has(karte["seltenheit"]) else 0.0) + (0.5 if karte["aufgewertet"] else 0.0)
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
		w -= maxf(0.0, int(kopf["menschen"]) - 9) * 1.5
		if int(kopf["essen"]) - preis < reserve + int(roh.get("portionen", 1)):
			w -= 4.0
	else:
		w -= maxf(0.0, int(kopf["befehle"]) - 6) * 1.2
	return w


static func beste(l: RefCounted, karten: Array, reserve: int, preise: Array = []) -> int:
	var best: int = -1
	var wert: float = 1.9
	for i: int in karten.size():
		var preis: int = int(preise[i]) if i < preise.size() else 0
		if preis > int(l.essen) - reserve:
			continue
		var w: float = wunsch(l, karten[i], reserve, preis)
		if w > wert:
			wert = w
			best = i
	return best
