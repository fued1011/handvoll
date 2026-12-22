class_name Loeser
extends RefCounted
## Sucht gute Packungen durch Tauschen. Nur Messwerkzeug: zeigt, ob eine Fahrt schaffbar ist und wo Gold liegt.

static func auswerten(l: Ladung, f: Dictionary) -> Array:
	var faelle: Array = ["a", "b"] if f.has("ereignis") else [""]
	var punkte := 0.0
	var werte: Array = []
	var ok := true
	for fall: String in faelle:
		var k := l.kopie()
		for i in int(f.std):
			k.schritt(f.ereignis[fall] if fall != "" and i + 1 == int(f.ereignis.std) else "")
		var w := k.gesamtwert()
		var fehlt := 0
		for art: String in f.auftrag:
			fehlt += maxi(0, int(f.auftrag[art]) - k.zaehle(art))
		ok = ok and fehlt == 0
		werte.append(w)
		punkte += (w - 40.0 * fehlt) / faelle.size()
	return [punkte, werte, ok]

static func suche(f: Dictionary, r: RandomNumberGenerator, runden: int) -> Array:
	var l := Ladung.new(int(f.b), int(f.h))
	var rampe: Array = []
	for art: String in f.rampe:
		for i in int(f.rampe[art]):
			rampe.append(art)
	for q: String in ["ofen", "becken"]:
		while rampe.has(q):
			if l.lege(q, r.randi() % l.b, r.randi() % l.h) != 0:
				rampe.erase(q)
	var gut := auswerten(l, f)
	var best := [gut, l.kopie()]
	for i in runden:
		var k := l.kopie()
		var ra := rampe.duplicate()
		for z in 1 + r.randi() % 2:
			var ids: Array = k.dinge.keys()
			var was := r.randf()
			if was < 0.4 and not ra.is_empty():
				var art: String = ra[r.randi() % ra.size()]
				if k.lege(art, r.randi() % k.b, r.randi() % k.h, r.randi() % 4) != 0:
					ra.erase(art)
			elif was < 0.9 and not ids.is_empty():
				k.bewege(ids[r.randi() % ids.size()], r.randi() % k.b, r.randi() % k.h, r.randi() % 4)
			elif not ids.is_empty():
				var id: int = ids[r.randi() % ids.size()]
				if not ["ofen", "becken"].has(k.dinge[id].art):
					ra.append(k.dinge[id].art)
					k.nimm(id)
		var neu := auswerten(k, f)
		var hitze := 6.0 * (1.0 - i / float(runden)) + 0.01
		if neu[0] >= gut[0] or r.randf() < exp((neu[0] - gut[0]) / hitze):
			l = k
			rampe = ra
			gut = neu
			if gut[0] > best[0][0]:
				best = [gut, l.kopie()]
	return best

static func bild(l: Ladung) -> String:
	var kurz := {"ofen": "##", "becken": "[]", "erz": "Er", "eis": "Ei", "holz": "Ho", "fleisch": "Fl", "pilz": "Pi", "pulver": "Pu", "stahl": "ST", "wasser": "Wa", "rauch": "~~", "kohle": "Ko", "asche": "As", "rauchfleisch": "RF", "roheisen": "Ro", "glut": "Gl", "trockenpilz": "TP", "braten": "Br", "faul": "xx", "schlamm": "Sl", "brand": "Bk"}
	var s := ""
	for y in l.h:
		for x in l.b:
			var i := l.bei(Vector2i(x, y))
			s += ".. " if i == 0 else (["G>", "Gv", "G<", "G^"][l.dinge[i].d % 4] if l.dinge[i].art == "greifer" else kurz[l.dinge[i].art]) + " "
		s += "\n"
	return s
