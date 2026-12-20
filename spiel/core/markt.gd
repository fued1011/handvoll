extends RefCounted
## Ereignis und Händler. `l` ist der Lauf.

const Inhalt := preload("res://core/inhalt.gd")
const Folgen := preload("res://core/folgen.gd")


static func oeffne_ereignis(l: Variant) -> void:
	var frei: Array = []
	for id: String in Inhalt.tabelle("ereignisse"):
		if not l.ereignisse_gesehen.has(id):
			frei.append(id)
	if frei.is_empty():
		l.ereignisse_gesehen = []
		frei = Inhalt.tabelle("ereignisse").keys()
	var wahl: String = frei[l.rng.randi_range(0, frei.size() - 1)]
	l.ereignisse_gesehen.append(wahl)
	l.offen = {"id": wahl}


static func ereignis_ansicht(l: Variant) -> Dictionary:
	var id: String = l.offen["id"]
	var e: Dictionary = Inhalt.ereignis(id)
	var antworten: Array = []
	for a: Dictionary in e["antworten"]:
		var kostet: int = Folgen.preis(l, int(a["kostet"])) if a.has("kostet") else 0
		var preis: String = a.get("preis", "")
		if a.has("kostet"):
			preis = "−%d Essen" % kostet
		antworten.append({"text": a["text"], "zeichen": a.get("zeichen", ""), "preis": preis,
			"lohn": a.get("lohn", ""), "moeglich": l.essen >= kostet})
	return {"id": id, "titel": e["titel"], "text": e["text"], "bild": e["bild"], "antworten": antworten}


static func oeffne_haendler(l: Variant) -> void:
	var karten: Array = []
	var auf: int = Inhalt.zahl_int("haendler_aufschlag")
	var ids: Array = Folgen.ziehe_karten(l, 2, "mensch", Inhalt.zahl("zuzug_gewicht"))
	ids += Folgen.ziehe_karten(l, 2, "befehl", Inhalt.zahl("gewicht"))
	for id: String in ids:
		karten.append({"id": id, "preis": Folgen.preis_karte(l, id, auf), "verkauft": false})
	var haeuser: Array = []
	for id: String in Folgen.freie_haeuser(l, 2):
		haeuser.append({"id": id, "preis": Folgen.preis(l, int(Inhalt.tabelle("haeuser")[id]["preis"])), "verkauft": false})
	l.offen = {"karten": karten, "haeuser": haeuser, "entfernt": false,
		"entfernen_preis": Folgen.preis(l, Inhalt.zahl_int("entfernen_preis"))}


static func haendler_ansicht(l: Variant) -> Dictionary:
	var o: Dictionary = l.offen
	var karten: Array = []
	for x: Dictionary in o["karten"]:
		karten.append({"karte": Inhalt.karten_ansicht(x["id"]), "preis": x["preis"],
			"bezahlbar": l.essen >= int(x["preis"]), "verkauft": x["verkauft"]})
	var haeuser: Array = []
	for x: Dictionary in o["haeuser"]:
		haeuser.append({"haus": Inhalt.haus(x["id"]), "preis": x["preis"],
			"bezahlbar": l.essen >= int(x["preis"]), "verkauft": x["verkauft"]})
	return {"essen": l.essen, "karten": karten, "haeuser": haeuser, "mahlzeit": load("res://core/stationen.gd").mahlzeit_vorab(l),
		"entfernen": {"preis": o["entfernen_preis"], "bezahlbar": l.essen >= int(o["entfernen_preis"]), "verbraucht": o["entfernt"]}}


static func haendler_kaufe(l: Variant, art: String, index: int) -> Dictionary:
	if l.phase_ != "haendler":
		return l.nein("phase")
	var liste: Array = l.offen.get("karten" if art == "karte" else ("haeuser" if art == "haus" else ""), [])
	if index < 0 or index >= liste.size() or liste[index]["verkauft"]:
		return l.nein("wahl")
	var x: Dictionary = liste[index]
	if l.essen < int(x["preis"]):
		return l.nein("essen")
	var folgen: Array = []
	Folgen.essen(l, -int(x["preis"]), folgen)
	x["verkauft"] = true
	if art == "karte":
		Folgen.karte_neu(l, x["id"], folgen)
	else:
		Folgen.haus(l, x["id"], folgen)
	return l.antwort(folgen)


static func haendler_entferne(l: Variant, uid: int) -> Dictionary:
	if l.phase_ != "haendler":
		return l.nein("phase")
	var k: Variant = l.finde_karte(uid)
	if k == null or l.offen["entfernt"]:
		return l.nein("wahl")
	if l.essen < int(l.offen["entfernen_preis"]):
		return l.nein("essen")
	var folgen: Array = []
	Folgen.essen(l, -int(l.offen["entfernen_preis"]), folgen)
	l.offen["entfernt"] = true
	l.karten.erase(k)
	folgen.append({"art": "karte_weg", "karte": Inhalt.ansicht_von(k)})
	return l.antwort(folgen)
