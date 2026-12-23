class_name Lehre
extends Node2D
## Die erste Fahrt an der Hand des alten Knechts: ein Handgriff nach dem anderen, und die Oberfläche geht erst auf, wenn man sie braucht.
## Danach meldet er sich nur noch, wenn etwas zum ersten Mal vorkommt. "merk.gelernt" und "merk.gesagt" bleiben über Reisen.
const SCHRITTE := ["erz", "eis", "zwei", "los", "fahrt", "verkauf", "ziel", "wie", "schuld", "fertig"]
const AB := {   # ab welchem Schritt etwas zu sehen ist
	"ware_eis": "eis", "links": "zwei", "erloes": "zwei", "losfahren": "los", "weg": "schuld", "ziele": "ziel", "theke": "ziel", "ausbau": "fertig", "zeit": "fertig"}
const EREIGNIS := {
	"regen": ["Regen", "Unterwegs regnet es. Nass wird alles in der blauen Reihe oben."],
	"sonne": ["Sonne", "Pralle Sonne. Sie heizt die rote Reihe oben auf wie ein Ofen."],
	"frost": ["Frost", "Bodenfrost. Er kühlt die blaue Reihe unten."],
	"raeuber": ["Räuber", "Räuber greifen in die rote Spalte hinten und nehmen das Beste. Leg da nichts Teures hin."],
	"schlagloch": ["Schlagloch", "Ein Schlagloch kommt. Alles Lose rutscht ein Feld nach hinten."]}
var fahrt: Fahrt
var merk := {}
var schritt := "fertig"
var text := ""
var _seit := 0.0
var _t := 0.0
var _hilfe: Array = []           # [Art, Feld]: der nächste gute Griff
var _hilfe_zu := ""
var _gesehen := {}
var _kurz := 0.0                 # Resthaltbarkeit einer einmaligen Bemerkung
var _ziel_kurz := ""

func aktiv() -> bool:
	return schritt != "fertig"

func _nr(s: String) -> int:
	return SCHRITTE.find(s)

func zeigt(was: String) -> bool:
	if not aktiv():
		return true
	if was in ["links", "erloes", "marken"] and schritt == "verkauf":
		return false
	return _nr(schritt) >= _nr(AB.get(was, "erz"))

func beginne() -> void:
	_hilfe_zu = ""
	if merk.get("gelernt", false) or fahrt.lauf.fahrt > 1 or fahrt.lauf.region > 0:
		schritt = "fertig"
		return
	_gehe("erz" if fahrt.lauf.fahrt == 0 else "verkauf")

func ueberspringe() -> void:
	merk["gelernt"] = true
	_gehe("fertig")

func _gehe(s: String) -> void:
	schritt = s
	_seit = 0.0
	text = {
		"erz": "Ich war Knecht bei deinem Meister. Pass auf: Leg das Erz neben den Ofen.",
		"eis": "Der Ofen macht es glühend. Jetzt Eis daneben, das kühlt es ab.",
		"zwei": "Das kleine Bild zeigt, was daraus wird: Stahl. Der Ort links will zwei.",
		"los": "Oben rechts steht, was es einbringt. Pack mehr dazu oder fahr los.",
		"fahrt": "Jetzt schau in den Wagen.",
		"verkauf": "Angekommen. Verkauf deinen Stahl.",
		"ziel": "Such dir aus, wohin es geht. Jeder Ort zahlt für etwas anderes.",
		"wie": "Halt die Maus auf eine Ware links. Dann siehst du, wie man sie macht.",
		"schuld": "Nach vier Fahrten will der Eintreiber %d Gold. Viel Glück." % fahrt.lauf.schuld()}.get(s, "")
	Probe.notiere("lehre", {"schritt": s})
	if s == "fertig":
		merk["gelernt"] = true
		fahrt.gelernt.emit()
	if fahrt.phase == "packen":
		fahrt.blase.weg()
		fahrt.waehle.call_deferred(fahrt.lauf.wahl)

## Einmalige Bemerkung zu etwas Neuem.
func _einmal(was: String, satz: String, ziel := "") -> bool:
	if not merk.has("gesagt"):
		merk["gesagt"] = {}
	if merk.gesagt.has(was):
		return false
	merk.gesagt[was] = true
	text = satz
	_seit = 0.0
	_kurz = 5.0 + satz.length() * 0.05
	_ziel_kurz = ziel
	fahrt.blase.weg()
	return true

func _process(dt: float) -> void:
	_t += dt
	_seit += dt
	queue_redraw()
	if fahrt == null or fahrt.lauf == null or not fahrt.visible:
		return
	if aktiv():
		_pruefe()
	elif _kurz > 0.0:
		_kurz -= dt
		if _kurz <= 0.0 or fahrt.phase == "ende":
			_kurz = 0.0
			text = ""
			_ziel_kurz = ""
	elif merk.get("gelernt", false) and not merk.get("still", false):
		_beobachte()

func _stahl() -> int:
	return fahrt.seiten.enden[0].zaehle("stahl") if not fahrt.seiten.enden.is_empty() else 0

func _pruefe() -> void:
	var f := fahrt
	var frei := f.griff.is_empty()
	match schritt:
		"erz":
			if frei and _stahl() + f.seiten.enden[0].zaehle("roheisen") + f.seiten.enden[0].zaehle("glut") > 0:
				_gehe("eis")
		"eis":
			if frei and _stahl() > 0:
				_gehe("zwei")
		"zwei":
			if frei and _stahl() > 1:
				_gehe("los")
		"fahrt":
			f.schnell = minf(f.schnell, 0.62)
			for q: Array in [["glut", "Das Erz glüht."], ["wasser", "Das Eis schmilzt."], ["stahl", "Zisch! Nass auf heiß: Stahl."]]:
				if not _gesehen.has(q[0]) and f.plan.zaehle(q[0]) > 0:
					_gesehen[q[0]] = true
					text = q[1]
					_seit = 0.0
			if f.phase == "packen":
				_gehe("verkauf")
		"verkauf":
			if f.phase == "packen" and f._wert_mitgebracht() == 0 and not f._laeuft and _seit > 0.6:
				_gehe("ziel")
		"wie":
			if f.hinweis.visible and f.hinweis.rezept and _seit > 1.0:
				_seit = maxf(_seit, 100.0)
			elif _seit > 101.0 or (_seit > 25.0 and _seit < 99.0):
				_gehe("schuld")
		"schuld":
			if _seit > 9.0 or f._zuege > 1:
				_gehe("fertig")
	if f.phase == "fahren" and _nr(schritt) < _nr("fahrt"):
		_gehe("fahrt")
	elif f.phase == "fahren" and _nr(schritt) > _nr("verkauf"):
		_gehe("fertig")
	if f.phase == "packen" and frei and schritt in ["erz", "eis", "zwei"]:
		var s := schritt + str(f.plan.dinge.values().map(func(t: Dictionary) -> Array: return [t.art, t.x, t.y]))
		if s != _hilfe_zu:
			_hilfe_zu = s
			_hilfe = _suche()

## Zielwahl angeklickt.
func gewaehlt() -> void:
	if schritt == "ziel":
		_gehe("wie")

## Welcher eine Griff (oder welche zwei) bringt mehr Stahl?
func _suche() -> Array:
	var p := fahrt.plan
	if schritt == "erz":
		for z: Vector2i in [Vector2i(0, 1), Vector2i(3, 1), Vector2i(0, 2), Vector2i(3, 2), Vector2i(1, 0), Vector2i(2, 0)]:
			if p.bei(z) == 0:
				return ["erz", z]
		return []
	var jetzt := _probe(p, [])
	for art: String in ["eis", "erz"]:
		for i in p.b * p.h:
			if _probe(p, [[art, i]]) > jetzt:
				return [art, Vector2i(i % p.b, i / p.b)]
	for i in p.b * p.h:
		for j in p.b * p.h:
			if i != j and _probe(p, [["erz", i], ["eis", j]]) > jetzt:
				return ["erz", Vector2i(i % p.b, i / p.b)]
	return []

func _probe(p: Ladung, dazu: Array) -> int:
	var k := p.kopie()
	for q: Array in dazu:
		if k.lege(q[0], q[1] % p.b, q[1] / p.b) == 0:
			return -1
	for i in int(fahrt.f.std):
		k.schritt("")
	return k.zaehle("stahl")

func _beobachte() -> void:
	var f := fahrt
	if f.phase == "halt":
		_einmal("halt", "Kurzer Halt. Du kannst etwas umlegen: ein Handgriff je Hand oben rechts. Dann weiter.")
		return
	if f.phase != "packen" or f._laeuft or not f.griff.is_empty() or f.lauf.zahltag() or f._seit < 0.0:
		return
	if f.f.has("boss") and _einmal("boss_" + f.f.boss, "%s: %s Bring es heil an." % [Ladung.stoff(f.f.boss).name, Ladung.stoff(f.f.boss).text], "auftrag"):
		return
	for std: Variant in f.f.fest:
		if _einmal(f.f.fest[std], EREIGNIS[f.f.fest[std]][1], "zeit"):
			return
	if f.f.has("ereignis"):
		if _einmal("oder", "Eins von beiden passiert unterwegs, keiner weiß welches. Klick die Zeichen auf der Schiene an.", "zeit"):
			return
	if f.plan.dinge.size() >= 4 and f.lauf.fahrt > 0:
		if _einmal("schiene", "Zieh an der Zahl auf der Schiene. Dann siehst du jede Stunde im Voraus.", "zeit"):
			return
	var a := f.lauf.naechster_ausbau()
	if not a.is_empty() and f.lauf.gold >= int(a[2]) + 15:
		_einmal("ausbau", "Du hast Gold übrig. Für %d wird der Wagen größer." % int(a[2]), "ausbau")

# --- Zeichnen ----------------------------------------------------------------

func _rahmen() -> Rect2:
	var s := fahrt.seiten
	match schritt if aktiv() else _ziel_kurz:
		"zwei", "auftrag":
			return Rect2(6, 111, 88, 41)
		"los":
			return Rect2(Stil.b - 84, 38, 77, 29)
		"verkauf":
			return Rect2(fahrt.knopf_verkauf.position, fahrt.knopf_verkauf.size)
		"ziel":
			return s.ziel_knopf(0).merge(s.ziel_knopf(fahrt.lauf.ziele.size() - 1))
		"wie":
			return Rect2(7, 81, 86, 27)
		"schuld":
			return Rect2(Stil.b - 84, 72, 77, 14)
		"zeit":
			return Rect2(12, fahrt.zeit.y() - 12, Stil.b - 122, 21)
		"ausbau":
			return s.platz_von("ausbau")
	return Rect2()

func _draw() -> void:
	if fahrt == null or fahrt.lauf == null or not fahrt.visible or text == "":
		return
	var f := fahrt
	# Der Knecht spricht
	var w := 196.0
	var n := Stil.absatz(self, text, Vector2.ZERO, w - 46, 19, Color.WHITE, false, true)
	var o := Vector2(Stil.b - 120 - w, 5 - pow(maxf(0.0, 1.0 - minf(_seit, 200.0) * 4.0), 2) * 70.0)
	draw_style_box(Stil.flaeche("u_papier", 10), Rect2(o, Vector2(w, maxf(36, n * Stil.zeile(19) + 12))))
	draw_texture(Stil.bild("q_knecht"), o + Vector2(8, 6))
	Stil.kasten(self, Rect2(o + Vector2(7, 5), Vector2(26, 26)), Color.TRANSPARENT, Color("3a1f12"), 1.25, 1.5)
	Stil.absatz(self, text if _seit > 3.0 else text.substr(0, int(_seit * 60.0)), o + Vector2(39, 13), w - 46, 19, Color("34101a"))
	# Worum es geht
	var puls := 0.5 + 0.5 * sin(_t * 3.0)
	var r := _rahmen()
	if r.size.x > 0 and (f.phase == "packen" or not aktiv()):
		Stil.kasten(self, r.grow(2.0 + puls * 1.2), Color.TRANSPARENT, Color("ffcf60"), 1.25, 4)
	if f.phase != "packen" or not f.griff.is_empty() or _hilfe.is_empty() or not schritt in ["erz", "eis", "zwei"] or (schritt == "zwei" and _seit < 7.0):
		if aktiv() and not f.griff.is_empty() and not _hilfe.is_empty() and f.griff.art == _hilfe[0]:
			_feld(puls)
		return
	_feld(puls)
	var von := f.seiten.platz_von(_hilfe[0]).get_center()
	var nach: Vector2 = f.wagen._basis + f.wagen.mitte(_hilfe[1])
	var u := fposmod(_t, 2.6) / 2.6
	var p := von.lerp(nach, smoothstep(0.12, 0.70, u))
	var a := smoothstep(0.0, 0.10, u) * smoothstep(0.98, 0.86, u)
	Stil.zeichne(self, "m_" + _hilfe[0], p, Color(1, 1, 1, 0.75 * a))
	Stil.zeichne(self, "z_hand", p + Vector2(6, 10), Color(1, 1, 1, a))

func _feld(puls: float) -> void:
	Stil.kasten(self, Rect2(fahrt.wagen._basis + Vector2(_hilfe[1]) * 32.0, Vector2(32, 32)).grow(-1), Color(1.0, 0.81, 0.38, 0.12 + 0.14 * puls), Color("ffcf60"), 1.0, 2)
