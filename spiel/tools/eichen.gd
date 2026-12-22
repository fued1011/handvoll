extends SceneTree
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var runden := int(a[0]) if a.size() > 0 else 6000
	var fahrten: Array = JSON.parse_string(FileAccess.get_file_as_string(a[1] if a.size() > 1 else "res://daten/fahrten.json"))
	for f: Dictionary in fahrten:
		var r := RandomNumberGenerator.new()
		r.seed = 11
		var alle: Array = []
		for i in 6:
			alle.append(Loeser.suche(f, r, runden))
		alle.sort_custom(func(p: Array, q: Array) -> bool: return p[0][0] > q[0][0])
		print("%s: %s" % [f.name, " | ".join(alle.map(func(x: Array) -> String: return "%s %s" % [x[0][1], "ok" if x[0][2] else "FEHLT"]))])
		for j in 2:
			print(Loeser.bild(alle[j][1]))
		var e: Ladung = alle[0][1].kopie()
		for i in int(f.std): e.schritt(f.ereignis.a if f.has("ereignis") and i + 1 == int(f.ereignis.std) else "")
		print("->\n", Loeser.bild(e))
	quit()
