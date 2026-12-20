extends RefCounted
## Das Vokabular der Wirkungen. Karten, Fähigkeiten und Befehle sind Daten:
## {"wenn": Auslöser, "tu": Wirkung, "ziel": Ziel, "wert": Zahl}.
##
## Auslöser (Menschen): antritt, abtritt, jede_runde (Rundenende vor den Schlägen), rundenbeginn,
##   schlag, toetet, getroffen, fall, freund_faellt, freund_antritt, freund_abtritt, befehl_gespielt, sieg.
## Wirkungen: schaden, opfer, schlag, schild, heilen, staerken, ziehen, kraft, kraft_naechste,
##   tauschen, zurueck, abtreten, ausdauer, essen, verzoegern, betaeuben, zustand, dornen, dorf_heilen.
## Ziele: selbst, ziel, gegenueber, nachbarn, alle_eigenen, andere_eigene, alle_angreifer,
##   schwaechster, verletzter, nachfolger (wer als Nächster in dieser Bahn antritt), keins.
## Wert: Zahl oder "angriff" (Angriff der Quelle), "gefallene", "eigene", "fehlt" (fehlendes Leben),
##   "schild", "abtritte" (Abtritte in diesem Kampf), "markierte", "familie:<id>" (Stehende der Familie),
##   "andere:<id>" (Stehende der Familie außer der Quelle). "mal": n vervielfacht den Wert.
## "nur_familie": id an einer Fähigkeit: zählt nur, wenn der andere Mensch zu dieser Familie gehört.

const Inhalt := preload("res://core/inhalt.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Schicht := preload("res://core/kampf_schicht.gd")
const Stapel := preload("res://core/kampf_stapel.gd")
const WORT: Dictionary = {"freund_faellt": "rache", "freund_antritt": "gesellig", "freund_abtritt": "gesellig", "befehl_gespielt": "befehlston"}


## anlass: der andere Mensch, um den es geht (bei freund_antritt, freund_abtritt, freund_faellt).
## Jede Fähigkeit löst je Runde höchstens zahlen.ausloesen_max-mal aus (gegen Schleifen).
static func ausloesen(k: Variant, u: Dictionary, wenn: String, anlass: Dictionary = {}) -> void:
	if k.ausgang_ == "niederlage":
		return
	if u["weg"] and not ["fall", "abtritt", "freund_abtritt"].has(wenn):
		return
	var faeh: Array = u["faehigkeiten"]
	for i: int in faeh.size():
		var f: Dictionary = faeh[i]
		if f["wenn"] != wenn:
			continue
		if f.has("nur_familie") and anlass.get("familie", "") != f["nur_familie"]:
			continue
		var marke: String = "%s:%d" % [u["id"], i]   # je Kartenart: zwei gleiche Menschen teilen sich den Deckel
		if int(k.ausgeloest.get(marke, 0)) >= Inhalt.zahl_int("ausloesen_max"):
			continue
		k.ausgeloest[marke] = int(k.ausgeloest.get(marke, 0)) + 1
		k.e.append({"art": "faehigkeit", "uid": u["uid"], "schlagwort": WORT.get(wenn, wenn)})
		wirke(k, f, u, {})


static func wirke(k: Variant, w: Dictionary, quelle: Dictionary, ziel: Dictionary) -> void:
	if str(w.get("ziel", "keins")) == "nachfolger":
		Schicht.vererbe(k, int(quelle["bahn"]), w)
		return
	var ziele: Array = _ziele(k, str(w.get("ziel", "keins")), quelle, ziel)
	var wert: int = _wert(k, w.get("wert", 0), quelle) * int(w.get("mal", 1))
	var befehl: bool = quelle.is_empty()
	match str(w["tu"]):
		"schaden":
			for t: Dictionary in ziele:
				Regeln.schaden(k, t, wert, "befehl" if befehl else "faehigkeit")
		"opfer":
			for t: Dictionary in ziele:
				Regeln.schaden(k, t, wert, "opfer")
		"schlag":
			for t: Dictionary in ziele:
				Regeln.schlag_mensch(k, t)
		"schild":
			for t: Dictionary in ziele:
				if not t["weg"]:
					t["schild"] = int(t["schild"]) + wert
					k.e.append({"art": "schild", "auf": t["uid"], "wert": wert, "schild": t["schild"]})
		"heilen":
			for t: Dictionary in ziele:
				var h: int = mini(wert, int(t["leben_max"]) - int(t["leben"]))
				if h > 0 and not t["weg"]:
					t["leben"] = int(t["leben"]) + h
					k.e.append({"art": "heilung", "auf": t["uid"], "wert": h, "leben": t["leben"]})
		"staerken":
			for t: Dictionary in ziele:
				if not t["weg"]:
					Regeln.staerken(k, t, wert, int(w.get("leben", 0)))
		"ziehen":
			Stapel.ziehen(k, wert)
		"kraft":
			k.kraft += wert
			k.e.append({"art": "kraft", "kraft": k.kraft, "kraft_max": k.kraft_max})
		"kraft_naechste":
			k.kraft_naechste += wert
			k.e.append({"art": "kraft_naechste", "wert": wert, "kraft_naechste": k.kraft_naechste})
		"tauschen":
			_tausche(k, int(ziel["bahn"]), int(ziel["nach"]))
		"zurueck":
			for t: Dictionary in ziele:
				Schicht.zurueck(k, t)
		"abtreten":
			Schicht.abtritt_gruppe(k, ziele, "befehl")
		"ausdauer":
			for t: Dictionary in ziele:
				Schicht.ausdauer_plus(k, t, wert)
		"essen":
			k.essen = maxi(0, k.essen + wert)
			k.e.append({"art": "essen", "wert": wert, "essen": k.essen, "grund": "befehl" if befehl else "faehigkeit"})
		"verzoegern":
			for t: Dictionary in ziele:
				Stapel.halte_auf(k, t, wert)
		"betaeuben":
			for t: Dictionary in ziele:
				Stapel.halte_auf(k, t, 0)
		"zustand":
			for t: Dictionary in ziele:
				if not t["weg"]:
					Stapel.zustand_plus(k, t, str(w["zustand"]), wert)
		"dornen":
			for t: Dictionary in ziele:
				if not t["weg"]:
					t["dornen"] = int(t["dornen"]) + wert
					if not (t["schlagworte"] as Array).has("dornen"):
						t["schlagworte"].append("dornen")
					k.e.append({"art": "zustand", "auf": t["uid"], "zustand": "dornen", "wert": t["dornen"]})
		"dorf_heilen":
			var h2: int = mini(wert, k.dorf_leben_max - k.dorf_leben)
			if h2 > 0:
				k.dorf_leben += h2
				k.e.append({"art": "dorfheilung", "wert": h2, "dorf_leben": k.dorf_leben})
		_:
			push_error("Unbekannte Wirkung: " + str(w["tu"]))


static func _wert(k: Variant, roh: Variant, quelle: Dictionary) -> int:
	if typeof(roh) != TYPE_STRING:
		return int(roh)
	match str(roh):
		"angriff":
			return int(quelle.get("angriff", 0))
		"gefallene":
			return k.gefallen.size()
		"eigene":
			return Regeln.menschen(k).size()
		"fehlt":
			return int(quelle.get("leben_max", 0)) - int(quelle.get("leben", 0))
		"schild":
			return int(quelle.get("schild", 0))
		"abtritte":
			return k.abtritte
		"markierte":
			return Regeln.angreifer_im_feld(k).filter(func(a: Dictionary) -> bool: return int(a["zustaende"].get("markiert", 0)) > 0).size()
	if str(roh).begins_with("andere:"):
		var f2: String = str(roh).trim_prefix("andere:")
		return Regeln.menschen(k).filter(func(m: Dictionary) -> bool: return m["familie"] == f2 and m != quelle).size()
	if str(roh).begins_with("familie:"):
		var fam: String = str(roh).trim_prefix("familie:")
		return Regeln.menschen(k).filter(func(m: Dictionary) -> bool: return m["familie"] == fam).size()
	match str(roh):
		"nie":
			return 0
	push_error("Unbekannter Wert: " + str(roh))
	return 0


static func _ziele(k: Variant, art: String, quelle: Dictionary, ziel: Dictionary) -> Array:
	var aus: Array = []
	match art:
		"keins":
			pass
		"selbst":
			aus.append(quelle)
		"ziel":
			var u: Variant = Regeln.finde(k, int(ziel.get("uid", -1)))
			if u != null:
				aus.append(u)
		"gegenueber":
			var a: Variant = k.bahnen[int(quelle["bahn"])]["angreifer"]
			if a != null:
				aus.append(a)
		"nachbarn":
			for nb: int in [int(quelle["bahn"]) - 1, int(quelle["bahn"]) + 1]:
				if nb >= 0 and nb <= 2 and k.bahnen[nb]["mensch"] != null:
					aus.append(k.bahnen[nb]["mensch"])
		"alle_eigenen":
			aus = Regeln.menschen(k)
		"andere_eigene":
			for m: Dictionary in Regeln.menschen(k):
				if m != quelle:
					aus.append(m)
		"alle_angreifer":
			aus = Regeln.angreifer_im_feld(k)
		"markierte":
			aus = Regeln.angreifer_im_feld(k).filter(func(a3: Dictionary) -> bool: return int(a3["zustaende"].get("markiert", 0)) > 0)
		"schwaechster":
			var bester: Variant = null
			for a2: Dictionary in Regeln.angreifer_im_feld(k):
				if bester == null or int(a2["leben"]) < int(bester["leben"]):
					bester = a2
			if bester != null:
				aus.append(bester)
		"verletzter":
			var schlimm: Variant = null
			var fehlt: int = 0
			for m2: Dictionary in Regeln.menschen(k):
				var f: int = int(m2["leben_max"]) - int(m2["leben"])
				if f > fehlt:
					fehlt = f
					schlimm = m2
			if schlimm != null:
				aus.append(schlimm)
		_:
			push_error("Unbekanntes Ziel: " + art)
	return aus


static func _tausche(k: Variant, a: int, b: int) -> void:
	var ma: Variant = k.bahnen[a]["mensch"]
	var mb: Variant = k.bahnen[b]["mensch"]
	k.bahnen[a]["mensch"] = mb
	k.bahnen[b]["mensch"] = ma
	if ma != null:
		ma["bahn"] = b
	if mb != null:
		mb["bahn"] = a
	k.e.append({"art": "tausch", "bahn_a": a, "bahn_b": b})
