extends Control
## Titelbild: das Dorf am Abend, das Feuer brennt, Funken steigen, drei Menschen als Karten. Wahl der Stufe, Beginn.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Grund := preload("res://ui/grund.gd")
const Karte := preload("res://ui/karte.gd")
const Ton := preload("res://ui/ton.gd")

signal beginnen(stufe: int)
signal beenden

const FEUER := Vector2(1534, 600)      # Feuerkorb im Bild

var start: Button
var ende: Button
var stufe := 0
var stufen_knoepfe: Array[Control] = []
var _karten: Array = []                # [Karte, Ruheort, Phase]
var _funken: Array = []
var _zeit := 0.0
var _feuer: Control
var _stufen: Array = []
var _frei := 0
var _stufenzeile: Control

func _init() -> void:
	size = Vector2(1920, 1080)
	var g: Control = Grund.neu("res://art/lagen/wache.jpg", Color(0, 0, 0, 0.1))
	g.helle = 1.0
	g.buehne = Vector2.ZERO
	g.links_dunkel = 0.6
	add_child(g)
	_feuer = Control.new()
	_feuer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_feuer.draw.connect(_male_feuer)
	add_child(_feuer)
	var x := 140.0
	var i := 0
	for buchstabe in "HANDVOLL":                              # jeder Buchstabe fällt einzeln an seinen Platz
		var l := Stil.text(buchstabe, 150, Stil.BEIN, 900)
		l.label_settings.outline_size = 16
		l.label_settings.outline_color = Stil.TINTE
		l.label_settings.shadow_color = Color(0, 0, 0, 0.6)
		l.label_settings.shadow_size = 24
		l.label_settings.shadow_offset = Vector2(0, 10)
		l.position = Vector2(x, 150)
		l.modulate.a = 0.0
		add_child(l)
		var tw := l.create_tween().set_parallel()
		tw.tween_property(l, "position:y", 330.0, 0.5).set_delay(0.06 * i).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.tween_property(l, "modulate:a", 1.0, 0.15).set_delay(0.06 * i)
		x += Stil.schrift(900).get_string_size(buchstabe, HORIZONTAL_ALIGNMENT_LEFT, -1, 150).x
		i += 1
	var strich := ColorRect.new()
	strich.color = Stil.GOLD
	strich.position = Vector2(148, 520)
	strich.size = Vector2(0, 6)
	add_child(strich)
	strich.create_tween().tween_property(strich, "size:x", 120.0, 0.4).set_delay(0.6)
	var unter := Stil.text("Jede Karte ist ein Mensch deines Dorfes.", 32, Stil.BEIN, 600)
	unter.position = Vector2(146, 550)
	unter.modulate.a = 0.0
	add_child(unter)
	unter.create_tween().tween_property(unter, "modulate:a", 0.85, 0.5).set_delay(0.7)
	_stufenzeile = Control.new()
	_stufenzeile.position = Vector2(146, 636)
	add_child(_stufenzeile)
	start = Stil.knopf("Aufbrechen", true, 34)
	start.position = Vector2(146, 720)
	start.size = Vector2(340, 92)
	start.pressed.connect(func() -> void:
		Ton.spiel("horn", 1.0, -8.0)
		beginnen.emit(stufe))
	add_child(start)
	ende = Stil.knopf("Beenden", false, 24)
	ende.position = Vector2(146, 846)
	ende.size = Vector2(200, 62)
	ende.pressed.connect(func() -> void: beenden.emit())
	add_child(ende)

## Stufen des Spiels als Reihe von Marken: freigeschaltete sind wählbar, die gewählte leuchtet.
func zeige_stufen(stufen: Array, frei: int, gewaehlt: int) -> void:
	_stufen = stufen
	_frei = frei
	stufe = clampi(gewaehlt, 0, maxi(0, frei))
	for k in stufen_knoepfe:
		k.queue_free()
	stufen_knoepfe = []
	if stufen.size() <= 1:
		return
	for i in stufen.size():
		var s: Dictionary = stufen[i]
		var k: Control = load("res://ui/hinweisknoten.gd").new()
		k.size = Vector2(64, 64)
		k.position = Vector2(i * 72, 0)
		k.tooltip_text = "%s|%s" % [s.get("name", "Stufe %d" % i), s.get("text", "")] if i <= frei else "Verschlossen|Gewinne die Stufe davor."
		k.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if i <= frei else Control.CURSOR_ARROW
		k.draw.connect(_male_stufe.bind(k, i))
		k.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and i <= _frei:
				stufe = i
				Ton.spiel("klick")
				for andere in stufen_knoepfe:
					andere.queue_redraw())
		_stufenzeile.add_child(k)
		stufen_knoepfe.append(k)

func _male_stufe(k: Control, i: int) -> void:
	var m := Vector2(32, 32)
	var offen := i <= _frei
	var an := i == stufe
	k.draw_circle(m + Vector2(0, 4), 30, Color(0, 0, 0, 0.5))
	k.draw_circle(m, 30, Stil.TINTE)
	k.draw_circle(m, 25, Stil.GOLD if an else (Stil.TAFEL_HELL if offen else Stil.TAFEL))
	var z: String = _stufen[i].get("zeichen", "")
	if i == 0 or z == "":
		Zeichen.schreibe(k, m + Vector2(0, -1), str(i), 30, Stil.TINTE if an else (Stil.BEIN if offen else Stil.KANTE), 0)
	else:
		Zeichen.male(k, z, m, 28, Stil.TINTE if an else (Stil.BEIN if offen else Stil.KANTE))
	if an:
		k.draw_arc(m, 34, 0, TAU, 40, Stil.GOLD, 3.0, true)

## Drei Karten als Fächer vor dem Feuer. ansichten: Kartenansichten (leer = keine Karten).
func zeige_karten(ansichten: Array) -> void:
	var lage := [[Vector2(1090, 440), -0.2, 1.1], [Vector2(1370, 420), 0.16, 1.1], [Vector2(1220, 380), -0.02, 1.32]]
	for i in mini(3, ansichten.size()):
		var c: Control = Karte.neu(ansichten[i])
		c.position = lage[i][0]
		c.rotation = lage[i][1]
		c.scale = Vector2.ONE * lage[i][2]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		c.modulate.a = 0.0
		c.position += Vector2(0, 120)
		var tw := c.create_tween().set_parallel()
		tw.tween_property(c, "modulate:a", 1.0, 0.3).set_delay(0.5 + 0.12 * i)
		tw.tween_property(c, "position", lage[i][0], 0.5).set_delay(0.5 + 0.12 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.chain().tween_callback(func() -> void: _karten.append([c, lage[i][0], i * 2.1, lage[i][1]]))

func _process(delta: float) -> void:
	_zeit += delta
	for k: Array in _karten:                                  # die Karten schweben leicht
		if is_instance_valid(k[0]):
			k[0].position = k[1] + Vector2(0, 7.0 * sin(_zeit * 1.1 + k[2]))
			k[0].rotation = k[3] + 0.012 * sin(_zeit * 0.8 + k[2])
	if randf() < delta * 26.0:
		_funken.append({"p": FEUER + Vector2(randf_range(-40, 40), -40), "v": Vector2(randf_range(-30, 50), randf_range(-190, -90)), "t": 0.0, "dauer": randf_range(1.2, 3.0), "g": randf_range(2.0, 4.5)})
	for f: Dictionary in _funken:
		f.t += delta
		f.p += (f.v + Vector2(34.0 * sin(_zeit * 2.0 + f.g * 3.0), 0)) * delta
	_funken = _funken.filter(func(f: Dictionary) -> bool: return f.t < f.dauer)
	_feuer.queue_redraw()

## Flackerndes Feuer im Korb, Schein darum, aufsteigende Funken.
func _male_feuer() -> void:
	var c := _feuer
	var p := FEUER
	var flack := 0.5 + 0.5 * sin(_zeit * 9.0) * sin(_zeit * 5.3 + 1.0)
	for r: float in [330.0, 220.0, 130.0]:
		c.draw_circle(p + Vector2(0, -30), r * (0.94 + 0.08 * flack), Color(1.0, 0.55, 0.15, 0.05 + 0.03 * flack))
	for i in 3:
		var z := 16.0 * sin(_zeit * (7.0 + i * 2.3) + i * 2.0)
		var h := 150.0 + 40.0 * sin(_zeit * (5.0 + i) + i)
		var x := (i - 1) * 34.0
		var farbe: Color = [Stil.GLUT, Color("ffb52e"), Color("ffe27a")][i]
		var b := 62.0 - i * 16.0
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(x * 0.5 - b, 10), p + Vector2(x * 0.5 - b * 0.6 + z * 0.3, -h * 0.45), p + Vector2(x + z, -h * (1.0 - i * 0.22)),
			p + Vector2(x * 0.5 + b * 0.6 + z * 0.3, -h * 0.4), p + Vector2(x * 0.5 + b, 10)]), Color(farbe, 0.9))
	for f: Dictionary in _funken:
		var al: float = 1.0 - f.t / f.dauer
		c.draw_circle(f.p, f.g * al + 1.0, Color(1.0, 0.75, 0.3, al))
