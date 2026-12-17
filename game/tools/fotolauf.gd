extends Node
## Durchlauf mit echten Mausereignissen und Bildschirmfotos. Start: godot --path game -- --fotos <ordner>
## Zieht jede Karte mit der Maus, klickt jede Auswahl und jeden Knopf wirklich an. Erfolgsmarke: FOTOS OK.

const Bot = preload("res://core/bot.gd")

var main: Control
var ordner := ""
var fotos := 0
var fehler := 0
var gesehen := {}

func _ready() -> void:
	name = "Fotolauf"
	DirAccess.make_dir_recursive_absolute(ordner)
	_lauf()

func warte(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func foto(n: String) -> void:
	await warte(40)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [ordner, n])
	fotos += 1
	print("FOTO ", n)

func _maus(pos: Vector2, gedrueckt: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = gedrueckt
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)

func _bewege(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)

func klick(pos: Vector2) -> void:
	_bewege(pos)
	await warte(3)
	_maus(pos, true)
	await warte(3)
	_maus(pos, false)
	await warte(6)

func zieh(a: Vector2, b: Vector2, bild: String = "") -> void:
	_bewege(a)
	await warte(2)
	_maus(a, true)
	await warte(2)
	for i in 8:
		_bewege(a.lerp(b, (i + 1) / 8.0))
		await warte(1)
	await warte(2)
	if bild != "":
		await foto(bild)
	_maus(b, false)
	await warte(8)

func mitte(c: Control) -> Vector2:
	return c.global_position + c.size * c.scale / 2.0

func pruefe(b: bool, was: String) -> void:
	if not b:
		fehler += 1
		print("FEHLER ", was)

# Bedient die Auswahl, die gerade offen ist: erste Karte, sonst erster Knopf. nr wählt eine andere.
func waehle(nr: int = 0) -> void:
	var o: Control = main.offen
	await warte(20)
	var titel: String = o.titel
	if not gesehen.has(titel):
		gesehen[titel] = true
		await foto("%02d_%s" % [fotos + 1, titel.to_lower().replace(" ", "_").replace("?", "").replace("ü", "ue").replace("ä", "ae").replace("ö", "oe")])
	var ziel: Control = null
	if o.buttons.get_child_count() > 0:
		ziel = o.buttons.get_child(mini(nr, o.buttons.get_child_count() - 1))
	else:
		ziel = o.row.get_child(mini(nr, o.row.get_child_count() - 1)).get_child(0)
	var kennung: int = o.get_instance_id()
	await klick(mitte(ziel))
	await warte(10)
	var noch_da: bool = main.offen != null and is_instance_valid(main.offen) and main.offen.get_instance_id() == kennung
	pruefe(not noch_da, "Auswahl '%s' reagiert nicht auf den Klick" % titel)
	if noch_da:
		main.offen.choose(0)
		await warte(10)

func _lauf() -> void:
	await warte(40)
	await foto("01_titel")
	await klick(mitte(main.get_node("Start")))
	await warte(20)
	pruefe(main.offen != null, "Titelknopf öffnet die Gründung nicht")
	await _spiele(false)
	# Zweiter Lauf: niemand tut etwas. Zeigt Wunden, Hunger und die Niederlage.
	if fehler == 0 and main.offen != null:
		await klick(mitte(main.offen.buttons.get_child(0)))
		await warte(20)
		gesehen.erase("Abend")
		await _spiele(true)
	print("KLICKTEST zuege=%d schuebe=%d tage=%d fehler=%d" % [zuege, schuebe, tage, fehler])
	if fehler == 0:
		print("FOTOS OK ", fotos)
	get_tree().quit()

var zuege := 0
var tage := 0
var schuebe := 0

func _spiele(faul: bool) -> void:
	var vs := "f" if faul else ""
	var wahl := 0
	var alt: RefCounted = main.lauf
	while main.lauf == alt:
		if main.offen != null:
			await waehle([0, 2, 2][wahl] if not faul else [1, 0, 1][wahl])
			wahl = mini(wahl + 1, 2)
		await warte(5)
	while true:
		await warte(10)
		if fehler > 3:
			break
		if main.offen != null:
			var t: String = main.offen.titel
			if t.contains("geschafft") or t.contains("verloren"):
				await foto("90%s_ergebnis" % vs)
				print("ERGEBNIS ", t)
				break
			if faul and t == "Abend" and main.lauf.verwundet() > 0:
				gesehen.erase("Abend")
			await waehle(0 if not t.contains("Wohin") else 1)
			continue
		var tb: Control = main.table
		if tb == null or tb.gesperrt:
			continue
		await warte(70)
		var d: RefCounted = tb.d
		tage += 1
		if not faul and (main.lauf.tag <= 2 or main.lauf.tag in [4, 7, 8]) or faul and main.lauf.tag in [2, 3]:
			await foto("%02d%s_tag%d_morgen" % [10 + main.lauf.tag * 2, vs, main.lauf.tag])
		for schritt in 12:
			if faul:
				break
			d = tb.d
			var zg: Dictionary = Bot.naechster(d)
			if schuebe == 0 and schritt == 0:                 # einmal Senta zuerst spielen, damit ihr Schieben wirklich geklickt wird
				for platz in d.hand.size():
					var offene := 0
					for z in ["G", "A", "B", "Z"]:
						offene += 1 if d.rest[z] > 0 else 0
					if main.lauf.typ[d.hand[platz]] == "S" and offene >= 2 and d.rest["G"] > 2 and d.vorschau(platz, "G").ok:
						zg = {"art": "mensch", "platz": platz, "ziel": "G"}
			if zg.is_empty():
				break
			var vor := [d.rest.duplicate(), d.handlungen, d.essen]
			if zg.art == "mensch":
				if zuege == 3:
					await zieh(mitte(tb.karten[zg.platz]), mitte(tb.ziele[zg.ziel]), "14_beim_ziehen")
				else:
					await zieh(mitte(tb.karten[zg.platz]), mitte(tb.ziele[zg.ziel]))
			else:
				var knopf: Control = tb.ebene.get_node_or_null("Zahl" if zg.art == "zahl" else "Nutze_" + zg.art)
				pruefe(knopf != null, "Knopf für %s fehlt" % zg.art)
				if knopf == null:
					break
				await klick(mitte(knopf))
			d = tb.d
			pruefe(vor != [d.rest, d.handlungen, d.essen], "Zug %s kam am Tisch nicht an (Tag %d)" % [zg, main.lauf.tag])
			zuege += 1
			if d.senta_darf:                                  # Senta schiebt mit der Maus von Ziel zu Ziel
				var von := ""
				var nach := ""
				for z in ["G", "B", "Z", "A"]:
					if von == "" and d.rest[z] > 1:
						von = z
				for z in ["A", "Z", "B", "G"]:
					if nach == "" and z != von and d.rest[z] > 0:
						nach = z
				if von != "" and nach != "":
					var rv: int = d.rest[von]
					await zieh(mitte(tb.ziele[von]), mitte(tb.ziele[nach]), "15_senta_schiebt" if schuebe == 0 else "")
					pruefe(tb.d.rest[von] < rv, "Sentas Schieben kam nicht an (Tag %d)" % main.lauf.tag)
					schuebe += 1
			if zuege == 2:
				await foto("13_nach_zwei_zuegen")
		d = tb.d
		var f: int = Bot.feuer(d)
		if f >= 0 and not faul:
			await zieh(mitte(tb.karten[f]), mitte(tb.feld_feuer))
			pruefe(tb.feuer_platz == f, "Karte liegt nicht am Feuer (Tag %d)" % main.lauf.tag)
			if tb.feld_scheune != null:
				var g: int = Bot.feuer(d, f)
				if g >= 0:
					await zieh(mitte(tb.karten[g]), mitte(tb.feld_scheune))
					pruefe(tb.scheune_platz == g, "Karte liegt nicht in der Scheune")
		if not faul and (main.lauf.tag <= 2 or main.lauf.tag in [4, 8]):
			await foto("%02d_tag%d_vor_abend" % [11 + main.lauf.tag * 2, main.lauf.tag])
		var tag_vor: int = main.lauf.tag
		await klick(mitte(tb.ebene.get_node("Ende")))
		await warte(10)
		pruefe(main.offen != null or main.lauf.tag != tag_vor, "Tag beenden reagiert nicht (Tag %d)" % tag_vor)
