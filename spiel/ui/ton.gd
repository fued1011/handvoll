class_name Ton
extends Node
var stumm := false
var _spieler: Array[AudioStreamPlayer] = []
var _musik := {}
var _aktiv := ""

func _ready() -> void:
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_spieler.append(p)
	for n: String in ["musik_packen", "musik_fahrt"]:
		var p := AudioStreamPlayer.new()
		var s: AudioStreamWAV = load("res://sfx/%s.wav" % n)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)
		p.stream = s
		p.volume_db = -60
		add_child(p)
		p.play()
		_musik[n] = p

func spiel(n: String, laut := 0.0, hoehe := 1.0) -> void:
	for p in _spieler:
		if not p.playing:
			p.stream = load("res://sfx/%s.wav" % n)
			p.volume_db = laut
			p.pitch_scale = hoehe * randf_range(0.97, 1.03)
			p.play()
			return

func musik(n: String) -> void:
	if n == _aktiv:
		return
	_aktiv = n
	for k: String in _musik:
		create_tween().tween_property(_musik[k], "volume_db", -13.0 if k == n else -60.0, 1.2)

func schalte() -> void:
	stumm = not stumm
	AudioServer.set_bus_mute(0, stumm)
