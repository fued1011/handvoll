extends SceneTree
## Testspieler: spielt ganze Reisen, sucht je Fahrt nach Einkauf und Packung. Nur zum Eichen der Schulden.
## Aufruf: -s tools/reise.gd -- <startwert> <reisen> <suchschritte>
var r := RandomNumberGenerator.new()

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	r.seed = int(a[0])
	for n in int(a[1]):
		var l := Lauf.neu((int(a[0]) + n) % 3, 0, r.randi())
		var zeile := "start%d " % ((int(a[0]) + n) % 3)
		while true:
			while not l.naechster_ausbau().is_empty() and l.gold >= int(l.naechster_ausbau()[2]) * 1.7 and l.fahrt < 3:
				l.baue_aus()
			var best: Array = [-9999.0, null, 0]
			for z in l.ziele.size():
				l.wahl = z
				var e := suche(l, int(a[2]), r)
				if e[0] > best[0]:
					best = [e[0], e[1], z]
			l.wahl = best[2]
			l.ladung = best[1][0]
			l.gold -= best[1][1]
			var vor := l.gold
			l.abfahrt()
			var fall := "a" if r.randf() < 0.5 else "b"
			for i in int(l.ziel().std):
				l.ladung.schritt(l.ereignis(l.ziel(), i + 1, fall))
			l.ankunft()
			for id: int in l.ladung.dinge.keys():
				if l.ladung.dinge.has(id) and not Ladung.stoff(l.ladung.dinge[id].art).get("geraet", false):
					l.verkaufe(id)
			zeile += "%d>%d " % [vor, l.gold]
			if l.zahltag():
				zeile += "[%d/%d %dx%d] " % [l.gold, l.schuld(), l.ladung.b, l.ladung.h]
				l.gold = maxi(20, l.gold - l.schuld())
				if l.letzte_region():
					break
				l.umbauten[l.drei_umbauten()[0]] = true
				l.naechste_region()
		print(zeile, " bestes ", l.bilanz.bestes, l.bilanz.wert)
	quit()

static func suche_fuer(l: Lauf, n: int, z: RandomNumberGenerator) -> Array:
	return suche(l, n, z)[1]

static func note(l: Lauf, k: Ladung) -> float:
	var z := l.ziel()
	var s := 0.0
	var f: Array = ["a", "b"] if z.has("ereignis") else ["a"]
	for x: String in f:
		var q := k.kopie()
		for i in int(z.std):
			q.schritt(l.ereignis(z, i + 1, x))
		s += l.erloes(q, z)
	return s / f.size()

static func suche(l: Lauf, runden: int, r: RandomNumberGenerator) -> Array:
	var k := l.ladung.kopie()
	k.umbauten = l.umbauten
	for id: int in k.dinge:
		k.dinge[id]["los"] = 0
	if l.ziel().has("boss"):
		for i in 400:
			if k.lege(l.ziel().boss, r.randi() % k.b, r.randi() % k.h) != 0:
				break
			var ids: Array = k.dinge.keys()
			k.bewege(ids[r.randi() % ids.size()], r.randi() % k.b, r.randi() % k.h, 0)
	var waren: Dictionary = l.ort.angebot.duplicate()
	waren.merge(l.ort.geraete)
	var kosten := 0
	var last := 0.0                    # Geräte zählen nur zu einem Viertel
	var kauf := {}
	var gut := note(l, k)
	var best: Array = [gut, [k, 0]]
	for i in runden:
		var q := k.kopie()
		var ko := kosten
		var la := last
		var kf := kauf.duplicate()
		for zug in 1 + r.randi() % 2:
			var ids: Array = q.dinge.keys()
			var w := r.randf()
			if w < 0.42:
				var art: String = waren.keys()[r.randi() % waren.size()]
				var p := int(waren[art][1])
				if kf.get(art, 0) < int(waren[art][0]) and ko + p <= l.gold and q.lege(art, r.randi() % q.b, r.randi() % q.h, r.randi() % 4) != 0:
					kf[art] = kf.get(art, 0) + 1
					ko += p
					la += p * (0.3 if Ladung.stoff(art).get("geraet", false) else 1.0)
			elif w < 0.85 and not ids.is_empty():
				q.bewege(ids[r.randi() % ids.size()], r.randi() % q.b, r.randi() % q.h, r.randi() % 4)
			elif not ids.is_empty():
				var art: String = q.dinge[ids[r.randi() % ids.size()]].art
				if kf.get(art, 0) > 0:
					for id: int in ids:
						if q.dinge[id].art == art and id >= l.ladung.naechste_id:
							q.nimm(id)
							kf[art] -= 1
							ko -= int(waren[art][1])
							la -= int(waren[art][1]) * (0.3 if Ladung.stoff(art).get("geraet", false) else 1.0)
							break
		var n := note(l, q) - la
		if n >= gut or r.randf() < exp((n - gut) / (5.0 * (1.0 - i / float(runden)) + 0.05)):
			k = q
			gut = n
			kosten = ko
			last = la
			kauf = kf
			if n > best[0]:
				best = [n, [k.kopie(), ko]]
	return best
