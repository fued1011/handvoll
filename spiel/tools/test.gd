extends SceneTree
var n := 0
var f := 0
func p(ok: bool, was: String) -> void:
	n += 1
	if not ok:
		f += 1
		print("FEHLT ", was)
func fahre(l: Ladung, std: int, e := {}) -> Ladung:
	for i in std:
		l.schritt(e.get(l.stunde + 1, ""))
		var s := {}
		for id: int in l.dinge:
			for q in l.felder(l.dinge[id]):
				p(l.bei(q) == id and not s.has(q), "Feld stimmt nicht")
				s[q] = 1
		var belegt := 0
		for v in l.feld: belegt += 1 if v != 0 else 0
		p(belegt == s.size(), "Feld übrig")
	return l
func art(l: Ladung, x: int, y: int) -> String:
	var i := l.bei(Vector2i(x, y))
	return "" if i == 0 else l.dinge[i].art
func _init() -> void:
	var l := Ladung.new(6, 5)
	l.lege("ofen", 1, 2); l.lege("erz", 3, 3); l.lege("eis", 3, 2)
	fahre(l, 1); p(art(l, 3, 2) == "wasser", "Eis schmilzt")
	fahre(l, 1); p(art(l, 3, 3) == "glut", "Erz glüht")
	fahre(l, 1); p(art(l, 3, 3) == "stahl", "Stahl")
	l = Ladung.new(6, 5); l.lege("ofen", 1, 2); l.lege("erz", 3, 3); l.lege("eis", 3, 2); l.lege("pulver", 3, 4)
	fahre(l, 3); p(l.dinge.size() == 2 and l.zaehle("stahl") == 0, "Knall räumt ab")
	l = Ladung.new(5, 4); l.lege("ofen", 0, 2); l.lege("holz", 2, 3); l.lege("fleisch", 2, 0)
	fahre(l, 2); p(l.zaehle("kohle") == 2 and l.zaehle("rauch") == 1, "Holz")
	fahre(l, 1); p(l.zaehle("rauchfleisch") == 1, "Räuchern")
	l = Ladung.new(6, 3); l.lege("ofen", 0, 0); l.lege("erz", 2, 0); l.lege("greifer", 3, 0, 2); l.lege("erz", 4, 0); l.lege("wasser", 4, 1); l.lege("schlamm", 4, 2)
	fahre(l, 2); p(art(l, 4, 0) == "glut" and art(l, 2, 0) == "erz", "Greifer tauscht")
	fahre(l, 2); p(art(l, 4, 0) == "glut" and art(l, 2, 0) == "stahl", "Greifer zweite Runde")
	fahre(l, 1); p(l.zaehle("stahl") == 2, "zwei Stahl aus einem Platz")
	l = Ladung.new(4, 3); l.lege("fleisch", 0, 0); l.lege("eis", 1, 0); fahre(l, 8); p(l.zaehle("fleisch") == 1, "Kälte hält frisch")
	l = Ladung.new(4, 3); l.lege("fleisch", 0, 0); fahre(l, 5); p(l.zaehle("faul") == 1, "verdirbt")
	l = Ladung.new(4, 3); l.lege("erz", 1, 1); l.lege("stahl", 2, 1); fahre(l, 1, {1: "schlagloch"}); p(art(l, 0, 1) == "erz" and art(l, 1, 1) == "stahl", "rutscht")
	l = Ladung.new(4, 3); l.lege("erz", 0, 1); l.lege("stahl", 0, 2); fahre(l, 1, {1: "raeuber"}); p(l.zaehle("stahl") == 0 and l.zaehle("erz") == 1, "Raub")
	l = Ladung.new(4, 3); l.lege("pulver", 0, 0); l.lege("eis", 2, 0); fahre(l, 1, {1: "regen"}); p(l.zaehle("schlamm") == 1, "Regen")
	l = Ladung.new(4, 3); l.lege("pilz", 1, 2); l.lege("wasser", 0, 2); fahre(l, 2); p(l.zaehle("pilz") == 2, "Pilz wächst")
	l = Ladung.new(4, 3); var a := l.lege("holz", 0, 0); var c := l.lege("erz", 3, 0)
	p(l.tausch_mit(a, 2, 0, 0) == c and l.bewege(a, 2, 0, 0) and art(l, 0, 0) == "erz", "Tausch")
	# Werkbank, Kälte, Umbauten, Sonderfracht
	l = Ladung.new(4, 3); l.lege("werkbank", 1, 1); l.lege("stahl", 0, 1); l.lege("holz", 2, 1); fahre(l, 1); p(l.zaehle("axt") == 1 and l.dinge.size() == 2 and art(l, 0, 1) == "axt", "Axt")
	l = Ladung.new(4, 3); l.lege("eiskiste", 0, 0); l.lege("kristall", 1, 0); l.lege("wasser", 0, 1); l.lege("schlamm", 0, 2); fahre(l, 2); p(art(l, 1, 0) == "froststein" and art(l, 0, 1) == "eis", "Kälte")
	l = Ladung.new(5, 3); l.umbauten = {"kupferboden": true}; l.lege("becken", 0, 2); l.lege("erz", 2, 2); fahre(l, 2); p(art(l, 2, 2) == "glut", "Kupferboden")
	l = Ladung.new(5, 3); l.umbauten = {"sprengmeister": true}; l.lege("becken", 0, 0); l.lege("pulver", 1, 0); l.lege("erz", 2, 0); fahre(l, 1); p(art(l, 2, 0) == "glut" and l.zaehle("pulver") == 0, "Sprengmeister")
	l = Ladung.new(4, 3); l.umbauten = {"gussform": true}; l.lege("glut", 0, 0); fahre(l, 2); p(l.zaehle("stahl") == 1, "Gussform")
	l = Ladung.new(5, 4); l.lege("nimmersatt", 0, 0); l.lege("asche", 2, 0); l.lege("stahl", 4, 3); fahre(l, 2); p(l.zaehle("stahl") == 1 and l.zaehle("asche") == 0, "Nimmersatt frisst Abfall"); fahre(l, 2); p(l.zaehle("stahl") == 0, "Nimmersatt bricht aus")
	l = Ladung.new(5, 3); l.lege("sturm", 4, 2); l.lege("erz", 2, 1); fahre(l, 2); p(art(l, 1, 1) == "erz", "Sturm nach hinten"); fahre(l, 2); p(art(l, 2, 1) == "erz", "Sturm nach vorn")
	l = Ladung.new(6, 3); l.lege("drachenei", 0, 0); l.lege("erz", 3, 0); fahre(l, 3); p(art(l, 3, 0) == "erz", "Ei noch klein"); fahre(l, 3); p(art(l, 3, 0) == "glut", "Ei strahlt weit")
	# Ganze Reisen: kaufen, zurückgeben, speichern, laden
	for i in 60:
		var q := Lauf.neu(i % 3, 0, i)
		p(q.ziele.size() == 2 and q.gold > 0, "Start")
		var g := q.gold
		var w: String = q.ort.angebot.keys()[0]
		for x in 12:
			var id := q.ladung.lege(w, x % 4, x / 4)
			if id != 0:
				q.kaufe(w, id); q.verkaufe(id); break
		p(q.gold == g, "Rückgabe")
		while true:
			var z := Lauf.lade(q.sichere())
			p(z.sichere() == q.sichere(), "Speichern")
			q.abfahrt()
			for std in int(q.ziel().std): q.ladung.schritt(q.ereignis(q.ziel(), std + 1, "a"))
			q.ankunft(); q.gold += 2000
			if q.zahltag():
				p(q.zahle(), "Zahlen")
				if q.letzte_region(): break
				q.umbauten[q.drei_umbauten()[0]] = true
				while not q.naechster_ausbau().is_empty(): q.baue_aus()
				q.naechste_region()
			else: p(q.ziele.size() == (1 if q.fahrt == 3 else 3), "Ziele")
		p(q.bilanz.fahrten == 12, "zwölf Fahrten")
	# Zufallsfahrten: Felder und Dinge bleiben stimmig
	var r := RandomNumberGenerator.new(); r.seed = 5
	var arten: Array = Ladung.stoffe().keys()
	for i in 200:
		l = Ladung.new(6, 5)
		for j in 40: l.lege(arten[r.randi() % arten.size()], r.randi() % 6, r.randi() % 5, r.randi() % 4)
		var k := l.kopie()
		var e := {4: ["regen", "sonne", "schlagloch", "raeuber"][i % 4]}
		fahre(l, 8, e); fahre(k, 8, e)
		p(str(l.dinge) == str(k.dinge), "Kopie fährt gleich")
	print("TESTS OK %d/%d" % [n, n] if f == 0 else "TESTS FEHLER %d von %d" % [f, n])
	quit()
