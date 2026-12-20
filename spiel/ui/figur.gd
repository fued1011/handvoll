extends RefCounted
## Gezeichnete Figuren für Angreifer ohne Bild: Brustbild mit Kopfbedeckung und Gerät oder Wolfskopf, Blick nach links zum Dorf.
## Flache Farben mit Tuschekontur wie die gemalten Porträts. Ersetzt wird jede Figur, sobald ihr Bild geliefert ist.

const Stil := preload("res://ui/stil.gd")

const HAUT := Color("e0a86a")
## id -> {art: "mensch"|"wolf", grund, kleid, kopf, geraet, ...}
const FIGUREN := {
	"schuetze": {"grund": Color("2f4a26"), "kleid": Color("5a6a34"), "kopf": "kapuze", "hut": Color("3d4a22"), "geraet": "bogen"},
	"soeldner": {"grund": Color("6a4a18"), "kleid": Color("8a8a90"), "kopf": "helm", "hut": Color("a8a8ae"), "geraet": "schwert"},
	"winterkrieger": {"grund": Color("2c4863"), "kleid": Color("7a8fa3"), "kopf": "helm", "hut": Color("c4d2de"), "geraet": "schild", "bart": Color("eef4f8")},
	"schildknecht": {"grund": Color("2f4f72"), "kleid": Color("5a6672"), "kopf": "helm", "hut": Color("8f9aa6"), "geraet": "turmschild"},
	"eisenwand": {"grund": Color("3f444c"), "kleid": Color("6a7078"), "kopf": "topf", "hut": Color("9aa2ac"), "geraet": "turmschild"},
	"geharnischter": {"grund": Color("474d57"), "kleid": Color("7a828c"), "kopf": "topf", "hut": Color("aab2bc"), "geraet": "keule"},
	"kopfjaeger": {"grund": Color("2a3f26"), "kleid": Color("5a4630"), "kopf": "kappe", "hut": Color("3a2c1e"), "geraet": "armbrust"},
	"brandstifter": {"grund": Color("7a2a10"), "kleid": Color("4a3a30"), "kopf": "kappe", "hut": Color("2e2420"), "geraet": "fackel"},
	"fackeltraeger": {"grund": Color("5a1f3a"), "kleid": Color("3a2a3a"), "kopf": "kapuze", "hut": Color("2a1c2a"), "geraet": "fackel"},
	"henker": {"grund": Color("2a1616"), "kleid": Color("5a2a22"), "kopf": "maske", "hut": Color("141012"), "geraet": "axt"},
	"trommler": {"grund": Color("5a2f52"), "kleid": Color("8a4a3a"), "kopf": "helm", "hut": Color("b0a090"), "geraet": "trommel"},
	"kriegstrommler": {"grund": Color("6a1a12"), "kleid": Color("3a2a26"), "kopf": "kahl", "hut": Color("e2492f"), "geraet": "trommel"},
	"seuchentraeger": {"grund": Color("46521c"), "kleid": Color("6a6a3a"), "kopf": "kapuze", "hut": Color("55552c"), "geraet": "rauch", "tuch": Color("c9c9a0")},
	"wundarzt": {"grund": Color("5e4a30"), "kleid": Color("d8cfb8"), "kopf": "kahl", "hut": Color("a82a1c"), "geraet": "saege", "bart": Color("b8b0a0")},
	"frostriese": {"grund": Color("34506e"), "kleid": Color("8a7a66"), "kopf": "fell", "hut": Color("e6eef4"), "geraet": "keule", "bart": Color("eef6fb"), "gross": true},
	"eiswolf": {"art": "wolf", "grund": Color("265672"), "fell": Color("dfeef7"), "schatten": Color("9fc2d6"), "auge": Color("58c8ff"), "eis": true},
	"leitwolf": {"art": "wolf", "grund": Color("521a1a"), "fell": Color("6a5a50"), "schatten": Color("3e342e"), "auge": Color("ffc23a"), "narbe": true},
}

static func kennt(id: String) -> bool:
	return FIGUREN.has(id)

## Fläche mit Tuschekontur. Punkte in Einheiten der Figur (−1..1), m = Mitte, s = halbe Kantenlänge.
static func _t(c: CanvasItem, m: Vector2, s: float, p: Array, f: Color, kontur: float = 4.0) -> void:
	var pts := PackedVector2Array()
	for i in range(0, p.size(), 2):
		pts.append(m + Vector2(p[i], p[i + 1]) * s)
	c.draw_colored_polygon(pts, f)
	if kontur > 0.0:                                          # Tuschekontur ungleichmäßig: zweiter, versetzter Zug macht sie unten rechts fetter
		pts.append(pts[0])
		c.draw_polyline(pts, Stil.TINTE, kontur + 1.0, true)
		var versetzt := PackedVector2Array()
		for ecke: Vector2 in pts:
			versetzt.append(ecke + Vector2(1.6, 1.8))
		c.draw_polyline(versetzt, Stil.TINTE, kontur * 0.7, true)

static func male(c: CanvasItem, id: String, r: Rect2) -> void:
	var d: Dictionary = FIGUREN[id]
	var m := r.get_center()
	var s := r.size.x / 2.0
	var grund: Color = d.grund
	# Grund: ein Stück echter gemalter Fläche, in die Farbe der Art getaucht (Pinselstruktur statt glatter Fläche)
	var gemalt := Stil.bild("res://art/lagen/frost.jpg")
	var saat := float(hash(id) % 1000)
	c.draw_rect(r, grund)
	if gemalt != null:
		c.draw_texture_rect_region(gemalt, r, Rect2(300.0 + fmod(saat, 300.0), 500.0 + fmod(saat * 7.0, 200.0), 70, 70), Color(grund.lightened(0.5), 0.5))
	c.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([Color(grund.lightened(0.2), 0.25), Color(grund.lightened(0.2), 0.25), Color(grund.darkened(0.5), 0.6), Color(grund.darkened(0.5), 0.6)]))
	for i in 7:                                               # Schraffur in den Ecken wie Federstriche
		var a := r.position + Vector2(6.0 + i * 9.0, r.size.y - 6.0)
		c.draw_line(a, a + Vector2(-4.0 - i * 5.0, -30.0 - i * 5.0).limit_length(64.0), Color(Stil.TINTE, 0.4), 2.0, true)
		var b := Vector2(r.end.x - 6.0 - i * 9.0, r.position.y + 6.0)
		c.draw_line(b, b + Vector2(5.0 + i * 4.0, 26.0 + i * 5.0).limit_length(58.0), Color(Stil.TINTE, 0.32), 2.0, true)
	if d.get("art", "mensch") == "wolf":
		_wolf(c, m, s, d)
		_schraffur(c, m, s, [[0.5, 0.0, 0.9, 0.7], [0.62, -0.1, 0.98, 0.5], [0.3, 0.3, 0.7, 0.95], [0.1, 0.42, 0.42, 0.96], [-0.05, 0.6, 0.2, 0.98]], 0.55)
	else:
		var sm := s * (1.12 if d.get("gross", false) else 1.0)
		_mensch(c, m, sm, d)
		_schraffur(c, m, sm, [[0.4, 0.46, 0.3, 0.98], [0.52, 0.5, 0.42, 0.98], [0.64, 0.52, 0.54, 0.98], [0.76, 0.56, 0.66, 0.98], [0.88, 0.62, 0.8, 0.98],
			[0.2, -0.3, 0.14, -0.12], [0.27, -0.26, 0.2, -0.06], [0.32, -0.16, 0.25, 0.02], [-0.7, 0.62, -0.78, 0.96], [-0.56, 0.52, -0.66, 0.96]], 0.5)
	# Körnung: dieselbe gemalte Fläche hauchdünn über alles, dazu Sprenkel wie Papierfasern
	if gemalt != null:
		c.draw_texture_rect_region(Stil.bild("res://art/lagen/hof.jpg"), r, Rect2(500.0 + fmod(saat * 3.0, 300.0), 600.0, 60, 60), Color(1.0, 0.9, 0.75, 0.13))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	for i in 46:
		var p := r.position + Vector2(rng.randf(), rng.randf()) * r.size
		if i % 3 == 0:
			c.draw_line(p, p + Vector2(rng.randf_range(-5, 5), rng.randf_range(2, 7)), Color(1.0, 0.95, 0.85, 0.16), 1.5)
		else:
			c.draw_circle(p, rng.randf_range(0.8, 1.8), Color(Stil.TINTE, 0.22))

## Federstriche im Schatten: Liste von [x1, y1, x2, y2] in Einheiten der Figur.
static func _schraffur(c: CanvasItem, m: Vector2, s: float, striche: Array, deckung: float) -> void:
	for st: Array in striche:
		c.draw_line(m + Vector2(st[0], st[1]) * s, m + Vector2(st[2], st[3]) * s, Color(Stil.TINTE, deckung), 2.5, true)

static func _mensch(c: CanvasItem, m: Vector2, s: float, d: Dictionary) -> void:
	var kleid: Color = d.kleid
	var hut: Color = d.hut
	var geraet: String = d.get("geraet", "")
	var kopf: String = d.get("kopf", "kahl")
	if geraet == "bogen":                                     # Bogen hinter der Figur, Sehne gespannt
		c.draw_arc(m + Vector2(-0.2, 0.1) * s, s * 0.82, PI * 0.7, PI * 1.3, 16, Stil.TINTE, 12.0, true)
		c.draw_arc(m + Vector2(-0.2, 0.1) * s, s * 0.82, PI * 0.7, PI * 1.3, 16, Color("8a5a2a"), 6.0, true)
	_t(c, m, s, [-1.0, 1.0, -0.86, 0.5, -0.4, 0.28, 0.4, 0.28, 0.86, 0.5, 1.0, 1.0], kleid)
	_t(c, m, s, [0.1, 0.3, 0.86, 0.5, 1.0, 1.0, 0.3, 1.0], kleid.darkened(0.25), 0.0)
	_t(c, m, s, [-0.16, 0.08, 0.16, 0.08, 0.2, 0.36, -0.2, 0.36], HAUT.darkened(0.2))
	# Kopf im Halbprofil nach links: Nase steht links vor
	_t(c, m, s, [-0.3, -0.46, 0.26, -0.5, 0.36, -0.2, 0.3, 0.06, 0.02, 0.2, -0.26, 0.12, -0.34, -0.04, -0.44, -0.1, -0.33, -0.22], HAUT)
	_t(c, m, s, [0.06, -0.5, 0.26, -0.5, 0.36, -0.2, 0.3, 0.06, 0.1, 0.16], HAUT.darkened(0.22), 0.0)
	c.draw_line(m + Vector2(-0.32, -0.3) * s, m + Vector2(-0.06, -0.2) * s, Stil.TINTE, 5.0, true)      # finstere Braue
	c.draw_line(m + Vector2(0.0, -0.22) * s, m + Vector2(0.2, -0.28) * s, Stil.TINTE, 5.0, true)
	c.draw_circle(m + Vector2(-0.19, -0.19) * s, s * 0.035, Stil.TINTE)
	c.draw_line(m + Vector2(-0.24, 0.04) * s, m + Vector2(-0.06, 0.05) * s, Stil.TINTE, 4.0, true)       # Mund
	if d.has("bart"):
		_t(c, m, s, [-0.3, 0.0, 0.3, -0.02, 0.26, 0.3, 0.06, 0.52, -0.1, 0.34, -0.26, 0.4], d.bart)
	if d.has("tuch"):
		_t(c, m, s, [-0.4, -0.12, 0.34, -0.14, 0.3, 0.1, 0.0, 0.26, -0.3, 0.16], d.tuch)
	match kopf:
		"helm":
			_t(c, m, s, [-0.36, -0.3, -0.3, -0.62, 0.0, -0.8, 0.3, -0.64, 0.4, -0.28], hut)
			_t(c, m, s, [-0.4, -0.34, 0.42, -0.34, 0.42, -0.24, -0.4, -0.24], hut.darkened(0.25))
			_t(c, m, s, [-0.3, -0.26, -0.2, -0.26, -0.24, 0.02, -0.32, 0.0], hut.darkened(0.1), 3.0)   # Nasenschutz
		"topf":
			_t(c, m, s, [-0.42, 0.18, -0.4, -0.56, -0.2, -0.76, 0.24, -0.76, 0.42, -0.56, 0.42, 0.18, 0.0, 0.3], hut)
			_t(c, m, s, [0.1, -0.76, 0.24, -0.76, 0.42, -0.56, 0.42, 0.18, 0.1, 0.28], hut.darkened(0.25), 0.0)
			_t(c, m, s, [-0.38, -0.26, 0.22, -0.26, 0.22, -0.17, -0.38, -0.17], Stil.TINTE, 0.0)
			c.draw_line(m + Vector2(-0.1, -0.7) * s, m + Vector2(-0.1, 0.24) * s, Stil.TINTE, 3.0)
		"kapuze":
			_t(c, m, s, [-0.5, 0.3, -0.52, -0.3, -0.2, -0.74, 0.2, -0.8, 0.52, -0.36, 0.56, 0.34, 0.34, 0.1, 0.36, -0.3, 0.1, -0.52, -0.3, -0.42, -0.36, -0.1], hut)
		"kappe":
			_t(c, m, s, [-0.4, -0.3, -0.34, -0.6, 0.0, -0.72, 0.34, -0.6, 0.42, -0.26, 0.0, -0.4], hut)
		"maske":
			_t(c, m, s, [-0.5, 0.36, -0.44, -0.4, -0.1, -0.84, 0.3, -0.6, 0.5, 0.36, 0.0, 0.26], hut)
			c.draw_circle(m + Vector2(-0.2, -0.2) * s, s * 0.08, Color("e2492f"))
			c.draw_circle(m + Vector2(0.12, -0.22) * s, s * 0.08, Color("e2492f"))
		"fell":
			_t(c, m, s, [-0.46, -0.24, -0.5, -0.5, -0.34, -0.48, -0.3, -0.74, -0.12, -0.6, 0.0, -0.86, 0.14, -0.6, 0.32, -0.76, 0.34, -0.5, 0.5, -0.5, 0.44, -0.22], hut)
		"kahl":
			_t(c, m, s, [-0.34, -0.4, 0.3, -0.44, 0.3, -0.34, -0.34, -0.3], hut, 3.0)                    # Stirnband
	match geraet:
		"schwert":
			_t(c, m, s, [0.62, -0.9, 0.74, -0.74, 0.7, 0.42, 0.54, 0.42, 0.5, -0.74], Color("d6dde4"))
			_t(c, m, s, [0.36, 0.42, 0.88, 0.42, 0.88, 0.54, 0.36, 0.54], Color("8a5a2a"))
			_t(c, m, s, [0.5, 0.54, 0.74, 0.54, 0.76, 0.9, 0.48, 0.9], HAUT.darkened(0.1))
		"schild":
			c.draw_circle(m + Vector2(-0.5, 0.56) * s, s * 0.46, Stil.TINTE)
			c.draw_circle(m + Vector2(-0.5, 0.56) * s, s * 0.46 - 4.0, Color("8a2a1c"))
			c.draw_arc(m + Vector2(-0.5, 0.56) * s, s * 0.3, 0, TAU, 24, Color("e6d8b0"), 5.0, true)
			c.draw_circle(m + Vector2(-0.5, 0.56) * s, s * 0.1, Color("c4d2de"))
			_t(c, m, s, [0.5, -0.3, 0.74, -0.52, 0.94, -0.3, 0.86, -0.02, 0.7, -0.06, 0.68, 0.9, 0.56, 0.9, 0.58, -0.06], Color("c4d2de"))   # Axt
		"turmschild":
			_t(c, m, s, [-0.96, 0.0, -0.1, -0.02, -0.06, 1.0, -0.96, 1.0], Color("6a7684"))
			_t(c, m, s, [-0.96, 0.0, -0.1, -0.02, -0.1, 0.12, -0.96, 0.14], Color("9aa6b2"), 0.0)
			for y: float in [0.32, 0.62, 0.9]:
				c.draw_circle(m + Vector2(-0.84, y) * s, s * 0.035, Stil.TINTE)
				c.draw_circle(m + Vector2(-0.22, y) * s, s * 0.035, Stil.TINTE)
			_t(c, m, s, [0.6, -0.96, 0.66, -0.8, 0.64, 0.9, 0.56, 0.9, 0.54, -0.8], Color("c9b08a"))     # Speer
		"bogen":
			c.draw_line(m + Vector2(-0.95, 0.38) * s, m + Vector2(0.5, 0.5) * s, Stil.TINTE, 7.0, true)   # Pfeil
			c.draw_line(m + Vector2(-0.95, 0.38) * s, m + Vector2(0.5, 0.5) * s, Color("e6d8b0"), 3.0, true)
			_t(c, m, s, [-1.0, 0.38, -0.8, 0.28, -0.82, 0.5], Color("d6dde4"), 3.0)
			_t(c, m, s, [0.36, 0.4, 0.62, 0.44, 0.6, 0.62, 0.34, 0.58], HAUT.darkened(0.1))
		"armbrust":
			_t(c, m, s, [-0.9, 0.5, 0.3, 0.44, 0.3, 0.6, -0.9, 0.62], Color("7a4a22"))
			c.draw_arc(m + Vector2(-0.3, 0.55) * s, s * 0.6, PI * 0.78, PI * 1.22, 12, Stil.TINTE, 11.0, true)
			c.draw_arc(m + Vector2(-0.3, 0.55) * s, s * 0.6, PI * 0.78, PI * 1.22, 12, Color("a8a8ae"), 5.0, true)
			_t(c, m, s, [-1.0, 0.56, -0.86, 0.48, -0.86, 0.64], Color("d6dde4"), 3.0)
		"fackel":
			_t(c, m, s, [0.58, -0.3, 0.72, -0.3, 0.7, 0.9, 0.6, 0.9], Color("7a4a22"))
			_t(c, m, s, [0.42, -0.3, 0.5, -0.62, 0.6, -0.5, 0.66, -0.98, 0.78, -0.56, 0.88, -0.66, 0.9, -0.3], Color("ff8a2a"))
			_t(c, m, s, [0.56, -0.3, 0.66, -0.66, 0.78, -0.3], Color("ffe27a"), 0.0)
		"axt":
			_t(c, m, s, [0.6, -0.9, 0.7, -0.9, 0.7, 0.9, 0.6, 0.9], Color("5a3a1e"))
			_t(c, m, s, [0.7, -0.84, 0.98, -0.96, 1.0, -0.3, 0.7, -0.42], Color("c4ccd4"))
			_t(c, m, s, [0.6, -0.84, 0.3, -0.92, 0.26, -0.36, 0.6, -0.42], Color("c4ccd4"))
		"keule":
			_t(c, m, s, [0.56, -0.2, 0.7, -0.2, 0.68, 0.9, 0.58, 0.9], Color("6a4424"))
			_t(c, m, s, [0.4, -0.3, 0.46, -0.8, 0.64, -0.94, 0.82, -0.8, 0.88, -0.3, 0.64, -0.16], Color("8a5a2a"))
			for p: Vector2 in [Vector2(0.4, -0.6), Vector2(0.9, -0.6), Vector2(0.64, -0.98)]:
				c.draw_circle(m + p * s, s * 0.06, Color("d6dde4"))
		"trommel":
			_t(c, m, s, [-0.6, 0.5, 0.6, 0.5, 0.52, 1.0, -0.52, 1.0], Color("8a2a1c"))
			_t(c, m, s, [-0.64, 0.42, 0.64, 0.42, 0.6, 0.56, -0.6, 0.56], Color("efe2bd"))
			for x: float in [-0.5, 0.5]:
				c.draw_line(m + Vector2(x * 1.5, -0.1) * s, m + Vector2(x * 0.5, 0.44) * s, Stil.TINTE, 8.0, true)
				c.draw_line(m + Vector2(x * 1.5, -0.1) * s, m + Vector2(x * 0.5, 0.44) * s, Color("e6d8b0"), 4.0, true)
		"saege":
			_t(c, m, s, [0.46, -0.5, 0.9, -0.5, 0.9, -0.38, 0.6, -0.38, 0.6, 0.3, 0.46, 0.3], Color("8a5a2a"))
			_t(c, m, s, [0.6, 0.18, 0.9, 0.18, 0.9, -0.38, 0.84, -0.38, 0.84, 0.1, 0.6, 0.1], Color("c4ccd4"), 3.0)
			c.draw_circle(m + Vector2(-0.4, 0.66) * s, s * 0.1, Color("a82a1c"))
		"rauch":
			for i in 4:
				c.draw_circle(m + Vector2(0.62 + 0.1 * sin(i * 2.0), 0.4 - i * 0.3) * s, s * (0.12 + 0.05 * i), Color(0.8, 0.9, 0.4, 0.55 - 0.1 * i))
			c.draw_circle(m + Vector2(0.62, 0.62) * s, s * 0.14, Stil.TINTE)
			c.draw_circle(m + Vector2(0.62, 0.62) * s, s * 0.1, Color("8a8a40"))

## Wolfskopf im Profil nach links: Ohren, Schnauze, gefletschte Zähne, helles Auge.
static func _wolf(c: CanvasItem, m: Vector2, s: float, d: Dictionary) -> void:
	var fell: Color = d.fell
	var dunkel: Color = d.schatten
	_t(c, m, s, [1.0, 1.0, 1.0, -0.1, 0.7, -0.5, 0.2, -0.3, -0.2, 0.4, 0.0, 1.0], dunkel)                # Nacken
	if d.get("eis", false):
		for x: float in [0.3, 0.55, 0.8]:
			_t(c, m, s, [x - 0.1, -0.3, x + 0.02, -0.74 - 0.2 * x, x + 0.14, -0.3], Color("eaf8ff"), 3.0)
	_t(c, m, s, [0.5, -0.5, 0.62, -0.98, 0.3, -0.62, 0.16, -0.96, -0.02, -0.52, -0.5, -0.26, -0.96, -0.02, -0.98, 0.14, -0.62, 0.2, -0.3, 0.3,
		-0.1, 0.7, 0.3, 0.86, 0.5, 0.5, 0.66, 0.6, 0.72, 0.2, 0.84, 0.2, 0.74, -0.2], fell)
	_t(c, m, s, [-0.3, 0.3, -0.1, 0.7, 0.3, 0.86, 0.5, 0.5, 0.2, 0.36], dunkel, 0.0)                    # Kehle im Schatten
	_t(c, m, s, [-0.92, 0.2, -0.3, 0.3, -0.26, 0.48, -0.84, 0.44], Color("5a1410"))                      # offenes Maul
	_t(c, m, s, [-0.9, 0.44, -0.3, 0.48, -0.2, 0.62, -0.8, 0.6], fell.darkened(0.12))                    # Unterkiefer
	for x: float in [-0.84, -0.7, -0.56, -0.42]:
		_t(c, m, s, [x, 0.2, x + 0.1, 0.22, x + 0.05, 0.36], Color("fff8e8"), 2.0)
		_t(c, m, s, [x + 0.04, 0.46, x + 0.12, 0.46, x + 0.08, 0.36], Color("fff8e8"), 2.0)
	_t(c, m, s, [-0.98, -0.02, -0.86, -0.08, -0.84, 0.06, -0.96, 0.1], Stil.TINTE, 0.0)                  # Nase
	_t(c, m, s, [0.26, -0.62, 0.2, -0.9, 0.08, -0.56], dunkel, 0.0)
	c.draw_line(m + Vector2(-0.34, -0.3) * s, m + Vector2(0.04, -0.16) * s, Stil.TINTE, 6.0, true)       # Braue
	_t(c, m, s, [-0.26, -0.2, -0.02, -0.12, -0.2, -0.04], d.auge, 3.0)
	c.draw_circle(m + Vector2(-0.17, -0.13) * s, s * 0.03, Stil.TINTE)
	if d.get("narbe", false):
		c.draw_line(m + Vector2(-0.62, -0.2) * s, m + Vector2(-0.4, 0.14) * s, Color("c23a2a"), 5.0, true)
		c.draw_line(m + Vector2(0.3, -0.5) * s, m + Vector2(0.44, -0.86) * s, Stil.TINTE, 3.0)
