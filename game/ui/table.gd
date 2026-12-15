extends Control
## Der Tisch: Lagen oben, Hand unten. Führt ein Jahr über die Regelschicht.

signal finished(state: Dictionary)

const R = preload("res://core/rules.gd")
const P = preload("res://core/play.gd")
const E = preload("res://core/evening.gd")
const T = preload("res://ui/theme.gd")
const Hud = preload("res://ui/hud.gd")
const PersonCard = preload("res://ui/person_card.gd")
const LageCard = preload("res://ui/lage_card.gd")
const Probe = preload("res://ui/probe.gd")
const Flow = preload("res://ui/flow.gd")
const Side = preload("res://ui/side.gd")

const HAND_Y := 716.0
const LAGEN_Y := 160.0

var s: Dictionary
var sfx: Node
var auto := false
var shot: Callable = func(_n): pass
var busy := false
var fire_choice := -1
var masters_on: Array = []
var selected := -1
var drag := {}
var heal_for := []
var flash := ""
var seen_hand := {}
var back: TextureRect
var night: ColorRect
var hud: Control
var lagen_box: Control
var hand_box: Control
var side: Control
var hint: Label
var fire_slot: Panel
var hand_cards := {}
var lage_cards: Array = []

func _ready() -> void:
	size = Vector2(1920, 1080)
	back = T.crop("res://art/lagen/wache.jpg", Vector2(1920, 1080), 0.5)
	add_child(back)
	hud = Control.new(); add_child(hud)
	lagen_box = Control.new(); add_child(lagen_box)
	hint = T.label("", 24, T.PAPER, 700)
	hint.label_settings.outline_size = 12
	hint.label_settings.outline_color = T.INK
	hint.position = Vector2(0, 668); hint.size = Vector2(1920, 40)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)
	fire_slot = T.panel(Color(T.RUST, 0.12), T.RUST, 5, 14)
	fire_slot.position = Vector2(40, HAND_Y); fire_slot.size = Vector2(PersonCard.W, PersonCard.H)
	add_child(fire_slot)
	hand_box = Control.new(); add_child(hand_box)
	side = Control.new(); add_child(side)
	night = ColorRect.new()
	night.color = Color(T.NIGHT, 0.0)
	night.size = size
	night.z_index = 80
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(night)

func start(seed_value: int, random_start: bool, available: Array) -> void:
	s = R.new_game(seed_value, random_start, available)
	fire_choice = -1; masters_on = []; selected = -1; busy = true
	seen_hand = {}
	refresh()
	await Flow.morning(self, true)
	busy = false
	refresh()

func refresh() -> void:
	# Wer die Hand verlassen hat (Tausch, Meister, Tod), sitzt nicht mehr am Feuer.
	if fire_choice >= 0 and not (fire_choice in s.hand):
		fire_choice = -1
	var zi := R.season_index(min(s.day, R.days_total()))
	back.modulate = T.SEASON[zi]
	Hud.build(hud, s)
	_build_lagen()
	_build_hand()
	Side.build(self)
	_set_hint()

func _build_lagen() -> void:
	T.clear(lagen_box)
	lage_cards = []
	var n: int = s.lagen.size()
	var gap := 24.0 if n <= 5 else (14.0 if n == 6 else 8.0)
	var x0 := 960.0 - (n * LageCard.W + (n - 1) * gap) / 2.0
	for i in range(n):
		var c := LageCard.make(s.lagen[i], s)
		c.index = i
		c.position = Vector2(x0 + i * (LageCard.W + gap), LAGEN_Y)
		lagen_box.add_child(c)
		lage_cards.append(c)

func _build_hand() -> void:
	T.clear(hand_box)
	T.clear(fire_slot)
	hand_cards = {}
	var frost := R.has_lage(s, "frost")
	var ft := "FEUER\n\nSchützt heute Abend.\nBleibt für morgen\nauf der Hand.\n\nFrost: heilt nicht." if frost else "FEUER\n\nHeilt eine Wunde.\nSchützt heute Abend.\nBleibt für morgen\nauf der Hand."
	var fl := T.label(ft, 19, T.PAPER_DIM, 700)
	fl.size = fire_slot.size
	fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fire_slot.add_child(fl)
	var ids: Array = []
	for id in s.hand:
		if id != fire_choice:
			ids.append(id)
	var n := ids.size()
	var step: float = min(PersonCard.W + 16.0, 1250.0 / max(n, 1))
	var x0 := 925.0 - (step * (n - 1) + PersonCard.W) / 2.0
	for i in range(n):
		var c := PersonCard.of(s, ids[i])
		c.home = Vector2(x0 + i * step, HAND_Y)
		c.position = c.home
		c.set_dim(not _can_act(ids[i]))
		_tags(ids[i], c)
		if ids[i] == selected:
			c.set_glow(T.OCHRE, true)
			c.position.y -= 26
		hand_box.add_child(c)
		hand_cards[ids[i]] = c
		if not seen_hand.has(ids[i]):
			_deal_in(c, i)
	seen_hand = {}
	for id in s.hand:
		seen_hand[id] = true
	if fire_choice >= 0 and fire_choice in s.hand:
		var fc := PersonCard.of(s, fire_choice)
		fc.home = fire_slot.position
		fc.position = fc.home
		hand_box.add_child(fc)
		hand_cards[fire_choice] = fc

func _deal_in(c: Control, order: int) -> void:
	c.modulate.a = 0.0
	c.scale = Vector2(0.7, 0.7)
	var tw := c.create_tween().set_parallel(true)
	tw.tween_property(c, "modulate:a", 1.0, 0.18).set_delay(0.05 * order)
	tw.tween_property(c, "scale", Vector2.ONE, 0.26).set_delay(0.05 * order).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Werkstätten, die beim nächsten Zug gelten sollen.
func use_now() -> Array:
	return P.usable(s, masters_on)

## Merker für das, was gerade für diese Karte gilt.
func _tags(id: int, c: Control) -> void:
	if not R.playable(s, id) or s.locked or not _can_act(id):
		return
	var hs := P.handlungen(s, id, use_now())
	if s.double_next:
		c.add_tag("×2")
	if s.people[id].k == "mila":
		var ok: bool = not (s.last in P.NO_COPY)
		if ok:
			c.add_tag("wie %s" % R.M[s.last].name, T.PAPER_DIM)
		elif s.last != "":
			c.add_tag("macht %s nicht nach" % R.M[s.last].name, T.PAPER_DIM)
	var free := false
	if ("tam" in hs and R.has_played(s, "jorn")) or ("jorn" in hs and R.has_played(s, "tam")):
		free = true
	if s.moves == 0 and R.has_aus(s, id, "flink"):
		free = true
	if free:
		c.add_tag("gratis", T.OLIVE.lightened(0.25))
	elif "kuno" in hs:
		c.add_tag("gratis auf Gefahr", T.OLIVE.lightened(0.25))
	if not use_now().is_empty():
		c.add_tag("+ Werkstatt", T.OCHRE)

func _can_act(id: int) -> bool:
	if not R.playable(s, id) or s.locked:
		return false
	for li in range(s.lagen.size()):
		if P.can_play(s, id, li, use_now()):
			return true
	return false

func _set_hint() -> void:
	var t := ""
	if flash != "":
		t = flash
		flash = ""
	elif not heal_for.is_empty():
		t = "Gret heilt: klick einen Verwundeten auf der Hand. Klick daneben bricht ab."
	elif selected >= 0 and s.people.size() > selected:
		t = "%s gewählt: klick eine Lage oder das Feuer." % R.M[s.people[selected].k].name
	elif s.locked:
		t = "Nach Bolko spielt heute niemand mehr. Beende den Tag."
	elif not use_now().is_empty():
		t = "Werkstatt aktiv: Der nächste Mensch bekommt zusätzlich die Handlung des Meisters."
	elif s.double_next and s.actions > 0:
		t = "Der Nächste, den du spielst, senkt doppelt."
	elif s.day == 1 and s.moves == 0:
		t = "Zieh einen Menschen auf eine Lage. Rot zählt gegen GEFAHR, Grün bei ARBEIT."
	elif s.day == 1 and s.moves == 1:
		t = "Die Reihenfolge zählt: Manche verändern, was der Nächste kann."
	elif s.actions <= 0:
		t = "Keine Handlung mehr. Beende den Tag." if fire_choice >= 0 else "Keine Handlung mehr. Leg noch jemanden ans Feuer, dann Tag beenden."
	elif s.day == 1:
		t = "Offene Gefahren schlagen abends zu und bleiben liegen."
	elif s.day == 2 and s.moves == 0:
		t = "Am Feuer heilt ein Verwundeter und bleibt für morgen auf der Hand."
	elif R.day_in(s) == int(R.K.boss_ab_tag) and s.moves == 0:
		t = "Der Gegner liegt jetzt auf dem Tisch. Er schlägt erst am Abend von Tag 6 zu."
	hint.text = t

func _lage_at(p: Vector2) -> int:
	for c in lage_cards:
		if is_instance_valid(c) and c.get_global_rect().has_point(p):
			return c.index
	return -1

func _card_at(p: Vector2) -> int:
	var ids: Array = hand_cards.keys()
	ids.reverse()
	for id in ids:
		var c: Control = hand_cards[id]
		if is_instance_valid(c) and c.get_global_rect().has_point(p):
			return id
	return -1

func _clear_previews() -> void:
	for i in range(lage_cards.size()):
		if is_instance_valid(lage_cards[i]) and i < s.lagen.size():
			lage_cards[i].preview(-1, int(s.lagen[i].left))
			lage_cards[i].modulate = Color.WHITE

func _show_preview(id: int, p: Vector2) -> void:
	_clear_previews()
	for i in range(lage_cards.size()):
		if is_instance_valid(lage_cards[i]) and i < s.lagen.size() and not P.can_play(s, id, i, use_now()):
			lage_cards[i].modulate = Color(0.5, 0.47, 0.45)
	var li := _lage_at(p)
	if li >= 0 and P.can_play(s, id, li, use_now()):
		var left: int = s.lagen[li].left
		lage_cards[li].preview(max(left - P.amount(s, id, li, use_now()), 0), left)

func _input(ev: InputEvent) -> void:
	if busy or s.is_empty() or s.won or s.lost:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = ev.position
		if ev.pressed:
			var id := _card_at(p)
			if not heal_for.is_empty():
				var hf := heal_for
				heal_for = []
				if id >= 0 and s.people[id].w > 0 and id != hf[0]:
					do_play(hf[0], hf[1], id)
				else:
					refresh()
				return
			if id >= 0:
				var c: Control = hand_cards[id]
				drag = {"id": id, "card": c, "off": p - c.global_position, "from": p, "moved": false}
				c.z_index = 40
			elif selected >= 0:
				var li := _lage_at(p)
				if li >= 0:
					try_play(selected, li)
				elif fire_slot.get_global_rect().has_point(p):
					set_fire(selected)
		elif not drag.is_empty():
			var d := drag
			drag = {}
			_clear_previews()
			if not d.moved:
				selected = -1 if selected == d.id else d.id
				sfx.play("klick")
				refresh()
			elif _lage_at(p) >= 0:
				try_play(d.id, _lage_at(p))
			elif fire_slot.get_global_rect().has_point(p):
				set_fire(d.id, false)
			else:
				if d.id == fire_choice:
					fire_choice = -1
				refresh()
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
		if selected >= 0 or not heal_for.is_empty():
			selected = -1
			heal_for = []
			refresh()
	elif ev is InputEventMouseMotion:
		var p: Vector2 = ev.position
		if not drag.is_empty():
			if p.distance_to(drag.from) > 8.0:
				drag.moved = true
			if drag.moved and is_instance_valid(drag.card):
				drag.card.global_position = p - drag.off
				drag.card.rotation = clamp(ev.relative.x * 0.004, -0.12, 0.12)
				_show_preview(drag.id, p)
		elif selected >= 0:
			_show_preview(selected, p)
		else:
			var over := _card_at(p)
			for id in hand_cards:
				var c: Control = hand_cards[id]
				if is_instance_valid(c):
					c.position.y = c.home.y - (22.0 if id == over else 0.0)
					c.z_index = 10 if id == over else 0

func set_fire(id: int, toggle: bool = true) -> void:
	selected = -1
	if id in s.hand:
		fire_choice = -1 if (toggle and fire_choice == id) else id
		sfx.play("karte", 0.8)
	refresh()

func fill_workshop() -> void:
	if busy:
		return
	busy = true
	P.open_master(s)
	await Flow.resolve_pending(self)
	busy = false
	refresh()

func toggle_master(mi: int) -> void:
	if busy or mi in s.masters_used:
		return
	if mi in masters_on:
		masters_on.erase(mi)
	else:
		masters_on.append(mi)
	sfx.play("pip")
	refresh()

func _reject(id: int) -> void:
	var nm: String = R.M[s.people[id].k].name
	if not R.playable(s, id):
		flash = "%s ist verwundet: ans Feuer legen oder von Gret heilen lassen." % nm
	elif s.locked:
		flash = "Nach Bolko spielt heute niemand mehr."
	else:
		flash = "Keine Handlung mehr. %s kann noch ans Feuer." % nm
	sfx.play("nein")
	selected = -1
	refresh()
	if hand_cards.has(id):
		T.hit(hand_cards[id])

func try_play(id: int, li: int) -> void:
	if not P.can_play(s, id, li, use_now()):
		_reject(id)
		return
	if "gret" in P.handlungen(s, id, use_now()):
		for other in s.hand:
			if other != id and s.people[other].w > 0:
				heal_for = [id, li]
				selected = -1
				refresh()
				return
	do_play(id, li, -1)

func do_play(id: int, li: int, heal: int) -> void:
	busy = true
	selected = -1
	heal_for = []
	if id == fire_choice:
		fire_choice = -1
	var lage: Dictionary = s.lagen[li]
	var target: Control = lage_cards[li]
	var use := use_now()
	var before := {"food": s.food, "left": int(lage.left), "count": s.lagen.size(), "hand": s.hand.size(), "w": int(s.people[id].w), "actions": s.actions, "free": P.is_free(s, id, li, use), "uid": lage.uid}
	var center: Vector2 = target.global_position + target.size / 2
	var hs_before: Array = P.handlungen(s, id, use)
	var combo := []
	if s.double_next:
		combo.append("DOPPELT!")
	if s.people[id].k == "mila" and not (s.last in P.NO_COPY):
		combo.append("WIE %s!" % str(R.M[s.last].name).to_upper())
	if not use.is_empty():
		combo.append("WERKSTATT!")
	if ("tam" in hs_before and R.has_played(s, "jorn")) or ("jorn" in hs_before and R.has_played(s, "tam")):
		combo.append("BRÜDER!")
	var was_boss: bool = lage.boss
	var boss_name: String = R.L[lage.k].name
	if hand_cards.has(id):
		var c: Control = hand_cards[id]
		c.z_index = 40
		var tw := c.create_tween().set_parallel(true)
		tw.tween_property(c, "global_position", center - c.size / 2, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(c, "scale", Vector2(0.45, 0.45), 0.15)
		await get_tree().create_timer(0.17).timeout
	var probe_vor := Probe.snap(s) if Probe.active() else {}
	var kerben_vor: int = int(s.people[id].get("kerben", 0))
	P.play(s, id, li, use, heal)
	if int(s.people[id].get("kerben", 0)) > kerben_vor:
		T.floating(self, "Kerbe für %s" % R.M[s.people[id].k].name, center + Vector2(-120, 40), T.OCHRE, 30, 40.0)
	Probe.note("zug", {"wer": Probe.names(s, [id])[0], "auf": lage.k, "vorher": before.left, "nachher": int(lage.left),
		"werkstatt": use.size(), "gratis": before.free, "geheilt": heal >= 0, "kombo": combo, "davor": probe_vor}, s)
	for mi in use:
		masters_on.erase(mi)
	var done := true
	for l in s.lagen:
		if l.uid == before.uid:
			done = false
	var drop: int = before.left - (0 if done else int(lage.left))
	sfx.play("treffer", 1.0 + 0.04 * drop)
	if not combo.is_empty():
		T.callout(self, " ".join(combo), center + Vector2(0, -180), T.OCHRE.lightened(0.15), 54 if combo.size() == 1 else 44, 0.5)
		for ci in range(combo.size()):
			sfx.play("pip", 1.2 + 0.15 * ci, 0.06 * ci)
	if drop >= 4 or not combo.is_empty():
		T.shake(self, 6.0 + 2.0 * min(drop, 10), 6)
	if done and was_boss:
		T.flash(self, T.PAPER, 0.5, 0.45)
		T.shake(self, 34.0, 12)
		T.callout(self, "%s BESIEGT" % boss_name.to_upper(), Vector2(960, 420), T.OCHRE.lightened(0.2), 96, 1.1)
		sfx.play("sieg", 1.0, 0.15)
		for bi in range(5):
			T.burst(self, center + Vector2(randf_range(-160, 160), randf_range(-140, 100)), T.OCHRE if bi % 2 == 0 else T.RUST, 16)
		await get_tree().create_timer(0.5 if auto else 1.0).timeout
	if done:
		sfx.play("erledigt", 1.0, 0.1)
		if hand_cards.has(id) and is_instance_valid(hand_cards[id]):
			hand_cards[id].visible = false
		if is_instance_valid(target):
			target.stamp()
			T.burst(self, center + Vector2(0, -60), target.art_color, 22)
			T.shake(self, 12.0, 6)
		await get_tree().create_timer(0.62).timeout
	refresh()
	var now: int = s.lagen.find(lage)
	if not done and now >= 0 and now < lage_cards.size():
		var card: Control = lage_cards[now]
		if drop > 0:
			T.floating(self, "−%d" % drop, card.global_position + card.size / 2 + Vector2(-30, -150), T.PAPER, 64)
			T.burst(self, card.global_position + Vector2(card.size.x - 30, 24), card.art_color, 5 + drop)
		elif lage.absorb > 0:
			T.floating(self, "fängt 1 Wunde ab", card.global_position + Vector2(20, 60), T.OLIVE.lightened(0.35), 30)
		card.punch()
		if drop > 0:
			card.count_from(before.left, int(lage.left))
	if s.food != before.food:
		var df: int = s.food - before.food
		T.floating(self, "%+d Essen" % df, Vector2(300, 136), T.OLIVE.lightened(0.35) if df > 0 else T.RUST.lightened(0.2), 40, -30.0)
		sfx.play("essen", 1.0 if df > 0 else 0.6, 0.12)
		var vb := hud.get_node_or_null("Vorrat")
		if vb != null:
			T.count(T.first_label(vb), before.food, int(s.food), 0.4)
			var pw := vb.create_tween()
			pw.tween_property(vb, "scale", Vector2(1.3, 1.3), 0.08)
			pw.tween_property(vb, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if id < s.people.size() and s.people[id].w > before.w:
		T.floating(self, "%s blutet" % R.M[s.people[id].k].name, center + Vector2(-110, -120), T.RUST.lightened(0.2), 38)
		sfx.play("wunde", 1.0, 0.15)
		T.flash(self, T.BLOOD, 0.3, 0.3)
		T.shake(self, 14.0, 6)
	if heal >= 0:
		T.floating(self, "geheilt", Vector2(900, HAND_Y - 52), T.OLIVE.lightened(0.3), 38, 14.0)
	if s.hand.size() >= before.hand:
		T.floating(self, "nachgezogen" if s.hand.size() == before.hand else "zurück auf die Hand", Vector2(1060, HAND_Y - 52), T.OCHRE, 34, 14.0)
	if s.actions > before.actions or (s.actions == before.actions and not before.free):
		T.floating(self, "+1 Handlung", Vector2(1612, 600), T.OCHRE, 34)
		sfx.play("pip", 1.3)
	elif before.free:
		T.floating(self, "gratis", Vector2(1612, 600), T.OLIVE.lightened(0.3), 30)
	await get_tree().create_timer(0.2).timeout
	await Flow.resolve_pending(self)
	busy = false
	refresh()

func end_day() -> void:
	if busy:
		return
	busy = true
	heal_for = []
	selected = -1
	masters_on = []
	refresh()
	Probe.note("tag_beendet", {"feuer": Probe.names(s, [fire_choice])[0] if fire_choice >= 0 else "",
		"nicht_gespielt": Probe.names(s, s.hand.filter(func(i): return i != fire_choice)),
		"vorschau": Flow.preview_lines(s, fire_choice).get("lines", [])}, s)
	await Flow.evening(self)
	Probe.note("abend", {"bericht": s.log.duplicate(true), "gewonnen": s.won, "verloren": s.lost}, s)
	fire_choice = -1
	if s.won or s.lost:
		finished.emit(s)
		return
	refresh()
	await Flow.morning(self, false)
	busy = false
	refresh()
