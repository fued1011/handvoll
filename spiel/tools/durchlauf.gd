extends Node
## Klicktest: spielt mit echten Mausereignissen eine ganze Reise vom Titel bis zum Ende, macht dabei Fotos.
## Aufruf: godot --path spiel -- --fotos <ordner> [--kurz]
var haupt: Node
var ordner := "/tmp/fracht"
var _nr := 0
var fehler := 0
var klicks := 0

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	_lauf()

func foto(name: String) -> void:
	await RenderingServer.frame_post_draw
	_nr += 1
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [ordner, _nr, name])

func warte(s: float) -> void:
	await get_tree().create_timer(s).timeout

func maus(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = get_window().get_final_transform() * (p * Stil.k)
	e.global_position = e.position
	Input.parse_input_event(e)
	await get_tree().process_frame

func taste(p: Vector2, unten: bool, knopf := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.position = get_window().get_final_transform() * (p * Stil.k)
	e.global_position = e.position
	e.button_index = knopf
	e.pressed = unten
	Input.parse_input_event(e)
	await get_tree().process_frame
	await get_tree().process_frame

func klick(p: Vector2, knopf := MOUSE_BUTTON_LEFT) -> void:
	klicks += 1
	await maus(p)
	await taste(p, true, knopf)
	await taste(p, false, knopf)

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)
	else:
		print("GEPRUEFT ", was)

func knopf(text: String) -> void:
	var b := _suche(haupt, text)
	if b == null:
		pruefe(false, "Knopf " + text)
		return
	await klick(b.global_position + b.size / 2.0)

func _suche(n: Node, text: String) -> Button:
	if n is Button and n.text == text and n.is_visible_in_tree() and not n.is_queued_for_deletion():
		return n
	for k in n.get_children():
		var b := _suche(k, text)
		if b:
			return b
	return null

## Zieht etwas mit echten Mausereignissen, dreht dabei mit Rechtsklick.
func ziehe(von: Vector2, art: String, d: int, feld: Vector2i, drehungen: int) -> void:
	var fa: Fahrt = haupt.fahrt
	klicks += 1
	await maus(von)
	await taste(von, true)
	await maus(von + Vector2(5, -8))
	for i in drehungen:
		await taste(von + Vector2(5, -8), true, MOUSE_BUTTON_RIGHT)
	var ziel := fa.wagen._basis + (Vector2(feld) + Vector2(Ladung.form(art, d)) / 2.0) * 32.0
	await maus(von.lerp(ziel, 0.5))
	await maus(ziel)
	await taste(ziel, false)

func kaufe(art: String, feld: Vector2i, d: int) -> void:
	var fa: Fahrt = haupt.fahrt
	var fo := Ladung.form(art, 0)
	var dreh := d % 4 if art == "greifer" else d % 2 if fo.x != fo.y else 0
	await ziehe(fa.seiten.platz_von(art).get_center(), art, dreh, feld, dreh)
	var i := fa.plan.bei(feld)
	pruefe(i != 0 and fa.plan.dinge[i].art == art, "Kauf %s nach %s" % [art, feld])

func raeume_um(l: Ladung) -> void:
	var fa: Fahrt = haupt.fahrt
	for runde in 5:
		var offen := 0
		for id: int in l.dinge:
			if not fa.plan.dinge.has(id):
				continue
			var t: Dictionary = l.dinge[id]
			var j: Dictionary = fa.plan.dinge[id]
			var fo := Ladung.form(t.art, 0)
			var mod := 4 if t.art == "greifer" else 2 if fo.x != fo.y else 1
			if j.x != t.x or j.y != t.y or j.d % mod != t.d % mod:
				offen += 1
				await ziehe(fa.wagen._basis + (Vector2(j.x, j.y) + Vector2(Ladung.form(j.art, j.d)) / 2.0) * 32.0, t.art, t.d, Vector2i(t.x, t.y), posmod(t.d - j.d, mod))
		if offen == 0:
			return

func bis(bedingung: Callable, sek := 60.0) -> bool:
	var t := 0.0
	while not bedingung.call():
		await get_tree().process_frame
		t += get_process_delta_time()
		if t > sek:
			return false
	return true

func fahre(bilder: Array) -> void:
	var fa: Fahrt = haupt.fahrt
	await warte(0.2)
	await knopf("Losfahren")
	pruefe(fa.phase == "fahren", "Abfahrt nach " + fa.f.name)
	while fa.phase != "packen":
		await get_tree().process_frame
		if not bilder.is_empty() and fa.plan.stunde >= bilder[0]:
			await foto("r%df%d_stunde%d" % [fa.lauf.region, fa.lauf.fahrt, bilder.pop_front()])
		if fa.phase == "halt":
			await warte(0.3)
			await knopf("Weiter")
	await warte(1.0)

## Eine ganze Reise: verkaufen, Ziel wählen, umräumen, kaufen, fahren, zahlen, umbauen.
func _lauf() -> void:
	haupt.merk.gelernt = true
	haupt.merk.still = true
	haupt.REISE = "user://klicktest_reise.txt"
	DirAccess.remove_absolute(haupt.REISE)
	await warte(2.6)
	await foto("titel")
	await knopf("Frachtbuch")
	await warte(0.4)
	await foto("buch")
	await knopf("Zurück")
	await knopf("Neue Reise")
	await warte(1.4)
	await foto("startwahl")
	var karten: Node = haupt._tafel.get_child(1)
	await klick(karten._platz(0).get_center())
	await warte(3.5)
	await foto("brief")
	await knopf("Aufbrechen")
	await warte(1.0)
	var fa: Fahrt = haupt.fahrt
	var r := RandomNumberGenerator.new()
	r.seed = 4
	pruefe(fa.phase == "packen" and fa.lauf.gold == 24, "Reise beginnt")
	await foto("erster_markt")
	await maus(fa.seiten.platz(0).get_center())
	await warte(0.7)
	await foto("hinweis")
	await maus(Vector2(200, 30))
	# Kaufen, Rückgängig, Zurückgeben
	await kaufe("erz", Vector2i(3, 0), 0)
	pruefe(fa.lauf.gold == 21, "Bezahlt")
	await klick(fa.wagen._basis + Vector2(112, 16), MOUSE_BUTTON_RIGHT)
	await warte(0.6)
	pruefe(fa.lauf.gold == 24 and fa.plan.zaehle("erz") == 0, "Rechtsklick gibt zurück")
	await kaufe("eis", Vector2i(3, 0), 0)
	var st := InputEventKey.new()
	st.keycode = KEY_Z
	st.ctrl_pressed = true
	st.pressed = true
	Input.parse_input_event(st)
	await warte(0.3)
	pruefe(fa.lauf.gold == 24 and fa.plan.zaehle("eis") == 0, "Rückgängig")
	await klick(fa.seiten.ziel_knopf(1).get_center())
	pruefe(fa.lauf.wahl == 1, "Ziel gewechselt")
	await klick(fa.seiten.ziel_knopf(0).get_center())
	var suche: Script = load("res://tools/reise.gd")
	while true:
		var l: Lauf = fa.lauf
		if fa.knopf_verkauf.visible:
			var vor := l.gold
			await klick(fa.knopf_verkauf.global_position + Vector2(43, 13))
			await warte(1.6)
			pruefe(l.gold > vor, "Verkauft")
		if l.zahltag():
			await foto("r%d_zahltag" % l.region)
			if l.gold < l.schuld():          # der Test soll das ganze Spiel sehen
				print("HILFE region=%d gold=%d schuld=%d" % [l.region, l.gold, l.schuld()])
				l.gold = l.schuld() + 60
				fa._knoepfe()
			await knopf("Zahlen")
			await warte(1.6)
			if l.letzte_region():
				break
			await foto("umbauten")
			await klick(haupt._tafel.get_child(1)._platz(1).get_center())
			await warte(1.2)
			pruefe(l.umbauten.size() == l.region and l.fahrt == 0 and fa.griff.is_empty(), "Umbau")
		if fa.seiten.platz_von("ausbau").size.x > 0 and l.gold > int(l.naechster_ausbau()[2]) * 1.6:
			var gross := l.ladung.b * l.ladung.h
			await klick(fa.seiten.platz_von("ausbau").get_center())
			await warte(0.5)
			pruefe(l.ladung.b * l.ladung.h > gross, "Ausbau")
		var ab := l.ladung.naechste_id
		var plan: Ladung = suche.suche_fuer(l, 260, r)[0]
		await raeume_um(plan)
		for id: int in plan.dinge:
			if id >= ab:
				var t: Dictionary = plan.dinge[id]
				if fa.plan.bei(Vector2i(t.x, t.y)) == 0:
					await kaufe(t.art, Vector2i(t.x, t.y), t.d)
		if l.ziel().has("boss") and fa.plan.zaehle(l.ziel().boss) == 0:
			pruefe(false, "Sonderfracht nicht geladen")
			break
		await maus(Vector2(200, 30))
		await warte(0.3)
		await foto("r%df%d_gepackt" % [l.region, l.fahrt])
		await fahre([3, 5] if l.fahrt in [0, 3] else [4])
		await foto("r%df%d_angekommen" % [l.region, l.fahrt])
	await warte(2.0)
	await foto("ende")
	pruefe(fa.lauf.bilanz.fahrten == 12, "Zwölf Fahrten")
	await knopf("Zum Titel")
	await warte(0.6)
	pruefe(_suche(haupt, "Neue Reise") != null, "Wieder am Titel")
	await _verlieren()
	await _menue_test()
	await _lehre_test()
	print("KLICKTEST klicks=%d fehler=%d" % [klicks, fehler])
	print("FOTOS OK %d" % _nr)
	get_tree().quit()

## Zweite, kurze Reise: speichern, zum Titel, weiterfahren, am Zahltag scheitern.
func _verlieren() -> void:
	await knopf("Neue Reise")
	await warte(1.4)
	await klick(haupt._tafel.get_child(1)._platz(1).get_center())
	await warte(1.0)
	await knopf("Aufbrechen")
	await warte(1.5)
	haupt.lauf.gold = 33
	haupt._sichere()
	haupt.titel()
	await warte(1.0)
	await foto("titel_weiter")
	await knopf("Weiterfahren")
	await warte(1.5)
	pruefe(haupt.lauf.gold == 33 and haupt.fahrt.phase == "packen", "Weiterfahren")
	haupt.lauf.fahrt = 4
	haupt._stelle_auf(false)
	await warte(1.0)
	await foto("pleite_zahltag")
	await knopf("Aufgeben")
	await warte(2.0)
	await foto("pleite")
	pruefe(not FileAccess.file_exists(haupt.REISE), "Spielstand nach dem Ende gelöscht")
	await knopf("Zum Titel")
	await warte(0.6)
	pruefe(_suche(haupt, "Weiterfahren") == null, "Kein Weiterfahren mehr")

func _esc() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_ESCAPE
	e.pressed = true
	Input.parse_input_event(e)
	await warte(0.3)

## Menü mit Escape: hält die Fahrt an, lässt nichts durch, geht wieder zu.
func _menue_test() -> void:
	await knopf("Neue Reise")
	await warte(1.4)
	await klick(haupt._tafel.get_child(1)._platz(0).get_center())
	await warte(1.0)
	await knopf("Aufbrechen")
	await warte(1.5)
	haupt._sichere()
	await kaufe("erz", Vector2i(3, 0), 0)
	var gold: int = haupt.lauf.gold
	haupt._sichere_jetzt()
	haupt.titel()
	await warte(0.8)
	await knopf("Weiterfahren")
	await warte(1.5)
	pruefe(haupt.lauf.gold == gold and haupt.fahrt.plan.zaehle("erz") == 1, "Einkauf überlebt das Beenden")
	await knopf("Losfahren")
	await warte(1.0)
	await _esc()
	pruefe(get_tree().paused and haupt._pause != null, "Escape hält an")
	await foto("menue")
	var st: int = haupt.fahrt.plan.stunde
	await warte(4.0)
	pruefe(haupt.fahrt.plan.stunde == st, "Fahrt steht")
	await knopf("Weiter")
	await warte(4.0)
	pruefe(not get_tree().paused and haupt.fahrt.plan.stunde > st, "Fahrt geht weiter")
	await bis(func() -> bool: return haupt.fahrt.phase == "packen", 120)
	await warte(1.0)
	DirAccess.remove_absolute(haupt.REISE)

## Erste Reise eines Neulings: genau das tun, was der Knecht sagt, und nichts anderes.
func _lehre_test() -> void:
	haupt.titel()
	haupt.merk.gelernt = false
	await warte(0.6)
	await knopf("Neue Reise")
	await warte(2.0)
	await foto("lehre_brief")
	await knopf("Aufbrechen")
	await warte(2.0)
	var fa: Fahrt = haupt.fahrt
	var le: Lehre = fa.lehre
	pruefe(le.schritt == "erz" and not fa.knopf_los.visible and fa.seiten.waren.size() == 1, "Lehre: nur Erz zu sehen")
	await foto("lehre_erz")
	for i in 8:
		if not le.schritt in ["erz", "eis", "zwei"]:
			break
		if le._hilfe.is_empty():
			pruefe(false, "Lehre weiß nicht weiter bei " + le.schritt)
			break
		await kaufe(le._hilfe[0], le._hilfe[1], 0)
		await warte(1.4 if i < 2 else 0.5)
		await foto("lehre_griff_%d" % i)
	pruefe(le.schritt == "los" and fa.knopf_los.visible, "Lehre: bereit zur Abfahrt")
	await warte(2.0)
	await foto("lehre_los")
	await knopf("Losfahren")
	await bis(func() -> bool: return le._gesehen.has("stahl"), 40)
	await warte(0.5)
	await foto("lehre_stahl")
	await bis(func() -> bool: return fa.phase == "packen", 60)
	await warte(1.5)
	pruefe(le.schritt == "verkauf", "Lehre: Verkaufen")
	await foto("lehre_verkauf")
	await klick(fa.knopf_verkauf.global_position + Vector2(43, 13))
	await warte(2.5)
	pruefe(le.schritt == "ziel" and fa.lauf.gold > 50, "Lehre: Ziel wählen")
	await foto("lehre_ziel")
	await klick(fa.seiten.ziel_knopf(1).get_center())
	await warte(1.5)
	pruefe(le.schritt == "wie", "Lehre: Ware ansehen")
	for i in fa.f.will.size():
		await maus(Vector2(18 + i * 64.0 / (fa.f.will.size() - 1), 92))
		await warte(0.8)
		await foto("lehre_wie_%d" % i)
	await bis(func() -> bool: return le.schritt == "schuld", 8)
	await maus(Vector2(200, 30))
	await warte(1.0)
	await foto("lehre_schuld")
	await bis(func() -> bool: return le.schritt == "fertig", 14)
	pruefe(haupt.merk.gelernt and fa.knopf_los.visible and fa.zeit.visible, "Lehre fertig, alles offen")
	await maus(Vector2(Stil.b - 40, 80))
	await warte(0.8)
	await foto("lehre_fertig")
	haupt.merk.still = false
	await maus(Vector2(200, 30))
	await warte(2.0)
	pruefe(le.text != "" and haupt.merk.gesagt.size() == 1, "Knecht erklärt Neues einmal")
	await foto("lehre_neu")
	haupt.merk.still = true
	DirAccess.remove_absolute(haupt.REISE)
