extends SceneTree
## Regeltests: godot --headless --path game -s tests/tests.gd

const R = preload("res://core/rules.gd")

var passed := 0
var total := 0

func check(name: String, cond: bool) -> void:
	total += 1
	if cond:
		passed += 1
	else:
		print("FEHLGESCHLAGEN: ", name)

## Spiel mit festgelegter Hand und festgelegten Lagen.
func setup(hand: Array, lagen: Array, food: int = 3) -> Dictionary:
	var s := R.new_game(1)
	s.deck = []; s.discard = []; s.hand = []; s.lagen = []; s.food = food
	for id in range(s.people.size()):
		if s.people[id].k in hand:
			s.hand.append(id)
		else:
			s.deck.append(id)
	for k in lagen:
		s.lagen.append({"k": k, "art": R.L[k].art, "left": int(R.L[k].st), "absorb": 0})
	return s

func pid(s: Dictionary, k: String) -> int:
	for id in range(s.people.size()):
		if s.people[id].k == k:
			return id
	return -1

func add(s: Dictionary, k: String) -> int:
	s.people.append({"k": k, "w": 0, "alive": true})
	s.hand.append(s.people.size() - 1)
	return s.people.size() - 1

func first(_s: Dictionary, c: Array) -> int:
	return c[0]

func _init() -> void:
	R.setup()
	var s := setup(["hedda", "oswin", "rik", "tam", "jorn"], ["pluenderer", "acker"])
	R.play(s, pid(s, "hedda"), 0)
	check("Hedda senkt um 2", s.lagen[0].left == 5)
	R.play(s, pid(s, "rik"), 0)
	check("Rik nach Hedda senkt 8 und erledigt, Lohn 3, Kosten 1", s.lagen.size() == 1 and s.food == 5)
	check("zwei Handlungen verbraucht", s.actions == 1)

	s = setup(["rik", "oswin", "tam", "jorn", "gret"], ["woelfe", "acker"], 0)
	R.play(s, pid(s, "rik"), 0)
	check("Rik ohne Vorrat senkt nur 1", s.lagen[0].left == 4 and s.food == 0)

	s = setup(["tam", "jorn", "oswin", "gret", "rik"], ["acker", "woelfe"])
	R.play(s, pid(s, "tam"), 0)
	R.play(s, pid(s, "jorn"), 0)
	check("zweiter Bruder kostet nichts", s.actions == 2)
	check("Arbeit zahlt je Punkt", s.food == 7)
	R.play(s, pid(s, "oswin"), 0)
	check("Oswin erledigt Acker und zieht nach", s.lagen.size() == 1 and s.hand.size() == 3)
	var s2 := setup(["oswin", "tam", "jorn", "rik", "gret"], ["acker", "woelfe"])
	R.play(s2, pid(s2, "oswin"), 0)
	check("Oswin zieht nicht nach, wenn die Arbeit offen bleibt", s2.lagen.size() == 2 and s2.hand.size() == 4)
	R.play(s2, pid(s2, "tam"), 1)
	check("auf einer Gefahr zieht niemand nach", s2.hand.size() == 3)
	check("Überschuss verfällt", s.food == 9)

	s = setup(["hedda", "mila", "oswin", "tam", "gret"], ["schmiede", "acker"])
	R.play(s, pid(s, "hedda"), 0)
	R.play(s, pid(s, "mila"), 0)
	check("Mila nach Hedda senkt doppelt", s.lagen[0].left == 4)
	R.play(s, pid(s, "oswin"), 0)
	check("Mila gibt die Verdopplung weiter", s.lagen.size() == 1 or s.lagen[0].left == 0)

	s = setup(["yrsa", "gret", "oswin", "tam", "rik"], ["woelfe", "acker"])
	var y := pid(s, "yrsa")
	R.play(s, y, 0)
	check("Yrsa senkt 2 und ist verwundet", s.lagen[0].left == 3 and s.people[y].w == 1)
	check("verwundete Yrsa hat Stärke 5 und bleibt spielbar", R.strength(s, y) == 5 and R.playable(s, y))
	R.evening(s, -1, first, false)
	check("offene Gefahr bleibt gesenkt liegen", s.lagen.size() == 1 and s.lagen[0].left == 3)

	s = setup(["yrsa", "gret", "oswin", "tam", "rik"], ["pluenderer", "acker"])
	y = pid(s, "yrsa")
	s.people[y].w = 1
	R.play(s, y, 1)
	R.evening(s, -1, first, false)
	check("verwundet gespielte Yrsa stirbt an der ersten Abendwunde", not s.people[y].alive and s.deaths == 1)

	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["acker", "brand"])
	var o := pid(s, "oswin")
	s.people[o].w = 1
	check("Verwundete sind nicht spielbar", not R.can_play(s, o, 0))
	R.play(s, pid(s, "gret"), 0, false, o)
	check("Gret heilt, Mensch sofort spielbar", R.can_play(s, o, 0))

	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["pluenderer", "acker"])
	o = pid(s, "oswin")
	s.people[o].w = 1
	R.evening(s, o, first, false)
	check("Feuer heilt und schützt", s.people[o].w == 0 and s.hand == [o])
	var wounded := 0
	for p in s.people:
		wounded += int(p.w)
	check("zwei Wunden verteilt", wounded == 2)

	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["acker"], 5)
	s.day = 3
	R.evening(s, -1, first, false)
	check("Hunger: 3 fehlende Essen sind 3 Wunden", s.food == 0 and s.deaths == 1)
	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["acker"], 3)
	s.day = 3
	R.evening(s, -1, func(t, c): return c.filter(func(id): return t.people[id].w == 0)[0], false)
	check("Niederlage unter fünf Spielbaren", s.lost)

	s = setup(["gret", "oswin", "tam", "jorn", "rik"], ["brand", "acker"], 2)
	R.evening(s, -1, first, false)
	check("Brand ohne Vorrat gibt eine Wunde", s.food == 2 and R.playable_count(s) == 7)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["woelfe", "acker"])
	var ku := add(s, "kuno")
	R.play(s, ku, 0)
	check("Kuno kostet nichts und senkt nicht", s.actions == 3 and s.lagen[0].left == 5)
	R.evening(s, -1, first, false)
	check("Kuno fängt die Wunde ab", R.playable_count(s) == 9)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["brand", "acker"], 1)
	ku = add(s, "kuno")
	R.play(s, ku, 0)
	R.evening(s, -1, first, false)
	check("Kuno fängt auch die Wunde des Brands ab", R.playable_count(s) == 9 and s.food == 1)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["woelfe", "acker"])
	R.evening(s, -1, first, false)
	check("Abendprotokoll nennt Quelle und was liegen bleibt", s.log.size() == 2 and s.log[0].quelle == "woelfe" and s.log[1].art == "bleibt")

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["woelfe", "acker"])
	var bo := add(s, "bolko")
	R.play(s, bo, 0)
	check("Bolko erledigt Wölfe, danach gesperrt", s.lagen.size() == 1 and not R.can_play(s, pid(s, "oswin"), 0))

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["hof", "acker"])
	R.play(s, pid(s, "tam"), 0)
	R.play(s, pid(s, "jorn"), 0)
	check("Hof gibt 2 Essen und eine Handlung", s.food == 5 and s.actions == 3)

	s = setup(["oswin", "tam", "jorn", "rik", "gret"], ["acker"])
	var il := add(s, "wenzel")
	s.deck = [s.deck[0]]
	s.discard = [pid(s, "hedda")] if pid(s, "hedda") != s.deck[0] else [pid(s, "mila")]
	R.play(s, il, 0)
	check("Nachziehen mischt die Ablage sofort", s.hand.size() == 7)

	s = setup(["hedda", "oswin", "tam", "jorn", "rik"], ["schmiede"])
	s.lagen[0].left = 2
	R.play(s, pid(s, "tam"), 0)
	check("fertige Schmiede verlangt einen Meister", s.pending == "meister")
	R.choose(s, pid(s, "gret"))
	check("Meister verlässt den Stapel und ist nicht spielbar", s.master == pid(s, "gret") and not (s.master in s.deck) and not R.playable(s, s.master))
	s.lagen.append({"k": "acker", "art": "arbeit", "left": 6, "absorb": 0})
	R.play(s, pid(s, "oswin"), s.lagen.size() - 1, true)
	check("Schmiede verdoppelt einmal am Tag", s.smith_used and s.lagen.size() == 0)

	s = R.new_game(42)
	check("Tag 1: fünf auf der Hand, drei Lagen, drei Handlungen", s.hand.size() == 5 and s.lagen.size() == 3 and s.actions == 3)
	for i in range(6):
		s.lagen.append({"k": "woelfe", "art": "gefahr", "left": 5, "absorb": 0})
	R.evening(s, -1, first, false)
	s.lost = false
	R.start_day(s)
	check("neue Gefahr kommt nicht über die Tischgrenze hinaus doppelt", s.lagen.size() >= 5)

	if passed == total:
		print("TESTS OK %d/%d" % [passed, total])
	else:
		print("TESTS FEHLER %d/%d" % [passed, total])
	quit()
