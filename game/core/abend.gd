extends RefCounted
# Der Abend: Feuer, Folgen des Tisches, Wunden, Mahlzeit, Ablage. Ändert den Lauf und liefert, was geschah.
# Reihenfolge wie im Rechenmodell (sim.c, evening).

# Welche Entscheidungen der Abend vom Spieler braucht, bevor er abgerechnet wird: Liste von Kennungen.
static func fragen(lauf: RefCounted, d: RefCounted) -> Array:
	var r: Array = []
	for regel in d.daten.get("abend", []):
		if regel.has("wahl") and _gilt(regel, d, d.hat):
			r.append(regel.wahl)
	return r

static func _gilt(regel: Dictionary, d: RefCounted, hat: Dictionary) -> bool:
	var w: String = regel.get("wenn", "")
	if w != "":
		var z := w.substr(0, 1)
		var ok: bool = d.fertig(z) if w.ends_with("_fertig") else d.offen(z)
		if not ok:
			return false
	if regel.has("hat") and not hat.has(regel.hat):
		return false
	return true

# Wen eine frei verteilte Wunde trifft: den Entbehrlichsten. Gesunde nur, solange genug Gesunde bleiben.
static func _waehle(lauf: RefCounted, darf: Dictionary) -> int:
	var best := -1
	var bv := 1 << 30
	var hl: int = lauf.gesund()
	for p in lauf.typ.size():
		if not darf.has(p) or not lauf.lebt(p):
			continue
		var v: int = int(lauf.mensch(p).wert) * 4 + p % 4
		if lauf.wund[p] == 0:
			v += 0 if hl >= lauf.noetig() + 2 else 200
		else:
			v += 100
		if v < bv:
			bv = v
			best = p
	return best

static func _wunde(lauf: RefCounted, p: int, grund: String, was: Array) -> void:
	lauf.wund[p] += 1
	was.append({"art": "wunde", "wer": p, "grund": grund, "tot": lauf.wund[p] >= 2})

static func _heile_einen(lauf: RefCounted, durch: String, was: Array) -> bool:
	var best := -1
	var bv := -1
	for p in lauf.typ.size():
		if lauf.wund[p] == 1 and int(lauf.mensch(p).wert) > bv:
			bv = int(lauf.mensch(p).wert)
			best = p
	if best < 0:
		return false
	lauf.wund[best] = 0
	was.append({"art": "heilung", "wer": best, "durch": durch})
	return true

static func _wunden_am_ziel(lauf: RefCounted, d: RefCounted, z: String, zahl: int, schutz: Array, was: Array) -> void:
	var traf := {}
	for platz in d.helfer[z]:                      # Kuno fängt eine Wunde ab
		if zahl <= 0:
			break
		var p: int = d.hand[platz]
		if lauf.typ[p] == "U" and z == "G" and lauf.wund[p] == 0:
			zahl -= 1
			traf[p] = true
			was.append({"art": "abgefangen", "wer": p})
			break
	for platz in d.helfer[z]:                      # erst die Helfer am Ziel, in Einsatzfolge
		if zahl <= 0:
			break
		var p: int = d.hand[platz]
		if schutz.has(p) or traf.has(p) or not lauf.lebt(p):
			continue
		_wunde(lauf, p, z, was)
		traf[p] = true
		zahl -= 1
	while zahl > 0:                                # dann die übrigen Leute des Tages
		var darf := {}
		for p in d.hand:
			if not schutz.has(p) and not traf.has(p) and lauf.lebt(p):
				darf[p] = true
		if darf.is_empty():
			var einer := false
			for p in d.hand:
				if not schutz.has(p) and lauf.lebt(p):
					einer = true
			if not einer:
				return
			for p in d.hand:
				traf.erase(p)
			continue
		var p: int = _waehle(lauf, darf)
		_wunde(lauf, p, z, was)
		traf[p] = true
		zahl -= 1

# feuer_platz, scheune_platz: Handplätze oder -1. wahlen: {"saat": true|false, "haendler": "essen"|"heilung"}.
# Liefert die Ereignisse des Abends in ihrer Reihenfolge. Danach steht lauf.verloren fest.
static func abend(lauf: RefCounted, d: RefCounted, feuer_platz: int, scheune_platz: int, wahlen: Dictionary = {}) -> Array:
	var was: Array = []
	var feuer: int = d.hand[feuer_platz] if d.feuer_moeglich(feuer_platz) else -1
	var gehalten: int = -1
	if lauf.haeuser.has("scheune") and scheune_platz != feuer_platz and d.feuer_moeglich(scheune_platz):
		gehalten = d.hand[scheune_platz]
	var schutz: Array = []
	lauf.essen = d.essen
	lauf.hat = d.hat.duplicate()
	for p in [feuer, gehalten]:
		if p < 0:
			continue
		schutz.append(p)
		if lauf.wund[p] == 1:
			lauf.wund[p] = 0
			was.append({"art": "heilung", "wer": p, "durch": "feuer" if p == feuer else "scheune"})
	var w_g := 1 if d.offen("G") else 0
	var verlust := 0
	var spaeter: Array = []
	for regel in d.daten.get("abend", []):
		if not _gilt(regel, d, lauf.hat):
			continue
		if regel.has("wahl"):
			if regel.wahl == "saat":
				if wahlen.get("saat", true):
					lauf.hat["saat"] = true
					was.append({"art": "gewinn", "was": "saat"})
				else:
					lauf.essen += 3
					was.append({"art": "essen", "delta": 3, "grund": "Saat getauscht"})
			else:
				spaeter.append(regel.wahl)
			continue
		if regel.has("gib"):
			lauf.hat[regel.gib] = true
			was.append({"art": "gewinn", "was": regel.gib})
		if regel.has("haus"):
			lauf.haeuser[regel.haus] = true
			was.append({"art": "haus", "was": regel.haus})
		if regel.has("essen"):
			lauf.essen += int(regel.essen)
			was.append({"art": "essen", "delta": int(regel.essen), "grund": lauf.inhalt.dinge.get(regel.get("gib", ""), {}).get("name", "")})
		if regel.has("wunden"):
			w_g = int(regel.wunden)
		if regel.has("verlust"):
			verlust = int(regel.verlust)
	if w_g > 0:
		w_g += d.rest["G"] / 4
		_wunden_am_ziel(lauf, d, "G", w_g, schutz, was)
	if lauf.haeuser.has("brunnen") and not lauf.brunnen_leer and lauf.verwundet() > 0:
		_heile_einen(lauf, "brunnen", was)
		lauf.brunnen_leer = true
	if verlust > 0:
		var v := mini(verlust, lauf.essen)
		lauf.essen -= v
		if v > 0:
			was.append({"art": "essen", "delta": -v, "grund": "geraubt"})
	if spaeter.has("haendler"):
		lauf.hat.erase("haendler")
		var wahl: String = wahlen.get("haendler", "")
		if wahl == "":
			var reicht: bool = lauf.essen + (2 if lauf.hat.has("faehrfrau") else 0) >= lauf.portionen()
			wahl = "heilung" if lauf.verwundet() > 0 and reicht else "essen"
		if wahl == "heilung" and lauf.verwundet() > 0:
			_heile_einen(lauf, "haendler", was)
		else:
			lauf.essen += 3
			was.append({"art": "essen", "delta": 3, "grund": "Dank des Händlers"})
	if lauf.ist_mahlzeit(lauf.tag):
		var need: int = lauf.portionen()
		if lauf.hat.has("faehrfrau") and (lauf.essen < need or lauf.tag == 7):
			lauf.essen += 2
			lauf.hat.erase("faehrfrau")
			was.append({"art": "essen", "delta": 2, "grund": "Fährfrau"})
		var fehlt: int = maxi(0, need - lauf.essen)
		lauf.essen -= need - fehlt
		was.append({"art": "mahlzeit", "brauchte": need, "fehlte": fehlt})
		var traf := {}
		while fehlt > 0:
			var darf := {}
			for p in lauf.typ.size():
				if lauf.lebt(p) and not schutz.has(p) and not traf.has(p):
					darf[p] = true
			if darf.is_empty():
				var einer := false
				for p in lauf.typ.size():
					if lauf.lebt(p) and not schutz.has(p):
						einer = true
				if not einer:
					break
				traf.clear()
				continue
			var p: int = _waehle(lauf, darf)
			_wunde(lauf, p, "hunger", was)
			traf[p] = true
			fehlt -= 1
	lauf.feuer = feuer if feuer >= 0 and lauf.lebt(feuer) else -1
	lauf.gehalten = gehalten if gehalten >= 0 and lauf.lebt(gehalten) else -1
	for p in d.hand:
		if p == feuer or p == gehalten or not lauf.lebt(p):
			continue
		lauf.ablage.append(p)
	lauf.stapel = lauf.stapel.filter(func(q): return lauf.lebt(q))
	lauf.ablage = lauf.ablage.filter(func(q): return lauf.lebt(q))
	lauf.verloren = lauf.gesund() < lauf.noetig()
	return was
