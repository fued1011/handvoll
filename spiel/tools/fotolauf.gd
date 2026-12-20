extends Node
## Durchlauf mit echten Mausereignissen und Bildschirmfotos. Start: godot --path spiel -- --fotos <ordner>
## Lauf 1: niemand spielt Karten (Dorf wird getroffen, Niederlage, Neustart). Danach Läufe mit dem Bot des Kerns,
## bis jede Station bedient wurde. Erfolgsmarken: KLICKTEST ... fehler=0 und FOTOS OK n.

const BotKampf := preload("res://core/bot_kampf.gd")
const Einheit := preload("res://ui/einheit.gd")
const Karte := preload("res://ui/karte.gd")
const Kampf := preload("res://ui/kampf.gd")
const Raster := preload("res://ui/raster.gd")
const Vorfuehrung := preload("res://ui/vorfuehrung.gd")
const Inhalt := preload("res://core/inhalt.gd")

const ALLE: Array[String] = ["anfuehrer", "weg", "kampf", "beute", "haus", "mahlzeit", "zuzug", "schmiede", "rast", "ereignis", "haendler", "ende"]

var haupt: Control
var ordner := ""
var fotos := 0
var fehler := 0
var gesehen := {}                     # Namen schon gemachter Fotos
var bedient := {}                     # Phase -> wie oft bedient
var arten := {}                       # Knotenarten, die betreten wurden
var zuege := 0
var runden := 0
var klicks := 0
var bis := 0                          # > 0: nach so vielen Fotos abbrechen (schnelle Sichtprüfung, kein Erfolg)
var ziel_arten := {}                  # Zielarten von Karten, die schon mit der Maus gespielt wurden
var laengste_gegner := 0.0           # längste Gegnerrunde allein (erster Zähler bis Abwerfen)
var gegner_soll: Array = []           # vorgesehene Dauer jeder nicht übersprungenen Gegnerrunde
var gestalt := ""                     # Name der Gestalt des Hauptgegners, um den Phasenwechsel zu erwischen
var laengste_runde := 0.0            # längste nicht übersprungene Gegnerrunde in Sekunden
var folgen := false                   # nur die beiden Bildfolgen aufnehmen (mit --fixed-fps starten)
var abtritte := 0                    # gesehene Abtritte am Rundenende
var schonen := false                  # Dorf vor jedem Kampf auffüllen, damit der Lauf weit kommt (nur für die Abdeckung)

func _ready() -> void:
	name = "Fotolauf"
	load("res://ui/meldung.gd").halte_mal = 5.0
	DirAccess.make_dir_recursive_absolute(ordner)
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--bis" and i + 1 < args.size():
			bis = int(args[i + 1])
		if args[i] == "--folgen":
			folgen = true
	if folgen:
		_folgen.call_deferred()
		return
	_lauf.call_deferred()

func warte(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func foto(n: String, einmal: bool = true, ruhe: int = 24) -> void:
	if einmal and gesehen.has(n):
		return
	gesehen[n] = true
	await warte(ruhe)
	await RenderingServer.frame_post_draw
	fotos += 1
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [ordner, fotos, n])
	print("FOTO %02d_%s" % [fotos, n])
	if bis > 0 and fotos >= bis:
		print("ABBRUCH nach %d Fotos (--bis)" % fotos)
		get_tree().quit()

## Spielkoordinaten (1920×1080) in Fensterkoordinaten: Ereignisse werden vor der Streckung eingespeist.
func _fenster(pos: Vector2) -> Vector2:
	return get_tree().root.get_final_transform() * pos

func _maus(pos: Vector2, gedrueckt: bool, taste: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = taste
	e.pressed = gedrueckt
	e.position = _fenster(pos)
	e.global_position = e.position
	Input.parse_input_event(e)

func _bewege(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = _fenster(pos)
	e.global_position = e.position
	Input.parse_input_event(e)

func klick(pos: Vector2) -> void:
	klicks += 1
	_bewege(pos)
	await warte(3)
	_maus(pos, true)
	await warte(2)
	_maus(pos, false)
	await warte(4)

func zieh(a: Vector2, b: Vector2, bild: String = "") -> void:
	_bewege(a)
	await warte(4)
	_maus(a, true)
	await warte(2)
	for i in 6:
		_bewege(a.lerp(b, (i + 1) / 6.0))
		await warte(1)
	if bild != "":
		await foto(bild, true, 10)
	_maus(b, false)
	await warte(3)

func mitte(c: Control) -> Vector2:
	return c.get_global_rect().get_center()

func pruefe(b: bool, was: String) -> void:
	if not b:
		fehler += 1
		print("FEHLER ", was)

## Wartet, bis die Folgen einer Wahl gezeigt sind. Eine Meldung wird einmal fotografiert und dann weggeklickt.
func ruhig() -> void:
	for i in 600:
		await warte(2)
		if haupt.meldung != null and is_instance_valid(haupt.meldung):
			await warte(4)
			await foto("meldung_%d" % mini(4, gesehen.keys().filter(func(k: String) -> bool: return k.begins_with("meldung")).size()), true, 0)
			await klick(Vector2(960, 1000))
			continue
		if not haupt.beschaeftigt:
			return
	pruefe(false, "Bildschirm bleibt beschäftigt")

func _lauf() -> void:
	var beginn := Time.get_ticks_msec()
	await warte(30)
	await foto("titel")
	await _schau()
	await klick(mitte(haupt.schirm.start))
	await warte(12)
	pruefe(haupt.phase == "anfuehrer", "Titelknopf öffnet die Anführerwahl nicht")
	await _spiele(true)
	if haupt.phase == "ende" and fehler == 0:
		await klick(mitte(haupt.schirm.nochmal))
		await warte(12)
		pruefe(haupt.phase == "anfuehrer", "Neuer Lauf startet nicht")
	schonen = true
	for versuch in 3:
		if fehler > 0 or haupt.phase != "anfuehrer":
			break
		await _spiele(false)
		var fehlt := ALLE.filter(func(p: String) -> bool: return not bedient.has(p))
		if fehlt.is_empty() and arten.has("haupt"):
			break
		if haupt.phase == "ende":
			haupt.fester_startwert += 1
			if haupt.schirm.hoeher != null:                      # nach dem Sieg die nächste Stufe wirklich anklicken
				await klick(mitte(haupt.schirm.hoeher))
				await warte(12)
				pruefe(haupt.phase == "anfuehrer" and int(haupt.lauf.kopf().get("stufe", 0)) > 0, "Nächste Stufe startet nicht")
				print("GEPRUEFT Nächste Stufe, Stufe=", haupt.lauf.kopf().get("stufe", 0))
			else:
				await klick(mitte(haupt.schirm.nochmal))
				await warte(12)
	if haupt.phase == "ende" and haupt.schirm.hoeher != null and fehler == 0:   # nach dem Sieg die nächste Stufe wirklich anklicken
		await foto("ende_sieg_stufe")
		await klick(mitte(haupt.schirm.hoeher))
		await warte(12)
		pruefe(haupt.phase == "anfuehrer" and int(haupt.lauf.kopf().get("stufe", 0)) > 0, "Nächste Stufe startet nicht")
		print("GEPRUEFT Nächste Stufe, Stufe=", haupt.lauf.kopf().get("stufe", 0))
		await foto("anfuehrer_stufe_1")
	var offen := ALLE.filter(func(p: String) -> bool: return not bedient.has(p))
	pruefe(offen.is_empty(), "nicht bedient: %s" % ", ".join(offen))
	pruefe(arten.has("hart"), "kein harter Gegner erreicht")
	pruefe(arten.has("haupt"), "Hauptgegner nicht erreicht")
	for was: String in ["gesperrte_karte", "rechtsklick", "stoss_stapel", "stoss_ablage", "haendler_fortschicken"]:
		pruefe(gesehen.has(was), "nicht geprüft: %s" % was)
	for za: String in ["bahn", "eigener", "angreifer", "keins", "eigener_bahn"]:
		pruefe(ziel_arten.has(za), "keine Karte mit Zielart '%s' gezogen" % za)
	pruefe(ziel_arten.has("abloesen") or ziel_arten.has("hilfe"), "keine Karte auf eine besetzte Bahn gezogen")
	if haupt.stufen().size() > 0:
		pruefe(abtritte > 0, "kein Abtritt am Rundenende gesehen")
	print("ABTRITTE ", abtritte)
	print("STATIONEN ", bedient)
	print("RUNDENZEIT ganze_runde=%.2f s gegnerrunde=%.2f s (nicht übersprungen, bei %d Bildern je Sekunde)" % [laengste_runde, laengste_gegner, int(Engine.get_frames_per_second())])
	gegner_soll.sort()
	if not gegner_soll.is_empty():
		print("GEGNERRUNDE vorgesehen: mittel=%.2f s laengste=%.2f s ueber_2_5=%d von %d" % [gegner_soll[gegner_soll.size() / 2], gegner_soll[-1], gegner_soll.filter(func(x: float) -> bool: return x > 2.5).size(), gegner_soll.size()])
	print("ZEIT sek=%d bilder_je_sek=%.1f" % [(Time.get_ticks_msec() - beginn) / 1000, Engine.get_frames_per_second()])
	print("KLICKTEST klicks=%d zuege=%d runden=%d fehler=%d" % [klicks, zuege, runden, fehler])
	if fehler == 0:
		print("FOTOS OK ", fotos)
	get_tree().quit()

## Spielt einen Lauf bis zum Ende. faul = keine Karten spielen, nur Runden beenden.
func _spiele(faul: bool) -> void:
	for schritt in 400:
		await ruhig()
		if fehler > 3:
			return
		var p: String = haupt.phase
		var s: Control = haupt.schirm
		bedient[p] = int(bedient.get(p, 0)) + 1
		var vorher: int = s.get_instance_id()
		match p:
			"anfuehrer":
				await foto("anfuehrer")
				await klick(mitte(s.felder[1 if faul else 2]))
				if schonen:                                       # je eine Karte jeder Zielart, damit jede Art zu ziehen geprüft wird
					_setze({"karten": ["platzwechsel", "steinwurf", "kriegsrat"]})
					print("SCHONLAUF Karten zugesteckt: platzwechsel, steinwurf, kriegsrat")
			"weg":
				await foto("weg")
				await _weg(s)
			"kampf":
				await _kampf(s, faul)
			"beute":
				await foto("beute")
				if s.mahlzeit != null and not gesehen.has("beute_mahlzeit"):   # über dem Menschen springt die Mahlzeit auf den Stand mit ihm
					_bewege(mitte(s.felder[0]))
					await warte(12)
					pruefe(s.mahlzeit.mit, "Mahlzeitmarke der Beute reagiert nicht auf den Menschen")
					await foto("beute_mahlzeit", true, 4)
					print("GEPRUEFT Mahlzeit in der Beute: %d Essen gegen %d Portionen" % [s.mahlzeit.essen(), s.mahlzeit.portionen()])
				if int(bedient[p]) % 4 == 0:
					await klick(mitte(s.auslassen))
				else:
					await klick(mitte(s.felder[int(bedient[p]) % s.felder.size()]))
			"haus":
				await foto("haus")
				await klick(mitte(s.felder[0]))
			"mahlzeit":
				await foto("mahlzeit")
				await klick(mitte(s.knopf))
				await warte(20)
				await foto("mahlzeit_gegessen", true, 2)
			"zuzug":
				await foto("zuzug")
				var ziel: Control = s.auslassen
				for f: Control in s.felder:
					if f.moeglich and ziel == s.auslassen:
						ziel = f
				var n_vor: int = haupt.lauf.stapel_ansicht().size()
				var gekauft: bool = ziel != s.auslassen
				await klick(mitte(ziel))
				await ruhig()
				if gekauft:
					pruefe(haupt.lauf.stapel_ansicht().size() == n_vor + 1, "Zuzug mit Kauf kam nicht an")
					print("GEPRUEFT Zuzug mit Kauf")
			"schmiede":
				await _bewege_ueber(s.raster.felder[mini(2, s.raster.felder.size() - 1)])
				await foto("schmiede")
				await klick(mitte(s.raster.felder[mini(2, s.raster.felder.size() - 1)]))
			"rast":
				await foto("rast")
				var ziel: Control = null
				for f: Control in s.felder:
					if f.moeglich and ziel == null:
						ziel = f
				await klick(mitte(ziel))
			"ereignis":
				await foto("ereignis")
				var ziel: Control = null
				for a: Control in s.antworten:
					if a.a.get("moeglich", true) and ziel == null:
						ziel = a
				await klick(mitte(ziel))
			"haendler":
				await _haendler(s)
			"ende":
				await warte(30)
				await foto("ende_sieg" if haupt.lauf.ende_ansicht().sieg else "ende_niederlage")
				print("ERGEBNIS sieg=%s reihe=%d" % [haupt.lauf.ende_ansicht().sieg, int(haupt.lauf.ende_ansicht().reihe)])
				return
		await ruhig()
		await warte(4)
		var neu: bool = haupt.schirm == null or haupt.schirm.get_instance_id() != vorher
		pruefe(neu, "Bildschirm '%s' reagiert nicht auf den Klick" % p)
		if not neu:
			return

func _bewege_ueber(c: Control) -> void:
	_bewege(mitte(c))
	await warte(6)

func _weg(s: Control) -> void:
	var l: RefCounted = haupt.lauf
	var wahl := -1
	var beste := -1.0
	var merk := {}
	for id: int in l.moegliche_knoten():
		var wert := _aussicht(s, id, merk)
		if wert > beste:
			beste = wert
			wahl = id
	var art: String = s.knoten[wahl].k.art
	if not gesehen.has("weg_hinweis"):
		_bewege(mitte(s.knoten[wahl]))
		await warte(50)
		await foto("weg_hinweis", true, 2)
	arten[art] = true
	if schonen and art in ["kampf", "hart", "haupt"]:
		l.dorf_leben_max = 150                               # Felder bleiben laut API; der Schonlauf soll den Weg zeigen, nicht die Balance
		l.dorf_leben = 150
		print("SCHONLAUF Dorf vor dem Kampf auf 150 gesetzt (", art, ")")
	if schonen and art in ["haendler", "zuzug"]:
		_setze({"essen": 60})
		print("SCHONLAUF Essen auf 60 gesetzt vor ", art)
	await klick(mitte(s.knoten[wahl]))
	await warte(10)
	pruefe(haupt.phase != "weg" or int(l.weg_ansicht().ort) == wahl, "Knoten %d reagiert nicht" % wahl)
	print("WEG ", art)

## Wie viele noch nicht betretene Knotenarten liegen auf dem besten Weg ab diesem Knoten?
func _aussicht(s: Control, id: int, merk: Dictionary) -> float:
	if merk.has(id):
		return merk[id]
	var k: Dictionary = s.knoten[id].k
	var wert := 0.0
	if not arten.has(k.art):
		wert = 10.0
	elif not k.art in ["kampf", "hart"]:
		wert = 0.5
	var weiter := 0.0
	for nach: Variant in k.nach:
		weiter = maxf(weiter, _aussicht(s, int(nach), merk))
	merk[id] = wert + weiter
	return wert + weiter

## Ein Zug mit einer Zielart, die noch nie mit der Maus gespielt wurde (Bahn, eigener, Angreifer, keins, zwei Schritte).
func _ungepruefter_zug(k: RefCounted) -> Dictionary:
	var kraft := int(k.ansicht().kraft)
	for karte: Dictionary in k.ansicht().hand:
		if not k.kann_spielen(int(karte.uid)):
			continue
		for z: Dictionary in k.gueltige_ziele(int(karte.uid)):
			if not ziel_arten.has(z.get("art", "keins")) and int(z.get("kosten", 0)) <= kraft:
				return {"uid": int(karte.uid), "ziel": z, "karte": karte}
	return {}

## Prüfeinstieg des Kerns, sonst die Felder des Laufs direkt.
func _setze(werte: Dictionary) -> void:
	var l: RefCounted = haupt.lauf
	if l.has_method("pruef_setze"):
		l.pruef_setze(werte)
		return
	if werte.has("dorf_leben"):
		l.dorf_leben = int(werte.dorf_leben)
	if werte.has("essen"):
		l.essen = int(werte.essen)
	for id: String in werte.get("karten", []):
		l.neue_karte(id)

func _bot_zug(k: RefCounted) -> Dictionary:
	var bot: RefCounted = BotKampf.new()
	if bot.has_method("naechster_zug"):
		return bot.call("naechster_zug", k, "voraus")
	return bot.call("_voraus", k)

func _stand(k: RefCounted) -> Array:
	var a: Dictionary = k.ansicht()
	return [a.kraft, a.runde, a.hand.map(func(x: Dictionary) -> int: return int(x.uid)), a.ablage]

func _bereit(s: Control) -> void:
	for i in 900:
		if not is_instance_valid(s) or not s.gesperrt or s.kampf.vorbei():
			return
		await warte(1)

func _kampf(s: Control, faul: bool) -> void:
	var k: RefCounted = haupt.lauf.kampf
	var stufe: String = k.ansicht().get("stufe", "kampf")
	await warte(8)
	if stufe != "kampf":
		await foto("kampf_auftakt_" + stufe, true, 2)
	await _bereit(s)
	await foto("kampf_rundenanfang" if stufe == "kampf" else "kampf_" + stufe)
	if haupt.schau == null and not gesehen.has("stapel"):
		await klick(mitte(haupt.kopf.leute))
		await warte(10)
		pruefe(haupt.schau != null, "Stapelansicht öffnet nicht")
		await foto("stapel")
		if haupt.schau != null:
			await klick(mitte(haupt.schau.zurueck))
			await warte(8)
			pruefe(haupt.schau == null, "Stapelansicht schließt nicht")
	while not k.vorbei():
		if fehler > 3:
			return
		if not faul:
			await _nebenbei(s, k)
		for zug_nr in 12:
			if faul or k.vorbei():
				break
			var zug: Dictionary = _ungepruefter_zug(k)
			if zug.is_empty():
				zug = _bot_zug(k)
			if zug.is_empty():
				break
			await _zug(s, k, zug)
			await _bereit(s)
		if k.vorbei():
			break
		if s.feld.einheiten.size() >= 5:
			await foto("kampf_voll")
		_bewege(mitte(s.knopf))
		await warte(8)
		await foto("kampf_vorschau_runde", true, 4)
		var vr: Dictionary = k.vorschau_runde()
		if vr.get("niederlage", false):
			pruefe(s.gefahr_niederlage and s.feld.dorf.niederlage, "Niederlage droht, wird aber nicht gezeigt")
			await foto("kampf_vorschau_niederlage", true, 6)
		elif not vr.get("tote", []).is_empty():
			await foto("kampf_vorschau_tod", true, 6)
		var gehen: Array = []
		for n: Control in s.feld.einheiten.values():
			if is_instance_valid(n) and not n.feind and n.e.get("tritt_ab", false):
				gehen.append(n.uid)
		if not gehen.is_empty():
			await foto("kampf_vor_abtritt", true, 4)
		var vor := _stand(k)
		await klick(mitte(s.knopf))
		runden += 1
		pruefe(_stand(k) != vor or k.vorbei(), "Runde beenden reagiert nicht")
		var genau: bool = runden <= 3 or not gesehen.has("angriff_dorf") or not gesehen.has("angriff_mensch") or runden % 7 == 0 or stufe != "kampf"
		var t0 := Time.get_ticks_msec()
		for i in 900:                                         # Angriff im Sprung erwischen
			if not s.gesperrt or k.vorbei():
				break
			for n: Control in s.feld.einheiten.values():
				if is_instance_valid(n) and n.feind and n.scale.x > 0.9 and n.position.distance_to(n.heim) > 90.0:
					await foto("angriff_dorf" if int(n.e.get("absicht", {}).get("ziel", 0)) == 0 else "angriff_mensch", true, 0)
				if is_instance_valid(n) and n.feind and n.e.get("hart", false) and stufe == "haupt" and n.e.get("name", "") != gestalt:
					if gestalt != "":
						await foto("phase_" + str(n.e.name).to_lower().replace(" ", "_"), true, 3)
					gestalt = n.e.get("name", "")
				if is_instance_valid(n) and not n.feind and n.position.x < n.heim.x - 50.0 and n.modulate.a < 0.95:
					await foto("abtritt", true, 0)
			if not genau and i == 6:
				await klick(Vector2(1500, 760))                # Rest der Runde überspringen
			await warte(1)
		await _bereit(s)
		for uid: int in gehen:
			if not k.vorbei() and s.feld.einheit(uid) == null:
				abtritte += 1
		if genau and not k.vorbei():
			laengste_runde = maxf(laengste_runde, (Time.get_ticks_msec() - t0) / 1000.0)
			laengste_gegner = maxf(laengste_gegner, s.ablauf.gegner_sek)
			gegner_soll.append(snappedf(s.ablauf.gegner_soll, 0.01))
		if stufe != "kampf" and k.ansicht().runde in [3, 5]:
			await foto("kampf_%s_runde%d" % [stufe, int(k.ansicht().runde)])
	await foto("kampf_ende_" + k.ausgang(), true, 12)
	for i in 300:
		if haupt.phase != "kampf" or haupt.meldung != null:
			break
		await warte(1)

## Einmal je Lauf: Stapel und Ablage im Kampf öffnen, eine nicht spielbare Karte anfassen, ein Ziehen mit Rechtsklick abbrechen.
func _nebenbei(s: Control, k: RefCounted) -> void:
	for stoss: Array in [["stoss_stapel", s.stapel], ["stoss_ablage", s.ablage]]:
		if not gesehen.has(stoss[0]) and stoss[1].anzahl > 0:
			await klick(mitte(stoss[1]))
			await warte(8)
			pruefe(haupt.schau != null, "%s öffnet nicht" % stoss[0])
			await foto(stoss[0])
			if haupt.schau != null:
				var vor := _stand(k)
				await klick(Vector2(960, 950))                   # Klick aufs verdeckte Feld darf nichts greifen
				pruefe(s.zieht == null and _stand(k) == vor, "Feld nimmt Eingaben unter der Stapelansicht an")
				await klick(mitte(haupt.schau.zurueck))
				await warte(8)
				pruefe(haupt.schau == null, "%s schließt nicht" % stoss[0])
	var a: Dictionary = k.ansicht()
	for karte: Dictionary in a.hand:
		if not gesehen.has("gesperrte_karte") and not karte.spielbar:
			gesehen["gesperrte_karte"] = true
			var c: Control = s.hand.knoten(int(karte.uid))
			var vor := _stand(k)
			var p: Vector2 = c.position + Karte.MASS / 2.0
			_bewege(p)
			await warte(4)
			_maus(p, true)
			await warte(3)
			pruefe(s.zieht == null, "nicht spielbare Karte lässt sich greifen")
			_bewege(Vector2(700, 420))
			await warte(2)
			_maus(Vector2(700, 420), false)
			await warte(6)
			pruefe(_stand(k) == vor, "nicht spielbare Karte wurde gespielt")
			print("GEPRUEFT nicht spielbare Karte")
	for karte: Dictionary in a.hand:
		if not gesehen.has("rechtsklick") and karte.spielbar:
			gesehen["rechtsklick"] = true
			var c: Control = s.hand.knoten(int(karte.uid))
			var vor := _stand(k)
			var p: Vector2 = c.position + Karte.MASS / 2.0
			_bewege(p)
			await warte(4)
			_maus(p, true)
			await warte(2)
			_bewege(Vector2(800, 420))
			await warte(3)
			pruefe(s.zieht != null, "Karte lässt sich nicht greifen")
			_maus(Vector2(800, 420), true, MOUSE_BUTTON_RIGHT)
			await warte(2)
			_maus(Vector2(800, 420), false, MOUSE_BUTTON_RIGHT)
			await warte(3)
			pruefe(s.zieht == null, "Rechtsklick bricht das Ziehen nicht ab")
			_maus(Vector2(800, 420), false)
			await warte(8)
			pruefe(_stand(k) == vor, "nach Rechtsklick wurde die Karte doch gespielt")
			print("GEPRUEFT Rechtsklick-Abbruch")

## Spielt einen Zug des Bots mit der Maus: Karte greifen, aufs Ziel ziehen, loslassen.
func _zug(s: Control, k: RefCounted, zug: Dictionary) -> void:
	var c: Control = s.hand.knoten(int(zug.uid))
	pruefe(c != null, "Karte %d liegt nicht in der Hand" % int(zug.uid))
	if c == null:
		return
	var z: Dictionary = zug.ziel
	var ziel := Vector2(820, 420)
	match z.get("art", "keins"):
		"bahn":
			ziel = s.feld.platz_eigen(int(z.bahn)) + Einheit.MASS / 2.0
		"eigener", "angreifer", "eigener_bahn", "hilfe", "abloesen":
			ziel = s.feld.mitte(int(z.uid))
	var vor := _stand(k)
	var von: Vector2 = c.position + Karte.MASS / 2.0
	var bild := ""
	ziel_arten[c.k.ziel_art] = true
	ziel_arten[z.get("art", "keins")] = true
	if z.get("art", "") in ["hilfe", "abloesen"] and not gesehen.has("ziehen_auf_besetzte_bahn"):
		bild = "ziehen_auf_besetzte_bahn"
	if z.get("art", "") == "keins" and not gesehen.has("ziehen_keins"):
		bild = "ziehen_keins"
	if z.get("art", "") in ["bahn", "abloesen"] and not s.feld.erbe[int(z.bahn)].is_empty() and not gesehen.has("ziehen_mit_erbe"):
		bild = "ziehen_mit_erbe"
	elif z.get("art", "") == "bahn" and not gesehen.has("ziehen_mensch"):
		bild = "ziehen_mensch"
	elif z.get("art", "") in ["angreifer", "eigener"] and not gesehen.has("ziehen_befehl"):
		bild = "ziehen_befehl"
	await zieh(von, ziel, bild)
	if z.get("art", "") == "eigener_bahn":
		await foto("zweite_wahl", true, 6)
		await klick(s.feld.platz_eigen(int(z.nach)) + Einheit.MASS / 2.0)
	zuege += 1
	pruefe(_stand(k) != vor or k.vorbei(), "Zug %s kam nicht an" % str(zug.get("karte", {}).get("id", zug.uid)))
	if zuege == 2:
		await foto("kampf_nach_zug", true, 30)

func _haendler(s: Control) -> void:
	await foto("haendler")
	var l: RefCounted = haupt.lauf
	var a: Dictionary = l.haendler_ansicht()
	for i in a.karten.size():
		if a.karten[i].bezahlbar and not a.karten[i].verkauft:
			var n: int = l.stapel_ansicht().size()
			await klick(mitte(s.karten[i]))
			await ruhig()
			pruefe(l.stapel_ansicht().size() == n + 1, "Kauf beim Händler kam nicht an")
			print("GEPRUEFT Kartenkauf")
			break
	s = haupt.schirm
	a = l.haendler_ansicht()
	for i in a.haeuser.size():
		if a.haeuser[i].bezahlbar and not a.haeuser[i].verkauft:
			var n: int = l.haeuser_ansicht().size()
			await klick(mitte(s.haeuser[i]))
			await ruhig()
			pruefe(l.haeuser_ansicht().size() == n + 1, "Hauskauf kam nicht an")
			print("GEPRUEFT Hauskauf")
			break
	s = haupt.schirm
	a = l.haendler_ansicht()
	if a.entfernen.bezahlbar and not a.entfernen.verbraucht:
		await klick(mitte(s.fort))
		await warte(10)
		pruefe(s.auswahl != null, "Fortschicken öffnet keine Auswahl")
		if s.auswahl != null:
			await foto("haendler_fortschicken")
			var n: int = l.stapel_ansicht().size()
			var r: ScrollContainer = s.auswahl.get_node("Raster")
			await klick(mitte(r.felder[r.felder.size() - 1]) if r.felder.size() <= 16 else mitte(r.felder[0]))
			await ruhig()
			pruefe(l.stapel_ansicht().size() == n - 1, "Fortschicken kam nicht an")
			print("GEPRUEFT Fortschicken")
	await foto("haendler_danach")
	await klick(mitte(haupt.schirm.weiter))

## Sichtprüfung mit erfundenen Ständen: volles Feld mit Wartenden, acht Handkarten, lange Namen, alle Karten des Spiels.
func _schau() -> void:
	var k: Control = Kampf.new()
	haupt.add_child(k)
	var a: Dictionary = Vorfuehrung.ansicht()
	k.feld.baue(a)
	k.zeige_gefahr({"dorfschaden": 3, "faellt": [2]})
	k.feld.dorf.zermuerbung = 2
	k.hand.setze(a.hand, 2)
	k.kraft.naechste = 1
	k.kraft.setze(2, 4)
	k.stapel.setze(14)
	k.ablage.setze(9)
	await warte(30)
	await foto("schau_volles_feld")
	# Vorschau: Kuno (verwundet) stürbe endgültig, Ilse fiele nur; danach dieselbe Runde als Ende des Laufs
	k.zeige_gefahr({"dorfschaden": 6, "faellt": [1, 2], "tote": [1]})
	pruefe(k.feld.einheit(1).warnung_tod and k.feld.einheit(2).warnung and not k.feld.einheit(2).warnung_tod, "Vorschau unterscheidet Tod und Fall nicht")
	await foto("schau_vorschau_tod")
	k.zeige_gefahr({"dorfschaden": 9, "faellt": [1, 2], "tote": [1], "niederlage": true})
	pruefe(k.feld.dorf.niederlage and k.gefahr_niederlage, "Vorschau zeigt die Niederlage nicht")
	await foto("schau_vorschau_niederlage")
	k.zeige_gefahr({"dorfschaden": 3, "faellt": [2]})
	await warte(4)
	var ruhe: Vector2 = k.hand.karten[2].position
	_bewege(k.hand.karten[2].position + Karte.MASS * 0.39)
	await warte(30)
	pruefe(k.hand.schwebt == k.hand.karten[2] and k.hand.karten[2].position.y < ruhe.y - 60.0 and k.hand.karten[2].scale.x > 1.2, "Karte hebt sich beim Darüberfahren nicht")
	await foto("schau_karte_gehoben", true, 4)
	for n in [7, 9, 12]:                                         # sieben und zehn Karten: nichts verdeckt, nichts abgeschnitten
		var hand: Array = Vorfuehrung.hand(8).slice(0, 7) if n == 7 else (Vorfuehrung.hand(0) + Vorfuehrung.hand(20).slice(0, n - 8))
		_bewege(Vector2(960, 300))
		k.hand.setze(hand, 2)
		await warte(30)
		for c: Control in k.hand.karten:
			var oben: float = c.position.y + Karte.MASS.y / 2.0 - Karte.MASS.y * c.scale.y / 2.0
			pruefe(oben + (206.0 if n >= 9 else Karte.MASS.y) * c.scale.y <= 1080.0, "Handkarte ragt unten aus dem Bild (%d Karten)" % n)
			pruefe(n < 9 or c.eng, "Handkarte nicht in enger Fassung (%d Karten)" % n)
		if n == 12:                                               # auch aus der engen Hand hebt sich die Karte ganz ins Bild
			_bewege(k.hand.karten[5].position + Vector2(40, 60))
			await warte(30)
			pruefe(k.hand.schwebt == k.hand.karten[5] and not k.hand.karten[5].eng, "Karte hebt sich aus der engen Hand nicht")
			await foto("schau_hand_12_gehoben", true, 4)
			_bewege(Vector2(960, 300))
			await warte(20)
		await foto("schau_hand_%d" % n)
	k.hand.setze(a.hand, 2)
	_bewege(k.feld.mitte(1001))
	await warte(60)
	await foto("schau_hinweis_angreifer", true, 2)
	_bewege(Vector2(960, 760))
	k.queue_free()
	await _schau_rest()
	var alle: Array = Inhalt.alle_karten()
	for seite in 2:
		var r: ScrollContainer = Raster.new()
		r.size = Vector2(1920, 1080)
		var hinten := ColorRect.new()
		hinten.color = Color("141a22")
		hinten.size = Vector2(1920, 1080)
		haupt.add_child(hinten)
		haupt.add_child(r)
		var karten: Array = []
		for i in range(seite * 24, mini(alle.size(), seite * 24 + 24)):
			karten.append(Inhalt.karten_ansicht(alle[i], seite == 1 and i % 2 == 0))
		r.setze(karten, 8, 0.95, false)
		await foto("schau_karten_%d" % seite)
		r.queue_free()
		hinten.queue_free()
	await warte(4)

## Einzelbild ohne Wartezeit (für Bildfolgen).
func bild(n: String) -> void:
	await RenderingServer.frame_post_draw
	fotos += 1
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [ordner, n])

## Zwei Bildfolgen mit festem Zeitschritt (Aufruf mit --fixed-fps 30): eine Karte ausspielen, ein Schlag der Angreifer.
func _folgen() -> void:
	load("res://ui/meldung.gd").halte_mal = 0.2
	await warte(40)
	await klick(mitte(haupt.schirm.start))
	await warte(20)
	await klick(mitte(haupt.schirm.felder[1]))
	for i in 200:
		await warte(1)
		if haupt.phase == "weg" and not haupt.beschaeftigt:
			break
	await warte(10)
	var l: RefCounted = haupt.lauf
	await klick(mitte(haupt.schirm.knoten[int(l.moegliche_knoten()[0])]))
	await warte(20)
	var s: Control = haupt.schirm
	var k: RefCounted = l.kampf
	await _bereit(s)
	await warte(10)
	var zug: Dictionary = {}                                 # ein Mensch auf eine freie Bahn
	for karte: Dictionary in k.ansicht().hand:
		for z: Dictionary in k.gueltige_ziele(int(karte.uid)):
			if zug.is_empty() and z.get("art", "") == "bahn" and k.kann_spielen(int(karte.uid)):
				zug = {"uid": int(karte.uid), "ziel": z}
	pruefe(not zug.is_empty(), "Bildfolge: keine Menschenkarte spielbar")
	if not zug.is_empty():
		var c: Control = s.hand.knoten(int(zug.uid))
		var von: Vector2 = c.position + Karte.MASS / 2.0
		var nach: Vector2 = s.feld.platz_eigen(int(zug.ziel.bahn)) + Einheit.MASS / 2.0
		_bewege(von)
		await warte(6)
		await bild("folge_karte_00")
		_maus(von, true)
		await warte(1)
		for i in 5:
			_bewege(von.lerp(nach, (i + 1) / 5.0))
			await warte(2)
			await bild("folge_karte_%02d" % (i + 1))
		_maus(nach, false)
		for i in 8:
			await warte(1)
			await bild("folge_karte_%02d" % (i + 6))
	await _bereit(s)
	await warte(10)
	await klick(mitte(s.knopf))
	var gefunden := false
	for i in 400:                                             # warten, bis ein Angreifer ausholt
		for n: Control in s.feld.einheiten.values():
			if is_instance_valid(n) and n.feind and not n.wartend and n.position.distance_to(n.heim) > 6.0:
				gefunden = true
		if gefunden:
			break
		await warte(1)
	pruefe(gefunden, "Bildfolge: kein Schlag eines Angreifers")
	for i in 16:
		await bild("folge_schlag_%02d" % i)
		await warte(1)
	print("FOLGEN OK %d fehler=%d" % [fotos, fehler])
	get_tree().quit()

## Kopfleiste im Höchstfall, alle Angreifer als Einheiten, alle Häuser als Tafeln.
func _schau_rest() -> void:
	var hinten := ColorRect.new()
	hinten.color = Color("1a2330")
	hinten.size = Vector2(1920, 1080)
	haupt.add_child(hinten)
	var kopf: Control = load("res://ui/kopf.gd").new()
	hinten.add_child(kopf)
	var haeuser: Array = []
	for id: String in Inhalt.tabelle("haeuser"):
		haeuser.append(Inhalt.haus(id))
	kopf.setze({"dorf_leben": 100, "dorf_leben_max": 100, "essen": 188, "menschen": 18, "befehle": 12, "verwundete": 3, "stufe": 4,
		"familien": {"jaeger": 12, "schmiede": 10, "bauern": 11, "raufbolde": 10}}, haeuser)
	kopf.titel.text = "Raubritter mit großem Gefolge  ·  Runde 12"
	await warte(10)
	var ende_links: float = kopf.familien.get_global_rect().end.x
	var anfang_rechts := 1920.0
	for z: Control in kopf.haeuser.get_children():
		anfang_rechts = minf(anfang_rechts, z.get_global_rect().position.x)
	pruefe(ende_links < anfang_rechts, "Kopfleiste: Familien (%d) und Häuser (%d) überlappen" % [int(ende_links), int(anfang_rechts)])
	pruefe(kopf.haeuser.get_global_rect().end.x <= 1800.0, "Kopfleiste: Häuser reichen in die Ton-Schalter")
	print("KOPFLEISTE haeuser=%d links_bis=%d haeuser_ab=%d" % [haeuser.size(), int(ende_links), int(anfang_rechts)])
	var alle: Array = Inhalt.tabelle("angreifer").keys()
	for i in alle.size():
		var roh: Dictionary = Inhalt.angreifer(alle[i])
		var muster: Dictionary = roh.muster[0]
		var e: Control = Einheit.neu({"uid": 2000 + i, "id": alle[i], "name": roh.name, "bild": roh.get("bild", ""), "leben": int(roh.leben), "leben_max": int(roh.leben), "schild": 0,
			"schlagworte": roh.get("schlagworte", []), "zustaende": {}, "zaehler": int(muster.get("zaehler", 2)), "zaehler_max": 2, "hart": roh.get("hart", false),
			"absicht": {"art": muster.art, "wert": int(muster.get("wert", 0)), "ziel": -1}}, true)
		e.position = Vector2(110 + (i % 9) * 200, 150 + (i / 9) * 236)
		hinten.add_child(e)
		var n: Label = load("res://ui/stil.gd").text(roh.name, 18)
		n.position = e.position + Vector2(0, 194)
		hinten.add_child(n)
	await foto("schau_kopfleiste_und_angreifer")
	for c in hinten.get_children():
		if c != kopf:
			c.queue_free()
	for i in haeuser.size():
		var tafel: Control = load("res://ui/haustafel.gd").neu(haeuser[i])
		tafel.scale = Vector2(0.88, 0.88)
		tafel.position = Vector2(50 + (i % 8) * 230, 130 + (i / 8) * 300)
		hinten.add_child(tafel)
	await foto("schau_haeuser")
	for c in hinten.get_children():
		if c != kopf:
			c.queue_free()
	var wahl: Control = load("res://ui/wahl.gd").new()        # Beute: ein Mensch mehr, und das Essen reicht nicht mehr
	var ids: Array = ["lene", "steinwurf", "yrsa"].filter(func(id: String) -> bool: return Inhalt.alle_karten().has(id))
	wahl.setze("res://art/lagen/hof.jpg", "Beute", ids.map(func(id: String) -> Control: return Karte.neu(Inhalt.karten_ansicht(id))), 1.5, [], "Auslassen", {"zeichen": "brot", "text": "+7"})
	wahl.zeige_mahlzeit({"essen": 8, "portionen": 8, "portionen_mit": 9})
	hinten.add_child(wahl)
	hinten.move_child(wahl, 0)
	await warte(30)
	pruefe(wahl.mahlzeit != null and wahl.mahlzeit.reicht(), "Mahlzeitmarke fehlt oder warnt ohne Grund")
	_bewege(mitte(wahl.felder[0]))
	await warte(12)
	pruefe(wahl.mahlzeit != null and wahl.mahlzeit.mit and not wahl.mahlzeit.reicht(), "Mahlzeitmarke warnt nicht über einem Menschen")
	var tafel: Control = wahl.felder[0].inhalt._tafel
	pruefe(tafel != null and not tafel.get_global_rect().intersects(wahl.felder[0].inhalt.get_global_rect()), "Hinweistafel liegt über ihrer Karte")
	await foto("schau_beute_mahlzeit_warnung", true, 4)
	_bewege(mitte(wahl.felder[1]))
	await warte(12)
	pruefe(wahl.mahlzeit != null and not wahl.mahlzeit.mit, "Mahlzeitmarke springt über einem Befehl nicht zurück")
	_bewege(Vector2(960, 1000))
	hinten.queue_free()
	await warte(4)
