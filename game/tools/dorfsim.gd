extends SceneTree
# Hängertest und grobe Zahlen für den Versuch "Das Dorf ist die Maschine". Erfolgsmarke: DORF OK
const Inhalt = preload("res://core/inhalt.gd")
const Dorf = preload("res://core/dorf.gd")

func spiele(d: RefCounted, art: int) -> void:
	for schritt in 30:
		var best := {}
		var bw := 0.0
		for p in d.hand:
			for h in d.haeuser:
				var v: Dictionary = d.vorschau(p, h)
				if not v.ok:
					continue
				var s: float = 1.0 + float(v.wert) + d.rng.randf() * (12.0 if art == 0 else 0.5)
				if art > 0:
					if h == "wachturm":
						s += 6.0 if d.wache() < d.staerke() and d.tage_bis() <= (1 if art == 1 else 2) else -20.0
					if h == "feld" or h == "raeucherhaus":
						s += 4.0 if d.essen < d.portionen() * 2 else -1.0
					if h == "taverne" or h == "schmiede":
						s += 3.0
					if h == "bauplatz":
						s += 2.0
					if h == "schule":
						s += 2.0
				if s > bw:
					bw = s
					best = {"p": p, "h": h}
		if best.is_empty():
			return
		var wahl := ""
		if best.h == "schule":
			wahl = d.schule_angebot()[0]
		d.setze(best.p, best.h, wahl)

func _init() -> void:
	var inh := Inhalt.lade("menschen")
	var dd := Inhalt.lade("dorf")
	for art in 3:
		var sieg := 0
		var tage := 0.0
		var hs := 0.0
		var w1 := 0
		for i in 300:
			var d = Dorf.neu(inh, dd, ["H", "O", "F"][i % 3], ["I", "U", "S"][(i / 3) % 3], i + 1)
			var sicher := 0
			while not d.verloren and not d.gewonnen and sicher < 40:
				sicher += 1
				d.morgen()
				if d.projekt == "" and not d.angebot.is_empty():
					d.waehle_projekt(d.angebot[i % d.angebot.size()])
				spiele(d, art)
				var f := -1
				for p in d.hand:
					if f < 0 or d.wund[p] == 1:
						f = p
				var kam: bool = d.ueberfall_heute()
				d.abend(f)
				if kam and not d.verloren and not d.gewonnen:
					d.nimm(d.beute_angebot()[i % 2])
				if kam and d.welle == 1 and not d.verloren:
					w1 += 1
			if sicher >= 40:
				print("FEHLER Lauf endet nicht")
			sieg += 1 if d.gewonnen else 0
			tage += d.tag
			hs += d.haeuser.size()
		print("%s: %d von 300 gewinnen, erster Überfall überstanden %d, %.1f Tage, %.1f Häuser" % [["Zufall", "Wache spät", "Wache früh"][art], sieg, w1, tage / 300.0, hs / 300.0])
	print("DORF OK")
	quit()
