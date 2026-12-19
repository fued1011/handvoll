extends Control
## Lauf von Titel bis Ergebnis: Gründung, Tage, Abend, Halt.

const T = preload("res://ui/theme.gd")
const Inhalt = preload("res://core/inhalt.gd")
const Lauf = preload("res://core/lauf.gd")
const Abend = preload("res://core/abend.gd")
const Table = preload("res://ui/table.gd")
const Overlay = preload("res://ui/overlay.gd")
const PersonCard = preload("res://ui/person_card.gd")
const Sfx = preload("res://ui/sfx.gd")
const Probe = preload("res://ui/probe.gd")
const Flow = preload("res://ui/flow.gd")
const Kampf = preload("res://ui/kampf.gd")
const Begegnung = preload("res://core/begegnung.gd")
const DorfUi = preload("res://ui/dorf.gd")
const Dorf = preload("res://core/dorf.gd")

var inh: Dictionary
var lauf: RefCounted
var d: RefCounted
var table: Control
var sfx: Node
var flow: RefCounted
var start_ms := 0
var startwert := 0
var offen: Control = null       # die Auswahl, die gerade wartet (für den Durchlauf mit Bildschirmfotos)

func _ready() -> void:
	inh = Inhalt.alles("fruehling")
	var th := Theme.new()                             # Hinweise beim Darüberfahren im Stil des Spiels
	var tb := T.box(Color("1a1410"), T.OCHRE, 3, 8)
	tb.content_margin_left = 14; tb.content_margin_right = 14; tb.content_margin_top = 8; tb.content_margin_bottom = 8
	th.set_stylebox("panel", "TooltipPanel", tb)
	th.set_font("font", "TooltipLabel", T.font(600))
	th.set_font_size("font_size", "TooltipLabel", 19)
	th.set_color("font_color", "TooltipLabel", T.PAPER)
	theme = th
	sfx = Sfx.new()
	add_child(sfx)
	flow = Flow.new()
	flow.main = self
	var args := OS.get_cmdline_user_args()
	_titel()
	if args.size() >= 2 and args[0] == "--fotos":
		var f: Node = load("res://tools/dorflauf.gd").new()
		f.main = self
		f.ordner = args[1]
		add_child(f)

func _leeren() -> void:
	for c in get_children():
		if c != sfx and not c.name.begins_with("Foto"):
			c.queue_free()
	table = null

func _titel() -> void:
	_leeren()
	var back := T.crop("res://art/lagen/wache.jpg", Vector2(1920, 1080), 0.5)
	back.modulate = Color(0.5, 0.44, 0.38)
	add_child(back)
	var t := T.label("HANDVOLL", 150, T.PAPER, 900)
	t.position = Vector2(0, 250); t.size = Vector2(1920, 180)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.label_settings.outline_size = 24
	t.label_settings.outline_color = T.INK
	add_child(t)
	var u := T.label("Versuch · Das Dorf ist die Maschine", 40, T.OCHRE, 800)
	u.position = Vector2(0, 440); u.size = Vector2(1920, 60)
	u.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	u.label_settings.outline_size = 12
	u.label_settings.outline_color = T.INK
	add_child(u)
	var s := T.label("Jede Karte ist ein Mensch.", 26, T.PAPER, 600)
	s.position = Vector2(0, 510); s.size = Vector2(1920, 40)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.label_settings.outline_size = 8
	s.label_settings.outline_color = T.INK
	add_child(s)
	var b := T.button("Ein Dorf gründen", 40, T.RUST)
	b.name = "Start"
	b.position = Vector2(710, 640); b.size = Vector2(500, 110)
	b.pressed.connect(func(): sfx.play("klick"); _dorf_start())
	add_child(b)

func _gruenden() -> void:
	var wahl: Dictionary = await flow.gruendung()
	startwert = int(Time.get_unix_time_from_system()) % 1000000 if not has_node("Fotolauf") else 4711
	lauf = Lauf.neu(inh, wahl.hof, wahl.p1, wahl.p2, startwert)
	start_ms = Time.get_ticks_msec()
	if not has_node("Fotolauf"):                 # der automatische Durchlauf zeichnet nicht auf
		Probe.begin({"seed": startwert, "hof": wahl.hof, "p1": wahl.p1, "p2": wahl.p2})
	_leeren()
	table = Table.new()
	table.sfx = sfx
	table.tag_ende.connect(_abend)
	add_child(table)
	_morgen()

func _morgen() -> void:
	d = lauf.morgen()
	table.start(lauf, d)
	Probe.note("morgen", {"name": d.daten.name}, lauf, d)
	sfx.play("morgen")
	var unter: String = "%s" % d.daten.name
	if lauf.ist_mahlzeit(lauf.tag):
		unter += "  ·  heute Abend wird gegessen"
	T.banner(self, "Tag %d" % lauf.tag, unter, T.SEASON_LIGHT[0], 0.7)

func _abend(feuer_platz: int, scheune_platz: int) -> void:
	var wahlen := {}
	for frage in Abend.fragen(lauf, d):
		wahlen[frage] = await flow.frage(frage)
		Probe.note("wahl", {"frage": frage, "antwort": wahlen[frage]}, lauf, d)
	var vorher: Array = lauf.wund.duplicate()
	var was: Array = Abend.abend(lauf, d, feuer_platz, scheune_platz, wahlen)
	Probe.note("abend", {"feuer": lauf.mensch(lauf.feuer).name if lauf.feuer >= 0 else "", "scheune": lauf.mensch(lauf.gehalten).name if lauf.gehalten >= 0 else "",
		"wunden": was.filter(func(e): return e.art == "wunde").size(), "verloren": lauf.verloren}, lauf, d)
	await flow.abend_zeigen(was, vorher)
	if lauf.verloren:
		_ergebnis(false)
		return
	if lauf.kapitel_vorbei():
		_ergebnis(true)
		return
	if lauf.halt_faellig():
		await flow.halt()
	_morgen()

func _ergebnis(geschafft: bool) -> void:
	Probe.note("ende", {"geschafft": geschafft, "dauer_min": snappedf((Time.get_ticks_msec() - start_ms) / 60000.0, 0.1), "dinge": lauf.hat.keys(), "haeuser": lauf.haeuser.keys()}, lauf)
	Probe.end()
	sfx.play("sieg" if geschafft else "niederlage")
	var nochmal: bool = await flow.ergebnis(geschafft)
	if nochmal:
		_gruenden()
	else:
		_titel()


# ---------- Versuch "Begegnung in Runden" (docs/ENTWURF_TAG.md) ----------

var beg: RefCounted
var kampf: Control

func _kampf_start() -> void:
	var bg: Dictionary = Inhalt.lade("begegnungen")
	var wahl: Dictionary = await flow.gruendung(false, bg.faehig)
	startwert = int(Time.get_unix_time_from_system()) % 1000000 if not has_node("Fotolauf") else 4711
	beg = Begegnung.neu(inh.menschen, bg, wahl.p1, wahl.p2, startwert)
	start_ms = Time.get_ticks_msec()
	if not has_node("Fotolauf"):
		Probe.begin({"seed": startwert, "p1": wahl.p1, "p2": wahl.p2, "fassung": "begegnung"})
	_leeren()
	kampf = Kampf.new()
	kampf.sfx = sfx
	kampf.begegnung_ende.connect(_kampf_weiter)
	add_child(kampf)
	_kampf_naechste()

func _kampf_naechste() -> void:
	beg.naechste()
	kampf.start(beg)
	sfx.play("morgen")
	T.banner(self, beg.g.name, "", T.RUST, 0.8)

func _kampf_weiter() -> void:
	if not beg.verloren and not beg.letzte():
		var l: Dictionary = await flow.lohn(beg)
		beg.nimm(l)
		Probe.note("lohn", {"wahl": l.get("wer", l.get("was", ""))})
		var was: Array = beg.mahlzeit()
		Probe.note("rast", {"essen": beg.essen, "wund": "".join(beg.wund.map(func(x): return str(x)))})
		await flow.rast(beg, was)
		if not beg.verloren:
			_kampf_naechste()
			return
	var geschafft: bool = not beg.verloren
	Probe.note("ende", {"geschafft": geschafft, "dauer_min": snappedf((Time.get_ticks_msec() - start_ms) / 60000.0, 0.1), "gegner": beg.g.name, "runde": beg.runde})
	Probe.end()
	sfx.play("sieg" if geschafft else "niederlage")
	if await flow.kampf_ergebnis(beg, geschafft):
		_kampf_start()
	else:
		_titel()


# ---------- Versuch "Das Dorf ist die Maschine" (docs/ENTWURF_MASCHINE.md) ----------

var dorf: RefCounted
var dorf_ui: Control

func _dorf_start() -> void:
	var dd: Dictionary = Inhalt.lade("dorf")
	var wahl: Dictionary = await flow.gruendung(false, dd.faehig)
	startwert = int(Time.get_unix_time_from_system()) % 1000000 if not has_node("Fotolauf") else 4711
	dorf = Dorf.neu(inh.menschen, dd, wahl.p1, wahl.p2, startwert)
	start_ms = Time.get_ticks_msec()
	if not has_node("Fotolauf"):
		Probe.begin({"seed": startwert, "p1": wahl.p1, "p2": wahl.p2, "fassung": "dorf"})
	_leeren()
	dorf_ui = DorfUi.new()
	dorf_ui.sfx = sfx
	dorf_ui.tag_ende.connect(_dorf_abend)
	dorf_ui.schule_gefragt.connect(_dorf_schule)
	add_child(dorf_ui)
	_dorf_morgen()

func _dorf_morgen() -> void:
	dorf.morgen()
	dorf_ui.start(dorf)
	sfx.play("morgen")
	if dorf.projekt == "" and not dorf.angebot.is_empty():
		dorf_ui.gesperrt = true
		var h: String = await flow.projekt(dorf)
		dorf.waehle_projekt(h)
		Probe.note("projekt", {"haus": h, "tag": dorf.tag})
		dorf_ui.gesperrt = false
		dorf_ui.zeichne()

func _dorf_schule(p: int) -> void:
	var angebot: Array = dorf.schule_angebot()
	var wahl: String = await flow.schule(dorf, angebot)
	dorf_ui.setze(p, "schule", wahl)

func _dorf_abend(feuer: int) -> void:
	var kam: bool = dorf.ueberfall_heute()
	var was: Array = dorf.abend(feuer)
	Probe.note("abend", {"tag": dorf.tag, "essen": dorf.essen, "holz": dorf.holz, "ueberfall": kam, "haeuser": dorf.haeuser, "wund": "".join(dorf.wund.map(func(x): return str(x))),
		"wunden": was.filter(func(e): return e.art == "wunde").size(), "feuer": dorf.mensch(feuer).name if feuer >= 0 else ""})
	if kam:
		await flow.ueberfall(dorf, was)
	else:
		var hungrig: Array = was.filter(func(e): return e.art == "wunde")
		if not hungrig.is_empty():
			sfx.play("wunde")
			T.flash(dorf_ui, T.BLOOD, 0.3)
			var namen: Array = []
			for e in hungrig:
				namen.append(dorf.mensch(e.wer).name + (" †" if e.tot else ""))
			T.floating(dorf_ui.ebene, "Hunger: " + ", ".join(namen), Vector2(620, 560), T.BLOOD.lightened(0.45), 36, 30.0)
			await get_tree().create_timer(1.1).timeout
		else:
			await get_tree().create_timer(0.35).timeout
	if dorf.verloren or dorf.gewonnen:
		Probe.note("ende", {"geschafft": dorf.gewonnen, "tag": dorf.tag, "dauer_min": snappedf((Time.get_ticks_msec() - start_ms) / 60000.0, 0.1)})
		Probe.end()
		sfx.play("sieg" if dorf.gewonnen else "niederlage")
		if await flow.dorf_ergebnis(dorf):
			_dorf_start()
		else:
			_titel()
		return
	if kam:
		var l: Dictionary = await flow.beute_d(dorf)
		dorf.nimm(l)
		Probe.note("beute", {"wahl": l.get("wer", l.art)})
	_dorf_morgen()
