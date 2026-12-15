extends RefCounted
## Spielstile für Messläufe. Sie spielen nur über die Regelschicht.
## zufällig, gierig (stärkster Mensch auf die größte Gefahr) und klug (jeder Zug
## wird mit einem gierig zu Ende gespielten Tag bewertet).

const R = preload("res://core/rules.gd")
const P = preload("res://core/play.gd")
const E = preload("res://core/evening.gd")

static func legal(s: Dictionary) -> Array:
	var out := []
	for id in s.hand:
		for li in range(s.lagen.size()):
			if P.can_play(s, id, li):
				out.append([id, li])
	return out

static func worth(s: Dictionary, id: int) -> int:
	var k: String = s.people[id].k
	if k == "hedda":
		return 4
	if k == "yrsa" and s.people[id].w == 0:
		return -1
	return R.strength(s, id) + s.people[id].aus.size()

static func heal_target(s: Dictionary) -> int:
	var best := -1
	for id in s.hand:
		if s.people[id].w > 0 and s.people[id].k != "yrsa":
			if best < 0 or R.strength(s, id) > R.strength(s, best):
				best = id
	return best

## Löst offene Auswahlen: Neuankömmling und Ausbildung zufällig, Meister nach Wert.
static func resolve(s: Dictionary, smart: bool) -> void:
	var guard := 0
	while s.pending != "" and guard < 6:
		guard += 1
		match s.pending:
			"neu":
				# Wie in den Aufzeichnungen: den Stärksten nehmen, nie ablehnen.
				var bi := R.rnd(s, s.offer.size())
				if smart:
					for i in range(s.offer.size()):
						if _recruit_value(s.offer[i]) > _recruit_value(s.offer[bi]):
							bi = i
				P.choose(s, bi)
			"ausbildung":
				var ai := R.rnd(s, s.offer.size())
				if smart:
					var order := ["jaeger", "zaeh", "pflueger", "vorarbeiter", "verbissen", "flink"]
					for i in range(s.offer.size()):
						if order.find(s.offer[i]) >= 0 and (order.find(s.offer[ai]) < 0 or order.find(s.offer[i]) < order.find(s.offer[ai])):
							ai = i
				P.choose(s, ai)
			"tausch":
				# Früh den Platz eines Einfachen nehmen, später dazunehmen.
				var sw := P.swap_candidates(s)
				P.choose(s, sw[R.rnd(s, sw.size())] if smart and s.day <= 12 else -1)
			"kerbe":
				var kv: Array = R.values(s, s.kerbe_id)
				P.choose(s, (0 if kv[0] >= kv[1] else 1) if smart else R.rnd(s, 2))
			"fort":
				P.choose(s, -1)
			"meister":
				var c := P.master_candidates(s)
				var pick: int = c[R.rnd(s, c.size())]
				if smart:
					for id in c:
						if _master_value(s, id) > _master_value(s, pick):
							pick = id
				P.choose(s, pick)
			"aus_wer":
				var c2 := P.training_candidates(s)
				var pick2: int = c2[R.rnd(s, c2.size())]
				if smart:
					for id in c2:
						if R.strength(s, id) > R.strength(s, pick2):
							pick2 = id
				P.choose(s, pick2)

static func _recruit_value(k: String) -> float:
	var good := {"yrsa": 3.0, "ilse": 2.5, "hedda": 3.0, "bolko": 2.0, "oswin": 2.0, "rik": 1.5, "falk": 1.5, "ansgar": 1.0}
	return float(R.M[k].kampf) + float(R.M[k].arbeit) + float(good.get(k, 0.0))

static func _master_value(s: Dictionary, id: int) -> float:
	var k: String = s.people[id].k
	var good := {"hedda": 5.0, "lene": 4.0, "rik": 3.5, "ottilie": 3.0, "wenzel": 3.0, "falk": 3.0, "ilse": 2.5, "oswin": 2.0, "gret": 2.0, "runa": 2.5, "ansgar": 2.5}
	return float(good.get(k, 0.5)) - 0.4 * R.strength(s, id) + 0.01 * R.rnd(s, 50)

static func do_move(s: Dictionary, m: Array, use: Array, smart: bool, counts: Dictionary = {}) -> void:
	if counts.has("_on"):
		var k: String = s.people[m[0]].k
		counts[k] = int(counts.get(k, 0)) + 1
	P.play(s, m[0], m[1], use, heal_target(s))
	resolve(s, smart)

static func pick_random(s: Dictionary, cands: Array) -> int:
	return cands[R.rnd(s, cands.size())]

static func pick_smart(s: Dictionary, cands: Array) -> int:
	var best := -1
	for id in cands:
		if s.people[id].w == 0 and (best < 0 or worth(s, id) < worth(s, best)):
			best = id
	if best >= 0:
		return best
	best = cands[0]
	for id in cands:
		if worth(s, id) < worth(s, best):
			best = id
	return best

static func fire_smart(s: Dictionary) -> int:
	var best := heal_target(s)
	if best >= 0 and not R.has_lage(s, "frost"):
		return best
	best = -1
	for id in s.hand:
		if s.people[id].w == 0 and (best < 0 or worth(s, id) > worth(s, best)):
			best = id
	return best

static func day_random(s: Dictionary, counts: Dictionary) -> void:
	resolve(s, false)
	while true:
		var moves := legal(s)
		if moves.is_empty():
			break
		do_move(s, moves[R.rnd(s, moves.size())], _all_masters(s) if R.rnd(s, 2) == 1 else [], false, counts)
	var fire := -1
	if not s.hand.is_empty() and R.rnd(s, 2) == 1:
		fire = s.hand[R.rnd(s, s.hand.size())]
	E.run(s, fire, pick_random)

static func _all_masters(s: Dictionary) -> Array:
	var out := []
	for mi in range(s.masters.size()):
		if not (mi in s.masters_used):
			out.append(mi)
	return out

static func _greedy_key(s: Dictionary, m: Array) -> int:
	var lage: Dictionary = s.lagen[m[1]]
	var art := 0
	if lage.art == "gefahr":
		art = 2
	elif lage.art == "arbeit":
		art = 1
	# Zählt, was der Zug auf dieser Lage wirklich senkt (Kampf oder Arbeit), nicht den höheren Wert.
	var eff: int = min(P.amount(s, m[0], m[1]), int(lage.left))
	var done: int = 1 if eff >= int(lage.left) and lage.art == "gefahr" else 0
	return done * 100000 + eff * 1000 + art * 100 + int(lage.left)

static func greedy_rest(s: Dictionary, counts: Dictionary) -> void:
	var guard := 0
	while guard < 20:
		guard += 1
		var moves := legal(s)
		if moves.is_empty():
			break
		var best: Array = moves[0]
		for m in moves:
			if _greedy_key(s, m) > _greedy_key(s, best):
				best = m
		do_move(s, best, [], true, counts)

static func day_greedy(s: Dictionary, counts: Dictionary) -> void:
	resolve(s, true)
	greedy_rest(s, counts)
	E.run(s, fire_smart(s), pick_smart)

## Wert eines Tagesendes: der Abend wird auf einer Kopie gespielt.
static func leaf_value(s: Dictionary) -> float:
	var t: Dictionary = s.duplicate(true)
	E.run(t, fire_smart(t), pick_smart, false)
	if t.lost:
		return -1000.0 + R.score(t)
	var alive := R.living(t)
	var v: float = 4.0 * R.playable_count(t) + 2.0 * alive.size() + 6.0 * t.bosses.size() + 3.0 * t.masters.size()
	for id in alive:
		v -= 1.5 * int(t.people[id].w)
		v += 1.0 * t.people[id].aus.size()
	var need := alive.size()
	var meals_soon := 2.0 if R.days_to_meal(t) <= 1 else 1.0
	v += meals_soon * min(t.food, need) + 0.3 * min(max(t.food - need, 0), need)
	for lage in t.lagen:
		if lage.boss:
			v += 0.7 * (int(lage.full) - int(lage.left))
		elif lage.art == "gefahr":
			v -= 1.5 * int(lage.wunden) + 0.25 * int(lage.left) + (1.0 if lage.k == "brand" else 0.0)
		else:
			v += (0.9 if lage.art == "bau" else (0.8 if lage.art == "gelegenheit" else 0.35)) * (int(lage.full) - int(lage.left))
	return v

## Bester nächster Zug nach dem klugen Bot: [zug, werkstätten] oder [] für "aufhören".
static func best_move(s: Dictionary) -> Array:
	var moves := legal(s)
	if moves.is_empty():
		return []
	var best_v: float = leaf_value(s)
	var best: Array = []
	var best_use: Array = []
	var options: Array = [[]]
	for mi in _all_masters(s):
		options.append([mi])
	for m in moves:
		for use in options:
			if not P.can_play(s, m[0], m[1], use):
				continue
			var t: Dictionary = s.duplicate(true)
			do_move(t, m, use, true)
			greedy_rest(t, {})
			var v: float = leaf_value(t)
			if v > best_v + 0.01:
				best_v = v
				best = m
				best_use = use
	return [best, best_use] if not best.is_empty() else []

## Kluger Bot: probiert jeden Zug (mit und ohne Werkstatt), spielt den Rest gierig
## zu Ende und nimmt den besten. Hört auf, wenn kein Zug den Tag verbessert.
static func day_smart(s: Dictionary, counts: Dictionary, info: Dictionary) -> void:
	resolve(s, true)
	var guard := 0
	while guard < 16:
		guard += 1
		var mv := best_move(s)
		if mv.is_empty():
			break
		do_move(s, mv[0], mv[1], true, counts)
		info.zuege = int(info.get("zuege", 0)) + 1
	# Wahl des nächsten Tages: riskant, solange die Siedlung gesund und satt ist.
	var wund := 0
	for id in R.living(s):
		wund += int(s.people[id].w)
	R.choose_way(s, 1 if wund <= 1 and s.food >= R.living(s).size() / 2 else 0)
	E.run(s, fire_smart(s), pick_smart)
