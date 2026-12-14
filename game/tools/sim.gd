extends SceneTree
## Messläufe: godot --headless --path game -s tools/sim.gd -- <läufe>

const R = preload("res://core/rules.gd")
const B = preload("res://core/bots.gd")

func _init() -> void:
	R.setup()
	var runs := 200
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		runs = int(args[0])
	var only := ""
	if args.size() > 1:
		only = args[1]
	var offset := 0
	if args.size() > 2:
		offset = int(args[2])
	if args.size() > 3:
		for pair in args[3].split(","):
			var kv := pair.split("=")
			R.K[kv[0]] = float(kv[1])
		print("REGELN ", args[3])
	var done := 0
	for bot in ["zufall", "gierig", "rechnend"]:
		if only != "" and only != bot:
			continue
		var wins := 0; var total := 0.0; var sq := 0.0; var deaths := 0; var boss := 0
		var lost_days := {}; var counts := {"_on": true}; var info := {"open": {}}
		var by_new := {}
		for i in range(runs):
			var s := R.new_game((i + offset) * 7919 + 13)
			while not s.won and not s.lost:
				match bot:
					"zufall": B.day_random(s, counts)
					"gierig": B.day_greedy(s, counts)
					"rechnend": B.day_search(s, counts, info)
			var sc := R.score(s)
			if s.won:
				wins += 1
			else:
				lost_days[s.lost_day] = int(lost_days.get(s.lost_day, 0)) + 1
			total += sc; sq += sc * sc; deaths += s.deaths
			if s.boss_done:
				boss += 1
			var nk: String = s.picked if s.picked != "" else "keiner"
			if not by_new.has(nk):
				by_new[nk] = [0, 0.0, 0]
			by_new[nk][0] += 1; by_new[nk][1] += sc; by_new[nk][2] += (1 if s.won else 0)
			done += 1
		var mean := total / runs
		var sd := sqrt(max(sq / runs - mean * mean, 0.0))
		counts.erase("_on")
		print("BOT %s laeufe=%d geschafft=%.1f%% wertung=%.1f (+-%.1f) tote_je_lauf=%.2f hauptmann_erledigt=%.1f%%" % [bot, runs, 100.0 * wins / runs, mean, sd, float(deaths) / runs, 100.0 * boss / runs])
		print("  gescheitert_an_tag ", lost_days)
		print("  gespielt ", counts)
		for nk in by_new:
			print("  neuankoemmling %s: laeufe=%d wertung=%.1f geschafft=%.0f%%" % [nk, by_new[nk][0], by_new[nk][1] / by_new[nk][0], 100.0 * by_new[nk][2] / by_new[nk][0]])
		if bot == "rechnend":
			print("  gieriger_zug_so_gut_wie_bester %d von %d Abschnitten (%.0f%%), zuege_je_tag %.1f" % [int(info.get("klar", 0)), int(info.get("punkte", 0)), 100.0 * int(info.get("klar", 0)) / max(int(info.get("punkte", 0)), 1), float(info.get("zuege", 0)) / max(float(info.get("punkte", 0)) / R.phases(), 1.0)])
			print("  eroeffnung_tag1 ", info.open)
	print("SIM OK laeufe=%d" % done)
	quit()
