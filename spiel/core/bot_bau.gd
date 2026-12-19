extends RefCounted
## Build-Bots: spielen im Kampf nach Faustregeln, wählen aber Anführer, Karten, Häuser
## und Aufwertungen gezielt für eine Bauweise. Zeigt, ob eine Bauweise gewinnen kann.

const Inhalt := preload("res://core/inhalt.gd")

const BAU: Dictionary = {
	"mauer": {"anfuehrer": "kuno", "menschen": 10, "befehle": 8,
		"karten": {"tam": 5, "ansgar": 5, "runa": 4, "schildwall": 4, "ottilie": 3, "jorn": 3, "ilse": 3, "netz": 3,
			"brandpfeil": 3, "verband": 2, "stolperdraht": 2, "steinwurf": 2, "deckung": 2},
		"haeuser": ["wall", "palisade", "brunnen", "wachturm", "lazarett"], "entfernt": []},
	"breit": {"anfuehrer": "hedda", "menschen": 12, "befehle": 6,
		"karten": {"mila": 5, "rik": 5, "oswin": 5, "sturmglocke": 5, "lene": 4, "gret": 3, "ilse": 3, "ansporn": 3,
			"tam": 2, "kriegsrat": 2, "pfeilhagel": 2},
		"haeuser": ["uebungsplatz", "glockenturm", "backhaus", "kornspeicher", "halle"], "entfernt": []},
	"stark": {"anfuehrer": "falk", "menschen": 7, "befehle": 12,
		"karten": {"bolko": 5, "yrsa": 5, "wenzel": 5, "ilse": 4, "steinwurf": 4, "brandpfeil": 4, "ansporn": 4,
			"zorn": 3, "kriegsrat": 3, "verband": 3, "netz": 3, "stolperdraht": 3, "atem": 2, "pfeilhagel": 3, "rueckzug": 2},
		"haeuser": ["esse", "halle", "glockenturm", "markt", "wall"], "entfernt": ["tageloehner", "knecht"]},
	"opfer": {"anfuehrer": "falk", "menschen": 10, "befehle": 8,
		"karten": {"gret": 5, "jorn": 5, "zorn": 5, "blutzoll": 4, "rik": 4, "runa": 3, "yrsa": 3, "verband": 3,
			"ottilie": 3, "ansporn": 2, "steinwurf": 2},
		"haeuser": ["kapelle", "lazarett", "esse", "uebungsplatz"], "entfernt": []},
}


static func von(art: String) -> Dictionary:
	return BAU.get(art, {})


static func namen() -> Array:
	return BAU.keys()


static func gewicht(bau: Dictionary, id: String) -> int:
	return int(bau["karten"].get(id, 0))


## Index der besten Karte aus einem Angebot von Kartenansichten, -1 wenn keine passt.
static func beste(bau: Dictionary, karten: Array, kopf: Dictionary, darf: Callable) -> int:
	var best: int = -1
	var wert: int = 0
	for i: int in karten.size():
		var k: Dictionary = karten[i]
		var g: int = gewicht(bau, k["id"])
		var voll: bool = int(kopf["menschen"]) >= int(bau["menschen"]) if k["art"] == "mensch" else int(kopf["befehle"]) >= int(bau["befehle"])
		if g > wert and not voll and darf.call(i):
			wert = g
			best = i
	return best


static func bestes_haus(bau: Dictionary, haeuser: Array) -> int:
	var best: int = -1
	var rang: int = 99
	for i: int in haeuser.size():
		var r: int = (bau["haeuser"] as Array).find(haeuser[i]["id"])
		if r >= 0 and r < rang:
			rang = r
			best = i
	return best
