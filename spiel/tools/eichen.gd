extends SceneTree
## Raten eichen. Aufruf: -s tools/eichen.gd -- <startwert> <reisen> [takt]
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var takt := float(a[2]) if a.size() > 2 else 1.6
	for n in int(a[1]):
		var l := Laden.neu(int(a[0]) + n)
		var b := Bot.new(l, takt)
		var zeile := ""
		b.plane()
		while true:
			while l.phase == "ort":
				l.schritt(0.1)
				b.schritt(0.1)
				if l.uhr <= 0.0 or (b.offen().is_empty() and l.uhr < l.dauer * 0.35):
					if l.halt >= Laden.HALTE:
						break
					l.fahr_los()
			if l.phase == "ort":
				zeile += " | %d/%d" % [l.gold, l.schuld()]
				l.gold = maxi(l.gold, l.schuld())
				l.zahle()
				if l.letzte_region():
					break
				l.naechste_region()
				for x: String in l.drei_stuecke():
					var p := l.raster.platz_fuer(x)
					if not p.is_empty():
						l.raster.lege(x, p[0], p[1], 0)
						break
				b.kaufe_geraet()
				b.plane()
				l.uhr = 50.0
			while l.phase == "fahrt":
				l.schritt(0.1)
				b.schritt(0.1)
			b.waehle_tier()
			if l.halt < Laden.HALTE:
				b.kaufe_geraet()
				b.plane()
		print("reise %d%s [%s] bedient %d verpasst %d griffe %d gewartet %d" % [int(a[0]) + n, zeile, " ".join(l.raster.tiere().map(func(t: Dictionary) -> String: return "%s%d" % [t.art, t.get("stufe", 1)])), l.bilanz.bedient, l.bilanz.verpasst, b.griffe, b.gewartet])
	quit()
