extends "res://tools/fotolauf.gd"
## Durchlauf des Versuchs "Begegnung in Runden" mit echten Mausereignissen und Bildschirmfotos. Erfolgsmarke: FOTOS OK.

func _lauf() -> void:
	await warte(40)
	await foto("01_titel")
	await klick(mitte(main.get_node("Start")))
	await warte(20)
	pruefe(main.offen != null, "Titelknopf öffnet die Wahl nicht")
	var wahl := 0
	var runden := 0
	var bilder := {}
	while fehler <= 3:
		await warte(10)
		if main.offen != null:
			var t: String = main.offen.titel
			if t == "Geschafft" or t.contains("verloren"):
				await foto("90_ergebnis")
				print("ERGEBNIS ", t)
				break
			await waehle([0, 1, 0, 0, 0][mini(wahl, 4)])
			wahl += 1
			continue
		var k: Control = main.kampf
		if k == null or k.gesperrt:
			continue
		await warte(60)
		var b: RefCounted = main.beg
		var marke := "%d_%d" % [b.nr, b.runde]
		if b.runde <= 2 and not bilder.has(marke):
			bilder[marke] = true
			await foto("1%d_begegnung%d_runde%d" % [b.nr * 2 + b.runde, b.nr + 1, b.runde])
		# Züge: erst eine Arbeit in Runde 1, dann Wache, wenn sie eine Wunde spart, sonst Angriff
		for schritt in 8:
			if k.gesperrt or b.vorbei:
				break
			var zug := {}
			for p in b.hand:
				if p == k.feuer:
					continue
				var wo: Array = []
				if b.runde == 1 and b.arbeit(p) > b.kampf(p):
					for z in b.ziele:
						wo.append(z.daten.id)
				var vw: Dictionary = b.vorschau(p, "wache")
				if vw.ok and maxi(0, b.durch() - int(vw.wert)) / 3 < b.wunden_drohen():
					wo.append("wache")
				wo.append("angriff")
				for w in wo:
					if zug.is_empty() and b.vorschau(p, w).ok:
						zug = {"p": p, "w": w}
			if zug.is_empty():
				break
			var vor := [b.staerke, b.block, b.handlungen, b.essen, b.hand.size()]
			var ziel: Vector2 = mitte(k.gegner) if zug.w == "angriff" else (mitte(k.bahn) if zug.w == "wache" else mitte(k.zielkarten[zug.w]))
			var name_ := ""
			if zug.w == "wache" and not bilder.has("wache"):
				bilder["wache"] = true
				name_ = "20_beim_davorstellen"
			await zieh(mitte(k.karten[zug.p]), ziel, name_)
			pruefe(vor != [b.staerke, b.block, b.handlungen, b.essen, b.hand.size()], "Zug %s kam nicht an" % zug)
			zuege += 1
			if zuege == 3:
				await foto("15_nach_drei_zuegen")
		if b.vorbei or k.gesperrt:
			continue
		var f := -1
		for p in b.hand:
			if f < 0 or b.wund[p] == 1:
				f = p
		if f >= 0:
			await zieh(mitte(k.karten[f]), mitte(k.feld_feuer))
			pruefe(k.feuer == f, "Karte liegt nicht am Feuer")
		if runden == 1:
			await foto("16_vor_rundenende")
		var runde_vor: int = b.runde
		var nr_vor: int = b.nr
		await klick(mitte(k.ebene.get_node("Ende")))
		await warte(90)
		pruefe(b.runde != runde_vor or b.nr != nr_vor or b.verloren or main.offen != null, "Runde beenden reagiert nicht")
		runden += 1
	print("KLICKTEST zuege=%d runden=%d fehler=%d" % [zuege, runden, fehler])
	if fehler == 0:
		print("FOTOS OK ", fotos)
	get_tree().quit()
