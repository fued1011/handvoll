extends RefCounted
## Drei Spielstile für Messläufe. Sie spielen nur über die Regelschicht.

const R = preload("res://core/rules.gd")

static func legal(s: Dictionary) -> Array:
	var out := []
	for id in s.hand:
		for li in range(s.lagen.size()):
			if R.can_play(s, id, li):
				out.append([id, li])
	return out

static func worth(s: Dictionary, id: int) -> int:
	var k: String = s.people[id].k
	if k == "hedda":
		return 4
	if k == "yrsa" and s.people[id].w == 0:
		return -1
	return R.strength(s, id)

static func heal_target(s: Dictionary) -> int:
	var best := -1
	for id in s.hand:
		if s.people[id].w > 0 and s.people[id].k != "yrsa":
			if best < 0 or R.strength(s, id) > R.strength(s, best):
				best = id
	return best

static func _resolve(s: Dictionary, smart: bool) -> void:
	if s.pending == "neu":
		R.choose(s, R.rnd(s, s.offer.size()))
	elif s.pending == "meister":
		var c := R.master_candidates(s)
		var pick: int = c[R.rnd(s, c.size())]
		if smart:
			for id in c:
				if int(R.M[s.people[id].k].st) < int(R.M[s.people[pick].k].st):
					pick = id
		R.choose(s, pick)

static func do_move(s: Dictionary, m: Array, smith: bool, smart: bool, counts: Dictionary = {}) -> void:
	if counts.has("_on"):
		var k: String = s.people[m[0]].k
		counts[k] = int(counts.get(k, 0)) + 1
	R.play(s, m[0], m[1], smith, heal_target(s))
	_resolve(s, smart)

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
	if best >= 0:
		return best
	for id in s.hand:
		if s.people[id].w == 0 and (best < 0 or worth(s, id) > worth(s, best)):
			best = id
	return best

static func day_random(s: Dictionary, counts: Dictionary) -> void:
	for ph in range(R.phases()):
		if ph > 0:
			R.next_phase(s)
		while true:
			var moves := legal(s)
			if moves.is_empty():
				break
			do_move(s, moves[R.rnd(s, moves.size())], R.rnd(s, 2) == 1, false, counts)
	var fire := -1
	if not s.hand.is_empty() and R.rnd(s, 2) == 1:
		fire = s.hand[R.rnd(s, s.hand.size())]
	R.evening(s, fire, pick_random)

static func greedy_phase(s: Dictionary, counts: Dictionary) -> void:
	while true:
		var moves := legal(s)
		if moves.is_empty():
			break
		var best: Array = moves[0]
		for m in moves:
			if _greedy_key(s, m) > _greedy_key(s, best):
				best = m
		do_move(s, best, true, true, counts)

static func day_greedy(s: Dictionary, counts: Dictionary) -> void:
	for ph in range(R.phases()):
		if ph > 0:
			R.next_phase(s)
		greedy_phase(s, counts)
	R.evening(s, fire_smart(s), pick_smart)

static func _greedy_key(s: Dictionary, m: Array) -> int:
	var lage: Dictionary = s.lagen[m[1]]
	var art := 0
	if lage.art == "gefahr":
		art = 2
	elif lage.art == "arbeit":
		art = 1
	return R.strength(s, m[0]) * 1000 + art * 100 + int(lage.left)

static func leaf_value(s: Dictionary) -> float:
	var t: Dictionary = s.duplicate(true)
	R.evening(t, fire_smart(t), pick_smart, false)
	if t.lost:
		return -1000.0 + R.score(t)
	var alive := R.living(t)
	var v := 4.0 * R.playable_count(t) + 2.0 * alive.size()
	for id in alive:
		v -= 1.5 * int(t.people[id].w)
	var need := alive.size()
	v += 1.0 * min(t.food, need) + 0.25 * max(t.food - need, 0)
	for lage in t.lagen:
		if lage.art == "gefahr":
			v -= 1.5 * int(R.L[lage.k].wunden) + 0.2 * int(lage.left) + (1.0 if lage.k == "brand" else 0.0)
		else:
			v += 0.3 * (int(R.L[lage.k].st) - int(lage.left))
	if t.master >= 0:
		v += 3.0
	return v

## Probiert alle Reihenfolgen und Ziele eines Tagesabschnitts. info sammelt Messwerte:
## "klar" zählt Abschnitte, in denen der gierige Zug so gut ist wie der beste.
static func day_search(s: Dictionary, counts: Dictionary, info: Dictionary) -> void:
	for ph in range(R.phases()):
		if ph > 0:
			R.next_phase(s)
		var best := {"v": -INF, "seq": [], "vals": {}, "memo": {}}
		_dfs(s, [], best)
		var g: Dictionary = s.duplicate(true)
		greedy_phase(g, {})
		info.punkte = int(info.get("punkte", 0)) + 1
		if leaf_value(g) >= best.v - 0.5:
			info.klar = int(info.get("klar", 0)) + 1
		info.zuege = int(info.get("zuege", 0)) + best.seq.size()
		if s.day == 1 and ph == 0 and not best.seq.is_empty():
			var m: Array = best.seq[0]
			var key: String = s.people[m[0][0]].k + ">" + s.lagen[m[0][1]].k
			info.open[key] = int(info.open.get(key, 0)) + 1
		for step in best.seq:
			do_move(s, step[0], step[1], true, counts)
	R.evening(s, fire_smart(s), pick_smart)

static func _sig(s: Dictionary) -> String:
	var h: Array = s.hand.duplicate()
	h.sort()
	var w := []
	for p in s.people:
		w.append(p.w if p.alive else 9)
	return str(h, s.lagen, s.actions, s.food, s.double_next, s.locked, s.last, s.yrsa_risk, s.smith_used, s.master, s.seed, w)

static func _dfs(s: Dictionary, seq: Array, best: Dictionary) -> void:
	var sig := _sig(s)
	if best.memo.has(sig):
		return
	best.memo[sig] = true
	var moves := legal(s)
	if moves.is_empty() or seq.size() >= 8:
		var v := leaf_value(s)
		best.vals[int(round(v * 100.0))] = true
		if v > best.v:
			best.v = v
			best.seq = seq
		return
	for m in moves:
		var options := [false, true] if R.smith_available(s) else [false]
		for smith in options:
			var t: Dictionary = s.duplicate(true)
			do_move(t, m, smith, true)
			_dfs(t, seq + [[m, smith]], best)
