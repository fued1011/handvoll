extends Control
## Ende des Laufs: erzählt ihn nach. Der gegangene Weg als Kette von Stationen, die Gefallenen mit Bild, der Stapel, schneller Neustart.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Karte := preload("res://ui/karte.gd")
const Banner := preload("res://ui/banner.gd")
const Knoten := preload("res://ui/wegknoten.gd")
const Hinweisknoten := preload("res://ui/hinweisknoten.gd")

signal neu(stufe: int)
signal titel

var nochmal: Button
var zum_titel: Button
var hoeher: Button = null             # "Nächste Stufe", nur nach einem Sieg mit freigeschalteter Stufe

func _init() -> void:
	size = Vector2(1920, 1080)

## e = lauf.ende_ansicht(), weg = Arten der besuchten Knoten in Reihenfolge.
func setze(e: Dictionary, weg: Array = []) -> void:
	var sieg: bool = e.get("sieg", false)
	var f := Stil.GOLD if sieg else Stil.ROT
	var g: Control = Grund.neu("res://art/lagen/wache.jpg" if sieg else "res://art/lagen/brand.jpg", Color(0.05, 0.04, 0.03, 0.2) if sieg else Color(0.12, 0.02, 0.02, 0.35))
	g.buehne = Vector2(300, 900)
	g.buehne_stark = 0.72
	add_child(g)
	var t := Stil.text("DAS DORF STEHT" if sieg else "DAS DORF IST GEFALLEN", 92, f, 900)
	t.label_settings.outline_size = 16
	t.label_settings.outline_color = Stil.TINTE
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.position = Vector2(0, 76)
	t.size = Vector2(1920, 120)
	t.pivot_offset = t.size / 2.0
	t.scale = Vector2(1.5, 1.5)
	t.modulate.a = 0.0
	add_child(t)
	var tw := t.create_tween().set_parallel()
	tw.tween_property(t, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(t, "modulate:a", 1.0, 0.15)
	add_child(Banner.neu(("%s besiegt" if sieg else "Gefallen gegen: %s") % str(e.get("gegner", "")), Vector2(960, 232), Stil.GOLD_TIEF.darkened(0.3) if sieg else Stil.ROT_TIEF, 30))
	_male_weg(weg, sieg)
	# Zahlen des Laufs mit Wort darunter
	var zahlen := [["schwert", Stil.BEIN, str(int(e.get("kaempfe", 0))), "Kämpfe"], ["uhr", Stil.STAHL, str(int(e.get("runden", 0))), "Runden"],
		["wunde", Stil.ROT, str(int(e.get("verwundete", 0))), "Verwundete"], ["schaedel", Stil.BEIN_MATT, str(e.get("tote", []).size()), "Tote"]]
	for i in zahlen.size():
		var z: Array = zahlen[i]
		var m := Vector2(960 + (i - 1.5) * 190.0, 456)
		var zeichen := Zeichen.neu(z[0], 40, z[1])
		zeichen.position = m + Vector2(-62, -22)
		add_child(zeichen)
		var wert := Stil.zahl(z[2], 44, Stil.BEIN)
		wert.position = m + Vector2(-20, -32)
		wert.size = Vector2(90, 60)
		add_child(wert)
		var wort := Stil.text(z[3], 19, Stil.BEIN_MATT, 700)
		wort.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wort.position = m + Vector2(-90, 26)
		wort.size = Vector2(180, 26)
		add_child(wort)
	# Die Gefallenen mit Bild links, der Stapel rechts
	var tote: Array = e.get("tote", [])
	var stapel: Array = e.get("stapel", [])
	var links := 80.0
	if not tote.is_empty():
		var kopf := Stil.text("Gefallen", 24, Stil.ROT.lightened(0.25), 800)
		kopf.position = Vector2(links, 520)
		add_child(kopf)
		var mal: Control = Hinweisknoten.new()
		mal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mal.draw.connect(func() -> void:
			for i in mini(tote.size(), 8):
				var p := Vector2(links + 66 + (i % 4) * 128, 624 + (i / 4) * 150)
				mal.draw_circle(p + Vector2(0, 5), 58, Color(0, 0, 0, 0.5))
				mal.draw_circle(p, 58, Stil.TINTE)
				Stil.male_rund(mal, Stil.bild(str(tote[i].get("bild", ""))), p, 52, 0.08, Color(0.6, 0.5, 0.5))
				mal.draw_arc(p, 54, 0, TAU, 48, Stil.ROT_TIEF, 5.0, true)
				mal.draw_circle(p + Vector2(40, 40), 21, Stil.TINTE)
				Zeichen.male(mal, "schaedel", p + Vector2(40, 40), 26, Stil.BEIN)
				Zeichen.schreibe(mal, p + Vector2(0, 72), str(tote[i].get("name", "")), 18, Stil.BEIN, 3))
		add_child(mal)
		links = 640.0
	var breite := 1840.0 - links
	var mass := 0.5
	var schritt := Karte.MASS.x * mass + 8.0
	var je := int(breite / schritt)
	var n := mini(stapel.size(), je * 2)
	var zeilen := (n - 1) / je + 1 if n > 0 else 0
	for i in n:
		var zeile := i / je
		var in_zeile := mini(je, n - zeile * je)
		var c: Control = Karte.neu(stapel[i])
		c.scale = Vector2(mass, mass)
		c.position = Vector2(links + breite / 2.0 + (i % je - (in_zeile - 1) / 2.0) * schritt, (700 if zeilen == 1 else 618) + zeile * 178.0) - Karte.MASS / 2.0
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		add_child(c)
		c.modulate.a = 0.0
		c.create_tween().tween_property(c, "modulate:a", 1.0, 0.12).set_delay(0.25 + 0.015 * i)
	if stapel.size() > n:
		var mehr := Stil.zahl("+%d" % (stapel.size() - n), 34, Stil.BEIN)
		mehr.position = Vector2(1800, 780)
		mehr.size = Vector2(100, 50)
		add_child(mehr)
	# Knöpfe
	var naechste := int(e.get("naechste_stufe", -1))
	var x := 960.0 - (330.0 if naechste <= 0 else 500.0)
	nochmal = Stil.knopf("Neuer Lauf", naechste <= 0, 32)
	nochmal.position = Vector2(x, 944)
	nochmal.size = Vector2(320, 88)
	nochmal.pressed.connect(func() -> void: neu.emit(-1))
	add_child(nochmal)
	x += 350.0
	if naechste > 0:
		hoeher = Stil.knopf("Stufe %d wagen" % naechste, true, 32)
		hoeher.position = Vector2(x, 944)
		hoeher.size = Vector2(340, 88)
		hoeher.pressed.connect(func() -> void: neu.emit(naechste))
		add_child(hoeher)
		x += 370.0
	zum_titel = Stil.knopf("Zum Titel", false, 26)
	zum_titel.position = Vector2(x, 954)
	zum_titel.size = Vector2(240, 70)
	zum_titel.pressed.connect(func() -> void: titel.emit())
	add_child(zum_titel)

## Der gegangene Weg: Dorf, dann jede Station als kleine Marke, am Ende Krone (Sieg) oder Schädel (Niederlage).
func _male_weg(weg: Array, sieg: bool) -> void:
	var n := weg.size()
	if n == 0:
		return
	var schritt := minf(86.0, 1500.0 / (n + 1))
	var x0 := 960.0 - schritt * n / 2.0
	var linie := ColorRect.new()
	linie.color = Color("a3301c")
	linie.position = Vector2(x0, 341)
	linie.size = Vector2(0, 7)
	add_child(linie)
	linie.create_tween().tween_property(linie, "size:x", schritt * n, 0.05 * n + 0.1)
	var dorf := Zeichen.neu("haus", 44, Stil.GOLD)
	dorf.position = Vector2(x0 - 22, 322)
	add_child(dorf)
	for i in n:
		var k: Control = Knoten.new()
		var letzter := i == n - 1
		k.k = {"art": weg[i] if not (letzter and not sieg) else "hart", "besucht": false, "moeglich": false, "id": i}
		k.mass = 0.62 if not letzter else 0.9
		k.voll = true
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.position = Vector2(x0 + schritt * (i + 1), 345) - k.size / 2.0
		k.scale = Vector2.ZERO
		add_child(k)
		k.create_tween().tween_property(k, "scale", Vector2.ONE, 0.16).set_delay(0.05 * i + 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
