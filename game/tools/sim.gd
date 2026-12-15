extends SceneTree
## Messläufe über ein ganzes Jahr:
## godot --headless --path game -s tools/sim.gd -- <läufe> [bot] [versatz] [regeln] [zufallsstart]

const R = preload("res://core/rules.gd")
const B = preload("res://core/bots.gd")

func _init() -> void:
	R.setup()
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() > 0 else 100
	var only: String = args[1] if args.size() > 1 else ""
	var offset := int(args[2]) if args.size() > 2 else 0
	if args.size() > 3 and args[3] != "":
		_apply(args[3])
	var random_start: bool = args.size() > 4 and args[4] == "1"
	var avail: Array = []
	if args.size() > 5:
		avail = Array(args[5].split(","))
	var done := 0
	var names: Array = R.K.zeiten.map(func(z): return z.name)
	for bot in ["zufall", "gierig", "klug"]:
		if only != "" and only != bot:
			continue
		var wins := 0; var total := 0.0; var sq := 0.0; var deaths := 0
		var lost_in := [0, 0, 0, 0]; var boss := {}; var counts := {"_on": true}; var info := {}
		var cause := {}; var size_sum := 0; var masters := 0; var master_by := {}; var days := 0; var min_food := 0.0; var aus := 0
		for i in range(runs):
			var s := R.new_game((i + offset) * 7919 + 13, random_start, avail)
			var low := 99
			while not s.won and not s.lost:
				match bot:
					"zufall": B.day_random(s, counts)
					"gierig": B.day_greedy(s, counts)
					"klug": B.day_smart(s, counts, info)
				days += 1
				low = min(low, s.food)
				for e in s.log:
					if e.art == "wunde" or e.art == "tod":
						cause[e.quelle] = int(cause.get(e.quelle, 0)) + 1
			var sc := R.score(s)
			if s.won:
				wins += 1
			else:
				lost_in[R.season_index(s.lost_day)] += 1
			for b in s.bosses:
				boss[b] = int(boss.get(b, 0)) + 1
			total += sc; sq += sc * sc; deaths += s.deaths
			size_sum += R.living(s).size(); masters += s.masters.size(); min_food += low
			for id in s.masters:
				var mk: String = s.people[id].k
				if not master_by.has(mk):
					master_by[mk] = [0, 0]
				master_by[mk][0] += 1; master_by[mk][1] += (1 if s.won else 0)
			for p in s.people:
				aus += p.aus.size()
			done += 1
		var mean := total / runs
		var sd := sqrt(max(sq / runs - mean * mean, 0.0))
		counts.erase("_on")
		print("BOT %s laeufe=%d geschafft=%.1f%% wertung=%.1f (+-%.1f) tote=%.2f leute_am_ende=%.1f meister=%.2f ausbildungen=%.2f tage=%.1f" % [bot, runs, 100.0 * wins / runs, mean, sd, float(deaths) / runs, float(size_sum) / runs, float(masters) / runs, float(aus) / runs, float(days) / runs])
		var lost_txt := []
		for zi in range(names.size()):
			lost_txt.append("%s %d" % [names[zi], lost_in[zi]])
		print("  gescheitert_in ", ", ".join(lost_txt))
		var boss_txt := []
		for z in R.K.zeiten:
			boss_txt.append("%s %.0f%%" % [z.boss, 100.0 * int(boss.get(z.boss, 0)) / runs])
		print("  gegner_erledigt ", ", ".join(boss_txt))
		var cause_txt := []
		for q in cause:
			cause_txt.append("%s %.1f" % [q, float(cause[q]) / runs])
		print("  wunden_je_lauf ", ", ".join(cause_txt))
		print("  gespielt ", counts)
		print("  meister_wer [mal, davon gewonnen] ", master_by)
		if bot == "klug":
			print("  zuege_je_tag %.1f" % (float(info.get("zuege", 0)) / max(days, 1)))
	print("SIM OK laeufe=%d" % done)
	quit()

## Versuchsregeln: "schluessel=wert" für oberste Ebene, "zeit.1.hand=6" für eine
## Jahreszeit, "lage.winterheer.st=36" für eine Lage.
func _apply(text: String) -> void:
	for pair in text.split(","):
		var kv := pair.split("=")
		var path := kv[0].split(".")
		if path[0] == "zeit":
			R.K.zeiten[int(path[1])][path[2]] = float(kv[1])
		elif path[0] == "lage":
			R.L[path[1]][path[2]] = float(kv[1])
		else:
			R.K[kv[0]] = float(kv[1])
	print("REGELN ", text)
