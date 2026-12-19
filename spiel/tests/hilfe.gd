extends RefCounted
## Hilfen für die Tests: Kämpfe mit festem Aufbau, ohne Zufall.

const Inhalt := preload("res://core/inhalt.gd")
const Kampf := preload("res://core/kampf.gd")
const Regeln := preload("res://core/kampf_regeln.gd")
const Lauf := preload("res://core/lauf.gd")


## Kampf mit allen Karten auf der Hand (uid = Platz + 1), viel Kraft, Angreifern nach Wunsch.
## Einträge der Karten: "id", "id+" (aufgewertet), "id!" (verwundet).
static func kampf(karten: Array, feinde: Array = [null, null, null], wartende: Array = [], bonus: Dictionary = {}, kraft: int = 20) -> RefCounted:
	var liste: Array = []
	for i: int in karten.size():
		var roh: String = karten[i]
		var k: Dictionary = Inhalt.neue_karte(i + 1, roh.trim_suffix("+").trim_suffix("!"), roh.ends_with("+"))
		k["wund"] = roh.ends_with("!")
		liste.append(k)
	var k2: RefCounted = Kampf.new()
	k2.richte_ein(liste, "rudel", 30, 30, 10, bonus, 1, 0)
	k2.begonnen = true
	k2.runde = 1
	k2.kraft = kraft
	k2.hand = k2.stapel
	k2.stapel = []
	for i: int in 3:
		if feinde[i] != null:
			var a: Dictionary = Regeln.neuer_angreifer(k2, feinde[i])
			a["bahn"] = i
			k2.bahnen[i]["angreifer"] = a
	for id: String in wartende:
		k2.wartende.append(Regeln.neuer_angreifer(k2, id))
	Regeln.schutz_neu(k2)
	k2.e = []
	return k2


static func arten(ev: Array) -> Array:
	return ev.map(func(x: Dictionary) -> String: return x["art"])


static func hat(ev: Array, art: String) -> bool:
	return arten(ev).has(art)


static func finde(ev: Array, art: String) -> Dictionary:
	for x: Dictionary in ev:
		if x["art"] == art:
			return x
	return {}


static func mensch(k: RefCounted, bahn: int) -> Variant:
	return k.bahnen[bahn]["mensch"]


static func feind(k: RefCounted, bahn: int) -> Variant:
	return k.bahnen[bahn]["angreifer"]


## Spielt die Karte mit dieser uid auf Bahn (Mensch) oder auf das erste gültige Ziel.
static func setze(k: RefCounted, uid: int, bahn: int) -> Array:
	return k.spiele(uid, {"art": "bahn", "bahn": bahn})


static func erstes(k: RefCounted, uid: int) -> Array:
	var z: Array = k.gueltige_ziele(uid)
	return k.spiele(uid, z[0] if not z.is_empty() else {})


static func auf(k: RefCounted, uid: int, bahn: int) -> Array:
	for z: Dictionary in k.gueltige_ziele(uid):
		if int(z.get("bahn", -1)) == bahn:
			return k.spiele(uid, z)
	return [{"art": "ungueltig", "grund": "ziel"}]


static func lauf(startwert: int = 1, anfuehrer: int = 0) -> RefCounted:
	var l: RefCounted = Lauf.new()
	l.beginne(startwert)
	l.waehle_anfuehrer(anfuehrer)
	return l


## Gewinnt den laufenden Kampf des Laufs ohne Gegenwehr.
static func gewinne(l: RefCounted) -> Dictionary:
	l.kampf.beginne()
	for b: Dictionary in l.kampf.bahnen:
		b["angreifer"] = null
	l.kampf.wartende = []
	l.kampf.runde_beenden()
	return l.kampf_abschliessen()


## Wert der i-ten Wirkung eines Befehls (aus den Daten, damit Tests nicht an Zahlen hängen).
static func w(id: String, i: int = 0, plus: bool = false) -> int:
	return int(Inhalt.werte(id, plus)["wirkungen"][i]["wert"])


## Wert der i-ten Fähigkeit eines Menschen.
static func f(id: String, i: int = 0) -> int:
	return int(Inhalt.karte(id)["faehigkeiten"][i]["wert"])


static func grund(id: String, feld: String) -> int:
	return int(Inhalt.karte(id)[feld])


## Macht die Angreifer in den Bahnen zu zähen Übungspuppen mit 100 Leben.
static func puppen(k: RefCounted) -> void:
	for b: Dictionary in k.bahnen:
		if b["angreifer"] != null:
			b["angreifer"]["leben"] = 100
			b["angreifer"]["leben_max"] = 100


## Wert des i-ten Mustereintrags eines Angreifers.
static func a(id: String, i: int = 0) -> int:
	return int(Inhalt.angreifer(id)["muster"][i]["wert"])


## Der Mensch in dieser Bahn bleibt für den Test beliebig lange stehen.
static func steh(k: RefCounted, bahn: int) -> Dictionary:
	var m: Dictionary = k.bahnen[bahn]["mensch"]
	m["ausdauer"] = 99
	return m


## Setzt und lässt stehen.
static func stelle(k: RefCounted, uid: int, bahn: int) -> Dictionary:
	setze(k, uid, bahn)
	return steh(k, bahn)
