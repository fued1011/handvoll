extends SceneTree
## Regeltests: godot --headless --path game -s tests/tests.gd

const R = preload("res://core/rules.gd")
const P = preload("res://core/play.gd")
const E = preload("res://core/evening.gd")

var passed := 0
var total := 0

func check(name: String, cond: bool) -> void:
	total += 1
	if cond:
		passed += 1
	else:
		print("FEHLGESCHLAGEN: ", name)

## Spiel mit festgelegter Hand und festgelegten Lagen. Fehlende Leute kommen dazu.
func setup(hand: Array, lagen: Array, food: int = 3, day: int = 1) -> Dictionary:
	var s := R.new_game(1)
	s.day = day
	s.actions = R.actions_per_day(s)
	s.deck = []; s.discard = []; s.hand = []; s.lagen = []; s.food = food; s.pending = ""; s.offer = []
	s.werk_bereit = true
	s.people = []
	for k in ["oswin", "hedda", "rik", "yrsa", "tam", "jorn", "mila", "gret"]:
		R.add_person(s, k, "deck")
		s.pool.erase(k)
	for k in hand:
		if pid(s, k) < 0:
			R.add_person(s, k, "deck")
			s.pool.erase(k)
	for id in range(s.people.size()):
		s.deck.erase(id)
		if s.people[id].k in hand:
			s.hand.append(id)
		else:
			s.deck.append(id)
	for k in lagen:
		s.lagen.append(R.make_lage(s, k))
	return s

func pid(s: Dictionary, k: String) -> int:
	for id in range(s.people.size()):
		if s.people[id].k == k:
			return id
	return -1

func first(_s: Dictionary, c: Array) -> int:
	return c[0]

func unhurt(t: Dictionary, c: Array) -> int:
	for id in c:
		if t.people[id].w == 0:
			return id
	return c[0]

## Eine Nacht ohne Schaden: nur der Gegner bleibt liegen, niemand hungert.
func night(s: Dictionary, keep_boss: bool) -> void:
	s.lagen = s.lagen.filter(func(l): return l.boss and keep_boss)
	if not keep_boss:
		s.lagen = []
	s.food = 30
	E.run(s, -1, unhurt, false)
	s.lost = false
	R.start_day(s)

func _init() -> void:
	R.setup()
	# Die Tests prüfen Regeln, nicht die Abstimmung: feste Zahlen, unabhängig von den Inhaltsdateien.
	R.K.min_spielbar = 5
	R.L.hof.essen = 2
	R.K.rik_betrag = 3
	R.K.kerben = 99
	R.L.woelfe.essen = 2
	R.L.pluenderer.essen = 3
	R.K.esstakt = 3
	R.K.start_wahlen = 1
	for k in R.M:
		R.M[k].kampf = R.M[k].st
		R.M[k].arbeit = R.M[k].st
	var hl := [3, 4, 4, 5]
	for zi in range(4):
		R.K.zeiten[zi].handlungen = hl[zi]
		R.K.zeiten[zi].zweite_gefahr = 0
	R.K.ausbildungen.erase("kraeftig")
	for zi in range(4):
		R.K.zeiten[zi].stufe = zi
	var fest := {"hauptmann": 14, "raubritter": 20, "belagerung": 26, "winterheer": 34}
	for k in fest:
		R.L[k].st = fest[k]
	_fruehling()
	_jahr()
	_neue_leute()
	_zwei_werte()
	if passed == total:
		print("TESTS OK %d/%d" % [passed, total])
	else:
		print("TESTS FEHLER %d/%d" % [passed, total])
	quit()

func _fruehling() -> void:
	var s := setup(["hedda", "oswin", "rik", "tam", "jorn"], ["pluenderer", "acker"])
	P.play(s, pid(s, "hedda"), 0)
	check("Hedda senkt um 2", s.lagen[0].left == 4)
	P.play(s, pid(s, "rik"), 0)
	check("Rik nach Hedda senkt 8 und erledigt, Lohn 3, Kosten 1", s.lagen.size() == 1 and s.food == 5)
	check("zwei Handlungen verbraucht", s.actions == 1)

	s = setup(["rik", "oswin", "tam", "jorn", "gret"], ["woelfe", "acker"], 0)
	P.play(s, pid(s, "rik"), 0)
	check("Rik ohne Vorrat senkt nur 1", s.lagen[0].left == 4 and s.food == 0)

	s = setup(["tam", "jorn", "oswin", "gret", "rik"], ["acker", "woelfe"])
	P.play(s, pid(s, "tam"), 0)
	P.play(s, pid(s, "jorn"), 0)
	check("zweiter Bruder kostet nichts", s.actions == 2)
	check("Arbeit zahlt je Punkt", s.food == 7)
	P.play(s, pid(s, "oswin"), 0)
	check("Oswin erledigt Acker und zieht nach", s.lagen.size() == 1 and s.hand.size() == 3)
	check("Überschuss verfällt", s.food == 9)
	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["acker", "woelfe"])
	P.play(s, pid(s, "oswin"), 0)
	check("Oswin zieht nicht nach, wenn die Arbeit offen bleibt", s.lagen.size() == 2 and s.hand.size() == 4)

	s = setup(["hedda", "mila", "oswin", "tam", "gret"], ["schmiede", "acker"])
	P.play(s, pid(s, "hedda"), 0)
	P.play(s, pid(s, "mila"), 0)
	check("Mila nach Hedda senkt doppelt", s.lagen[0].left == 2)
	P.play(s, pid(s, "oswin"), 0)
	check("Mila gibt die Verdopplung weiter", s.lagen.size() == 1)

	s = setup(["yrsa", "gret", "oswin", "tam", "rik"], ["woelfe", "acker"])
	var y := pid(s, "yrsa")
	P.play(s, y, 0)
	check("Yrsa senkt 2 und ist verwundet", s.lagen[0].left == 3 and s.people[y].w == 1)
	check("verwundete Yrsa hat Stärke 5 und bleibt spielbar", R.strength(s, y) == 5 and R.playable(s, y))
	E.run(s, -1, first, false)
	check("offene Gefahr bleibt gesenkt liegen", s.lagen.size() == 1 and s.lagen[0].left == 3)

	s = setup(["yrsa", "gret", "oswin", "tam", "rik"], ["pluenderer", "acker"])
	y = pid(s, "yrsa")
	s.people[y].w = 1
	P.play(s, y, 1)
	E.run(s, -1, first, false)
	check("verwundet gespielte Yrsa stirbt an der ersten Abendwunde", not s.people[y].alive and s.deaths == 1)

	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["acker", "brand"])
	var o := pid(s, "oswin")
	s.people[o].w = 1
	check("Verwundete sind nicht spielbar", not P.can_play(s, o, 0))
	P.play(s, pid(s, "gret"), 0, [], o)
	check("Gret heilt, Mensch sofort spielbar", P.can_play(s, o, 0))

	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["pluenderer", "acker"])
	o = pid(s, "oswin")
	s.people[o].w = 1
	E.run(s, o, first, false)
	check("Feuer heilt und schützt", s.people[o].w == 0 and s.hand == [o])
	var wounded := 0
	for p in s.people:
		wounded += int(p.w)
	check("zwei Wunden verteilt", wounded == 2)

	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["acker"], 5, 3)
	E.run(s, -1, first, false)
	check("Hunger: 3 fehlende Essen sind 3 Wunden", s.food == 0 and s.deaths == 1)
	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["acker"], 3, 3)
	E.run(s, -1, unhurt, false)
	check("Niederlage unter fünf Spielbaren", s.lost)
	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["acker"], 6, 3)
	E.run(s, -1, unhurt, false)
	check("mit sechs Spielbaren steht die Siedlung noch", not s.lost)

	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["brand", "acker"], 2)
	E.run(s, -1, first, false)
	check("Brand ohne Vorrat gibt eine Wunde", s.food == 2 and R.playable_count(s) == 7)

	s = setup(["oswin", "tam", "jorn", "rik", "gret", "kuno"], ["woelfe", "acker"])
	P.play(s, pid(s, "kuno"), 0)
	check("Kuno kostet auf einer Gefahr nichts und senkt mit seinem Kampf", s.actions == 3 and s.lagen[0].left == 3)
	E.run(s, -1, first, false)
	check("Kuno fängt die Wunde ab", R.playable_count(s) == 9)
	check("Abendprotokoll nennt, was liegen bleibt und was verfällt", s.log.any(func(e): return e.art == "bleibt") and s.log.any(func(e): return e.art == "verfallen"))

	s = setup(["oswin", "tam", "jorn", "rik", "gret", "bolko"], ["woelfe", "acker"])
	P.play(s, pid(s, "bolko"), 0)
	check("Bolko erledigt Wölfe, danach gesperrt", s.lagen.size() == 1 and not P.can_play(s, pid(s, "oswin"), 0))

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["hof", "acker"])
	P.play(s, pid(s, "tam"), 0)
	P.play(s, pid(s, "jorn"), 0)
	check("Hof gibt 2 Essen und eine Handlung", s.food == 5 and s.actions == 3)

	s = setup(["oswin", "tam", "jorn", "rik", "gret", "wenzel"], ["acker"])
	s.discard = [s.deck.pop_back()]
	s.deck = [s.deck[0]]
	P.play(s, pid(s, "wenzel"), 0)
	check("Nachziehen mischt die Ablage sofort", s.hand.size() == 7)

func _jahr() -> void:
	var s := R.new_game(42)
	check("Tag 1: fünf auf der Hand, drei Lagen, drei Handlungen", s.hand.size() == 5 and s.lagen.size() == 3 and s.actions == 3)
	check("24 Tage, Essen an Tag 3", R.days_total() == 24 and R.is_meal_day(3) and not R.is_meal_day(4))
	for d in range(3):
		night(s, false)
	check("Tag 4: der Gegner liegt auf dem Tisch", s.day == 4 and R.has_lage(s, "hauptmann"))
	night(s, true)
	check("an Tag 4 schlägt der Gegner nicht zu", s.log.all(func(e): return e.get("quelle", "") != "hauptmann"))
	night(s, true)
	check("Tag 6: Gegner liegt noch", s.day == 6 and R.has_lage(s, "hauptmann"))
	s.lagen = s.lagen.filter(func(l): return l.boss)
	s.food = 30
	E.run(s, -1, unhurt, false)
	check("am Abend von Tag 6 schlägt er zu und zieht ab", s.log.any(func(e): return e.get("quelle", "") == "hauptmann") and s.log.any(func(e): return e.art == "abzug") and not R.has_lage(s, "hauptmann"))
	s.lost = false
	for p in s.people:
		p.w = 0
	s.pending = ""
	s.zuzug_wartet = false
	R.start_day(s)
	check("Sommer: sechs auf der Hand, vier Handlungen, Zuzug wartet", s.day == 7 and s.hand.size() == 6 and s.actions == 4 and s.pending == "neu")
	var n: int = s.people.size()
	P.choose(s, 0)
	P.choose(s, -1)
	check("Zuzug kommt auf die Ablage", s.people.size() == n + 1 and s.pending == "" and (n in s.discard))
	check("Gefahren im Sommer sind stärker", R.make_lage(s, "woelfe").left == 6)
	check("Vor der Wahl zeigt Kommt keinen veralteten Plan", R.coming(s).is_empty() and s.wege.size() == 2)
	R.choose_way(s, 1)
	check("Nach der Wahl zeigt Kommt die Gefahr von morgen", R.coming(s).size() > 0 and R.coming(s)[0].k == s.wege[1].gefahr)
	s.plan[s.day].dritte = "schmiede"
	R.choose_way(s, 0)
	check("Ein verschobener Bau übersteht die Wahl", s.plan[s.day].dritte == "schmiede")

	# Werkstatt: eine Regel für alle Meister
	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["schmiede", "acker", "pluenderer"])
	s.lagen[0].left = 2
	P.play(s, pid(s, "tam"), 0)
	check("fertige Werkstatt verlangt einen Meister", s.pending == "meister" and s.bau_done == 1)
	P.choose(s, pid(s, "hedda"))
	check("Meisterin verlässt Hand und Stapel, ist nicht spielbar", s.masters == [pid(s, "hedda")] and not (pid(s, "hedda") in s.hand) and not R.playable(s, pid(s, "hedda")))
	P.play(s, pid(s, "oswin"), 1, [0])
	check("mit Hedda als Meisterin senkt der Nächste doppelt", s.double_next and s.masters_used == [0])
	P.play(s, pid(s, "jorn"), 1)
	check("Verdopplung der Werkstatt wirkt auf den nächsten Zug", s.lagen.size() == 1 or s.food >= 8)
	check("Werkstatt nur einmal am Tag", P.usable(s, [0]).is_empty())
	check("Meisterin isst mit", R.living(s).has(pid(s, "hedda")))

	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["pluenderer", "acker"])
	s.masters = [pid(s, "rik")]
	s.hand.erase(pid(s, "rik"))
	P.play(s, pid(s, "tam"), 0, [0])
	check("mit Rik als Meister: Kampf +3 für 1 Essen", s.lagen[0].left == 1 and s.food == 2)

	# Ausbildungen
	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["wanderhaendler", "acker", "woelfe"])
	s.lagen[0].left = 2
	P.play(s, pid(s, "tam"), 0)
	check("Wanderhändler bietet Ausbildungen", s.pending == "ausbildung" and s.offer.size() == 3)
	s.offer = ["flink", "kraeftig", "jaeger"]
	P.choose(s, 0)
	P.choose(s, pid(s, "oswin"))
	check("Ausbildung hängt am Menschen", R.has_aus(s, pid(s, "oswin"), "flink") and s.pending == "")
	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["acker", "woelfe"])
	s.people[pid(s, "oswin")].aus = ["flink"]
	P.play(s, pid(s, "oswin"), 0)
	check("Flink: der Erste des Tages kostet nichts", s.actions == 3)
	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["acker", "woelfe"])
	s.people[pid(s, "tam")].aus = ["vorarbeiter"]
	P.play(s, pid(s, "tam"), 1)
	P.play(s, pid(s, "jorn"), 1)
	check("Vorarbeiter: der Nächste auf derselben Lage senkt 2 mehr", s.lagen.size() == 1)
	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["acker", "woelfe"])
	s.people[pid(s, "oswin")].aus = ["verbissen"]
	s.lagen[1].alt = 1
	check("Verbissen: doppelt auf Lagen von gestern", P.amount(s, pid(s, "oswin"), 1) == 6 and P.amount(s, pid(s, "oswin"), 0) == 3)

	# Jahreszeiten
	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["woelfe"], 20, 13)
	var left: int = s.lagen[0].left
	E.run(s, -1, unhurt)
	s.lost = false
	check("Herbst: liegengebliebene Gefahr wird stärker", s.lagen[0].k == "woelfe" and s.lagen[0].left == left + 1)
	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["frost"], 20, 19)
	var h := pid(s, "hedda")
	s.people[h].w = 1
	E.run(s, h, unhurt, false)
	check("Frost: das Feuer heilt nicht, schützt aber", s.people[h].w == 1)
	s = R.new_game(5)
	check("Winter kennt als Arbeit nur die Jagd", s.plan.slice(18, 24).all(func(p): return p.arbeit == "jagd"))
	s = R.new_game(9)
	var keys: Array = s.people.map(func(p): return p.k)
	check("Start: sechs einfache Leute, Wahl des Ersten wartet", keys.size() == 6 and keys.count("knecht") == 3 and keys.count("tageloehner") == 3 and s.pending == "neu" and s.offer.size() == 3)
	P.choose(s, 0)
	check("Der Gewählte ist am ersten Tag auf der Hand", s.people.size() == 7 and (6 in s.hand) and s.pending == "")
	s = R.new_game(9, false, ["knecht", "tageloehner", "oswin", "hedda", "tam", "jorn", "bolko"])
	var pool: Array = s.pool.duplicate(); pool.sort()
	check("Angebot: nur freigegebene Besondere, keine Einfachen, keine Brüder", pool == ["bolko", "hedda", "oswin"])
	s = R.new_game(9)
	P.choose(s, 0)
	s.day = 3; s.locked = false
	R.start_day(s)
	var before: int = s.people.size()
	check("Zuzug auch an Tag 4", s.day == 4 and s.pending == "neu")
	P.choose(s, -1)
	check("Zuzug darf abgelehnt werden", s.people.size() == before and s.pending == "")

func _neue_leute() -> void:
	var s := setup(["ansgar", "oswin", "tam", "jorn", "rik"], ["pluenderer", "acker"], 20)
	P.play(s, pid(s, "ansgar"), 0)
	E.run(s, -1, unhurt)
	s.lost = false
	check("Ansgar: die Lage sinkt am Morgen noch einmal um 2", s.lagen[0].k == "pluenderer" and s.lagen[0].left == 2)

	s = setup(["runa", "oswin", "tam", "jorn", "rik"], ["acker"], 20)
	var k: String = s.plan[1].gefahr
	var base: int = R.make_lage(s, k).left
	P.play(s, pid(s, "runa"), 0)
	E.run(s, -1, unhurt)
	s.lost = false
	var found := -1
	for lage in s.lagen:
		if lage.k == k:
			found = lage.left
	check("Runa: die Gefahr von morgen kommt um 4 schwächer", found == max(base - 4, 1))

	s = setup(["berta", "oswin", "tam", "jorn", "rik"], ["acker", "woelfe"])
	P.play(s, pid(s, "oswin"), 1)
	P.play(s, pid(s, "berta"), 0)
	check("Berta holt den Vorgänger zurück auf die Hand", pid(s, "oswin") in s.hand and not (pid(s, "oswin") in s.played))
	P.play(s, pid(s, "oswin"), 1)
	check("der Zurückgeholte kann noch einmal gespielt werden", s.lagen.size() == 1 or s.lagen[1].left == 0)

	s = setup(["lene", "oswin", "tam", "jorn", "rik"], ["acker", "woelfe"])
	E.run(s, -1, first)
	check("Lene blieb auf der Hand: morgen zwei mehr", s.hand.size() == R.hand_size(s) + 2 and s.mehr_ziehen == 0)
	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["acker", "woelfe"])
	s.masters = [pid(s, "hedda")]
	s.werk_bereit = false
	check("Werkstatt ruht, bis heute jemand gearbeitet hat", P.usable(s, [0]).is_empty())
	P.play(s, pid(s, "tam"), 0)
	check("Nach Arbeit ist die Werkstatt bereit", P.usable(s, [0]) == [0])
	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["woelfe", "acker"])
	s.people[pid(s, "tam")].aus.append("zaeh")
	s.lagen[0].left = 30
	P.play(s, pid(s, "tam"), 0)
	E.run(s, -1, first, false)
	check("Zäh: die erste Wunde prallt ab", s.people[pid(s, "tam")].w == 0 and s.people[pid(s, "tam")].zaeh_weg)
	s = setup(["lene", "oswin", "tam", "jorn", "rik"], ["acker", "woelfe"])
	P.play(s, pid(s, "oswin"), 0)
	P.play(s, pid(s, "lene"), 0)
	check("Lene als Zweite kostet eine Handlung", s.actions == 1)

	s = setup(["falk", "oswin", "tam", "jorn", "rik"], ["pluenderer", "acker"])
	check("Falk auf frischer Gefahr senkt 2", P.amount(s, pid(s, "falk"), 0) == 2)
	P.play(s, pid(s, "tam"), 0)
	check("Falk: stand dort schon jemand, zählt sein Kampf doppelt", P.amount(s, pid(s, "falk"), 0) == 4)

	s = setup(["falk", "kuno", "tam", "jorn", "rik"], ["pluenderer", "acker"])
	P.play(s, pid(s, "kuno"), 0)
	check("Auch Kuno stand dort: Falk doppelt", P.amount(s, pid(s, "falk"), 0) == 4)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["acker"])
	s.pool = ["bolko", "ilse"]
	s.pending = "meister"
	s.zuzug_wartet = true
	P.choose(s, pid(s, "gret"))
	check("Zuzug wartet auf die Meisterwahl", s.pending == "neu" and s.masters.size() == 1 and s.offer.size() == 2)

	s = setup(["ottilie", "oswin", "tam", "jorn", "rik"], ["fremder", "acker"])
	s.lagen[0].left = 1
	P.play(s, pid(s, "ottilie"), 0)
	check("Ottilie erledigt eine Lage: Handlung zurück", s.actions == 3)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["seuche"], 20, 13)
	E.run(s, -1, func(_t, c): return c[c.size() - 1], false)
	check("Seuche kann jemanden im Stapel treffen", s.log.any(func(e): return e.art == "wunde" and e.quelle == "seuche"))

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["winterheer"], 20, 24)
	s.lagen[0].left = 3
	P.play(s, pid(s, "oswin"), 0)
	E.run(s, -1, unhurt)
	check("Winterheer erledigt, Tag 24 überstanden: gewonnen", s.won and "winterheer" in s.bosses)

func _zwei_werte() -> void:
	R.M.knecht.kampf = 2
	R.M.knecht.arbeit = 1
	var s := setup(["knecht", "oswin", "tam", "jorn", "rik"], ["woelfe", "acker", "fremder"])
	var kn: int = pid(s, "knecht")
	check("Knecht: Kampf zählt gegen Gefahr, Arbeit auf dem Acker, der höhere bei Gelegenheit", P.amount(s, kn, 0) == 2 and P.amount(s, kn, 1) == 1 and P.amount(s, kn, 2) == 2)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["pluenderer", "acker"])
	s.lagen[0].left = 30
	P.play(s, pid(s, "tam"), 0)
	P.play(s, pid(s, "jorn"), 0)
	E.run(s, -1, first, false)
	check("Gefahr trifft, wer dort stand", s.people[pid(s, "tam")].w == 1 and s.people[pid(s, "jorn")].w == 1 and s.people[pid(s, "oswin")].w == 0)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["woelfe", "acker"])
	E.run(s, -1, first, false)
	var hurt: Array = s.people.filter(func(p): return p.w > 0)
	check("Stand niemand dort, trifft es einen von der Hand", hurt.size() == 1 and hurt[0].k in ["oswin", "tam", "jorn", "rik", "gret"])

	R.K.start_wahlen = 2
	s = R.new_game(9)
	P.choose(s, 0)
	check("Start: nach der ersten Wahl kommt die zweite", s.pending == "neu" and s.offer.size() == 3 and s.people.size() == 7)
	P.choose(s, 0)
	check("Start: zwei Gewählte, beide auf der Hand", s.pending == "" and s.people.size() == 8 and (6 in s.hand) and (7 in s.hand))
	R.K.start_wahlen = 1

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["acker"])
	s.pending = "meister"
	s.werkstatt_offen = 1
	P.choose(s, -1)
	check("Meisterwahl darf ausbleiben, die Werkstatt steht leer", s.masters.is_empty() and s.werkstatt_offen == 1 and s.pending == "")
	P.open_master(s)
	P.choose(s, pid(s, "gret"))
	check("Leere Werkstatt später besetzen", s.masters.size() == 1 and s.werkstatt_offen == 0)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["acker"])
	s.pending = "neu"
	s.offer = ["bolko"]
	s.day = 4
	var n: int = R.living(s).size()
	P.choose(s, -2)
	check("Statt aufzunehmen: jemanden fortschicken", s.pending == "fort" and P.dismiss_candidates(s).size() == n)
	P.choose(s, pid(s, "rik"))
	check("Fortgeschickt zählt nicht als Toter", R.living(s).size() == n - 1 and s.deaths == 0 and s.pending == "" and not (pid(s, "rik") in s.hand))

	# Kerben und Platztausch
	R.K.kerben = 2
	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["fremder", "hof", "acker"])
	s.pool = []
	s.lagen[0].left = 1
	s.lagen[1].left = 1
	P.play(s, pid(s, "tam"), 0)
	check("Wer eine Lage erledigt, bekommt eine Kerbe", s.people[pid(s, "tam")].kerben == 1 and s.pending == "")
	P.play(s, pid(s, "jorn"), 1)
	s.people[pid(s, "tam")].kerben = 1
	s.lagen[0].left = 1
	s.hand.append(pid(s, "tam")); s.played.erase(pid(s, "tam")); s.actions = 3
	P.play(s, pid(s, "tam"), 0)
	check("Volle Kerben: Wahl steht an", s.pending == "kerbe" and s.kerbe_id == pid(s, "tam"))
	var before_k: int = R.strength(s, pid(s, "tam"), "gefahr")
	P.choose(s, 0)
	check("Kerben werden zu +1 Kampf", R.strength(s, pid(s, "tam"), "gefahr") == before_k + 1 and s.people[pid(s, "tam")].kerben == 0 and s.pending == "")
	R.K.kerben = 99

	s = setup(["knecht", "oswin", "tam", "jorn", "rik"], ["acker"])
	s.day = 4
	s.pending = "neu"
	s.offer = ["bolko"]
	s.pool = ["bolko"]
	var kn2: int = pid(s, "knecht")
	var at_hand: int = s.hand.find(kn2)
	P.choose(s, 0)
	check("Zuzug: danach die Frage nach dem Platz", s.pending == "tausch" and P.swap_candidates(s) == [kn2])
	var bo: int = pid(s, "bolko")
	P.choose(s, kn2)
	check("Der Neue übernimmt Platz und Stelle des Einfachen", s.hand[at_hand] == bo and not s.people[kn2].alive and s.deaths == 0 and not (bo in s.discard) and s.pending == "")
	s = setup(["knecht", "oswin", "tam", "jorn", "rik"], ["acker"])
	s.day = 4
	s.pending = "neu"; s.offer = ["bolko"]; s.pool = ["bolko"]
	var n3: int = R.living(s).size()
	P.choose(s, 0)
	P.choose(s, -1)
	check("Ohne Tausch: einfach aufgenommen", R.living(s).size() == n3 + 1 and s.pending == "")

	# Wahl des nächsten Tages
	s = R.new_game(5)
	P.choose(s, 0)
	check("Zwei Wege für morgen: ein ruhiger, ein riskanter", s.wege.size() == 2 and s.wege[0].art == "ruhig" and s.wege[1].art == "riskant" and s.weg == -1)
	var plan_alt: Dictionary = s.plan[1].duplicate()
	night(s, false)
	var ks: Array = s.lagen.map(func(l): return l.k)
	check("Ohne Wahl gilt der Plan des Jahres", plan_alt.arbeit in ks)
	s = R.new_game(5)
	P.choose(s, 0)
	var w1: Dictionary = s.wege[1]
	R.choose_way(s, 1)
	night(s, false)
	ks = s.lagen.map(func(l): return l.k)
	var alle := true
	for k in R.way_lagen(w1):
		if not (k in ks):
			alle = false
	check("Gewählter Weg bestimmt die Lagen von morgen", alle and s.weg == -1 and s.wege.size() == 2)
	s = R.new_game(5)
	P.choose(s, 0)
	s.day = 20
	R._offer_ways(s)
	var winter_ok := true
	for e in s.wege:
		for k in R.way_lagen(e):
			if k == "acker" or k == "fischgrund":
				winter_ok = false
	check("Im Winter gibt es auf keinem Weg Feld oder Fischgrund", winter_ok)
