extends SceneTree
## Rechnet Zusatzfahrten vor: Ladung würfeln, gute Packung suchen, daraus Auftrag und Medaillen ableiten.
## Aufruf: -s tools/erzeugen.gd -- <startwert> <anzahl> <runden> <datei> [fertige fahrten.json nur nachmessen]
const KUNDEN := ["oswin", "lene", "kuno", "ilse", "rik", "ottilie", "falk", "yrsa", "mila", "bolko", "gret", "tam"]
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var r := RandomNumberGenerator.new()
	r.seed = int(a[0])
	var aus: Array = []
	var fest: Array = JSON.parse_string(FileAccess.get_file_as_string(a[4])) if a.size() > 4 else []
	for n in (fest.size() if not fest.is_empty() else int(a[1])):
		var f: Dictionary = fest[n] if not fest.is_empty() else wuerfeln(r, n)
		var best: Array = []
		for i in 4:
			var s := Loeser.suche(f, r, int(a[2]))
			if best.is_empty() or s[0][0] > best[0][0]:
				best = s
		var w: int = best[0][1].min()
		if f.auftrag.is_empty():
			var enden: Array = []
			for fall: String in ["a", "b"]:
				var k: Ladung = best[1].kopie()
				for i in int(f.std): k.schritt(f.ereignis[fall] if f.has("ereignis") and i + 1 == int(f.ereignis.std) else "")
				enden.append(k)
			for art: String in ["stahl", "rauchfleisch", "trockenpilz", "braten"]:
				var z: int = mini(enden[0].zaehle(art), enden[1].zaehle(art))
				if z >= 1 and f.auftrag.size() < 2:
					f.auftrag[art] = maxi(1, int(ceil(z * 0.6)))
		if f.auftrag.is_empty() or (fest.size() > 0 and not best[0][2]):
			print("UNBRAUCHBAR ", f.name)
			continue
		f["medaillen"] = [int(w * 0.6), int(w * 0.78), int(w * 0.93)]
		f["best"] = w
		aus.append(f)
		print(f.name, " ", f.b, "x", f.h, " best ", best[0][1], " ", f.auftrag)
		print(Loeser.bild(best[1]))
		FileAccess.open(a[3], FileAccess.WRITE).store_string(JSON.stringify(aus, " "))
	print("FERTIG ", aus.size())
	quit()
func wuerfeln(r: RandomNumberGenerator, n: int) -> Dictionary:
	var masse: Array = [[5, 4], [6, 4], [4, 5], [7, 3], [6, 5], [5, 5]]
	var m: Array = masse[r.randi() % masse.size()]
	var platz: int = m[0] * m[1]
	var rampe := {}
	if r.randf() < 0.5: rampe["ofen"] = 1
	else: rampe["becken"] = 1 + int(platz >= 24)
	rampe["greifer"] = r.randi_range(1, 3)
	var themen: Array = [{"erz": 7, "eis": 4}, {"holz": 3, "fleisch": 4}, {"pilz": 4, "eis": 4}, {"pulver": 2}, {"erz": 4, "eis": 3}, {"fleisch": 2, "holz": 2}]
	for i in 3:
		var t: Dictionary = themen[r.randi() % (2 if i == 0 else themen.size())]
		for art: String in t:
			rampe[art] = mini(9, int(rampe.get(art, 0)) + t[art])
	var e: Array = ["regen", "sonne", "schlagloch", "raeuber"]
	var x := r.randi() % 4
	var y := (x + 1 + r.randi() % 3) % 4
	return {"name": ["Mühle", "Hafen", "Kloster", "Markt", "Zollhaus", "Burg", "Gerberei", "Leuchtturm"][n % 8], "kunde": KUNDEN[r.randi() % KUNDEN.size()], "b": m[0], "h": m[1], "std": 8, "gegend": ["wiese", "wald", "pass", "wueste"][r.randi() % 4], "rampe": rampe, "auftrag": {}, "ereignis": {"std": r.randi_range(3, 6), "a": e[x], "b": e[y]}}
