extends SceneTree
## Aufruf: godot --headless --path spiel -s tests/tests.gd
## Erfolgsmarke: TESTS OK n/n

const TEILE: Array[String] = ["res://tests/t_inhalt.gd", "res://tests/t_kampf.gd", "res://tests/t_wirkungen.gd",
	"res://tests/t_angreifer.gd", "res://tests/t_lauf.gd", "res://tests/t_stationen.gd", "res://tests/t_runde2.gd", "res://tests/t_runde3.gd", "res://tests/t_runde3b.gd"]

var gesamt: int = 0
var gut: int = 0
var fehler: Array = []


func ok(name: String, bedingung: bool) -> void:
	gesamt += 1
	if bedingung:
		gut += 1
	else:
		fehler.append(name)


func gleich(name: String, ist: Variant, soll: Variant) -> void:
	gesamt += 1
	if ist == soll:
		gut += 1
	else:
		fehler.append("%s (ist %s, soll %s)" % [name, str(ist), str(soll)])


func _init() -> void:
	for pfad: String in TEILE:
		var teil: RefCounted = (load(pfad) as GDScript).new()
		teil.laufe(self)
	for f: String in fehler:
		print("FEHLT: " + f)
	if fehler.is_empty() and gesamt > 0:
		print("TESTS OK %d/%d" % [gut, gesamt])
	else:
		print("TESTS FEHLER %d/%d" % [gut, gesamt])
	quit()
