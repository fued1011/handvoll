extends Node
## Klicktest mit echten Mausereignissen. Aufruf: godot --path spiel -- --fotos <ordner>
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

func ziehe(von: Vector2, nach: Vector2) -> void:
	klicks += 1
	await maus(von)
	await taste(von, true)
	await maus(von.lerp(nach, 0.5))
	await maus(nach)
	await taste(nach, false)

func drueck(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	Input.parse_input_event(e)
	await warte(0.25)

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

func bis(was: Callable, hoechstens: float) -> bool:
	var t := 0.0
	while t < hoechstens:
		if was.call():
			return true
		await warte(0.1)
		t += 0.1
	return false

func sp() -> Spielbild:
	return haupt.spiel

func im_wagen(id: int) -> Vector2:
	var t: Dictionary = sp().l.raster.dinge[id]
	if not t.has("arbeit") and t.art == "axt":
		return sp().bild.position + sp().bild.feld_ecke(id) + (Vector2(Raster.form(t.art, t.d)[0]) + Vector2(0.5, 0.5)) * Ware.Z
	return sp().bild.position + sp().bild.mitte(id) if not sp().l.raster.dinge[id].has("arbeit") else sp().bild.position + sp().bild.feld_ecke(id) + Vector2(5, 5)

func finde(a: String) -> int:
	for t: Dictionary in sp().l.raster.dinge.values():
		if t.art == a:
			return t.id
	return 0

func am_stand(a: String) -> Vector2:
	return sp().platz_stand(sp().stand_liste().find(a)).get_center()

func kammer(a: String) -> Vector2:
	return sp().bild.position + sp().bild.kammer_rechteck(finde(a)).get_center()

func fenster() -> Vector2:
	return Spielbild.PERSON.get_center()

func _lauf() -> void:
	haupt.REISE = "user://klicktest_reise.txt"
	DirAccess.remove_absolute(haupt.REISE)
	await warte(1.5)
	await foto("titel")
	await _anfang()
	await _reise()
	print("KLICKTEST klicks=%d fehler=%d" % [klicks, fehler])
	print("FOTOS OK %d" % _nr)
	get_tree().quit()

## Der erste Halt genau so, wie die Hand ihn vormacht.
func _anfang() -> void:
	await knopf("Neue Reise")
	await warte(2.5)
	await foto("brief")
	await knopf("Laden öffnen")
	await warte(2.4)
	await foto("erste_kundin")
	pruefe(sp().person().get("art", "") == "eisen", "Berta will Eisen")
	await ziehe(im_wagen(finde("erz")), kammer("ofen"))
	await warte(3.0)
	await foto("erz_im_ofen")
	await bis(func() -> bool: return finde("eisen") != 0, 20)
	await warte(0.2)
	await foto("eisen_fertig")
	await ziehe(im_wagen(finde("eisen")), fenster())
	await warte(0.4)
	await foto("verkauft")
	pruefe(sp().l.leute[0].weg and sp().l.gold == 36, "Eisen verkauft")
	await warte(1.2)
	for i in 2:
		await ziehe(am_stand("mehl"), kammer("ofen") + Vector2(-10 + i * 20, 0))
		await warte(0.4)
	pruefe(sp().l.raster.zaehle("mehl") == 2, "Mehl vom Stand in den Ofen")
	await maus(am_stand("mehl"))
	await warte(1.0)
	await foto("mehl")
	await bis(func() -> bool: return sp().l.raster.zaehle("brot") == 2, 20)
	for i in 2:
		await ziehe(im_wagen(finde("brot")), fenster())
		await warte(0.4)
	pruefe(sp().l.leute[1].weg, "Zwei Brote verkauft")
	await klick(im_wagen(finde("erz")), MOUSE_BUTTON_RIGHT)
	pruefe(sp().l.raster.geraet_von(finde("erz")) == finde("ofen"), "Rechtsklick legt Erz in den Ofen")
	await bis(func() -> bool: return finde("eisen") != 0, 20)
	await klick(im_wagen(finde("eisen")), MOUSE_BUTTON_RIGHT)
	await warte(2.6)
	pruefe(sp().modus == "plan" and sp().pause, "Alle bedient, jetzt planen")
	await foto("planen")
	await maus(sp()._zeile(0).get_center())
	await warte(0.8)
	await foto("planen_rezept")
	await maus(Vector2(200, 20))

## Danach spielt der Bot über die Regeln, Abfahrt, Zahltag und Karten werden geklickt.
func _reise() -> void:
	var erfolg := false
	sp().hoechst = 0.2
	for n in 14:
		if haupt.laden == null:
			break
		var l: Laden = haupt.laden
		var b := Bot.new(l, 0.9)
		if l.halt < Laden.HALTE:
			b.kaufe_geraet()
			if sp().bild.raster != l.raster:
				sp()._stelle_wagen()
			b.plane()
			for i in 26:
				b.tu()
				await warte(0.06)
			await foto("r%d_h%d_gepackt" % [l.region, l.halt])
			await knopf("Losfahren")
			await warte(1.0)
			if n == 0:
				await _menue()
				await drueck(KEY_TAB)
			sp().schnell = true
			Engine.time_scale = 3.0
			var fotografiert := false
			while l.phase == "fahrt":
				b.tu()
				await warte(0.8)
				if l.uhr < l.dauer * 0.5 and not fotografiert:
					fotografiert = true
					await foto("r%d_h%d_fahrt" % [l.region, l.halt])
				if sp().modus == "leute" and l.phase == "fahrt":
					if not l.leute.is_empty() and not l.leute[0].weg and l.leute[0].typ == "raub":
						await foto("raub")
						l.leute[0].weg = true
						sp().modus = "plan"
					elif l.leute.is_empty() or l.leute[0].weg:
						sp().modus = "plan"
			Engine.time_scale = 1.0
			await bis(func() -> bool: return haupt._tafel != null, 6.0)
			await warte(1.2)
			await foto("r%d_h%d_tiere" % [l.region, l.halt])
			var w: Array = l.passagiere.duplicate()
			b.waehle_tier_nur()
			await klick(haupt._tafel.get_child(1)._platz(w.find(b.gewaehlt)).get_center())
			await warte(0.5)
			pruefe(l.passagiere.is_empty() and haupt._tafel == null and l.stufe(b.gewaehlt) + l.ort.geraete.keys().count(b.gewaehlt) > 0, "Tier gewählt: " + b.gewaehlt)
			await warte(2.2)
			await foto("r%d_h%d_ort" % [l.region, l.halt])
		Engine.time_scale = 3.0
		await bis(func() -> bool:
			if Engine.get_process_frames() % 12 == 0:
				b.tu()
				if sp().modus == "leute" and sp().person().is_empty():
					sp()._naechste_person()
			return sp().modus != "leute", 110)
		Engine.time_scale = 1.0
		if l.halt >= Laden.HALTE:
			sp().modus = "zahltag"
			await warte(1.4)
			print("STAND region %d gold %d schuld %d bedient %d verpasst %d" % [l.region, l.gold, l.schuld(), l.bilanz.bedient, l.bilanz.verpasst])
			if l.gold < l.schuld():
				print("HILFE Gold aufgefüllt")
				l.gold = l.schuld() + 60
				await warte(0.3)
			await foto("r%d_zahltag" % l.region)
			var letzte := l.letzte_region()
			await knopf("Zahlen")
			await warte(1.8)
			if letzte:
				await foto("sieg")
				erfolg = true
				break
			await foto("r%d_karten" % l.region)
			await klick(haupt._tafel.get_child(1)._platz(1).get_center())
			await warte(0.8)
			pruefe(sp().aktiv and sp().modus == "plan", "Neue Gegend, planen")
	pruefe(erfolg, "Reise bis zum Ende")
	await _schluss()

## Nach dem Sieg: ohne Ende weiter, zurück zum Titel, Tierbuch, und eine Pleite.
func _schluss() -> void:
	await knopf("Weiterfahren")
	await warte(1.8)
	await klick(haupt._tafel.get_child(1)._platz(0).get_center())
	await warte(1.0)
	pruefe(sp().aktiv and sp().modus == "plan" and sp().l.region == 3 and sp().l.schuld() == 8400, "Ohne Ende weiter")
	await foto("ohne_ende")
	haupt.titel()
	await warte(1.0)
	await knopf("Tierbuch")
	await warte(0.6)
	pruefe(haupt.merk.tiere.size() > 0 and _suche(haupt, "Zurück") != null, "Tierbuch offen")
	await knopf("Zurück")
	await warte(0.6)
	await knopf("Neue Reise")
	await warte(1.0)
	await knopf("Laden öffnen")
	await warte(1.0)
	haupt.laden.halt = 4
	haupt.laden.gold = 3
	haupt.laden.uhr = 0.0
	haupt.laden.lehre = false
	for id: int in haupt.laden.raster.dinge.keys():
		haupt.laden.raster.nimm(id)
	await warte(1.0)
	await knopf("Aufgeben")
	await warte(2.0)
	await foto("pleite")
	pruefe(not FileAccess.file_exists(haupt.REISE), "Spielstand gelöscht")

func _menue() -> void:
	var u: float = haupt.laden.uhr
	await drueck(KEY_ESCAPE)
	u = haupt.laden.uhr
	await warte(1.0)
	await foto("menue")
	pruefe(is_equal_approx(haupt.laden.uhr, u), "Menü hält an")
	await knopf("Weiter")
	await warte(0.6)
	pruefe(haupt.laden.uhr < u, "Geht weiter")
	await drueck(KEY_SPACE)
	u = haupt.laden.uhr
	await warte(0.6)
	pruefe(is_equal_approx(haupt.laden.uhr, u), "Leertaste hält an")
	await drueck(KEY_SPACE)
