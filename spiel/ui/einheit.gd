extends Control
## Ein Mensch oder Angreifer auf dem Schlachtfeld: Bild, Angriff, Leben, Schild, Zustände, beim Angreifer Zähler und Absicht.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")
const Daten := preload("res://ui/daten.gd")
const Wappen := preload("res://ui/wappen.gd")

const MASS := Vector2(176, 176)
const ZUSTAND_FARBE := {"brand": Stil.GLUT, "gift": Stil.GIFT, "betaeubt": Stil.STAHL, "wut": Stil.ROT, "gehemmt": Stil.BEIN_MATT, "markiert": Stil.GOLD, "geschuetzt": Stil.STAHL}
## Dauerhafte Eigenschaften, die als Marke an der Einheit stehen.
const EIGENSCHAFT := {"panzer": Stil.STAHL, "wucht": Stil.ROT, "wacht": Stil.GOLD, "dornen": Stil.GRUEN, "doppelschlag": Stil.GOLD, "fernschuss": Stil.GOLD, "standhaft": Stil.BEIN, "brecher": Stil.ROT, "schuetzt": Stil.STAHL}

var e: Dictionary = {}
var feind := false
var uid := 0
var heim := Vector2.ZERO                       # Ruheplatz; Schläge und Wackeln kehren dorthin zurück
var blitz := 0.0: set = _setze_blitz            # 0..1 weißes Aufblitzen beim Treffer
var ruf := 0.0: set = _setze_ruf                # 0..1 goldener Ring (Fähigkeit, Handeln)
var ziel_glanz := 0.0: set = _setze_ziel        # 0..1 gültiges Ziel beim Ziehen
var ziel_zeichen := ""                           # Zeichen über dem Ziel beim Ziehen (Hand = helfen)
var vorschau_leben := -1                        # >= 0: Lebensmarke zeigt "alt › neu"
var vorschau_ende := false                      # fiele bei dieser Handlung
var wartend := false                            # steht in der Reihe hinten: zählt nicht, droht nicht
var vorschau_abtritt := false                    # träte bei "Runde beenden" ab (Vorschau über dem Knopf)
var warnung_tod := false                        # stürbe bei "Runde beenden" endgültig
var vorschau_tod := false                       # stürbe bei der Handlung unter der Maus endgültig
var warnung := false                            # fiele bei "Runde beenden"
var _zeit := 0.0

static func neu(daten: Dictionary, ist_feind: bool) -> Control:
	var n: Control = load("res://ui/einheit.gd").new()
	n.feind = ist_feind
	n.setze(daten)
	return n

func _init() -> void:
	custom_minimum_size = MASS
	size = MASS
	pivot_offset = MASS / 2.0

func setze(daten: Dictionary) -> void:
	e = daten.duplicate(true)
	uid = int(e.get("uid", 0))
	var z: PackedStringArray = ["%s|" % e.get("name", "")]
	var fam: Dictionary = Daten.familie(e.get("familie", ""))
	if not fam.is_empty():
		z.append("%s|%s" % [fam.get("name", ""), fam.get("text", "")])
	if not feind and e.has("ausdauer"):
		z.append(Daten.zeilen(["ausdauer"]))
	if feind and e.has("absicht"):
		var s := Daten.schlagwort("absicht_" + str(e.absicht.get("art", "")))
		if not s.is_empty():
			z.append("%s|%s" % [s.get("name", ""), s.get("text", "")])
	var danach: Variant = e.get("naechste_gestalt")
	if feind and danach is Dictionary and not danach.is_empty():
		var sa := Daten.schlagwort("absicht_" + str(danach.get("absicht", {}).get("art", "")))
		z.append("Danach|%s (%d Leben), beginnt mit %s %d" % [danach.get("name", ""), int(danach.get("leben", 0)), sa.get("name", ""), int(danach.get("absicht", {}).get("wert", 0))])
	var w := Daten.zeilen(e.get("schlagworte", []))
	if w != "":
		z.append(w)
	w = Daten.zeilen(e.get("zustaende", {}).keys())
	if w != "":
		z.append(w)
	tooltip_text = "\n".join(z)
	queue_redraw()

func aendere(felder: Dictionary) -> void:
	for f: String in felder:
		e[f] = felder[f]
	queue_redraw()

func zeige_vorschau(leben: int, ende: bool) -> void:
	if leben != vorschau_leben or ende != vorschau_ende:
		vorschau_leben = leben
		vorschau_ende = ende
		queue_redraw()

func _setze_blitz(v: float) -> void:
	blitz = v
	queue_redraw()

func _setze_ruf(v: float) -> void:
	ruf = v
	queue_redraw()

func _setze_ziel(v: float) -> void:
	ziel_glanz = v
	queue_redraw()

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)

func _dringend() -> bool:
	return feind and not wartend and int(e.get("zaehler", 9)) <= 1 and not e.get("zustaende", {}).has("betaeubt")

func _process(delta: float) -> void:
	if _dringend() or warnung or warnung_tod or vorschau_tod or ziel_glanz > 0.0 or (not feind and e.get("tritt_ab", false)):
		_zeit += delta
		queue_redraw()

func _draw() -> void:
	if e.is_empty():
		return
	var voll := Rect2(Vector2.ZERO, MASS)
	var hart: bool = e.get("hart", false)
	var rand: Color = (Stil.ROT if not hart else Stil.GOLD) if feind else Stil.FAMILIE.get(e.get("familie", ""), Stil.BEIN)
	var puls := 0.5 + 0.5 * sin(_zeit * 7.0)
	if ziel_glanz > 0.0:
		draw_style_box(Stil.kasten(Color(Stil.GOLD, 0.08 * ziel_glanz), Color(Stil.GOLD, (0.5 + 0.4 * puls) * ziel_glanz), 5, 20), voll.grow(10))
	if ruf > 0.0:
		draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Color(Stil.GOLD, ruf), 6, 22), voll.grow(8 + 14 * (1.0 - ruf)))
	if _dringend():
		draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Color(Stil.ROT, 0.35 + 0.5 * puls), 5, 20), voll.grow(5 + 4 * puls))
	var schatten := Stil.kasten(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 14)
	schatten.shadow_color = Color(0, 0, 0, 0.55)
	schatten.shadow_size = 16
	schatten.shadow_offset = Vector2(0, 8)
	draw_style_box(schatten, voll.grow(-6))
	draw_rect(voll.grow(-4), Color("e9dcc0"))
	var ton := Color.WHITE
	if not feind and e.get("frisch", false):
		ton = Color(0.86, 0.87, 0.92)
	if feind and not Wappen.hat_figur(e):
		Wappen.male(self, e, voll.grow(-4))
	else:
		Stil.male_ausschnitt(self, Stil.bild(e.get("bild", "")), voll.grow(-4), 0.1 if not feind else 0.25, ton)
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Stil.TINTE, 7, 14), voll)
	draw_style_box(Stil.kasten(Color(0, 0, 0, 0), rand.darkened(0.05), 4 if not feind and e.get("familie", "") != "" else 3, 12), voll.grow(-2))
	if hart:
		Zeichen.male(self, "krone", Vector2(MASS.x / 2.0, -6), 44, Stil.TINTE)
		Zeichen.male(self, "krone", Vector2(MASS.x / 2.0, -8), 36, Stil.GOLD)
	if blitz > 0.0:
		draw_style_box(Stil.kasten(Color(1, 1, 1, blitz * 0.85), Color(1, 1, 1, blitz), 3, 12), voll)
	# Angriff und Leben (Angreifer zeigen nur Leben: was sie tun, sagt die Absicht)
	if not feind:
		var schlaegt: bool = e.get("schlaegt", false) or not e.has("schlaegt")
		_paar(Vector2(-10, MASS.y - 26), "schwert", Stil.GOLD if schlaegt else Stil.KANTE, str(int(e.get("angriff", 0))), Stil.BEIN if schlaegt else Stil.BEIN_MATT, 86)
	var leben := int(e.get("leben", 0))
	var verletzt := leben < int(e.get("leben_max", leben))
	var lx := MASS.x - 76 if not feind else (MASS.x - 96) / 2.0
	if vorschau_leben >= 0 and vorschau_leben != leben:
		_paar(Vector2(lx - (32 if not feind else 17), MASS.y - 26), "herz", Stil.ROT, "%d›%d" % [leben, vorschau_leben], Stil.GOLD, 130)
	else:
		_paar(Vector2(lx, MASS.y - 26), "herz", Stil.ROT, str(leben), Stil.ROT.lightened(0.4) if verletzt else Stil.BEIN, 86 if not feind else 96)
	# Schild
	var schild := int(e.get("schild", 0))
	if schild > 0:
		var m := Vector2(MASS.x - 6, 18) if not feind else Vector2(MASS.x - 6, 18)
		Zeichen.male(self, "schild", m + Vector2(0, 2), 62, Stil.TINTE)
		Zeichen.male(self, "schild", m, 52, Stil.STAHL)
		Zeichen.schreibe(self, m + Vector2(0, -3), str(schild), 26, Stil.BEIN)
	# Zustände als kleine Marken
	var y := 62.0 if schild > 0 else 14.0
	var zx := MASS.x - (62.0 if schild > 0 else 20.0)        # Angreifer: Zustände als Reihe am oberen Rand
	var zs: Dictionary = e.get("zustaende", {})
	for zn: String in zs:
		var m := Vector2(MASS.x - 4, y + 14) if not feind else Vector2(zx - 8, 26)
		zx -= 44.0
		draw_circle(m, 21, Stil.TINTE)
		draw_circle(m, 18, ZUSTAND_FARBE.get(zn, Stil.KANTE).darkened(0.45))
		Zeichen.male(self, zn, m, 22, ZUSTAND_FARBE.get(zn, Stil.BEIN))
		Zeichen.schreibe(self, m + Vector2(13, 12), str(int(zs[zn])), 19, Stil.BEIN)
		y += 44.0
	_eigenschaften()
	if not feind and e.get("verwundet", false):
		Zeichen.male(self, "wunde", Vector2(MASS.x / 2.0, MASS.y - 6), 32, Stil.TINTE)
		Zeichen.male(self, "wunde", Vector2(MASS.x / 2.0, MASS.y - 6), 24, Stil.ROT)
	if not feind and e.has("ausdauer"):
		_ausdauer(puls)
	if ziel_glanz > 0.0 and ziel_zeichen != "":
		var zm := Vector2(MASS.x / 2.0, -4)
		draw_circle(zm, 30, Stil.TINTE)
		draw_circle(zm, 26, Stil.GOLD)
		Zeichen.male(self, ziel_zeichen, zm, 30, Stil.TINTE)
	if feind:
		_zaehler(puls)
	if vorschau_abtritt and not vorschau_ende:                # Vorschau: tritt ab, Pfeil zum Dorf
		draw_style_box(Stil.kasten(Color(Stil.TINTE, 0.45), Stil.STAHL, 3, 12), voll.grow(-2))
		Zeichen.male(self, "abtritt", MASS / 2.0, 90, Stil.TINTE)
		Zeichen.male(self, "abtritt", MASS / 2.0, 78, Stil.BEIN)
	if vorschau_tod or warnung_tod:                            # endgültiger Tod: schwarz, durchgekreuzt, Schädel groß
		var staerke := 1.0 if vorschau_tod else 0.6 + 0.4 * puls
		draw_style_box(Stil.kasten(Color(0.02, 0.02, 0.03, 0.72 if vorschau_tod else 0.5), Stil.TINTE, 9, 12), voll.grow(3))
		draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Color(Stil.ROT, staerke), 4, 10), voll.grow(-5))
		for kreuz: Array in [[Vector2(16, 16), MASS - Vector2(16, 16)], [Vector2(MASS.x - 16, 16), Vector2(16, MASS.y - 16)]]:
			draw_line(kreuz[0], kreuz[1], Stil.TINTE, 20.0, true)
			draw_line(kreuz[0], kreuz[1], Color(Stil.ROT, staerke), 10.0, true)
		draw_circle(MASS / 2.0, 50, Stil.TINTE)
		Zeichen.male(self, "schaedel", MASS / 2.0 + Vector2(0, -2), 78, Stil.BEIN)
	elif vorschau_ende:
		draw_style_box(Stil.kasten(Color(Stil.ROT_TIEF, 0.55), Stil.ROT, 3, 12), voll.grow(-2))
		Zeichen.male(self, "schaedel", MASS / 2.0 + Vector2(0, -8), 84, Stil.BEIN)
	elif warnung:                                             # fiele bei "Runde beenden": roter Rand, kleiner Schädel
		draw_style_box(Stil.kasten(Color(0, 0, 0, 0), Color(Stil.ROT, 0.5 + 0.5 * puls), 5, 14), voll.grow(1))
		var w := Vector2(MASS.x / 2.0, -2)
		draw_circle(w, 27, Stil.TINTE)
		draw_circle(w, 23, Stil.ROT_TIEF.lerp(Stil.ROT, puls))
		Zeichen.male(self, "schaedel", w, 30, Stil.BEIN)

## Zähler groß oben links, darunter die Absicht (Zeichen und Wert).
func _zaehler(puls: float) -> void:
	var z := int(e.get("zaehler", 0))
	var betaeubt: bool = e.get("zustaende", {}).has("betaeubt")
	var m := Vector2(-14, 26)
	var grund := Stil.ROT_TIEF
	if betaeubt or wartend:
		grund = Stil.KANTE
	elif z <= 1:
		grund = Stil.ROT.lerp(Stil.GLUT, puls * 0.5)
	var r := 36.0 + (3.0 * puls if z <= 1 and not betaeubt and not wartend else 0.0)
	Zeichen.marke(self, m, r, grund, str(z), Stil.BEIN, Stil.TINTE)
	var ab: Dictionary = e.get("absicht", {})
	if ab.is_empty():
		return
	var gleich := z <= 1 and not betaeubt and not wartend                    # handelt bei diesem Rundenende: Absicht größer und rot unterlegt
	var p := Vector2(-74, 70) if gleich else Vector2(-58, 74)
	var mass := Vector2(124, 54) if gleich else Vector2(92, 42)
	draw_style_box(Stil.kasten(Stil.ROT_TIEF.lerp(Stil.TINTE, 0.35 - 0.35 * puls) if gleich else Stil.TINTE, Stil.ROT.lerp(Stil.BEIN, puls * 0.5) if gleich else Stil.KANTE, 3 if gleich else 2, 26), Rect2(p, mass))
	var art: String = ab.get("art", "angriff")
	var zf := Stil.ROT.lightened(0.25) if not gleich else Stil.BEIN
	if art in ["stehlen", "rufen", "staerken", "trommeln", "heilen"]:
		zf = Stil.GOLD
	Zeichen.male(self, art, p + Vector2(mass.y * 0.62, mass.y / 2.0), mass.y * 0.66, zf)
	Zeichen.schreibe(self, p + Vector2(mass.x * 0.68, mass.y / 2.0 - 1), str(int(ab.get("wert", 0))), 36 if gleich else 28, Stil.BEIN, 0)
	_naechste_gestalt()

## Was nach dieser Gestalt kommt: kleine Tafel rechts oben mit dunklem Bild der nächsten Gestalt und ihrer ersten Absicht.
func _naechste_gestalt() -> void:
	var danach: Variant = e.get("naechste_gestalt")
	if not (danach is Dictionary) or danach.is_empty():
		return
	var r := Rect2(MASS.x + 56, 30, 92, 92)                   # ganz in der eigenen Bahn, rechts neben den Eigenschaftsmarken
	Zeichen.male(self, "weiter", Vector2(MASS.x + 38, r.get_center().y), 20, Stil.TINTE)
	Zeichen.male(self, "weiter", Vector2(MASS.x + 38, r.get_center().y), 14, Stil.BEIN)
	draw_rect(r.grow(5), Stil.TINTE)
	draw_rect(r, Color("1a2230"))
	var naechstes := {"id": e.get("id", ""), "bild": danach.get("bild", e.get("bild", ""))}   # eigenes Bild der nächsten Gestalt, sonst das jetzige
	if Wappen.hat_figur(naechstes):
		Stil.male_ausschnitt(self, Stil.bild(naechstes["bild"]), r, 0.2, Color(0.72, 0.76, 0.9), 0.85)
	draw_rect(r, Stil.GOLD.darkened(0.25), false, 2.0)
	var ab: Dictionary = danach.get("absicht", {})
	var p := Rect2(r.position.x - 10, r.end.y - 22, 112, 44)
	draw_style_box(Stil.kasten(Stil.ROT_TIEF.darkened(0.25), Stil.BEIN_MATT, 2, 22), p)
	Zeichen.male(self, str(ab.get("art", "angriff")), p.position + Vector2(30, 22), 28, Stil.BEIN)
	Zeichen.schreibe(self, p.position + Vector2(78, 21), str(int(ab.get("wert", 0))), 30, Stil.BEIN, 0)
	draw_circle(r.position + Vector2(r.size.x, 0), 20, Stil.TINTE)
	Zeichen.male(self, "herz", r.position + Vector2(r.size.x, 0), 30, Stil.ROT)
	Zeichen.schreibe(self, r.position + Vector2(r.size.x, -2), str(int(danach.get("leben", 0))), 18, Stil.BEIN)

func _paar(p: Vector2, z: String, zf: Color, wert: String, wf: Color, breit: float) -> void:
	draw_style_box(Stil.kasten(Stil.TINTE, Stil.KANTE, 2, 20), Rect2(p, Vector2(breit, 42)))
	Zeichen.male(self, z, p + Vector2(24, 21), 26, zf)
	Zeichen.schreibe(self, p + Vector2(24 + (breit - 24) / 2.0, 20), wert, 30, wf, 0)

## Panzer, Wucht, Wacht, Dornen und Ähnliches als kleine Marken mit Wert: bei eigenen links außen, bei Angreifern rechts unten.
func _eigenschaften() -> void:
	var y := 60.0 if (not feind and e.has("ausdauer")) else 14.0
	if feind:
		y = MASS.y - 66.0
	for wort: String in e.get("schlagworte", []):
		if not EIGENSCHAFT.has(wort):
			continue
		var m := Vector2(-6, y + 14) if not feind else Vector2(MASS.x + 4, y)
		var f: Color = EIGENSCHAFT[wort]
		draw_circle(m, 22, Stil.TINTE)
		draw_circle(m, 19, Stil.TAFEL)
		draw_arc(m, 19, 0, TAU, 24, f, 2.0, true)
		Zeichen.male(self, wort, m, 22, f)
		var w := int(e.get(wort, 0))
		if w == 0 and not e.has(wort):
			w = Daten.wert(e, wort, feind)
		if w > 0:
			Zeichen.schreibe(self, m + Vector2(15, 13), str(w), 20, Stil.BEIN)
		y += 46.0 if not feind else -46.0

## Ausdauer: die eine Zahl am Menschen, oben links. Wer am Ende dieser Runde abtritt, dessen Marke leuchtet und zeigt zum Dorf.
func _ausdauer(puls: float) -> void:
	var a := int(e.get("ausdauer", 0))
	var geht: bool = e.get("tritt_ab", false)
	var m := Vector2(-4, 6)
	if geht:
		draw_circle(m, 34.0 + 4.0 * puls, Color(Stil.BEIN, 0.25 + 0.25 * puls))
	draw_circle(m + Vector2(0, 3), 29, Color(0, 0, 0, 0.45))
	draw_circle(m, 29, Stil.TINTE)
	draw_circle(m, 25, Stil.BEIN.lerp(Stil.GOLD, puls) if geht else Color("2f4a63"))
	draw_arc(m, 25, 0, TAU, 28, Stil.BEIN if geht else Stil.STAHL, 2.0, true)
	Zeichen.male(self, "abtritt" if geht else "uhr", m + Vector2(-9, 0), 20 if geht else 18, Stil.TINTE if geht else Stil.STAHL)
	Zeichen.schreibe(self, m + Vector2(10, -1), str(a), 28, Stil.TINTE if geht else Stil.BEIN, 0 if geht else -1)
