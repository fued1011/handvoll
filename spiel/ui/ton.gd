extends Node
## Geräusche und Klangfläche. Ein Knoten für das ganze Spiel, erreichbar über Ton.spiel(...), Ton.schlag(...), Ton.klang(...).
## Geräusche entstehen aus sfx/erzeuge.py. Klangfläche und Geräusche sind getrennt abschaltbar (gemerkt in user://handvoll.cfg).

const NAMEN: Array[String] = ["treffer1", "treffer2", "treffer3", "hieb", "schild", "schildbruch", "dorf", "besiegt", "wunde", "tod", "karte", "kartezieh", "kartespiel",
	"karteab", "pip", "zaehler", "zaehlerernst", "kraft", "klick", "nein", "heil", "stark", "brand", "kauf", "essen", "sieg", "niederlage", "horn", "trommel", "phase", "gegner",
	"runde", "treffer", "erledigt", "meister"]
const FLAECHEN: Array[String] = ["weg", "kampf", "hart"]
const EINSTELLUNG := "user://handvoll.cfg"

static var _einer: Node = null
static var klang_an := true
static var ton_an := true

var _spieler: Array[AudioStreamPlayer] = []
var _klang := {}
var _flaeche := {}                     # Lage -> AudioStreamPlayer
var _lage := ""

func _ready() -> void:
	_einer = self
	var cfg := ConfigFile.new()
	if cfg.load(EINSTELLUNG) == OK:
		klang_an = cfg.get_value("ton", "klang", true)
		ton_an = cfg.get_value("ton", "geraeusche", true)
	for n in NAMEN:
		_klang[n] = load("res://sfx/%s.wav" % n)
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_spieler.append(p)
	for l in FLAECHEN:
		var s: AudioStreamWAV = load("res://sfx/klang_%s.wav" % l)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
		var p := AudioStreamPlayer.new()
		p.stream = s
		p.volume_db = -60.0
		add_child(p)
		_flaeche[l] = p

static func spiel(n: String, hoehe: float = 1.0, laut: float = -6.0) -> void:
	if _einer == null or not is_instance_valid(_einer) or not ton_an or not _einer._klang.has(n):
		return
	for p: AudioStreamPlayer in _einer._spieler:
		if not p.playing:
			p.stream = _einer._klang[n]
			p.pitch_scale = hoehe * randf_range(0.95, 1.05)
			p.volume_db = laut
			p.play()
			return

## Treffer nach Stärke: leicht, mittel, schwer.
static func schlag(schaden: int, feind: bool = false) -> void:
	var n := "treffer1" if schaden <= 2 else ("treffer2" if schaden <= 5 else "treffer3")
	spiel(n, 0.9 if feind else 1.05, -7.0 + minf(5.0, schaden * 0.7))

## Klangfläche der Lage ("weg", "kampf", "hart", "" = still) mit weichem Übergang.
static func klang(lage: String) -> void:
	if _einer == null or not is_instance_valid(_einer):
		return
	_einer._lage = lage
	for l: String in _einer._flaeche:
		var p: AudioStreamPlayer = _einer._flaeche[l]
		var an: bool = l == lage and klang_an
		if an and not p.playing:
			p.play()
		var tw := p.create_tween()
		tw.tween_property(p, "volume_db", -15.0 if an else -60.0, 1.2)
		if not an:
			tw.tween_callback(p.stop)

static func schalte(was: String) -> void:
	if was == "klang":
		klang_an = not klang_an
	else:
		ton_an = not ton_an
	var cfg := ConfigFile.new()
	cfg.set_value("ton", "klang", klang_an)
	cfg.set_value("ton", "geraeusche", ton_an)
	cfg.save(EINSTELLUNG)
	if _einer != null and is_instance_valid(_einer):
		klang(_einer._lage)
