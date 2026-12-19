extends Control
## Schlichter Knoten, dessen Hinweis im Stil des Spiels erscheint (für kleine, selbst gezeichnete Marken).

const Stil := preload("res://ui/stil.gd")

func _make_custom_tooltip(t: String) -> Object:
	return Stil.hinweis(t)
