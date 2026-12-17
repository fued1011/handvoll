extends SceneTree
# Prüft den Regelkern. Zwei Teile: einzelne Regeln und die Vergleichsläufe des Rechenmodells (tests/gold_fruehling.jsonl,
# erzeugt mit docs/kapitelsim/sim gold 120). Jeder Tag eines Vergleichslaufs ist eine Prüfung.
# Aufruf: godot --headless --path game -s tests/tests.gd      Erfolgsmarke: TESTS OK n/n

const Inhalt = preload("res://core/inhalt.gd")
const Lauf = preload("res://core/lauf.gd")
const Abend = preload("res://core/abend.gd")
const HOEFE := ["speicher", "brunnen", "scheune"]

var n := 0
var bad := 0
var inh: Dictionary

func ok(b: bool, name: String) -> void:
	n += 1
	if not b:
		bad += 1
		print("FEHLER ", name)

func dorf(leute: String, hof: String = "brunnen") -> RefCounted:
	var l = Lauf.neu(inh, hof, "H", "I", 1)
	l.typ = []
	l.wund = []
	l.stapel = []
	l.ablage = []
	for i in leute.length():
		l.typ.append(leute[i])
		l.wund.append(0)
		l.stapel.append(i)
	return l

func tisch(d: RefCounted, g: int, a: int, b: int, z: int) -> void:
	var w := {"G": g, "A": a, "B": b, "Z": z}
	d.rest = w.duplicate()
	d.anfang = w.duplicate()
	d.frist = {}

func zug(d: RefCounted, buchstabe: String, ziel: String, faehre: bool = false) -> bool:
	for i in d.hand.size():
		if d.in_hand[i] and d.lauf.typ[d.hand[i]] == buchstabe:
			return d.tu({"art": "mensch", "platz": i, "ziel": ziel, "faehre": faehre})
	return false

func _init() -> void:
	inh = Inhalt.alles("fruehling")
	regeln()
	gold()
	print("%s %d/%d" % ["TESTS OK" if bad == 0 else "TESTS FEHLGESCHLAGEN", n - bad, n])
	quit()

func regeln() -> void:
	var l = dorf("KTHIF")
	var d = l.morgen()
	ok(d.hand == [0, 1, 2, 3, 4] and d.handlungen == 3 and d.rest["G"] == 4 and d.rest["B"] == 4, "Morgen: Hand und Tisch")
	ok(zug(d, "K", "G") and d.rest["G"] == 2 and d.handlungen == 2, "Knecht kämpft mit 2")
	ok(zug(d, "T", "B") and d.rest["B"] == 2, "Tagelöhnerin arbeitet mit 2")
	ok(not zug(d, "F", "B"), "Falk kann nicht arbeiten")
	ok(zug(d, "F", "G") and d.rest["G"] == 0 and d.essen == 2, "Abschluss der Gefahr gibt 1 Essen")
	ok(not zug(d, "H", "B"), "keine Handlung mehr")
	l = dorf("HKTIF"); d = l.morgen(); tisch(d, 9, 0, 0, 0)
	ok(zug(d, "H", "G") and zug(d, "F", "G") and d.rest["G"] == 0, "Hedda und Falk: 2, dann 3 mal 2 mal 2 = 12")
	l = dorf("IKTTT"); d = l.morgen(); tisch(d, 2, 0, 0, 0)
	ok(zug(d, "I", "G") and d.essen == 4, "Ilse: 1 Essen und 2 dazu")
	l = dorf("UKTTT"); d = l.morgen(); tisch(d, 9, 0, 0, 0); d.handlungen = 0
	ok(zug(d, "U", "G") and d.rest["G"] == 7 and not zug(d, "K", "G"), "Kuno ist auf Gefahr kostenlos")
	l = dorf("OKTTT"); d = l.morgen(); tisch(d, 9, 0, 6, 0); d.handlungen = 1
	ok(zug(d, "K", "G") and zug(d, "O", "G") and d.rest["G"] == 5 and d.handlungen == 0, "Ottilie hilft kostenlos")
	ok(not zug(d, "T", "B"), "danach ist die Handlung weg")
	l = dorf("OKTTT"); d = l.morgen(); tisch(d, 9, 0, 6, 0)
	ok(zug(d, "O", "B") and d.rest["B"] == 3 and d.handlungen == 2, "Ottilie als Erste zahlt, Arbeit 3")
	l = dorf("SKTTT"); d = l.morgen(); tisch(d, 9, 0, 3, 0)
	ok(zug(d, "S", "G") and d.tu({"art": "schieben", "von": "B", "nach": "G"}) and d.rest["B"] == 1 and d.rest["G"] == 10, "Senta lässt einen Punkt stehen")
	ok(not d.tu({"art": "schieben", "von": "G", "nach": "B"}), "Senta schiebt nur einmal")
	l = dorf("SKTTT"); d = l.morgen(); tisch(d, 9, 0, 3, 0)
	ok(zug(d, "S", "G") and zug(d, "K", "G") and not d.tu({"art": "schieben", "von": "G", "nach": "B"}), "Schieben nur direkt nach Senta")
	l = dorf("KTTTT"); d = l.morgen(); tisch(d, 0, 2, 0, 0)
	ok(zug(d, "T", "A") and d.essen == 3, "Versorgung: 1 Essen je Punkt")
	l = dorf("KTTTT"); d = l.morgen(); tisch(d, 0, 1, 0, 0)
	ok(zug(d, "T", "A") and d.essen == 2, "Versorgung: höchstens der Anfangswert")
	l = dorf("KTTTT"); l.haeuser["faehrhaus"] = true; d = l.morgen(); tisch(d, 0, 2, 5, 0)
	ok(zug(d, "T", "A", true) and d.rest["B"] == 3 and d.faehre_weg, "Fährhaus gibt den Arbeitswert weiter")
	l = dorf("KTTTT"); l.hat["rad"] = true; d = l.morgen(); tisch(d, 0, 0, 3, 0)
	ok(d.tu({"art": "rad"}) and d.rest["B"] == 1 and d.handlungen == 3 and not d.tu({"art": "rad"}), "Rad: 2 Arbeit, einmal, kostenlos")
	l = dorf("KKTTT"); d = l.morgen(); tisch(d, 9, 0, 0, 4); d.frist = {"nach": 2, "verdirbt": "Z"}
	ok(zug(d, "K", "G") and zug(d, "K", "G") and d.rest["Z"] == 0 and d.verdorben["Z"] and not d.fertig("Z"), "Frist: Händler reist ab")
	# Abend
	l = dorf("KKTTTHI"); d = l.morgen(); tisch(d, 9, 0, 0, 0); zug(d, "K", "G")
	var was: Array = Abend.abend(l, d, 4, -1)
	ok(was.size() >= 3 and was[0].wer == 0 and was[1].wer == 1 and l.feuer == 4, "Offene Gefahr 7: zwei Wunden, Helfer zuerst, Feuer geschützt")
	ok(l.brunnen_leer and l.wund[0] == 0 and l.verwundet() == 1 and l.ablage == [0, 1, 2, 3], "Brunnen heilt einmal, Hand geht auf die Ablage")
	l = dorf("UKTTTHI"); d = l.morgen(); tisch(d, 3, 0, 0, 0); zug(d, "U", "G")
	Abend.abend(l, d, -1, -1)
	ok(l.verwundet() == 0, "Kuno fängt die Wunde ab")
	l = dorf("KTKTKTHI", "speicher"); l.tag = 3; l.essen = 5; d = l.morgen(); tisch(d, 0, 0, 0, 0)
	Abend.abend(l, d, -1, -1)
	ok(l.essen == 0 and l.verwundet() == 3 and not l.verloren, "Mahlzeit: 8 Portionen, 3 fehlen, 5 Gesunde reichen")
	l = dorf("KTKTKTHI", "speicher"); l.tag = 3; l.essen = 3; d = l.morgen(); tisch(d, 0, 0, 0, 0)
	Abend.abend(l, d, -1, -1)
	ok(l.verloren, "Weniger als die Hälfte gesund: verloren")
	l = dorf("KTKTKTHI", "scheune"); l.wund[0] = 1; l.wund[1] = 1; d = l.morgen(); tisch(d, 0, 0, 0, 0)
	Abend.abend(l, d, 0, 1)
	ok(l.wund[0] == 0 and l.wund[1] == 0 and l.feuer == 0 and l.gehalten == 1, "Scheune: zweiter Feuerplatz")
	d = l.morgen()
	ok(d.hand[0] == 0 and d.hand[1] == 1, "Feuer und Scheune kommen zuerst auf die Hand")
	l = dorf("KTKTKTHI", "speicher"); l.wund[0] = 1; l.stapel = [0, 5, 6, 7, 1, 2, 3, 4]; d = l.morgen(); tisch(d, 3, 0, 0, 0)
	d.helfer["G"] = [0]
	Abend.abend(l, d, -1, -1)
	ok(l.wund[0] == 2 and not l.stapel.has(0) and not l.ablage.has(0), "Tote verlassen Stapel und Ablage")
	l = dorf("KTKTKTHI", "scheune"); l.tag = 3; l.essen = 0; d = l.morgen(); tisch(d, 0, 0, 0, 0)
	Abend.abend(l, d, 0, 1)
	ok(l.wund[0] == 0 and l.wund[1] == 0 and l.gesund() == 2, "Feuer und Scheune schützen vor Hunger")
	l = dorf("KTKTKTHI", "speicher"); l.tag = 6; l.essen = 20; l.wund[3] = 1; l.hat["haendler"] = true; d = l.morgen(); tisch(d, 0, 0, 1, 0); zug(d, "T", "B")
	ok(Abend.fragen(l, d) == ["haendler"], "Händler fragt nach dem Lohn")
	Abend.abend(l, d, -1, -1, {"haendler": "heilung"})
	ok(l.wund[3] == 0 and l.essen == 20 + 2 - 8 and not l.hat.has("haendler"), "Salbe des Händlers heilt, Lager gibt 2 Essen")
	l = dorf("SKTTT"); d = l.morgen(); tisch(d, 9, 0, 3, 0); zug(d, "S", "G")
	ok(not d.tu({"art": "mensch", "platz": 9, "ziel": "G"}) and d.senta_darf, "Abgelehnter Zug nimmt Senta das Schieben nicht")
	l = dorf("HIOUKKKKT"); ok(l.portionen() == 10 and l.noetig() == 5, "Unterhalt: der vierte Besondere isst für zwei")

func gold() -> void:
	var f := FileAccess.open("res://tests/gold_fruehling.jsonl", FileAccess.READ)
	if f == null:
		ok(false, "Vergleichsläufe fehlen")
		return
	var l: RefCounted = null
	var lauf_nr := -1
	var kaputt := false
	while not f.eof_reached():
		var zeile := f.get_line()
		if zeile == "":
			continue
		var j: Dictionary = JSON.parse_string(zeile)
		if j.has("lauf"):
			lauf_nr = int(j.lauf)
			l = Lauf.neu(inh, HOEFE[int(j.hof)], j.p1, j.p2, 1)
			l.stapel = ints(j.start_stapel)
			l.ablage = []
			kaputt = false
			ok(l.essen == int(j.essen), "Lauf %d: Startessen" % lauf_nr)
			continue
		if kaputt:
			continue
		var wo := "Lauf %d Tag %d" % [lauf_nr, int(j.tag)]
		var grund := tag_pruefen(l, j)
		ok(grund == "", "%s: %s" % [wo, grund])
		if grund != "":
			kaputt = true

func ints(a: Array) -> Array:
	var r: Array = []
	for x in a:
		r.append(int(x))
	return r

func tag_pruefen(l: RefCounted, j: Dictionary) -> String:
	if l.stapel != ints(j.stapel_vor):
		return "Stapel %s statt %s" % [l.stapel, ints(j.stapel_vor)]
	if j.misch.size() > 0:
		l.misch_vorgabe = ints(j.misch)
	var d = l.morgen()
	if d.hand != ints(j.hand):
		return "Hand %s statt %s" % [d.hand, ints(j.hand)]
	var r: Array = ints(j.rest)
	if [d.rest["G"], d.rest["A"], d.rest["B"], d.rest["Z"]] != r:
		return "Tisch %s statt %s" % [d.rest, r]
	if d.handlungen != int(j.handlungen) or d.essen != int(j.essen):
		return "Handlungen oder Essen am Morgen"
	if "".join(l.typ) != j.typ or wundtext(l) != j.wund:
		return "Dorf am Morgen %s %s" % ["".join(l.typ), wundtext(l)]
	for z in j.zuege:
		var s: String = z
		var zg := {}
		if s == "rad" or s == "saat" or s == "zahl":
			zg = {"art": s}
		elif s[0] == "s":
			zg = {"art": "schieben", "von": s[1], "nach": s[2]}
		else:
			zg = {"art": "mensch", "platz": int(s[1]), "ziel": s[2], "faehre": s.ends_with("~")}
		if not d.tu(zg):
			return "Zug %s nicht erlaubt" % s
	var ra: Array = ints(j.rest_abend)
	if [d.rest["G"], d.rest["A"], d.rest["B"], d.rest["Z"]] != ra:
		return "Tisch am Abend %s statt %s" % [d.rest, ra]
	if d.handlungen != int(j.handlungen_abend):
		return "Handlungen am Abend %d statt %d" % [d.handlungen, int(j.handlungen_abend)]
	Abend.abend(l, d, int(j.feuer), int(j.scheune), {"saat": int(j.saat_behalten) == 1})
	if l.essen != int(j.essen_abend):
		return "Essen am Abend %d statt %d" % [l.essen, int(j.essen_abend)]
	if wundtext(l) != j.wund_abend:
		return "Wunden am Abend %s statt %s" % [wundtext(l), j.wund_abend]
	var soll: Array = j.hat
	for k in ["rad", "leine", "faehrhaus", "faehrfrau", "saat", "haendler", "lager", "hauptmann", "karren"]:
		var da: bool = l.haeuser.has(k) if k == "faehrhaus" else l.hat.has(k)
		if da != soll.has(k):
			return "Ding %s: %s statt %s" % [k, l.hat.has(k), soll.has(k)]
	if l.brunnen_leer != (int(j.brunnen_leer) == 1) or l.verloren == (int(j.ok) == 1):
		return "Brunnen oder Ausgang"
	if j.zuzug != "":
		l.zuzug(j.zuzug)
	l.weg = int(j.get("weg_danach", l.weg))
	return ""

func wundtext(l: RefCounted) -> String:
	var s := ""
	for w in l.wund:
		s += str(w)
	return s
