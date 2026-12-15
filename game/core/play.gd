extends RefCounted
## Ausspielen eines Menschen, Lohn erledigter Lagen und Auswahlen.

const R = preload("res://core/rules.gd")

const NO_COPY := ["", "yrsa", "bolko", "mila", "berta", "knecht", "tageloehner"]

## Handlungen, die für diesen Zug gelten: die eigene und die der eingesetzten Meister.
## use: Positionen in s.masters, deren Werkstatt bei diesem Zug gelten soll.
static func handlungen(s: Dictionary, id: int, use: Array = []) -> Array:
	var hs := []
	var k: String = s.people[id].k
	if k == "mila":
		if not (s.last in NO_COPY):
			hs.append(s.last)
	else:
		hs.append(k)
	for mi in usable(s, use):
		var mk: String = s.people[s.masters[mi]].k
		if mk == "mila":
			if not (s.last in NO_COPY) and not (s.last in hs):
				hs.append(s.last)
		elif mk == "yrsa":
			hs.append("yrsa_meister")
		elif not (mk in hs):
			hs.append(mk)
	return hs

## Die eigene Handlung allein, für Anzeigen.
static func own(s: Dictionary, id: int) -> String:
	var hs := handlungen(s, id)
	return hs[0] if not hs.is_empty() else ""

## Die Werkstatt arbeitet erst, wenn heute schon jemand auf ARBEIT oder Bau gespielt wurde.
static func workshop_ready(s: Dictionary) -> bool:
	return bool(s.get("werk_bereit", false))

static func usable(s: Dictionary, use: Array) -> Array:
	var out := []
	if not workshop_ready(s):
		return out
	for mi in use:
		if mi >= 0 and mi < s.masters.size() and not (mi in s.masters_used) and not (mi in out):
			out.append(mi)
	return out

static func is_free(s: Dictionary, id: int, li: int, use: Array = []) -> bool:
	var hs := handlungen(s, id, use)
	if "tam" in hs and R.has_played(s, "jorn"):
		return true
	if "jorn" in hs and R.has_played(s, "tam"):
		return true
	if "kuno" in hs and s.lagen[li].art == "gefahr":
		return true
	if s.moves == 0 and R.has_aus(s, id, "flink"):
		return true
	return false

static func can_play(s: Dictionary, id: int, li: int, use: Array = []) -> bool:
	if s.pending != "" or s.locked or s.won or s.lost:
		return false
	if not (id in s.hand) or not R.playable(s, id) or li < 0 or li >= s.lagen.size():
		return false
	return s.actions > 0 or is_free(s, id, li, use)

## Betrag, um den die Lage fallen würde. Für Vorschau und Bots.
static func amount(s: Dictionary, id: int, li: int, use: Array = []) -> int:
	var hs := handlungen(s, id, use)
	var lage: Dictionary = s.lagen[li]
	var a := R.strength(s, id, s.lagen[li].art)
	var danger: bool = lage.art == "gefahr"
	if "rik" in hs and danger and s.food >= 1:
		a += int(R.K.rik_betrag)
	if "falk" in hs and danger and not lage.get("who", []).is_empty():
		a *= 2
	if "yrsa_meister" in hs and danger:
		a += 3
	if danger and R.has_aus(s, id, "jaeger"):
		a += 2
	if lage.art == "arbeit" and R.has_aus(s, id, "pflueger"):
		a += 2
	if s.vor == lage.uid:
		a += 2
	if s.double_next or (R.has_aus(s, id, "verbissen") and lage.alt >= 1):
		a *= 2
	return a

static func play(s: Dictionary, id: int, li: int, use: Array = [], heal: int = -1) -> void:
	var lage: Dictionary = s.lagen[li]
	var hs := handlungen(s, id, use)
	var p: Dictionary = s.people[id]
	var danger: bool = lage.art == "gefahr"
	if not is_free(s, id, li, use):
		s.actions -= 1
	var a := amount(s, id, li, use)
	for mi in usable(s, use):
		s.masters_used.append(mi)
	if "rik" in hs and danger and s.food >= 1:
		s.food -= 1
	if "kuno" in hs and danger:
		lage.absorb += 1
	s.double_next = "hedda" in hs
	s.vor = lage.uid if R.has_aus(s, id, "vorarbeiter") else -1
	if p.k == "yrsa":
		if p.w > 0:
			s.yrsa_risk = true
		elif danger:
			p.w = 1
	elif "yrsa_meister" in hs and danger:
		p.w += 1
	if not lage.has("who"):
		lage["who"] = []
	lage.who.append(id)
	var delta: int = min(a, lage.left)
	lage.left -= delta
	if delta > 0 and (lage.art == "arbeit" or lage.art == "bau"):
		s.werk_bereit = true
	if delta > 0:
		lage.touched = true
	if lage.art == "arbeit":
		s.food += delta
	if "ansgar" in hs:
		lage.ansgar = true
	if "runa" in hs and s.day < R.days_total() and s.plan[s.day].gefahr != "":
		s.plan[s.day].minus += 4
	s.hand.erase(id)
	s.played.append(id)
	if "berta" in hs and s.last_id >= 0 and s.last_id in s.played and s.last_id != id and not (s.last_id in s.returned) and s.people[s.last_id].alive:
		s.played.erase(s.last_id)
		s.hand.append(s.last_id)
		s.returned.append(s.last_id)
		if s.people[s.last_id].k == "yrsa":
			s.yrsa_risk = false
	s.last = p.k
	s.last_id = id
	s.moves += 1
	if "wenzel" in hs:
		R.draw(s, 2)
	if int(R.K.get("nachzug", 0)) > 0:
		R.draw(s, int(R.K.nachzug))
	if "gret" in hs and heal >= 0 and heal in s.hand and s.people[heal].w > 0:
		s.people[heal].w = 0
	if "bolko" in hs:
		s.locked = true
	if p.w >= 2:
		p.w = 1
		R.wound(s, id)
	if lage.left == 0:
		finish(s, li, hs, id)
		# Wer eine Lage erledigt, bekommt eine Kerbe. Volle Kerben sind +1 auf einen Wert nach Wahl.
		if p.alive:
			p.kerben = int(p.get("kerben", 0)) + 1
			if p.kerben >= int(R.K.get("kerben", 3)):
				if s.pending == "":
					s.kerbe_id = id
					s.pending = "kerbe"
				else:
					s.kerbe_wartet = id

## Lohn einer erledigten Lage. hs: Handlungen des Menschen, der sie erledigt hat.
static func finish(s: Dictionary, li: int, hs: Array, _id: int) -> void:
	var lage: Dictionary = s.lagen[li]
	s.lagen.remove_at(li)
	s.food += int(R.L[lage.k].essen)
	if lage.art == "arbeit" and "oswin" in hs:
		R.draw(s, 1)
	if lage.art == "gefahr" and "ilse" in hs:
		s.food += 3
	if "ottilie" in hs:
		s.actions += 1
	if lage.boss:
		s.bosses.append(lage.k)
		if lage.k != "winterheer":
			_offer_training(s)
		return
	match lage.k:
		"hof":
			s.actions += 1
		"fremder":
			if not s.pool.is_empty():
				R.shuffle(s, s.pool)
				s.offer = s.pool.slice(0, 3)
				s.pending = "neu"
		"wanderhaendler":
			_offer_training(s)
		"schmiede":
			s.bau_done += 1
			s.werkstatt_offen += 1
			if not master_candidates(s).is_empty():
				s.pending = "meister"

static func _offer_training(s: Dictionary) -> void:
	if s.pending != "":
		return
	s.offer = R.K.ausbildungen.keys()
	R.shuffle(s, s.offer)
	s.offer = s.offer.slice(0, 3)
	s.pending = "ausbildung"

static func master_candidates(s: Dictionary) -> Array:
	var out := []
	for id in range(s.people.size()):
		if s.people[id].alive and s.people[id].w == 0 and not R.is_master(s, id) and not R.M[s.people[id].k].get("basis", false):
			out.append(id)
	return out

static func training_candidates(s: Dictionary) -> Array:
	var out := []
	for id in range(s.people.size()):
		if s.people[id].alive and not R.is_master(s, id) and not (s.aus_pick in s.people[id].aus):
			out.append(id)
	return out

## Wer fortgeschickt werden darf: alle Lebenden außer Meistern, solange genug bleiben.
static func dismiss_candidates(s: Dictionary) -> Array:
	var out := []
	if R.living(s).size() <= int(R.K.min_spielbar) + 1:
		return out
	for id in R.living(s):
		if not R.is_master(s, id):
			out.append(id)
	return out

## Eine leer stehende Werkstatt nachträglich besetzen.
static func open_master(s: Dictionary) -> void:
	if s.pending == "" and s.werkstatt_offen > 0 and not master_candidates(s).is_empty():
		s.pending = "meister"

## Schließt eine Auswahl ab und öffnet den Zuzug, falls er warten musste.
static func _done(s: Dictionary) -> void:
	s.pending = ""
	if s.get("zuzug_wartet", false) and not s.pool.is_empty():
		s.zuzug_wartet = false
		R.shuffle(s, s.pool)
		s.offer = s.pool.slice(0, 3)
		s.pending = "neu"
	if s.pending == "" and int(s.get("kerbe_wartet", -1)) >= 0:
		var wer: int = s.kerbe_wartet
		s.kerbe_wartet = -1
		# Wer inzwischen gegangen oder gestorben ist, bekommt keine Wahl mehr.
		if s.people[wer].alive:
			s.kerbe_id = wer
			s.pending = "kerbe"

## Einfache, deren Platz ein Neuer übernehmen kann.
static func swap_candidates(s: Dictionary) -> Array:
	var out := []
	for id in R.living(s):
		if R.M[s.people[id].k].get("basis", false) and not R.is_master(s, id):
			out.append(id)
	return out

## Auswahl: Neuankömmling (Nummer im Angebot), Meister (Mensch), Ausbildung
## (Nummer im Angebot), dann der Mensch, der sie bekommt.
static func choose(s: Dictionary, value: int) -> void:
	match s.pending:
		"neu":
			s.picked = ""
			if value >= 0:
				var k: String = s.offer[value]
				s.pool.erase(k)
				R.add_person(s, k, "discard" if s.day > 1 else "hand")
				if s.day <= 1 and s.hand.size() > R.hand_size(s):
					# Die Gewählten gehören zur ersten Hand; dafür geht ein Einfacher zurück auf den Stapel.
					s.deck.push_front(s.hand.pop_front())
				s.picked = k
			s.offer = []
			if value == -2:
				s.pending = "fort"
				return
			if value >= 0 and s.day > 1 and not swap_candidates(s).is_empty():
				s.neu_id = s.people.size() - 1
				s.pending = "tausch"
				return
			if s.day <= 1:
				s.startwahl -= 1
				if s.startwahl > 0 and not s.pool.is_empty():
					R.shuffle(s, s.pool)
					s.offer = s.pool.slice(0, 3)
					return
			_done(s)
		"tausch":
			# Der Neue übernimmt den Platz eines Einfachen: gleicher Stapel, gleiche Stelle.
			if value >= 0:
				var neu: int = s.neu_id
				for pile in ["hand", "played", "deck", "discard"]:
					var at: int = s[pile].find(value)
					if at >= 0:
						R.remove_everywhere(s, neu)
						s[pile][at] = neu
				R.remove_everywhere(s, value)
				s.people[value].alive = false
				s.people[value]["fort"] = true
			_done(s)
		"kerbe":
			var kp: Dictionary = s.people[s.kerbe_id]
			kp.kerben = int(kp.kerben) - int(R.K.get("kerben", 3))
			kp.plus[0 if value == 0 else 1] += 1
			_done(s)
		"fort":
			if value >= 0:
				R.remove_everywhere(s, value)
				s.people[value].alive = false
				s.people[value]["fort"] = true
			_done(s)
		"meister":
			if value >= 0:
				R.remove_everywhere(s, value)
				s.masters.append(value)
				s.werkstatt_offen = max(0, s.werkstatt_offen - 1)
			_done(s)
		"ausbildung":
			s.aus_pick = s.offer[value]
			s.offer = []
			if training_candidates(s).is_empty():
				_done(s)
			else:
				s.pending = "aus_wer"
		"aus_wer":
			s.people[value].aus.append(s.aus_pick)
			_done(s)
