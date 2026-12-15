extends RefCounted
## Spielregeln des Frühlings ohne Abhängigkeit von Szenen. Der Zustand ist ein
## Dictionary aus einfachen Werten, damit Bots ihn kopieren können.

static var M: Dictionary = {}   # Menschen
static var L: Dictionary = {}   # Lagen
static var K: Dictionary = {}   # Regelwerte

static func setup() -> void:
	M = _json("res://content/menschen.json")
	L = _json("res://content/lagen.json")
	K = _json("res://content/regeln.json")

static func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

static func rnd(s: Dictionary, n: int) -> int:
	s.seed = (s.seed * 1103515245 + 12345) & 0x7fffffff
	return (s.seed >> 8) % n

static func shuffle(s: Dictionary, a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rnd(s, i + 1)
		var t = a[i]; a[i] = a[j]; a[j] = t

static func new_game(seed_value: int) -> Dictionary:
	var s := {"seed": seed_value & 0x7fffffff, "day": 0, "food": int(K.vorrat), "actions": 0,
		"people": [], "deck": [], "discard": [], "hand": [], "played": [], "fire": -1,
		"lagen": [], "plan": [], "pool": [], "master": -1, "smith_used": false,
		"double_next": false, "locked": false, "last": "", "yrsa_risk": false,
		"pending": "", "offer": [], "lost": false, "won": false, "deaths": 0,
		"boss_done": false, "lost_day": 0, "picked": "", "log": [], "ask": {}, "abschnitt": 1}
	for k in M:
		if M[k].start:
			s.people.append({"k": k, "w": 0, "alive": true})
			s.deck.append(s.people.size() - 1)
		else:
			s.pool.append(k)
	shuffle(s, s.deck)
	shuffle(s, s.pool)
	var smith_day := 1 + rnd(s, 3)
	for d in range(1, int(K.tage) + 1):
		var gefahr: String = ["woelfe", "pluenderer", "brand"][rnd(s, 3)]
		if d == int(K.tage):
			gefahr = "hauptmann"
		var dritte: String = ["fremder", "hof"][rnd(s, 2)]
		if d == smith_day:
			dritte = "schmiede"
		s.plan.append({"arbeit": ["acker", "fischgrund"][rnd(s, 2)], "gefahr": gefahr, "dritte": dritte})
	start_day(s)
	return s

static func _add_lage(s: Dictionary, k: String) -> bool:
	if s.lagen.size() >= int(K.max_lagen):
		return false
	s.lagen.append({"k": k, "art": L[k].art, "left": int(L[k].st), "absorb": 0})
	return true

static func start_day(s: Dictionary) -> void:
	s.day += 1
	if s.day > int(K.tage):
		s.won = true
		return
	s.actions = int(K.handlungen)
	s.smith_used = false; s.double_next = false; s.locked = false
	s.last = ""; s.yrsa_risk = false; s.fire = -1
	s.abschnitt = 1
	draw(s, int(K.hand) - s.hand.size())
	var p: Dictionary = s.plan[s.day - 1]
	_add_lage(s, p.gefahr)
	_add_lage(s, p.arbeit)
	if not _add_lage(s, p.dritte) and p.dritte == "schmiede" and s.day < int(K.tage):
		s.plan[s.day].dritte = "schmiede"

## Versuchsregel: Ein Tag kann mehrere Abschnitte haben. Die Hand wird abgelegt und
## neu gezogen, die Lagen bleiben liegen. Mit K.abschnitte = 1 gibt es das nicht.
static func phases() -> int:
	return int(K.get("abschnitte", 1))

static func next_phase(s: Dictionary) -> void:
	s.abschnitt += 1
	for id in s.hand:
		s.discard.append(id)
	s.hand = []
	s.actions = int(K.handlungen)
	s.locked = false
	draw(s, int(K.hand))

static func draw(s: Dictionary, n: int) -> void:
	for i in range(n):
		if s.deck.is_empty():
			s.deck = s.discard
			s.discard = []
			shuffle(s, s.deck)
		if s.deck.is_empty():
			return
		s.hand.append(s.deck.pop_back())

static func strength(s: Dictionary, id: int) -> int:
	var p: Dictionary = s.people[id]
	if p.k == "yrsa" and p.w > 0:
		return int(K.yrsa_wund)
	return int(M[p.k].st)

static func playable(s: Dictionary, id: int) -> bool:
	var p: Dictionary = s.people[id]
	return p.alive and id != s.master and (p.w == 0 or p.k == "yrsa")

static func has_played(s: Dictionary, k: String) -> bool:
	for id in s.played:
		if s.people[id].k == k:
			return true
	return false

## Die Handlung, die beim Ausspielen gilt. Mila übernimmt die des Vorgängers.
static func handlung(s: Dictionary, id: int) -> String:
	var k: String = s.people[id].k
	if k != "mila":
		return k
	if s.last in ["", "yrsa", "bolko", "mila"]:
		return ""
	return s.last

static func is_free(s: Dictionary, id: int, li: int) -> bool:
	var h := handlung(s, id)
	if h == "tam":
		return has_played(s, "jorn")
	if h == "jorn":
		return has_played(s, "tam")
	if h == "kuno":
		return s.lagen[li].art == "gefahr"
	return false

static func can_play(s: Dictionary, id: int, li: int) -> bool:
	if s.pending != "" or s.locked or s.won or s.lost:
		return false
	if not (id in s.hand) or not playable(s, id) or li < 0 or li >= s.lagen.size():
		return false
	return s.actions > 0 or is_free(s, id, li)

static func smith_available(s: Dictionary) -> bool:
	return s.master >= 0 and not s.smith_used and not s.double_next

## Betrag, um den die Lage fallen würde. Für Vorschau und Bots.
static func amount(s: Dictionary, id: int, li: int, smith: bool) -> int:
	var h := handlung(s, id)
	var lage: Dictionary = s.lagen[li]
	var a := strength(s, id)
	if h == "rik" and lage.art == "gefahr" and s.food >= 1:
		a = int(K.rik_betrag)
	if h == "kuno" and lage.art == "gefahr":
		a = 0
	if s.double_next or (smith and smith_available(s)):
		a *= 2
	return a

static func play(s: Dictionary, id: int, li: int, smith: bool = false, heal: int = -1) -> void:
	var lage: Dictionary = s.lagen[li]
	var h := handlung(s, id)
	var p: Dictionary = s.people[id]
	if not is_free(s, id, li):
		s.actions -= 1
	var a := amount(s, id, li, smith)
	if h == "rik" and lage.art == "gefahr" and s.food >= 1:
		s.food -= 1
	if h == "kuno" and lage.art == "gefahr":
		lage.absorb += 1
	if s.double_next:
		s.double_next = false
	elif smith and smith_available(s):
		s.smith_used = true
	if h == "hedda":
		s.double_next = true
	if p.k == "yrsa":
		if p.w > 0:
			s.yrsa_risk = true
		elif lage.art == "gefahr":
			p.w = 1
	var delta: int = min(a, lage.left)
	lage.left -= delta
	if lage.art == "arbeit":
		s.food += delta
	s.hand.erase(id)
	s.played.append(id)
	s.last = p.k
	if int(K.get("nachzug", 0)) > 0:
		draw(s, int(K.nachzug))
	if h == "wenzel":
		draw(s, 2)
	if h == "gret" and heal >= 0 and heal in s.hand and s.people[heal].w > 0:
		s.people[heal].w = 0
	if h == "bolko":
		s.locked = true
	if lage.left == 0:
		_finish(s, li, h)

static func _finish(s: Dictionary, li: int, h: String) -> void:
	var lage: Dictionary = s.lagen[li]
	s.lagen.remove_at(li)
	s.food += int(L[lage.k].essen)
	if lage.art == "arbeit" and h == "oswin":
		draw(s, 1)
	if lage.art == "gefahr" and h == "ilse":
		s.food += 3
	match lage.k:
		"hauptmann":
			s.boss_done = true
		"hof":
			s.actions += 1
		"fremder":
			s.offer = s.pool.slice(0, 3)
			if not s.offer.is_empty():
				s.pending = "neu"
		"schmiede":
			if not master_candidates(s).is_empty():
				s.pending = "meister"

static func master_candidates(s: Dictionary) -> Array:
	var out := []
	for id in range(s.people.size()):
		if s.people[id].alive and s.people[id].w == 0:
			out.append(id)
	return out

## Auswahl nach einer erledigten Gelegenheit oder dem fertigen Bau.
static func choose(s: Dictionary, value: int) -> void:
	if s.pending == "neu":
		var k: String = s.offer[value]
		s.pool.erase(k)
		s.people.append({"k": k, "w": 0, "alive": true})
		s.discard.append(s.people.size() - 1)
		s.picked = k
		s.offer = []
	elif s.pending == "meister":
		_remove_everywhere(s, value)
		s.master = value
	s.pending = ""

static func _remove_everywhere(s: Dictionary, id: int) -> void:
	for pile in ["hand", "played", "deck", "discard"]:
		s[pile].erase(id)
	if s.fire == id:
		s.fire = -1

static func wound(s: Dictionary, id: int) -> void:
	var p: Dictionary = s.people[id]
	p.w += 1
	if p.w >= 2:
		p.alive = false
		s.deaths += 1
		_remove_everywhere(s, id)

static func living(s: Dictionary) -> Array:
	var out := []
	for id in range(s.people.size()):
		if s.people[id].alive:
			out.append(id)
	return out

static func playable_count(s: Dictionary) -> int:
	var n := 0
	for id in living(s):
		if playable(s, id):
			n += 1
	return n

## Wunden, die heute Abend anfallen, und Essen, das der Brand nimmt.
static func evening_preview(s: Dictionary) -> Dictionary:
	var wounds := 0
	var burn := 0
	for lage in s.lagen:
		if lage.art != "gefahr":
			continue
		if lage.k == "brand":
			if s.food - burn >= int(K.brand_essen):
				burn += int(K.brand_essen)
			elif int(lage.absorb) == 0:
				wounds += 1
		wounds += max(int(L[lage.k].wunden) - int(lage.absorb), 0)
	return {"wounds": wounds, "burn": burn}

## Abend. chooser(s, kandidaten) liefert, wen eine Wunde trifft. Vor jedem Aufruf
## stehen in s.ask Quelle, Nummer und Gesamtzahl. s.log hält fest, was geschah.
static func evening(s: Dictionary, fire_id: int, chooser: Callable, advance: bool = true) -> void:
	s.fire = fire_id if (fire_id in s.hand) else -1
	s.log = []
	var first := true
	for lage in s.lagen:
		if lage.art != "gefahr":
			continue
		var w: int = max(int(L[lage.k].wunden) - int(lage.absorb), 0)
		if lage.k == "brand":
			if s.food >= int(K.brand_essen):
				s.food -= int(K.brand_essen)
				s.log.append({"art": "brand", "n": int(K.brand_essen)})
			elif int(lage.absorb) == 0:
				w = 1
		if w > 0 and first and s.yrsa_risk:
			for id in s.played:
				if s.people[id].k == "yrsa":
					_hit(s, id, lage.k)
					w -= 1
					break
		if w > 0:
			first = false
		_deal(s, w, chooser, false, lage.k)
	if s.fire >= 0 and s.people[s.fire].w > 0:
		s.people[s.fire].w = 0
		s.log.append({"art": "heil", "id": s.fire})
	if K.esstage.has(float(s.day)):
		var need := living(s).size()
		var miss: int = max(need - s.food, 0)
		s.log.append({"art": "essen", "vor": s.food, "esser": need, "fehlt": miss})
		s.food = max(s.food - need, 0)
		_deal(s, miss, chooser, true, "hunger")
	if playable_count(s) < int(K.min_spielbar):
		s.lost = true
		s.lost_day = s.day
	for id in s.played:
		s.discard.append(id)
	for id in s.hand:
		if id != s.fire:
			s.discard.append(id)
	s.hand = [s.fire] if s.fire >= 0 else []
	s.played = []
	var keep := []
	for lage in s.lagen:
		if lage.art == "gefahr" or lage.art == "bau":
			lage.absorb = 0
			lage.erase("who")
			keep.append(lage)
			if lage.art == "gefahr":
				s.log.append({"art": "bleibt", "k": lage.k, "left": int(lage.left)})
	s.lagen = keep
	if advance and not s.lost:
		start_day(s)

static func _hit(s: Dictionary, id: int, source: String) -> void:
	wound(s, id)
	s.log.append({"art": "wunde" if s.people[id].alive else "tod", "id": id, "quelle": source})

static func _deal(s: Dictionary, n: int, chooser: Callable, everyone: bool, source: String) -> void:
	for i in range(n):
		var cands := []
		var src: Array = living(s) if everyone else (s.hand + s.played)
		for id in src:
			if s.people[id].alive and id != s.fire and id != s.master:
				cands.append(id)
		if cands.is_empty():
			return
		s.ask = {"quelle": source, "nr": i + 1, "von": n}
		_hit(s, chooser.call(s, cands), source)

static func score(s: Dictionary) -> int:
	var v: int = s.food
	for id in living(s):
		v += 3 - 2 * int(s.people[id].w)
	return v
