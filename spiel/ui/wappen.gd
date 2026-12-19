extends RefCounted
## Angreifer ohne eigenes Figurenbild bekommen ein Wappen: großes Zeichen der Art auf farbigem Grund, mit Tuschekontur.

const Stil := preload("res://ui/stil.gd")
const Zeichen := preload("res://ui/zeichen.gd")

## id -> [Zeichen, Grundfarbe, Farbe des Zeichens]
const WAPPEN := {
	"schuetze": ["bogen", Color("3d5a2a"), Color("f1e3b4")],
	"brandstifter": ["fackel", Color("8a2f12"), Color("ffc24a")],
	"seuchentraeger": ["gift", Color("4c5a1c"), Color("d9ee6a")],
	"winterkrieger": ["helm", Color("35506e"), Color("e4f0f8")],
	"wundarzt": ["kreuz", Color("6e5a3a"), Color("f6efd8")],
	"trommler": ["trommel", Color("5a2f52"), Color("f0c9a0")],
	"geharnischter": ["helm", Color("474d57"), Color("c9d0d8")],
	"leitwolf": ["wolf", Color("5a1c1c"), Color("e8d9c0")],
}
const NACH_ABSICHT := {"angriff": "schwert", "dorf": "bogen", "stehlen": "sack", "rufen": "horn", "staerken": "helm", "flaeche": "klauen", "brand": "fackel",
	"trommeln": "trommel", "heilen": "kreuz"}
## Angreifer, deren Bild eine Figur zeigt.
const FIGUR: Array[String] = ["wolf", "pluenderer", "raubritter", "hauptmann", "winterheer", "rammbock"]

static func hat_figur(e: Dictionary) -> bool:
	return FIGUR.has(e.get("id", "")) and Stil.bild(e.get("bild", "")) != null

static func male(c: CanvasItem, e: Dictionary, r: Rect2) -> void:
	var w: Array = WAPPEN.get(e.get("id", ""), [])
	if w.is_empty():
		w = [NACH_ABSICHT.get(e.get("absicht", {}).get("art", ""), "schaedel"), Color("4a2a2a"), Color("ecdcc0")]
	var grund: Color = w[1]
	var m := r.get_center()
	c.draw_rect(r, grund.darkened(0.35))
	var n := 14                                               # Strahlen wie im Holzschnitt
	for i in n:
		var a := TAU * i / n
		var b := a + TAU / n * 0.5
		var ra := r.size.x * 0.5 / maxf(absf(cos(a)), absf(sin(a)))
		var rb := r.size.x * 0.5 / maxf(absf(cos(b)), absf(sin(b)))
		c.draw_colored_polygon(PackedVector2Array([m, m + Vector2(cos(a), sin(a)) * ra, m + Vector2(cos(b), sin(b)) * rb]), grund.darkened(0.12))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 6)), Color(Stil.TINTE, 0.35))
	c.draw_circle(m, r.size.x * 0.4, Stil.TINTE)
	c.draw_circle(m, r.size.x * 0.4 - 5.0, grund)
	c.draw_arc(m, r.size.x * 0.4 - 11.0, 0, TAU, 40, grund.lightened(0.25), 2.0, true)
	var g := r.size.x * 0.56
	for v: Vector2 in [Vector2(-4, 0), Vector2(4, 0), Vector2(0, -4), Vector2(0, 5), Vector2(-3, -3), Vector2(3, 3), Vector2(3, -3), Vector2(-3, 3)]:
		Zeichen.male(c, w[0], m + v, g, Stil.TINTE)
	Zeichen.male(c, w[0], m, g, w[2])
