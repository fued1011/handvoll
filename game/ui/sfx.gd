extends Node
## Spielt kurze Geräusche mit leichter Tonhöhenstreuung.

var players: Array = []
var streams := {}

func _ready() -> void:
	for n in ["karte", "treffer", "essen", "wunde", "erledigt", "abend", "sieg", "niederlage", "tod", "klick", "gegner", "morgen", "jahreszeit", "meister", "nein", "pip"]:
		streams[n] = load("res://sfx/%s.wav" % n)
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)

func play(n: String, pitch: float = 1.0, delay: float = 0.0) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	for p in players:
		if not p.playing:
			p.stream = streams[n]
			p.pitch_scale = pitch * randf_range(0.94, 1.06)
			p.volume_db = -6.0
			p.play()
			return
