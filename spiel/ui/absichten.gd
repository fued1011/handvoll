extends Control
## Pfeile auf dem Feld: wen jeder Angreifer bei Rundenende trifft (rot, alle Ziele) und wen die eigenen Leute schlagen (hell, dünn).

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Einheit := preload("res://ui/einheit.gd")

var f: Control                         # Feld
var _zeit := 0.0

func _init(feld: Control) -> void:
	f = feld
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	_zeit += delta
	queue_redraw()

func _steht(n: Control) -> bool:
	return is_instance_valid(n) and not n.wartend and n.position.distance_to(n.heim) < 2.0 and n.modulate.a > 0.9

## Alle Ziele einer Absicht: aus dem Kern (absicht.ziele), sonst aus dem, was auf dem Feld steht.
func _ziele(n: Control, ab: Dictionary) -> Array:
	if ab.has("ziele"):
		return ab.ziele
	var eigene: Array = []
	var andere: Array = []
	for m: Control in f.einheiten.values():
		if _steht(m) and not m.feind:
			eigene.append(m.uid)
		elif _steht(m) and m.uid != n.uid:
			andere.append(m.uid)
	match ab.get("art", ""):
		"flaeche":
			return eigene if not eigene.is_empty() else [0]
		"stehlen", "dorf":
			return [0]
		"trommeln", "heilen":
			return andere
		"angriff", "brand":
			return [int(ab.get("ziel", 0))] if int(ab.get("ziel", -1)) >= 0 else []
	return []

func _draw() -> void:
	var puls := 0.5 + 0.5 * sin(_zeit * 6.0)
	var halb := Einheit.MASS / 2.0
	# eigene Schläge: dünn und hell, hinter den roten Pfeilen
	for n: Control in f.einheiten.values():
		if not _steht(n) or n.feind:
			continue
		var z: Control = f.einheit(int(n.e.get("schlagziel", 0))) if int(n.e.get("schlagziel", 0)) > 0 else null
		if z != null and _steht(z):
			var von: Vector2 = n.heim + Vector2(Einheit.MASS.x + 12, halb.y - 34)
			var nach: Vector2 = z.heim + Vector2(-66, halb.y - 34 + clampf((von.y - z.heim.y - halb.y + 34) * 0.12, -20, 20))
			_pfeil(von, nach, Color(Stil.BEIN, 0.7), 3.0, 12.0, false)
	# Absichten der Angreifer, die bei diesem Rundenende handeln
	for n: Control in f.einheiten.values():
		if not _steht(n) or not n.feind:
			continue
		var ab: Dictionary = n.e.get("absicht", {})
		if int(n.e.get("zaehler", 9)) > 1 or n.e.get("zustaende", {}).has("betaeubt"):
			continue
		var art: String = ab.get("art", "")
		var rot := Color(Stil.ROT, 0.5 + 0.4 * puls)
		var von: Vector2 = n.heim + Vector2(-84, halb.y + 9)
		for u: Variant in _ziele(n, ab):
			var uid := int(u)
			var z: Control = f.einheit(uid) if uid != 0 else null
			if art in ["trommeln", "heilen"]:
				if z != null and _steht(z):
					var m: Vector2 = z.heim + Vector2(Einheit.MASS.x - 16, Einheit.MASS.y - 64)
					draw_circle(m, 25, Stil.TINTE)
					draw_circle(m, 21, Stil.GOLD_TIEF.lerp(Stil.GOLD, puls * 0.6))
					Zeichen.male(self, "trommel" if art == "trommeln" else "kreuz", m, 26, Stil.TINTE)
				continue
			if uid == 0:
				var dorf := Vector2(296, von.y)
				var gold := Color(Stil.GOLD, 0.55 + 0.4 * puls)
				_pfeil(von, dorf, gold if art == "stehlen" else rot, 6.0, 26.0, true)
				if art == "stehlen":
					draw_circle(dorf + Vector2(34, -40), 27, Stil.TINTE)
					draw_circle(dorf + Vector2(34, -40), 23, Stil.GOLD_TIEF)
					Zeichen.male(self, "stehlen", dorf + Vector2(34, -40), 28, Stil.GOLD)
			elif z != null and _steht(z):
				var nach: Vector2 = z.heim + Vector2(Einheit.MASS.x + 16, halb.y + 9 if absf(z.heim.y - n.heim.y) < 10.0 else halb.y - 6)
				_pfeil(von, nach, rot, 6.0, 26.0, true)

## Gestrichelter Pfeil; laufend = die Striche wandern zum Ziel.
func _pfeil(von: Vector2, nach: Vector2, farbe: Color, breite: float, spitze: float, laufend: bool) -> void:
	var richtung := (nach - von).normalized()
	var laenge := von.distance_to(nach) - spitze * 0.8
	var schritt := 30.0 if laufend else 18.0
	var strich := 16.0 if laufend else 10.0
	var s := (fmod(_zeit * 60.0, schritt) if laufend else 0.0) - schritt
	while s < laenge:
		var a := maxf(0.0, s)
		var b := minf(laenge, s + strich)
		if b > a:
			draw_line(von + richtung * a, von + richtung * b, farbe, breite, true)
		s += schritt
	var quer := Vector2(-richtung.y, richtung.x)
	draw_colored_polygon(PackedVector2Array([nach, nach - richtung * spitze + quer * spitze * 0.58, nach - richtung * spitze - quer * spitze * 0.58]), farbe)
