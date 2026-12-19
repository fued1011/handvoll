extends RefCounted
## Was im Lauf außerhalb des Kampfes geschehen kann, als kleines Vokabular.
## Folgen in Ereignissen (content/ereignisse.json): essen, dorf, dorf_max, mensch_zufall,
## befehl_zufall, verwunden, pflegen, aufwerten, haus_zufall, kampf.
## `l` ist der Lauf. Jede Funktion hängt an `aus`, was der Bildschirm zeigen soll.

const Inhalt := preload("res://core/inhalt.gd")


static func wende_an(l: Variant, f: Dictionary, aus: Array) -> void:
	match str(f["art"]):
		"essen":
			essen(l, int(f["wert"]), aus)
		"dorf":
			dorf(l, int(f["wert"]), aus)
		"dorf_max":
			l.dorf_leben_max += int(f["wert"])
			l.dorf_leben += int(f["wert"])
			aus.append({"art": "dorf_max", "wert": int(f["wert"]), "dorf_leben_max": l.dorf_leben_max})
		"mensch_zufall":
			for id: String in ziehe_karten(l, 1, "mensch", Inhalt.zahl("zuzug_gewicht")):
				karte_neu(l, id, aus)
		"befehl_zufall":
			for id: String in ziehe_karten(l, 1, "befehl", Inhalt.zahl("gewicht")):
				karte_neu(l, id, aus)
		"verwunden":
			verwunden(l, int(f.get("anzahl", 1)), aus)
		"pflegen":
			pflegen(l, int(f.get("anzahl", 1)), aus)
		"aufwerten":
			var wahl: Array = l.karten.filter(func(k: Dictionary) -> bool: return not k["plus"])
			for i: int in int(f.get("anzahl", 1)):
				if wahl.is_empty():
					break
				var k: Dictionary = wahl.pop_at(l.rng.randi_range(0, wahl.size() - 1))
				k["plus"] = true
				aus.append({"art": "aufgewertet", "karte": Inhalt.ansicht_von(k)})
		"haus_zufall":
			for id: String in freie_haeuser(l, 1):
				haus(l, id, aus)
		"kampf":
			l.starte_kampf(str(f["begegnung"]), 1)
		_:
			push_error("Unbekannte Folge: " + str(f["art"]))


static func essen(l: Variant, wert: int, aus: Array) -> void:
	l.essen = maxi(0, l.essen + wert)
	aus.append({"art": "essen", "wert": wert, "essen": l.essen})


static func dorf(l: Variant, wert: int, aus: Array) -> void:
	var neu: int = clampi(l.dorf_leben + wert, 0, l.dorf_leben_max)
	if neu == l.dorf_leben:
		return
	aus.append({"art": "dorf", "wert": neu - l.dorf_leben, "dorf_leben": neu})
	l.dorf_leben = neu


static func karte_neu(l: Variant, id: String, aus: Array, aufgewertet: bool = false) -> void:
	var k: Dictionary = l.neue_karte(id, aufgewertet)
	l.gewaehlt.append(id)
	aus.append({"art": "karte_neu", "karte": Inhalt.ansicht_von(k)})


static func haus(l: Variant, id: String, aus: Array) -> void:
	l.haeuser.append(id)
	aus.append({"art": "haus", "haus": Inhalt.haus(id)})


## Verwundet zufällige unverwundete Menschen. Gibt zurück, wie viele es nicht traf.
static func verwunden(l: Variant, anzahl: int, aus: Array) -> int:
	var heil: Array = l.menschen().filter(func(k: Dictionary) -> bool: return not k["wund"])
	var rest: int = anzahl
	while rest > 0 and not heil.is_empty():
		var k: Dictionary = heil.pop_at(l.rng.randi_range(0, heil.size() - 1))
		k["wund"] = true
		aus.append({"art": "verwundet", "karte": Inhalt.ansicht_von(k)})
		rest -= 1
	return rest


static func pflegen(l: Variant, anzahl: int, aus: Array) -> void:
	var rest: int = anzahl
	for k: Dictionary in l.karten:
		if rest <= 0:
			break
		if k["wund"]:
			k["wund"] = false
			aus.append({"art": "geheilt", "karte": Inhalt.ansicht_von(k)})
			rest -= 1


## Gewichtete Auswahl ohne Wiederholung. art: "mensch", "befehl" oder "" (beides).
static func ziehe_karten(l: Variant, anzahl: int, art: String, gewicht: Dictionary, ausser: Array = []) -> Array:
	var ids: Array = []
	var gew: Array = []
	for id: String in Inhalt.alle_karten():
		var k: Dictionary = Inhalt.karte(id)
		var g: int = int(gewicht.get(k.get("seltenheit", "gewoehnlich"), 0)) * familien_faktor(l, k)
		if g > 0 and (art == "" or k["art"] == art) and not ausser.has(id):
			ids.append(id)
			gew.append(g)
	var aus: Array = []
	while aus.size() < anzahl and not ids.is_empty():
		var summe: int = 0
		for g: int in gew:
			summe += g
		var wurf: int = l.rng.randi_range(1, summe)
		for i: int in ids.size():
			wurf -= int(gew[i])
			if wurf <= 0:
				aus.append(ids[i])
				ids.remove_at(i)
				gew.remove_at(i)
				break
	return aus


## Wie viel häufiger eine Karte angeboten wird: die Familie des Stapels kommt öfter, Fremdes seltener.
static func familien_faktor(l: Variant, k: Dictionary) -> int:
	var haupt: String = l.hauptfamilie()
	var da: Dictionary = l.familien_gewicht()
	var fam: String = k.get("familie", "")
	var passt: Array = k.get("passt", [])
	if fam != "":
		return 6 if fam == haupt else (3 if da.has(fam) else 1)
	if passt.is_empty():
		return 2
	if passt.has(haupt):
		return 6
	for f: String in passt:
		if da.has(f):
			return 3
	return 1


static func freie_haeuser(l: Variant, anzahl: int, ausser: Array = []) -> Array:
	var frei: Array = []
	var fremd: Array = []
	var da: Dictionary = l.familien_gewicht()
	for id: String in Inhalt.tabelle("haeuser"):
		if not l.haeuser.has(id) and not ausser.has(id):
			var passt: Array = Inhalt.tabelle("haeuser")[id].get("passt", [])
			var nuetzt: bool = passt.is_empty() or not Inhalt.tabelle("haeuser")[id].get("nur_familie", false)
			for f: String in passt:
				nuetzt = nuetzt or da.has(f)
			if nuetzt:
				frei.append(id)
			else:
				fremd.append(id)
	if frei.size() < anzahl:
		frei += fremd
	var aus: Array = []
	while aus.size() < anzahl and not frei.is_empty():
		aus.append(frei.pop_at(l.rng.randi_range(0, frei.size() - 1)))
	return aus


static func preis(l: Variant, grund: int) -> int:
	return maxi(1, grund - l.bonus_wert("preis_minus"))


static func preis_karte(l: Variant, id: String, aufschlag: int = 0) -> int:
	return preis(l, int(Inhalt.zahl("preis")[Inhalt.karte(id).get("seltenheit", "gewoehnlich")]) + aufschlag)
