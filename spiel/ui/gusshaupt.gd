extends Node2D
## Rahmen der Probe: dieselbe Welt wie das Spiel, darin nur das Gießen.
var szene := Szene.new()
var bild := Gussbild.new()
var sicht := SubViewport.new()

func _ready() -> void:
	var rahmen := SubViewportContainer.new()
	rahmen.stretch = true
	rahmen.size = Vector2(1920, 1080)
	rahmen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rahmen.material = ShaderMaterial.new()
	rahmen.material.shader = load("res://ui/licht/farbe.gdshader")
	rahmen.add_child(sicht)
	sicht.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sicht.size_2d_override_stretch = true
	add_child(rahmen)
	Stil.setze(4)
	sicht.size_2d_override = Vector2i(Stil.b, Stil.h)
	sicht.add_child(szene)
	bild.szene = szene
	add_child(bild.ton)
	sicht.add_child(bild)
	szene.richte()
	bild.neu(randi())
	var a := OS.get_cmdline_user_args()
	if a.has("--guss"):
		var l: Node = load("res://tools/gusslauf.gd").new()
		l.haupt = self
		l.ordner = a[a.find("--guss") + 1]
		add_child(l)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			get_tree().quit()
		elif e.keycode == KEY_F11:
			var w := get_window()
			w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
