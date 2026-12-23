extends Node
## Klicktest: spielt mit echten Mausereignissen Titel, drei Fahrten und eine Fahrt der Reihe, macht dabei Fotos.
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
	e.position = get_window().get_final_transform() * p
	e.global_position = e.position
	Input.parse_input_event(e)
	await get_tree().process_frame

func taste(p: Vector2, unten: bool, knopf := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.position = get_window().get_final_transform() * p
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

func rampe_punkt(art: String) -> Vector2:
	var s: Seiten = haupt.fahrt.seiten
	return s.platz(s.arten().find(art)).get_center()

func lege(art: String, x: int, y: int, d := 0, bild := "") -> void:
	var fa: Fahrt = haupt.fahrt
	var von := rampe_punkt(art)
	await maus(von)
	await taste(von, true)
	klicks += 1
	await maus(von + Vector2(20, -30))
	for i in d:
		await taste(von + Vector2(20, -30), true, MOUSE_BUTTON_RIGHT)
	var ziel := fa.wagen._basis + (Vector2(x, y) + Vector2(Ladung.form(art, d)) / 2.0) * fa.wagen.zelle
	await maus(von.lerp(ziel, 0.5))
	await maus(ziel)
	if bild != "":
		await warte(0.3)
		await foto(bild)
	await taste(ziel, false)
	var i := fa.plan.bei(Vector2i(x, y))
	if i == 0 or fa.plan.dinge[i].art != art:
		pruefe(false, "%s auf %d,%d" % [art, x, y])

func packe(l: Ladung) -> void:
	for t: Dictionary in l.dinge.values():
		await lege(t.art, t.x, t.y, t.d)

func bis(bedingung: Callable, sek := 60.0) -> bool:
	var t := 0.0
	while not bedingung.call():
		await get_tree().process_frame
		t += get_process_delta_time()
		if t > sek:
			return false
	return true

func fahre(fotos: Array) -> void:
	var fa: Fahrt = haupt.fahrt
	await warte(0.1)
	await knopf("Losfahren")
	pruefe(fa.phase == "fahren", "Abfahrt " + fa.f.name)
	while fa.phase != "ende":
		await get_tree().process_frame
		if not fotos.is_empty() and fa.plan.stunde >= fotos[0]:
			await foto("fahrt_stunde_%d" % fotos.pop_front())
		if fa.phase == "halt":
			await warte(0.4)
			await foto("halt")
			var vor := fa.haende
			var a: Variant = null
			for t: Dictionary in fa.plan.dinge.values():
				if t.art == "erz" or t.art == "eis" or t.art == "pulver":
					a = t
			if a != null:
				var p := fa.wagen._basis + (Vector2(a.x, a.y) + Vector2(0.5, 0.5)) * fa.wagen.zelle
				await maus(p)
				await taste(p, true)
				await maus(p + Vector2(0, 40))
				await maus(Vector2(420, 600))
				await taste(Vector2(420, 600), false)
				pruefe(fa.haende == vor - 1, "Handgriff wirft hinaus")
				var st := InputEventKey.new()      # zurücknehmen, sonst kann der Auftrag am Wurf scheitern
				st.keycode = KEY_Z
				st.ctrl_pressed = true
				st.pressed = true
				Input.parse_input_event(st)
				await warte(0.2)
				pruefe(fa.haende == vor, "Handgriff zurückgenommen")
			await knopf("Weiter")
	await bis(func() -> bool: return haupt._tafel != null, 20)
	await warte(1.6)
	await foto("ergebnis")

func _lauf() -> void:
	await warte(1.6)
	await foto("titel")
	await knopf("Losfahren")
	await warte(1.4)
	var fa: Fahrt = haupt.fahrt
	pruefe(fa.phase == "packen", "Fahrt 1 offen")
	await foto("leer")
	await lege("ofen", 1, 0)
	await lege("eis", 3, 1)
	await lege("erz", 3, 0, 0, "ziehen")
	await lege("erz", 0, 1)
	await lege("eis", 0, 2)
	await lege("erz", 1, 2)
	await maus(rampe_punkt("erz"))
	await warte(0.7)
	await foto("hinweis")
	await maus(Vector2(700, 200))
	var z: Zeitleiste = fa.zeit
	await taste(Vector2(z.x_von(0), Zeitleiste.Y), true)
	await maus(Vector2(z.x_von(2), Zeitleiste.Y))
	await warte(0.4)
	await foto("vorschau_stunde_2")
	await maus(Vector2(z.x_von(6), Zeitleiste.Y))
	await taste(Vector2(z.x_von(6), Zeitleiste.Y), false)
	pruefe(z.zeige == 6, "Zeitleiste")
	await warte(0.3)
	await foto("vorschau_ende")
	var p := fa.wagen._basis + Vector2(1.5, 2.5) * fa.wagen.zelle
	await klick(p, MOUSE_BUTTON_RIGHT)
	pruefe(fa.rampe.erz == 1, "Rechtsklick zurück auf die Rampe")
	await lege("erz", 1, 2)
	await fahre([2, 3])
	pruefe(haupt._tafel != null, "Fahrt 1 geliefert")
	await knopf("Nochmal")
	await warte(0.5)
	pruefe(fa.phase == "packen" and fa.plan.dinge.size() == 6, "Nochmal behält die Packung")
	var vorher := fa.plan.dinge.size()
	await maus(fa.wagen._basis + Vector2(0.5, 1.5) * fa.wagen.zelle)
	await warte(0.7)
	await foto("hinweis_wagen")
	await klick(fa.wagen._basis + Vector2(0.5, 1.5) * fa.wagen.zelle, MOUSE_BUTTON_RIGHT)
	var st := InputEventKey.new()
	st.keycode = KEY_Z
	st.ctrl_pressed = true
	st.pressed = true
	Input.parse_input_event(st)
	await warte(0.2)
	pruefe(fa.plan.dinge.size() == vorher, "Rückgängig")
	await fahre([])
	await knopf("Weiter")
	for n in haupt.fahrten.size() - 1:
		await warte(0.5)
		var r := RandomNumberGenerator.new()
		r.seed = 40 + n
		var b: Array = [[0, [], false]]
		for versuch in 5:
			if not b[0][2]:
				b = Loeser.suche(fa.f, r, 2600)
		print("PACKUNG ", b[0])
		await packe(b[1])
		await warte(0.4)
		await foto("gepackt_%d" % (n + 2))
		await fahre([3, 5, 7])
		await knopf("Weiter" if _suche(haupt, "Weiter") else "Nochmal")
	await warte(0.5)
	pruefe(haupt.nr == haupt.fahrten.size(), "Reihe ohne Ende erreicht")
	await foto("reihe")
	await knopf("Losfahren")
	pruefe(fa.phase == "packen", "Leer losfahren geht nicht")
	await lege(fa.seiten.arten()[0], 0, 0)
	await fahre([])
	await knopf("Neue Reihe")
	await warte(0.4)
	pruefe(fa.phase == "packen" and haupt.reihe == 0, "Neue Reihe")
	print("KLICKTEST klicks=%d fehler=%d nr=%d" % [klicks, fehler, haupt.nr])
	print("FOTOS OK %d" % _nr)
	get_tree().quit()
