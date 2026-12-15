extends Control
## Der Tisch: Lagen oben, Hand unten. Führt einen Frühling über die Regelschicht.

signal finished(state: Dictionary)

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const Hud = preload("res://ui/hud.gd")
const PersonCard = preload("res://ui/person_card.gd")
const LageCard = preload("res://ui/lage_card.gd")
const Overlay = preload("res://ui/overlay.gd")
const Flow = preload("res://ui/flow.gd")

const HAND_Y := 716.0
const LAGEN_Y := 160.0

var s: Dictionary
var sfx: Node
var auto := false
var shot: Callable = func(_n): pass
var busy := false
var fire_choice := -1
var smith_on := false
var selected := -1
var drag := {}
var heal_for := []
var flash := ""
var seen_hand := {}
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
	var back := T.crop("res://art/lagen/wache.jpg", Vector2(1920, 1080), 0.5)
	back.modulate = Color(0.2, 0.17, 0.15)
	add_child(back)
	hud = Control.new(); add_child(hud)
	lagen_box = Control.new(); add_child(lagen_box)
	hint = T.label("", 26, T.PAPER, 700)
	hint.label_settings.outline_size = 12
	hint.label_settings.outline_color = T.INK
	hint.position = Vector2(0, 600); hint.size = Vector2(1920, 40)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)
	fire_slot = T.panel(Color(T.RUST, 0.12), T.RUST, 5, 14)
	fire_slot.position = Vector2(40, HAND_Y); fire_slot.size = Vector2(PersonCard.W, PersonCard.H)
	add_child(fire_slot)
	hand_box = Control.new(); add_child(hand_box)
	side = Control.new(); add_child(side)

func start(seed_value: int) -> void:
	s = R.new_game(seed_value)
	fire_choice = -1; smith_on = false; selected = -1; busy = false
	seen_hand = {}
	refresh()

func refresh() -> void:
	Hud.build(hud, s)
	_build_lagen()
	_build_hand()
	_build_side()
	_set_hint()

func _build_lagen() -> void:
	for c in lagen_box.get_children():
		c.queue_free()
	lage_cards = []
	var n: int = s.lagen.size()
	var x0 := 960.0 - (n * LageCard.W + (n - 1) * 24.0) / 2.0
	for i in range(n):
		var c := LageCard.make(s.lagen[i], s)
		c.index = i
		c.position = Vector2(x0 + i * (LageCard.W + 24.0), LAGEN_Y)
		lagen_box.add_child(c)
		lage_cards.append(c)

func _build_hand() -> void:
	for c in hand_box.get_children():
		c.queue_free()
	for c in fire_slot.get_children():
		c.queue_free()
	hand_cards = {}
	var fl := T.label("FEUER\n\nHeilt eine Wunde.\nSchützt heute Abend.\nBleibt für morgen\nauf der Hand.", 19, T.PAPER_DIM, 700)
	fl.size = fire_slot.size
	fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fire_slot.add_child(fl)
	var ids: Array = []
	for id in s.hand:
		if id != fire_choice:
			ids.append(id)
	var n := ids.size()
	var step: float = min(PersonCard.W + 18.0, 1240.0 / max(n, 1))
	var x0 := 930.0 - (step * (n - 1) + PersonCard.W) / 2.0
	for i in range(n):
		var c := _card(ids[i])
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
		var fc := _card(fire_choice)
		fc.home = fire_slot.position
		fc.position = fc.home
		hand_box.add_child(fc)
		hand_cards[fire_choice] = fc

## Neue Karte kommt sichtbar auf die Hand.
func _deal_in(c: Control, order: int) -> void:
	c.modulate.a = 0.0
	c.scale = Vector2(0.7, 0.7)
	var tw := c.create_tween().set_parallel(true)
	tw.tween_property(c, "modulate:a", 1.0, 0.18).set_delay(0.05 * order)
	tw.tween_property(c, "scale", Vector2.ONE, 0.26).set_delay(0.05 * order).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Merker für das, was gerade für diese Karte gilt: Verdopplung, Gratiszug, Milas Vorbild.
func _tags(id: int, c: Control) -> void:
	if not R.playable(s, id) or s.locked:
		return
	var h := R.handlung(s, id)
	if s.double_next or (smith_on and R.smith_available(s)):
		c.add_tag("×2")
	if s.people[id].k == "mila" and h != "":
		c.add_tag("wie %s" % R.M[h].name, T.PAPER_DIM)
	if (h == "tam" and R.has_played(s, "jorn")) or (h == "jorn" and R.has_played(s, "tam")):
		c.add_tag("gratis", T.OLIVE.lightened(0.25))
	elif h == "kuno":
		c.add_tag("gratis auf Gefahr", T.OLIVE.lightened(0.25))

func _card(id: int) -> Control:
	var p: Dictionary = s.people[id]
	var c := PersonCard.make(p.k, R.strength(s, id), p.w > 0)
	c.pid = id
	return c

func _can_act(id: int) -> bool:
	if not R.playable(s, id) or s.locked:
		return false
	for li in range(s.lagen.size()):
		if R.can_play(s, id, li):
			return true
	return false

func _build_side() -> void:
	for c in side.get_children():
		c.queue_free()
	var al := T.label("HANDLUNGEN", 18, T.PAPER_DIM, 900)
	al.position = Vector2(1612, 650)
	side.add_child(al)
	for i in range(max(int(R.K.handlungen), int(s.actions))):
		var pip := T.panel(T.OCHRE if i < s.actions else T.TABLE_LIGHT, T.INK, 4, 8)
		pip.position = Vector2(1612 + i * 46, 678); pip.size = Vector2(38, 30)
		side.add_child(pip)
	var pv := Flow.preview_lines(s, fire_choice)
	var box := T.panel(T.TABLE_LIGHT, T.RUST if pv.bad else T.INK, 5, 12)
	box.position = Vector2(1600, HAND_Y + 6); box.size = Vector2(284, 196)
	side.add_child(box)
	var head := T.label("WENN DU JETZT BEENDEST", 16, T.PAPER_DIM, 900)
	head.position = Vector2(1616, HAND_Y + 18)
	side.add_child(head)
	side.add_child(T.text("\n".join(pv.lines), 20, T.PAPER, 600, Vector2(1616, HAND_Y + 46), Vector2(252, 150)))
	if R.smith_available(s) or smith_on:
		var sb := T.button("Schmiede: Nächster doppelt" if not smith_on else "Schmiede: aktiv", 17, T.OCHRE if smith_on else T.STONE, T.INK)
		sb.position = Vector2(1600, HAND_Y + 208); sb.size = Vector2(284, 40)
		sb.disabled = busy
		sb.pressed.connect(func():
			if busy:
				return
			smith_on = not smith_on
			sfx.play("klick")
			refresh())
		side.add_child(sb)
	var eb := T.button("Tag beenden", 34)
	eb.name = "Ende"
	eb.position = Vector2(1600, HAND_Y + 254); eb.size = Vector2(284, 78)
	eb.disabled = busy
	eb.pressed.connect(end_day)
	side.add_child(eb)

func _set_hint() -> void:
	var t := ""
	if flash != "":
		t = flash
		flash = ""
	elif not heal_for.is_empty():
		t = "Gret heilt: klick einen Verwundeten auf der Hand. Klick daneben bricht ab."
	elif s.double_next and s.actions > 0:
		t = "Der Nächste, den du spielst, senkt doppelt."
	elif selected >= 0:
		t = "%s gewählt: klick eine Lage oder das Feuer." % R.M[s.people[selected].k].name
	elif s.locked:
		t = "Nach Bolko spielt heute niemand mehr. Beende den Tag."
	elif s.day == 1 and s.played.is_empty():
		t = "Zieh einen Menschen auf eine Lage. Drei Handlungen am Tag."
		if int(R.K.get("nachzug", 0)) > 0:
			t = "Zieh einen Menschen auf eine Lage. Nach jedem Zug kommt ein neuer nach."
	elif s.day == 1 and s.played.size() == 1:
		t = "Die Reihenfolge zählt: Manche verändern, was der Nächste kann."
	elif s.actions <= 0:
		t = "Keine Handlung mehr. Beende den Tag." if fire_choice >= 0 else "Keine Handlung mehr. Leg noch jemanden ans Feuer, dann Tag beenden."
	elif s.day == 1:
		t = "Offene Gefahren schlagen abends zu und bleiben liegen."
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

func _show_preview(id: int, p: Vector2) -> void:
	_clear_previews()
	var li := _lage_at(p)
	if li >= 0 and R.can_play(s, id, li):
		var left: int = s.lagen[li].left
		lage_cards[li].preview(max(left - R.amount(s, id, li, smith_on), 0), left)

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
	elif ev is InputEventMouseMotion:
		var p: Vector2 = ev.position
		if not drag.is_empty():
			if p.distance_to(drag.from) > 8.0:
				drag.moved = true
			if drag.moved:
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

## Sagt, warum ein Zug nicht geht.
func _reject(id: int) -> void:
	var nm: String = R.M[s.people[id].k].name
	if not R.playable(s, id):
		flash = "%s ist verwundet: ans Feuer legen oder von Gret heilen lassen." % nm
	elif s.locked:
		flash = "Nach Bolko spielt heute niemand mehr."
	else:
		flash = "Keine Handlung mehr. %s kann noch ans Feuer." % nm
	sfx.play("klick", 0.5)
	selected = -1
	refresh()

func try_play(id: int, li: int) -> void:
	if not R.can_play(s, id, li):
		_reject(id)
		return
	if R.handlung(s, id) == "gret":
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
	var before := {"food": s.food, "left": int(lage.left), "count": s.lagen.size(), "hand": s.hand.size(), "w": int(s.people[id].w), "actions": s.actions}
	var center: Vector2 = target.global_position + target.size / 2
	if hand_cards.has(id):
		var c: Control = hand_cards[id]
		c.z_index = 40
		var tw := c.create_tween().set_parallel(true)
		tw.tween_property(c, "global_position", center - c.size / 2, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(c, "scale", Vector2(0.45, 0.45), 0.16)
		await get_tree().create_timer(0.18).timeout
	if not lage.has("who"):
		lage["who"] = []
	lage.who.append(id)
	var used_smith: bool = smith_on and R.smith_available(s)
	R.play(s, id, li, smith_on, heal)
	if used_smith:
		smith_on = false
	var done: bool = s.lagen.size() < before.count
	var drop: int = before.left - (0 if done else int(lage.left))
	sfx.play("treffer")
	if done:
		sfx.play("erledigt", 1.0, 0.1)
		if hand_cards.has(id) and is_instance_valid(hand_cards[id]):
			hand_cards[id].visible = false
		if is_instance_valid(target):
			target.stamp()
		await get_tree().create_timer(0.6).timeout
	refresh()
	var now: int = s.lagen.find(lage)
	if not done and now >= 0 and now < lage_cards.size():
		var card: Control = lage_cards[now]
		if drop > 0:
			T.floating(self, "−%d" % drop, card.global_position + card.size / 2 + Vector2(-30, -150), T.PAPER, 64)
		card.punch()
	if s.food != before.food:
		var df: int = s.food - before.food
		T.floating(self, "%+d Essen" % df, Vector2(300, 136), T.OLIVE.lightened(0.35) if df > 0 else T.RUST.lightened(0.2), 40, -30.0)
		sfx.play("essen", 1.0 if df > 0 else 0.6, 0.12)
	if s.people[id].w > before.w:
		T.floating(self, "Yrsa blutet", center + Vector2(-110, -120), T.RUST.lightened(0.2), 38)
		sfx.play("wunde", 1.0, 0.15)
	if heal >= 0:
		T.floating(self, "geheilt", Vector2(900, HAND_Y - 52), T.OLIVE.lightened(0.3), 38, 14.0)
	if s.hand.size() >= before.hand:
		T.floating(self, "nachgezogen", Vector2(1060, HAND_Y - 52), T.OCHRE, 34, 14.0)
	if s.actions > before.actions:
		T.floating(self, "+1 Handlung", Vector2(1612, 620), T.OCHRE, 34)
	await get_tree().create_timer(0.22).timeout
	await Flow.resolve_pending(self)
	busy = false
	refresh()

func end_day() -> void:
	if busy:
		return
	busy = true
	heal_for = []
	selected = -1
	await Flow.evening(self)
	fire_choice = -1
	smith_on = false
	busy = false
	if s.won or s.lost:
		finished.emit(s)
	else:
		refresh()
