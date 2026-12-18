extends SceneTree
# Hängertest und grobe Zahlen für den Versuch "Begegnung in Runden". Erfolgsmarke: KAMPF OK
const Inhalt = preload("res://core/inhalt.gd")
const Beg = preload("res://core/begegnung.gd")

func zug(b: RefCounted, art: int) -> bool:
	var best := {}
	var bw := -1.0
	for p in b.hand:
		var wo: Array = ["angriff", "wache"]
		for z in b.ziele:
			wo.append(z.daten.id)
		for w in wo:
			var v: Dictionary = b.vorschau(p, w)
			if not v.ok:
				continue
			var s: float = float(v.wert) + b.rng.randf() * (0.5 if art > 0 else 20.0)
			if art == 1 and w != "angriff":
				s -= 3.0
			if art == 2:
				if w == "wache":
					var nach: int = maxi(0, b.durch() - int(v.wert)) / 3
					s += 6.0 * (b.wunden_drohen() - nach) - 4.0
				elif w != "angriff":
					s += 1.5 if b.arbeit(p) > b.kampf(p) else -2.0
			if s > bw:
				bw = s
				best = {"p": p, "w": w}
	if best.is_empty():
		return false
	return b.spiele(best.p, best.w)

func _init() -> void:
	var inh := Inhalt.lade("menschen")
	var bg := Inhalt.lade("begegnungen")
	for art in 3:
		var sieg := 0
		var runden := 0.0
		var tote := 0.0
		var erste := 0
		for i in 300:
			var b = Beg.neu(inh, bg, ["H", "O", "F"][i % 3], ["I", "U", "S"][(i / 3) % 3], i + 1)
			while not b.verloren and b.nr < 1 or (b.nr == 1 and not b.vorbei and not b.verloren):
				if b.nr >= 0 and b.vorbei:
					erste += 1
					b.nimm(b.lohn_angebot()[i % 3])
					b.mahlzeit()
					if b.verloren:
						break
				b.naechste()
				var schritte := 0
				while not b.vorbei and not b.verloren and schritte < 400:
					schritte += 1
					if not zug(b, art):
						var f := -1
						for p in b.hand:
							if b.wund[p] == 1 or (f < 0 and art == 2):
								f = p
						b.runde_beenden(f)
						runden += 1
				if schritte >= 400:
					print("FEHLER Begegnung endet nicht")
			if b.nr == 1 and b.vorbei and not b.verloren:
				sieg += 1
			tote += b.wund.count(2)
		print("%s: %d von 300 gewinnen beide, erste geschafft %d, %.1f Runden, %.2f Tote" % [["Zufall", "nur Angriff", "mit Wachen"][art], sieg, erste, runden / 300.0, tote / 300.0])
	print("KAMPF OK")
	quit()
