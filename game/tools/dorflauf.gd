extends "res://tools/fotolauf.gd"
## Durchlauf des Versuchs "Das Dorf ist die Maschine" mit echten Mausereignissen und Bildschirmfotos. Erfolgsmarke: FOTOS OK.

func _lauf() -> void:
	await warte(40)
	await foto("01_titel")
	await klick(mitte(main.get_node("Start")))
	await warte(20)
	pruefe(main.offen != null, "Titelknopf öffnet die Wahl nicht")
	var wahl := 0
	var tage := 0
	var bilder := {}
	while fehler <= 3:
		await warte(10)
		if main.offen != null:
			var t: String = main.offen.titel
			if t.contains("steht") or t.contains("verloren"):
				await foto("90_ergebnis")
				print("ERGEBNIS ", t)
				break
			await waehle([0, 1][mini(wahl, 1)] if wahl < 2 else 0)
			wahl += 1
			continue
		var u: Control = main.dorf_ui
		if u == null or u.gesperrt:
			continue
		await warte(50)
		var d: RefCounted = main.dorf
		if not bilder.has(d.tag) and (d.tag <= 2 or d.tag in [4, 6, 9]):
			bilder[d.tag] = true
			await foto("1%d_tag%d" % [d.tag, d.tag])
		for schritt in 12:
			if u.gesperrt or main.offen != null:
				break
			var zug := {}
			var bw := 0.0
			for p in d.hand:
				if p == u.feuer:
					continue
				for h in d.haeuser:
					var v: Dictionary = d.vorschau(p, h)
					if not v.ok:
						continue
					var s: float = 1.0 + float(v.wert)
					if h == "wachturm":
						s += 6.0 if d.wache() < d.staerke() and d.tage_bis() <= 2 else -20.0
					if h in ["taverne", "schmiede", "schule", "bauplatz"]:
						s += 3.0
					if (h == "feld" or h == "raeucherhaus") and d.essen < d.portionen() * 2:
						s += 4.0
					if s > bw:
						bw = s
						zug = {"p": p, "h": h}
			if zug.is_empty():
				break
			var vor := [d.essen, d.holz, d.wache(), d.fortschritt, d.hand.size(), d.belegt.size(), d.haeuser.size()]
			var bild := ""
			if zuege == 1:
				bild = "20_beim_ziehen"
			await zieh(mitte(u.karten[zug.p]), mitte(u.hauskarten[zug.h]), bild)
			if main.offen != null:                         # Schule fragt nach dem Beruf
				await waehle(0)
			pruefe(vor != [d.essen, d.holz, d.wache(), d.fortschritt, d.hand.size(), d.belegt.size(), d.haeuser.size()], "Zug %s kam nicht an (Tag %d)" % [zug, d.tag])
			zuege += 1
		if main.offen != null or u.gesperrt:
			continue
		var f := -1
		for p in d.hand:
			if f < 0 or d.wund[p] == 1:
				f = p
		if f >= 0:
			await zieh(mitte(u.karten[f]), mitte(u.feld_feuer))
			pruefe(u.feuer == f, "Karte liegt nicht am Feuer")
		if d.tag == 4:
			await foto("21_tag4_vor_abend")
		var tag_vor: int = d.tag
		await klick(mitte(u.ebene.get_node("Ende")))
		await warte(80)
		pruefe(d.tag != tag_vor or main.offen != null or d.verloren or d.gewonnen, "Tag beenden reagiert nicht (Tag %d)" % tag_vor)
		tage += 1
	print("KLICKTEST zuege=%d tage=%d fehler=%d" % [zuege, tage, fehler])
	if fehler == 0:
		print("FOTOS OK ", fotos)
	get_tree().quit()
