extends RefCounted
## Startbildschirm und "Wie es geht".

const R = preload("res://core/rules.gd")
const T = preload("res://ui/theme.gd")
const Overlay = preload("res://ui/overlay.gd")

static func build(main: Control) -> Control:
	var screen := Control.new()
	screen.size = Vector2(1920, 1080)
	var back := T.crop("res://art/lagen/wache.jpg", Vector2(1920, 1080), 0.5)
	back.modulate = Color(0.32, 0.24, 0.2)
	screen.add_child(back)
	var keys: Array = []
	for k in main.available():
		if not R.M[k].get("basis", false) and not R.M[k].get("aus", false):
			keys.append(k)
	keys.shuffle()
	keys = keys.slice(0, 7)
	var n := keys.size()
	for i in range(n):
		var holder := Control.new()
		var w := 230.0
		holder.size = Vector2(w, w * 4.0 / 3.0)
		var spread := (i - (n - 1) / 2.0)
		holder.position = Vector2(960 - w / 2 + spread * 236, 96 + abs(spread) * 22)
		holder.pivot_offset = Vector2(w / 2, w * 1.6)
		holder.rotation = spread * 0.045
		screen.add_child(holder)
		var mat := T.panel(T.PAPER, T.INK, 7, 14)
		mat.size = holder.size
		holder.add_child(mat)
		var pic := T.crop(T.portrait(keys[i]), holder.size - Vector2(14, 14), 0.0)
		pic.position = Vector2(7, 7)
		holder.add_child(pic)
		holder.modulate.a = 0.0
		var base_y: float = holder.position.y
		holder.position.y = base_y + 80
		var tw := holder.create_tween().set_parallel(true)
		tw.tween_property(holder, "modulate:a", 1.0, 0.3).set_delay(0.07 * i)
		tw.tween_property(holder, "position:y", base_y, 0.45).set_delay(0.07 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var bob := holder.create_tween().set_loops()
		bob.tween_interval(0.6 + 0.07 * i)
		bob.tween_property(holder, "rotation", spread * 0.045 + 0.012, 1.6 + 0.1 * i).set_trans(Tween.TRANS_SINE)
		bob.tween_property(holder, "rotation", spread * 0.045 - 0.012, 1.6 + 0.1 * i).set_trans(Tween.TRANS_SINE)
	var t := T.label("HANDVOLL", 168, T.PAPER, 900)
	t.position = Vector2(0, 470); t.size = Vector2(1920, 190)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.label_settings.outline_size = 28
	t.label_settings.outline_color = T.INK
	screen.add_child(t)
	var sub := T.label("Ein Jahr. Vierundzwanzig Tage. Eine Handvoll Leute.", 34, T.OCHRE, 700)
	sub.label_settings.outline_size = 12
	sub.label_settings.outline_color = T.INK
	sub.position = Vector2(0, 668); sub.size = Vector2(1920, 50)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	screen.add_child(sub)
	var later: bool = main.stats.n > 0
	var b := T.button("Das Jahr beginnen", 40)
	b.position = Vector2(690, 770); b.size = Vector2(540, 104)
	b.pressed.connect(func(): main.sfx.play("klick"); main.start_run(randi(), false, later))
	screen.add_child(b)
	var hb := T.button("Wie es geht", 26, T.STONE, T.INK)
	hb.position = Vector2(810, 892); hb.size = Vector2(300, 60)
	hb.pressed.connect(func(): main.sfx.play("klick"); how_to(screen))
	screen.add_child(hb)
	var info := "Ihr beginnt mit sechs einfachen Leuten und einem, den ihr wählt."
	if later:
		info = "%d Läufe · %d Siege · beste Wertung %d. Sechs einfache Leute und einer, den ihr wählt." % [main.stats.n, main.stats.siege, main.stats.beste]
	var il := T.label(info, 20, T.PAPER_DIM, 600)
	il.label_settings.outline_size = 8
	il.label_settings.outline_color = T.INK
	il.position = Vector2(0, 972); il.size = Vector2(1920, 30)
	il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	screen.add_child(il)
	var keyl := T.label("F11: Vollbild", 16, T.STONE, 600)
	keyl.position = Vector2(1760, 1040)
	screen.add_child(keyl)
	return screen

static func how_to(parent: Control) -> void:
	var o := Overlay.open(parent, "Wie es geht", "", T.OCHRE)
	for line in [
		"Jede Karte ist ein Mensch. Ihr beginnt mit einfachen Leuten und holt euch Besondere dazu.",
		"Rot ist Kampf: zählt gegen GEFAHR. Grün ist Arbeit: bei ARBEIT und Bau. Bei GELEGENHEIT der höhere.",
		"GEFAHREN, die abends noch liegen, verwunden zuerst, wer dort stand.",
		"Wer verwundet ist, kann nicht gespielt werden. Die zweite Wunde tötet.",
		"Alle %d Tage isst jeder. Jedes fehlende Essen ist eine Wunde." % int(R.K.esstakt),
		"Am sechsten Tag jeder Jahreszeit greift ihr Gegner an.",
		"Abends wählst du, was morgen ansteht: ein ruhiger Tag oder ein riskanter mit mehr Lohn.",
		"Wer eine Lage erledigt, bekommt eine Kerbe. %d Kerben machen ihn stärker." % int(R.K.kerben),
		"Verloren ist, wenn weniger als %d Leute spielbar sind." % int(R.K.min_spielbar),
	]:
		o.add_line(line, T.PAPER, 24)
	o.add_button("Verstanden", 0, T.OLIVE)
