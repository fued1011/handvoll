extends RefCounted
## Der Abend: Gefahren schlagen zu, das Feuer heilt, es wird gegessen.

const R = preload("res://core/rules.gd")

static func strikes(s: Dictionary, lage: Dictionary) -> bool:
	return lage.art == "gefahr" and (not lage.boss or R.day_in(s) == int(R.K.tage_je_zeit))

## Wunden und Essensverlust, die heute Abend anfallen, je Gefahr. Für die Vorschau.
static func preview(s: Dictionary) -> Array:
	var out := []
	var food: int = s.food
	for lage in s.lagen:
		if not strikes(s, lage):
			continue
		var w: int = max(int(lage.wunden) - int(lage.absorb), 0)
		var burn := 0
		if lage.k == "brand":
			if food >= int(R.K.brand_essen):
				burn = int(R.K.brand_essen)
			elif int(lage.absorb) == 0:
				w = 1
		if lage.k == "belagerung":
			burn = min(4, food)
		food -= burn
		out.append({"k": lage.k, "wunden": w, "essen": burn})
	return out

static func preview_total(s: Dictionary) -> Dictionary:
	var w := 0
	var b := 0
	for e in preview(s):
		w += e.wunden
		b += e.essen
	return {"wounds": w, "burn": b}

## chooser(s, kandidaten) liefert, wen eine Wunde trifft. Vor jedem Aufruf stehen in
## s.ask Quelle, Nummer und Gesamtzahl. s.log hält fest, was geschah.
static func run(s: Dictionary, fire_id: int, chooser: Callable, advance: bool = true) -> void:
	s.fire = fire_id if (fire_id in s.hand) else -1
	s.log = []
	var first := true
	for lage in s.lagen:
		if not strikes(s, lage):
			continue
		var w: int = max(int(lage.wunden) - int(lage.absorb), 0)
		if lage.k == "brand":
			if s.food >= int(R.K.brand_essen):
				s.food -= int(R.K.brand_essen)
				s.log.append({"art": "brand", "k": lage.k, "n": int(R.K.brand_essen)})
			elif int(lage.absorb) == 0:
				w = 1
		if lage.k == "belagerung":
			var loss: int = min(4, s.food)
			s.food -= loss
			s.log.append({"art": "brand", "k": lage.k, "n": loss})
		if w > 0 and first and s.yrsa_risk:
			for id in s.played:
				if s.people[id].k == "yrsa":
					_hit(s, id, lage.k)
					w -= 1
					break
		if w > 0:
			first = false
		_deal(s, w, chooser, lage.k == "seuche", lage.k, lage.get("who", []))
	var frost := R.has_lage(s, "frost")
	if s.fire >= 0 and s.people[s.fire].w > 0:
		if frost:
			s.log.append({"art": "frost", "id": s.fire})
		else:
			s.people[s.fire].w = 0
			s.log.append({"art": "heil", "id": s.fire})
	if R.is_meal_day(s.day):
		var need := R.living(s).size()
		var miss: int = max(need - s.food, 0)
		s.log.append({"art": "essen", "vor": s.food, "esser": need, "fehlt": miss})
		s.food = max(s.food - need, 0)
		_deal(s, miss, chooser, true, "hunger")
	if R.playable_count(s) < int(R.K.min_spielbar):
		s.lost = true
		s.lost_day = s.day
	for id in s.played:
		if not (id in s.discard):
			s.discard.append(id)
	for id in s.hand:
		if id != s.fire and not (id in s.discard):
			s.discard.append(id)
	# Lene: Blieb sie auf der Hand, zieht die Siedlung morgen zwei mehr.
	for id in s.hand:
		if s.people[id].k == "lene" and s.people[id].alive:
			s.mehr_ziehen = 2
	s.hand = [s.fire] if s.fire >= 0 else []
	s.played = []
	var keep := []
	var last_day: bool = R.day_in(s) == int(R.K.tage_je_zeit)
	for lage in s.lagen:
		if lage.boss:
			if last_day:
				s.log.append({"art": "abzug", "k": lage.k, "left": int(lage.left)})
			else:
				lage.absorb = 0
				keep.append(lage)
		elif lage.art == "gefahr" or lage.art == "bau":
			lage.absorb = 0
			keep.append(lage)
			if lage.art == "gefahr":
				s.log.append({"art": "bleibt", "k": lage.k, "left": int(lage.left)})
		else:
			s.log.append({"art": "verfallen", "k": lage.k})
	s.lagen = keep
	if advance and not s.lost:
		R.start_day(s)

static func _hit(s: Dictionary, id: int, source: String) -> void:
	var p: Dictionary = s.people[id]
	if "zaeh" in p.aus and not p.get("zaeh_weg", false):
		p["zaeh_weg"] = true
		s.log.append({"art": "zaeh", "id": id, "quelle": source})
		return
	R.wound(s, id)
	s.log.append({"art": "wunde" if s.people[id].alive else "tod", "id": id, "quelle": source})

## Gefahren treffen zuerst, wer heute auf sie gespielt wurde, sonst zufällig jemanden
## von Hand und Gespielten. Nur beim Hunger wählt der Spieler.
static func _deal(s: Dictionary, n: int, chooser: Callable, everyone: bool, source: String, who: Array = []) -> void:
	var taken := []
	for i in range(n):
		var cands := []
		var src: Array = R.living(s) if everyone else (s.hand + s.played)
		for id in src:
			if s.people[id].alive and id != s.fire and not R.is_master(s, id) and not (id in cands):
				cands.append(id)
		if cands.is_empty():
			return
		if source == "hunger":
			s.ask = {"quelle": source, "nr": i + 1, "von": n}
			_hit(s, chooser.call(s, cands), source)
			continue
		var pick: int = -1
		for id in who:
			if id in cands and not (id in taken):
				pick = id
				break
		if pick < 0:
			var rest: Array = cands.filter(func(c): return not (c in taken))
			if rest.is_empty():
				rest = cands
			pick = rest[R.rnd(s, rest.size())]
		taken.append(pick)
		_hit(s, pick, source)
