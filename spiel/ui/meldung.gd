extends Control
## Zeigt, was eine Wahl bewirkt hat (Folgen des Kerns): neue Karte, Wunde, Tod, Haus, ein Satz. Klick überspringt.

const Stil := preload("res://ui/stil.gd")
const Karte := preload("res://ui/karte.gd")
const Haustafel := preload("res://ui/haustafel.gd")
const Ton := preload("res://ui/ton.gd")

const WORT := {"karte_neu": ["NEU IM DORF", Stil.GOLD, "stark"], "aufgewertet": ["GESCHMIEDET", Stil.GRUEN, "meister"], "verwundet": ["VERWUNDET", Stil.ROT, "wunde"],
	"geheilt": ["GEPFLEGT", Stil.GRUEN, "heil"], "tod": ["TOT", Stil.BEIN_MATT, "tod"], "karte_weg": ["FORTGESCHICKT", Stil.BEIN_MATT, "karteab"], "haus": ["NEUES HAUS", Stil.GOLD, "meister"]}

static var halte_mal := 1.0            # der Durchlauf verlängert die Standzeit, um die Meldung zu fotografieren
var _weiter := false

func _init() -> void:
	size = Vector2(1920, 1080)
	z_index = 150
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		_weiter = true

## Gruppiert die Folgen und zeigt jede Gruppe kurz. Gibt zurück, wenn alles gezeigt ist.
func zeige(folgen: Array, ziel: Vector2) -> void:
	var dunkel := ColorRect.new()
	dunkel.color = Color(0.02, 0.03, 0.045, 0.78)
	dunkel.size = size
	dunkel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dunkel)
	var satz := ""
	var gruppen := {}
	var folge: Array = []
	for f: Dictionary in folgen:
		var art: String = f.get("art", "")
		if art == "text":
			satz = str(f.get("text", ""))
		elif WORT.has(art):
			if not gruppen.has(art):
				gruppen[art] = []
				folge.append(art)
			gruppen[art].append(f)
	if folge.is_empty() and satz != "":
		await _gruppe("", [], satz, ziel)
	for art: String in folge:
		await _gruppe(art, gruppen[art], satz, ziel)
		satz = ""
	queue_free()

func _gruppe(art: String, eintraege: Array, satz: String, ziel: Vector2) -> void:
	_weiter = false
	var ebene := Control.new()
	ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ebene)
	var w: Array = WORT.get(art, ["", Stil.BEIN, ""])
	if satz != "":
		var s := Stil.text(satz, 34, Stil.BEIN, 600)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.position = Vector2(360, 150 if art != "" else 480)
		s.size = Vector2(1200, 100)
		ebene.add_child(s)
	if art != "":
		var t := Stil.zahl(w[0], 60, w[1])
		t.position = Vector2(0, 250)
		t.size = Vector2(1920, 80)
		ebene.add_child(t)
		Ton.spiel(w[2])
	var n := mini(eintraege.size(), 6)
	var knoten: Array[Control] = []
	for i in n:
		var k: Control
		if art == "haus":
			k = Haustafel.neu(eintraege[i].haus)
		else:
			k = Karte.neu(eintraege[i].karte)
			if art == "tod":
				k.modulate = Color(0.45, 0.4, 0.42)
		k.pivot_offset = k.size / 2.0
		k.position = Vector2(960 + (i - (n - 1) / 2.0) * 300.0, 560) - k.size / 2.0
		k.scale = Vector2(0.6, 0.6)
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ebene.add_child(k)
		knoten.append(k)
		k.create_tween().tween_property(k, "scale", Vector2(1.3, 1.3), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var zeit := 0.0
	var halten := 0.75 if art != "" else 1.5
	if satz != "":
		halten += 0.8
	halten *= halte_mal
	while zeit < halten and not _weiter and is_inside_tree():
		await get_tree().process_frame
		zeit += get_process_delta_time()
	if not is_inside_tree():
		return
	for k in knoten:
		var tw := k.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(k, "position", ziel - k.size / 2.0, 0.2)
		tw.tween_property(k, "scale", Vector2(0.15, 0.15), 0.2)
	ebene.create_tween().tween_property(ebene, "modulate:a", 0.0, 0.2)
	await get_tree().create_timer(0.2).timeout
	ebene.queue_free()
