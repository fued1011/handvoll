extends RefCounted
## Baut zu jeder Phase außer dem Kampf den Bildschirm und verbindet dessen Wahl mit dem Kern.

const Stil := preload("res://ui/stil.gd")
const Karte := preload("res://ui/karte.gd")
const Haustafel := preload("res://ui/haustafel.gd")
const Optionstafel := preload("res://ui/optionstafel.gd")
const Wahl := preload("res://ui/wahl.gd")
const Weg := preload("res://ui/weg.gd")
const Mahlzeit := preload("res://ui/mahlzeit.gd")
const Schmiede := preload("res://ui/schmiede.gd")
const Ereignis := preload("res://ui/ereignis.gd")
const Haendler := preload("res://ui/haendler.gd")
const Ende := preload("res://ui/ende.gd")

const RAST_FARBE := {"dorf": Stil.STAHL, "wunden": Stil.GRUEN, "vorrat": Stil.GOLD}
const RAST_HINWEIS := {"dorf": "Ausbessern|Das Dorf bekommt Leben zurück.", "wunden": "Pflegen|Verwundete werden wieder gesund.", "vorrat": "Sammeln|Essen für den Weg."}

var h: Control                         # Haupt

func _init(haupt: Control) -> void:
	h = haupt

func _karten(ansichten: Array) -> Array:
	return ansichten.map(func(k: Dictionary) -> Control: return Karte.neu(k))

func baue(p: String) -> Control:
	var l: RefCounted = h.lauf
	match p:
		"anfuehrer":
			var a: Dictionary = l.anfuehrer_ansicht()
			var w: Control = Wahl.new()
			w.setze("res://art/lagen/wache.jpg", "Wer führt das Dorf?", _karten(a.karten), 1.6)
			w.gewaehlt.connect(func(i: int) -> void: h.antworte(l.waehle_anfuehrer(i), "anfuehrer", {"wahl": a.karten[i].id}))
			return w
		"weg":
			var w: Control = Weg.new()
			w.setze(l.weg_ansicht(), l.knoten_vorschau)
			w.gewaehlt.connect(func(id: int) -> void:
				var v: Dictionary = l.knoten_vorschau(id)
				h.antworte(l.betrete(id), "weg", {"knoten": id, "ziel": v.get("art", ""), "name": v.get("name", "")}))
			return w
		"beute":
			var a: Dictionary = l.beute_ansicht()
			var w: Control = Wahl.new()
			w.setze("res://art/lagen/hof.jpg", "Beute", _karten(a.karten), 1.5, [], "Auslassen", {"zeichen": "brot", "text": "+%d" % int(a.essen)})
			w.zeige_mahlzeit(a.get("mahlzeit"))
			w.gewaehlt.connect(func(i: int) -> void: h.antworte(l.beute_waehle(i), "beute", {"wahl": a.karten[i].id if i >= 0 else "", "angebot": a.karten.map(func(k: Dictionary) -> String: return k.id)}))
			return w
		"haus":
			var a: Dictionary = l.haus_ansicht()
			var w: Control = Wahl.new()
			w.setze("res://art/lagen/schmiede.jpg", "Ein neues Haus", a.haeuser.map(func(x: Dictionary) -> Control: return Haustafel.neu(x)), 1.4)
			w.gewaehlt.connect(func(i: int) -> void: h.antworte(l.haus_waehle(i), "haus", {"wahl": a.haeuser[i].id}))
			return w
		"mahlzeit":
			var w: Control = Mahlzeit.new()
			var a: Dictionary = l.mahlzeit_ansicht()
			w.setze(a, l.stapel_ansicht().filter(func(k: Dictionary) -> bool: return k.art == "mensch"))
			w.gegessen.connect(func() -> void: h.antworte(l.mahlzeit_essen(), "mahlzeit", {"portionen": a.portionen, "fehlt": a.fehlt}))
			return w
		"zuzug":
			var a: Dictionary = l.zuzug_ansicht()
			var w: Control = Wahl.new()
			w.setze("res://art/lagen/fremder.jpg", "Zuzug", _karten(a.angebot.map(func(x: Dictionary) -> Dictionary: return x.karte)), 1.5, a.angebot, "Niemand")
			w.zeige_mahlzeit(a.get("mahlzeit"))
			w.gewaehlt.connect(func(i: int) -> void: h.antworte(l.zuzug_waehle(i), "zuzug", {"wahl": a.angebot[i].karte.id if i >= 0 else ""}))
			return w
		"schmiede":
			var w: Control = Schmiede.new()
			w.setze(l.schmiede_ansicht())
			w.gewaehlt.connect(func(uid: int) -> void: h.antworte(l.schmiede_waehle(uid), "schmiede", {"uid": uid}))
			return w
		"rast":
			var a: Dictionary = l.rast_ansicht()
			var w: Control = Wahl.new()
			var tafeln: Array = []
			var geht: Array = []
			for o: Dictionary in a.moeglich:
				var hinweis: String = RAST_HINWEIS.get(o.id, "")
				for k: Dictionary in o.get("karten", []):
					hinweis += "\n%s" % k.name
				tafeln.append(Optionstafel.neu(o, RAST_FARBE.get(o.id, Stil.GOLD), hinweis))
				geht.append({"preis": -1, "bezahlbar": o.get("moeglich", true)})
			w.setze("res://art/lagen/fischgrund.jpg", "Rast", tafeln, 1.2, geht)
			w.gewaehlt.connect(func(i: int) -> void: h.antworte(l.rast_waehle(a.moeglich[i].id), "rast", {"wahl": a.moeglich[i].id}))
			return w
		"ereignis":
			var a: Dictionary = l.ereignis_ansicht()
			var w: Control = Ereignis.new()
			w.setze(a)
			w.gewaehlt.connect(func(i: int) -> void: h.antworte(l.ereignis_waehle(i), "ereignis", {"id": a.get("id", ""), "wahl": a.antworten[i].text}))
			return w
		"haendler":
			var w: Control = Haendler.new()
			w.setze(l.haendler_ansicht(), l.stapel_ansicht)
			w.kaufe.connect(func(art: String, i: int) -> void: h.antworte(l.haendler_kaufe(art, i), "haendler", {"kauf": art, "index": i}))
			w.entferne.connect(func(uid: int) -> void: h.antworte(l.haendler_entferne(uid), "haendler", {"fort": uid}))
			w.verlasse.connect(func() -> void: h.antworte(l.haendler_verlasse(), "haendler", {"weiter": true}))
			return w
		"ende":
			var w: Control = Ende.new()
			var besucht: Array = l.weg_ansicht().knoten.filter(func(k: Dictionary) -> bool: return k.besucht)
			besucht.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.reihe) < int(b.reihe))
			w.setze(l.ende_ansicht(), besucht.map(func(k: Dictionary) -> String: return k.art))
			w.neu.connect(h.neuer_lauf)
			w.titel.connect(h.zeige_titel)
			return w
	return Control.new()
