extends RefCounted
## Spielregeln eines Jahres ohne Abhängigkeit von Szenen. Der Zustand ist ein
## Dictionary aus einfachen Werten, damit Bots ihn kopieren können.
## Ausspielen und Auswahlen stehen in play.gd, der Abend in evening.gd.

static var M: Dictionary = {}   # Menschen
static var L: Dictionary = {}   # Lagen
static var K: Dictionary = {}   # Regelwerte
static var W: Array = []

static func setup() -> void:
	M = _json("res://content/menschen.json")
	L = _json("res://content/lagen.json")
	K = _json("res://content/regeln.json")
	W = _json("res://content/tage.json").tage

static func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

static func rnd(s: Dictionary, n: int) -> int:
	s.seed = (s.seed * 1103515245 + 12345) & 0x7fffffff
	return (s.seed >> 8) % n

static func shuffle(s: Dictionary, a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rnd(s, i + 1)
		var t = a[i]; a[i] = a[j]; a[j] = t

# ---------- Zeit ----------

static func days_total() -> int:
	return int(K.tage_je_zeit) * K.zeiten.size()

static func season_index(day: int) -> int:
	return clampi(int((day - 1) / int(K.tage_je_zeit)), 0, K.zeiten.size() - 1)

static func season(s: Dictionary) -> Dictionary:
	return K.zeiten[season_index(s.day)]

static func day_in(s: Dictionary) -> int:
	return (s.day - 1) % int(K.tage_je_zeit) + 1

static func is_meal_day(day: int) -> bool:
	return day % int(K.esstakt) == 0

static func days_to_meal(s: Dictionary) -> int:
	var t := int(K.esstakt)
	return (t - s.day % t) % t

static func hand_size(s: Dictionary) -> int:
	return int(K.get("hand", season(s).hand))

static func actions_per_day(s: Dictionary) -> int:
	return int(K.get("handlungen", season(s).handlungen))

# ---------- Start ----------

## available: Schlüssel der Menschen, die mitspielen dürfen (leer = alle).
static func new_game(seed_value: int, random_start: bool = false, available: Array = []) -> Dictionary:
	var s := {"seed": seed_value & 0x7fffffff, "day": 0, "food": int(K.vorrat), "actions": 0,
		"people": [], "deck": [], "discard": [], "hand": [], "played": [], "fire": -1,
		"lagen": [], "plan": [], "pool": [], "masters": [], "masters_used": [], "bau_done": 0,
		"double_next": false, "locked": false, "last": "", "last_id": -1, "returned": [],
		"vor": -1, "uid": 0, "yrsa_risk": false, "pending": "", "offer": [], "aus_pick": "",
		"startwahl": int(K.get("start_wahlen", 1)), "werkstatt_offen": 0,
		"lost": false, "won": false, "deaths": 0, "bosses": [], "lost_day": 0, "picked": "",
		"log": [], "ask": {}, "abschnitt": 1, "news": [], "moves": 0}
	var keys: Array = []
	for k in M:
		if available.is_empty() or k in available:
			keys.append(k)
	for k in K.start:
		for i in range(int(K.start[k])):
			add_person(s, k, "deck")
	for k in keys:
		if not M[k].get("basis", false) and not M[k].get("aus", false):
			s.pool.append(k)
	shuffle(s, s.deck)
	shuffle(s, s.pool)
	_make_plan(s)
	start_day(s)
	return s

static func add_person(s: Dictionary, k: String, pile: String) -> int:
	s.people.append({"k": k, "w": 0, "alive": true, "aus": [], "kerben": 0, "plus": [0, 0]})
	var id: int = s.people.size() - 1
	s[pile].append(id)
	return id

static func _make_plan(s: Dictionary) -> void:
	var per := int(K.tage_je_zeit)
	for zi in range(K.zeiten.size()):
		var z: Dictionary = K.zeiten[zi]
		var bau_day := 1 + rnd(s, 3) if zi < K.werkstatt_bau.size() else 0
		for d in range(1, per + 1):
			var gef: Array = ["woelfe", "pluenderer", "brand"]
			if float(z.unruhe) > 0:
				gef.append("seuche")
			if z.nur_jagd:
				gef.append("frost")
			var dritt: Array = ["fremder", "hof", "wanderhaendler"]
			var e := {"arbeit": "jagd" if z.nur_jagd else ["acker", "fischgrund"][rnd(s, 2)],
				"gefahr": gef[rnd(s, gef.size())], "dritte": dritt[rnd(s, dritt.size())], "minus": 0}
			if d == per:
				e.gefahr = ""
			elif d > 1 and rnd(s, 100) < int(z.get("zweite_gefahr", 0)):
				e["gefahr2"] = ["woelfe", "brand"][rnd(s, 2)]
			if d == bau_day:
				e.dritte = "schmiede"
			s.plan.append(e)

# ---------- Lagen ----------

static func make_lage(s: Dictionary, k: String, minus: int = 0) -> Dictionary:
	var z := season(s)
	var d: Dictionary = L[k]
	var st := int(d.st)
	var wunden := int(d.wunden)
	var boss: bool = d.get("boss", false)
	if k == "schmiede":
		st = int(K.werkstatt_bau[min(s.bau_done, K.werkstatt_bau.size() - 1)])
	elif not boss:
		if d.art == "gefahr":
			st += int(z.stufe)
			if wunden > 0:
				wunden += int(z.wunden)
		elif d.art == "arbeit" and k != "jagd":
			st += int(z.arbeit)
	s.uid += 1
	return {"k": k, "art": d.art, "left": max(st - minus, 1), "full": st, "wunden": wunden,
		"absorb": 0, "alt": 0, "ansgar": false, "boss": boss, "touched": false, "uid": s.uid}

static func _add_lage(s: Dictionary, k: String, minus: int = 0) -> bool:
	if k == "":
		return false
	if s.lagen.size() >= int(K.max_lagen):
		if s.has("news"):
			s.news.append({"art": "kein_platz", "k": k})
		return false
	s.lagen.append(make_lage(s, k, minus))
	return true

static func has_lage(s: Dictionary, k: String) -> bool:
	for lage in s.lagen:
		if lage.k == k:
			return true
	return false

## Was morgen und übermorgen kommt: Liste aus {k, st, tag, boss}.
static func coming(s: Dictionary) -> Array:
	var out := []
	var per := int(K.tage_je_zeit)
	for ahead in [1, 2]:
		var d: int = s.day + ahead
		if d > days_total():
			break
		var di := (d - 1) % per + 1
		var z: Dictionary = K.zeiten[season_index(d)]
		if di == int(K.boss_ab_tag):
			out.append({"k": z.boss, "st": int(L[z.boss].st), "ahead": ahead, "boss": true})
		# Gewiss ist nur ein gewählter Morgen. Alles andere entscheidet die Wahl am Abend.
		if ahead != 1 or (int(s.get("weg", -1)) < 0 and s.get("wege", []).size() == 2):
			continue
		var p: Dictionary = s.plan[d - 1]
		if p.gefahr != "":
			var base := int(L[p.gefahr].st) + int(z.stufe)
			out.append({"k": p.gefahr, "st": max(base - int(p.minus), 1), "ahead": ahead, "boss": false})
		if p.get("gefahr2", "") != "":
			out.append({"k": p.gefahr2, "st": int(L[p.gefahr2].st) + int(z.stufe), "ahead": ahead, "boss": false})
	return out

# ---------- Tagesbeginn ----------

static func start_day(s: Dictionary) -> void:
	s.day += 1
	s.news = []
	if s.day > days_total():
		s.won = true
		return
	var z := season(s)
	var di := day_in(s)
	s.actions = actions_per_day(s)
	s.masters_used = []
	s.werk_bereit = false
	s.double_next = false; s.locked = false
	s.last = ""; s.last_id = -1; s.returned = []; s.vor = -1
	s.yrsa_risk = false; s.fire = -1; s.abschnitt = 1; s.moves = 0
	# Was über Nacht mit liegengebliebenen Lagen geschieht
	var i := 0
	while i < s.lagen.size():
		var lage: Dictionary = s.lagen[i]
		lage.alt += 1
		lage.touched = false
		lage.erase("who")
		if lage.art == "gefahr" and not lage.boss and float(z.unruhe) > 0:
			lage.left += int(z.unruhe)
			s.news.append({"art": "unruhe", "k": lage.k, "n": int(z.unruhe)})
		if lage.ansgar:
			lage.ansgar = false
			var drop: int = min(2, int(lage.left))
			lage.left -= drop
			s.news.append({"art": "ansgar", "k": lage.k, "n": drop})
			if lage.left <= 0:
				load("res://core/play.gd").finish(s, i, [], -1)
				continue
		i += 1
	draw(s, hand_size(s) - s.hand.size() + int(s.get("mehr_ziehen", 0)))
	s.mehr_ziehen = 0
	var p: Dictionary = s.plan[s.day - 1]
	if di == int(K.boss_ab_tag):
		_add_lage(s, z.boss)
		s.news.append({"art": "boss", "k": z.boss})
	_add_lage(s, p.gefahr, int(p.minus))
	_add_lage(s, p.get("gefahr2", ""))
	_add_lage(s, p.arbeit)
	_add_lage(s, p.get("arbeit2", ""))
	_add_lage(s, p.get("dritte2", ""))
	var third: String = p.dritte
	if third == "schmiede" and (has_lage(s, "schmiede") or s.bau_done >= K.werkstatt_bau.size()):
		third = "hof"
	if not _add_lage(s, third) and p.dritte == "schmiede" and s.day < days_total():
		s.plan[s.day].dritte = "schmiede"
	_offer_ways(s)
	if K.zuzug_tage.has(float(di)) and not s.pool.is_empty():
		s.news.append({"art": "zuzug"})
		if s.pending != "":
			s.zuzug_wartet = true
		else:
			shuffle(s, s.pool)
			s.offer = s.pool.slice(0, 3)
			s.pending = "neu"

# ---------- Wahl des nächsten Tages ----------

## Legt zwei Möglichkeiten für morgen aus: eine ruhige, eine riskante. Wird keine gewählt,
## gilt der Plan des Jahres. Die Auswahl verbraucht keinen Zufall des Laufs.
static func _offer_ways(s: Dictionary) -> void:
	s.wege = []
	s.weg = -1
	if s.day >= days_total():
		return
	# Vor dem Angriffstag gibt es nichts zu wählen: Der Gegner bestimmt den Tag.
	if (s.day % int(K.tage_je_zeit)) + 1 == int(K.tage_je_zeit):
		return
	var zi := season_index(s.day + 1)
	for art in ["ruhig", "riskant"]:
		var pool := []
		for w in W:
			if w.art == art and int(w.ab) <= zi:
				pool.append(w)
		if pool.is_empty():
			return
		s.wege.append(way_entry(s, pool[(s.day * 7 + s.uid + (3 if art == "riskant" else 0)) % pool.size()]))

## Macht aus einem Tagesbündel den Plan für morgen. Bau, Runas Falle und der Angriffstag bleiben erhalten.
static func way_entry(s: Dictionary, w: Dictionary) -> Dictionary:
	var old: Dictionary = s.plan[s.day]
	var z: Dictionary = K.zeiten[season_index(s.day + 1)]
	var e := {"name": w.name, "art": w.art, "minus": int(old.minus)}
	for key in ["arbeit", "arbeit2", "gefahr", "gefahr2", "dritte", "dritte2"]:
		var k: String = w.get(key, "")
		if z.nur_jagd and (k == "acker" or k == "fischgrund"):
			k = "jagd" if key == "arbeit" else ""
		e[key] = k
	if (s.day % int(K.tage_je_zeit)) + 1 == int(K.tage_je_zeit):
		e.gefahr = ""
		e.gefahr2 = ""
	if old.dritte == "schmiede":
		if e.dritte2 == "":
			e.dritte2 = e.dritte
		e.dritte = "schmiede"
	return e

static func choose_way(s: Dictionary, i: int) -> void:
	if i < 0 or i >= s.get("wege", []).size() or s.day >= days_total():
		return
	var e: Dictionary = s.wege[i].duplicate()
	e.minus = int(s.plan[s.day].minus)
	if s.plan[s.day].dritte == "schmiede" and e.dritte != "schmiede":
		if e.get("dritte2", "") == "":
			e["dritte2"] = e.dritte
		e.dritte = "schmiede"
	s.plan[s.day] = e
	s.weg = i

## Namen der Lagen eines Weges, für Anzeige und Aufzeichnung.
static func way_lagen(e: Dictionary) -> Array:
	var out := []
	for key in ["gefahr", "gefahr2", "arbeit", "arbeit2", "dritte", "dritte2"]:
		if e.get(key, "") != "":
			out.append(e[key])
	return out

## Versuchsregel für Messläufe: mehrere Abschnitte je Tag.
static func phases() -> int:
	return int(K.get("abschnitte", 1))

static func next_phase(s: Dictionary) -> void:
	s.abschnitt += 1
	for id in s.hand:
		s.discard.append(id)
	s.hand = []
	s.actions = actions_per_day(s)
	s.locked = false
	draw(s, hand_size(s))

static func draw(s: Dictionary, n: int) -> void:
	for i in range(n):
		if s.deck.is_empty():
			s.deck = s.discard
			s.discard = []
			shuffle(s, s.deck)
		if s.deck.is_empty():
			return
		s.hand.append(s.deck.pop_back())

# ---------- Menschen ----------

## Kampf und Arbeit eines Menschen als [kampf, arbeit].
static func values_of(k: String, aus: Array, wounded: bool, plus: Array = [0, 0]) -> Array:
	var bonus: int = 1 if "kraeftig" in aus else 0
	var ka: int = int(M[k].kampf)
	if k == "yrsa" and wounded:
		ka = int(K.yrsa_wund)
	return [ka + bonus + int(plus[0]), int(M[k].arbeit) + bonus + int(plus[1])]

static func values(s: Dictionary, id: int) -> Array:
	var p: Dictionary = s.people[id]
	return values_of(p.k, p.aus, p.w > 0, p.get("plus", [0, 0]))

## Der Wert, der auf dieser Sorte Lage zählt: Kampf gegen GEFAHR, Arbeit bei ARBEIT
## und Bau, der höhere bei GELEGENHEIT. Ohne Sorte: der höhere.
static func strength(s: Dictionary, id: int, art: String = "") -> int:
	var v := values(s, id)
	if art == "gefahr":
		return v[0]
	if art == "arbeit" or art == "bau":
		return v[1]
	return max(v[0], v[1])

static func is_master(s: Dictionary, id: int) -> bool:
	return id in s.masters

static func playable(s: Dictionary, id: int) -> bool:
	var p: Dictionary = s.people[id]
	return p.alive and not is_master(s, id) and (p.w == 0 or p.k == "yrsa")

static func has_played(s: Dictionary, k: String) -> bool:
	for id in s.played:
		if s.people[id].k == k:
			return true
	return false

static func has_aus(s: Dictionary, id: int, a: String) -> bool:
	return a in s.people[id].aus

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

static func remove_everywhere(s: Dictionary, id: int) -> void:
	for pile in ["hand", "played", "deck", "discard"]:
		while id in s[pile]:
			s[pile].erase(id)
	if s.fire == id:
		s.fire = -1

static func wound(s: Dictionary, id: int) -> void:
	var p: Dictionary = s.people[id]
	p.w += 1
	if p.w >= 2:
		p.alive = false
		s.deaths += 1
		remove_everywhere(s, id)

static func score(s: Dictionary) -> int:
	var v: int = s.food + 4 * s.bosses.size()
	if "winterheer" in s.bosses:
		v += 6
	for id in living(s):
		v += 3 - 2 * int(s.people[id].w)
	return v
