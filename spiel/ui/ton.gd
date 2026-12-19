extends Node
## Spielt kurze Geräusche mit leichter Tonhöhenstreuung. Ein Knoten für das ganze Spiel, erreichbar über Ton.spiel(...).

const NAMEN: Array[String] = ["karte", "treffer", "essen", "wunde", "erledigt", "abend", "sieg", "niederlage", "tod", "klick", "gegner", "morgen", "jahreszeit", "meister", "nein", "pip"]

static var _einer: Node = null

var _spieler: Array[AudioStreamPlayer] = []
var _klang := {}

func _ready() -> void:
	_einer = self
	for n in NAMEN:
		_klang[n] = load("res://sfx/%s.wav" % n)
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_spieler.append(p)

static func spiel(n: String, hoehe: float = 1.0, laut: float = -6.0) -> void:
	if _einer == null or not is_instance_valid(_einer) or not _einer._klang.has(n):
		return
	for p: AudioStreamPlayer in _einer._spieler:
		if not p.playing:
			p.stream = _einer._klang[n]
			p.pitch_scale = hoehe * randf_range(0.95, 1.05)
			p.volume_db = laut
			p.play()
			return
