extends SceneTree
var n := 0
var gut := 0
func ok(x: bool, was: String) -> void:
	n += 1
	gut += int(x)
	if not x:
		print("FEHLER ", was)
func giesse(g: Guss, sp: int, k: int) -> Dictionary:
	g.metall = 99
	g.quelle = Vector2i(sp, 0)
	for i in k:
		g.tropfen()
	return g.dinge[g.erstarre()[0].id]
func giesse_hier(g: Guss, k: int) -> Dictionary:
	g.metall = 99
	for i in k:
		g.tropfen()
	return g.dinge[g.erstarre()[0].id]
func leer(w: Array) -> Guss:
	var g := Guss.new()
	for z: Array in w:
		ok(g.lege(z[0], z[1], z[2], z[3]) != 0, "legen %s" % str(z))
	return g
func _init() -> void:
	ok(Guss._schluessel.is_empty() and Guss.erkenne([Vector2i(3, 3), Vector2i(4, 3)])[0] == "messer", "Liegendes Messer")
	for a: String in Guss.FORM:
		for d in 4:
			ok(Guss.erkenne(Guss.dreh(Guss.felder(Guss.FORM[a][2]), d))[0] == a, "Form %s %d" % [a, d])
	var g := leer([["mehl", 0, 6, 0], ["mehl", 6, 6, 0]])
	ok(giesse(g, 3, 4).art == "schwert", "Zwischen zwei Säcken: liegendes Schwert")
	g = leer([["mehl", 0, 6, 0], ["mehl", 5, 6, 0]])
	ok(giesse(g, 3, 4).art == "hammer", "Mitte: Hammer")
	g = leer([["mehl", 0, 6, 0], ["mehl", 5, 6, 0]])
	ok(giesse(g, 2, 4).art == "axt", "Rand: Axt")
	g = leer([["mehl", 0, 6, 0], ["mehl", 5, 6, 0], ["kohle", 3, 6, 0]])
	var t := giesse(g, 2, 5)
	ok(t.art == "hufeisen" and t.eig == ["hart"], "U um die Kohle: gehärtetes Hufeisen (%s %s)" % [t.art, str(t.eig)])
	g = leer([["mehl", 0, 6, 0], ["mehl", 0, 4, 0], ["mehl", 5, 6, 0], ["mehl", 5, 4, 0], ["stein", 3, 6, 0]])
	t = giesse(g, 2, 8)
	ok(t.art == "ring" and t.stein == "stein" and g.wert(t) == 96 and g.dinge.size() == 5, "Ring um den Stein (%s)" % t.art)
	g = leer([["holz", 0, 4, 1], ["holz", 2, 4, 1]])
	t = giesse(g, 1, 4)
	ok(t.art == "schwert" and g.dinge.values().filter(func(q: Dictionary) -> bool: return q.art == "kohle").size() == 8, "Schacht aus Holz: Schwert, Holz wird Kohle")
	ok(g.schmilz(t.id) == 4 and not g.dinge.has(t.id), "Einschmelzen")
	g = leer([["holz", 0, 6, 0], ["mehl", 4, 6, 0]])
	g.quelle = Vector2i(2, 7)
	ok(g.vorschau(9).size() == 4, "Unter dem Balken ist nur Platz für vier")
	ok(giesse_hier(g, 9).art == "schwert", "Unter einem Deckel gegossen")
	g = Guss.neu(1)
	for h in 8:
		ok(g.kunden.size() >= 3 and g.kunden.all(func(k: Dictionary) -> bool: return k.form != "" or k.eig != ""), "Leute %d" % h)
		g.naechster_halt()
	# Zufall: Es gerät nie Metall in Ladung, und Feld und Dinge stimmen überein
	for wurf in 200:
		g = Guss.neu(wurf)
		g.quelle = Vector2i(wurf % Guss.B, wurf % 7)
		g.metall = 40
		for i in wurf % 30:
			g.tropfen()
		var f := g.guss.duplicate()
		var frei := f.all(func(q: Vector2i) -> bool: return not g.feld.has(q))
		g.erstarre()
		var summe := 0
		for q: Dictionary in g.dinge.values():
			summe += q.z.size()
		ok(frei and summe == g.feld.size(), "Stimmig %d" % wurf)
	print("GUSS %s %d/%d" % ["OK" if gut == n else "FEHLER", gut, n])
	quit()
