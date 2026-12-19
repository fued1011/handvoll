extends Control
## Hintergrund einer Station: das gemalte Bild scharf und bildfüllend, zu den Rändern dunkler, in der Mitte eine abgedunkelte Bühne für den Inhalt.

const Stil := preload("res://ui/stil.gd")

var bild := ""
var schleier := Color(0.03, 0.035, 0.05, 0.3)
var helle := 0.86
var buehne := Vector2(250, 900)        # von/bis (y): hier wird das Bild für den Inhalt abgedunkelt; (0, 0) = keine Bühne
var buehne_stark := 0.55
var oben := 0.5                        # Bildausschnitt senkrecht (0 = oberer Rand)
var links_dunkel := 0.0                # > 0: linke Bildhälfte läuft ins Dunkle (Titel, Ereignis rechts usw. über Spiegelung)
var rechts_dunkel := 0.0

static func neu(pfad: String, s: Color = Color(0.03, 0.035, 0.05, 0.3)) -> Control:
	var g: Control = load("res://ui/grund.gd").new()
	g.bild = pfad
	g.schleier = s
	g.size = Vector2(1920, 1080)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return g

func _verlauf(r: Rect2, a: Color, b: Color, quer: bool = false) -> void:
	var p := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	draw_polygon(p, PackedColorArray([a, b, b, a] if quer else [a, a, b, b]))

func _draw() -> void:
	var voll := Rect2(Vector2.ZERO, size)
	var dunkel := Color(0.025, 0.03, 0.045)
	draw_rect(voll, Stil.NACHT)
	Stil.male_ausschnitt(self, Stil.bild(bild), voll, oben, Color(helle, helle, helle))
	draw_rect(voll, schleier)
	_verlauf(Rect2(0, 0, size.x, 200), Color(dunkel, 0.85), Color(dunkel, 0.0))
	_verlauf(Rect2(0, size.y - 260, size.x, 260), Color(dunkel, 0.0), Color(dunkel, 0.9))
	_verlauf(Rect2(0, 0, 320, size.y), Color(dunkel, 0.6), Color(dunkel, 0.0), true)
	_verlauf(Rect2(size.x - 320, 0, 320, size.y), Color(dunkel, 0.0), Color(dunkel, 0.6), true)
	if buehne.y > buehne.x:
		var f := Color(dunkel, buehne_stark)
		_verlauf(Rect2(0, buehne.x - 90, size.x, 90), Color(dunkel, 0.0), f)
		draw_rect(Rect2(0, buehne.x, size.x, buehne.y - buehne.x), f)
		_verlauf(Rect2(0, buehne.y, size.x, 90), f, Color(dunkel, 0.0))
	if links_dunkel > 0.0:
		draw_rect(Rect2(0, 0, size.x * links_dunkel * 0.6, size.y), Color(dunkel, 0.82))
		_verlauf(Rect2(size.x * links_dunkel * 0.6, 0, size.x * links_dunkel * 0.4, size.y), Color(dunkel, 0.82), Color(dunkel, 0.0), true)
	if rechts_dunkel > 0.0:
		var x := size.x * (1.0 - rechts_dunkel)
		_verlauf(Rect2(x, 0, size.x * rechts_dunkel * 0.35, size.y), Color(dunkel, 0.0), Color(dunkel, 0.9), true)
		draw_rect(Rect2(x + size.x * rechts_dunkel * 0.35, 0, size.x * rechts_dunkel * 0.65, size.y), Color(dunkel, 0.9))
