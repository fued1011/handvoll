class_name Hinweis
extends Node2D
## Zettel an der Maus: was etwas ist, wie man es macht, was daraus wird.
var titel := ""
var _text := ""
var _oben: Array = []            # so macht man es
var _unten: Array = []           # das wird daraus / das kann das Gerät
var _g := Vector2.ZERO
var _preis := ""
var geraete: Array = []

func weg() -> void:
	visible = false
	titel = ""

func zeige_text(t: String, x: String, bei: Vector2) -> void:
	_oben = []
	_unten = []
	_preis = ""
	_setze(t, x, bei)

func zeige(a: String, bei: Vector2, preis := "") -> void:
	var s := Raster.art(a)
	_oben = []
	_unten = []
	_preis = preis
	if Raster.ist_tier(a):
		pass
	elif Raster.ist_geraet(a):
		_unten = Raster.rezepte_fuer(a)
	else:
		_kette(a)
		_unten = Raster.spiel().rezepte.filter(func(r: Array) -> bool: return r[1].has(a)).slice(0, 5)
	_setze(s.name, s.get("text", "") if _unten.is_empty() or not Raster.ist_geraet(a) else "", bei)      # Geräte erklären sich über ihre Rezepte

func _kette(a: String) -> void:
	var r := Raster.rezept_von(a)
	if r.is_empty():
		return
	for z: String in r[1]:
		_kette(z)
	if not _oben.has(r):
		_oben.append(r)

func _setze(t: String, x: String, bei: Vector2) -> void:
	titel = t
	_text = x
	var w := 112.0
	for r: Array in _oben + _unten:
		w = maxf(w, 76.0 + r[1].size() * 19.0)
	var h := 24.0
	if x != "":
		h += Stil.absatz(self, x, Vector2.ZERO, w - 20, 19, Color.WHITE, false, true) * Stil.zeile(19) + 2
	h += (_oben.size() + _unten.size()) * 16.0
	if not _oben.is_empty():
		h += 10
	if not _unten.is_empty() and not _oben.is_empty():
		h += 12
	_g = Vector2(w, h + 6)
	position = Vector2(clampf(bei.x + 12, 3, Stil.b - _g.x - 3), clampf(bei.y - _g.y * 0.4, 3, Stil.h - _g.y - 3))
	if bei.x + 12 + _g.x > Stil.b - 3:
		position.x = maxf(3, bei.x - _g.x - 12)
	visible = true
	queue_redraw()

func _draw() -> void:
	var braun := Color("4a2f3a")
	draw_style_box(Stil.flaeche("u_papier", 10), Rect2(Vector2.ZERO, _g))
	Stil.schreibe_links(self, titel, Vector2(11, 13), 21, Color("2a1c2e"))
	if _preis != "":
		Stil.schreibe(self, _preis, Vector2(_g.x - 20, 13), 19, Color("2f7d4a"))
	var y := 26.0
	if _text != "":
		y += Stil.absatz(self, _text, Vector2(11, y + 4), _g.x - 20, 19, braun) * Stil.zeile(19) + 2
	if not _oben.is_empty():
		Stil.schreibe_links(self, "So geht's", Vector2(11, y + 3), 8, Color("b8452c"))
		y += 10
		for r: Array in _oben:
			Ware.rezept(self, r, Vector2(11, y + 7), 14, true, geraete)
			y += 16
	if not _unten.is_empty():
		if not _oben.is_empty():
			draw_rect(Rect2(11, y, _g.x - 22, 0.5), Color("a4703c"))
			Stil.schreibe_links(self, "Daraus wird", Vector2(11, y + 6), 8, Color("b8452c"))
			y += 12
		for r: Array in _unten:
			Ware.rezept(self, r, Vector2(11, y + 7), 14, true, geraete)
			y += 16
