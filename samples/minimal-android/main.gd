extends Node3D
## Minimal but real Godot 4 mobile project: portrait, mobile renderer, 3D cube + touch UI.
## Everything is built in code so the scene file cannot drift out of sync.

var cube: MeshInstance3D
var taps := 0
var counter: Label
var t := 0.0

func _ready() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 1.1, 3.4)
	add_child(cam)
	cam.look_at(Vector3(0.0, 0.2, 0.0))

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	light.light_energy = 1.4
	add_child(light)

	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.03, 0.04, 0.07)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.25, 0.32, 0.55)
	e.ambient_light_energy = 1.0
	e.glow_enabled = true
	env.environment = e
	add_child(env)

	cube = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.2, 1.2, 1.2)
	cube.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.23, 0.47, 0.73)
	mat.metallic = 0.7
	mat.roughness = 0.2
	cube.material_override = mat
	add_child(cube)

	var layer := CanvasLayer.new()
	add_child(layer)

	var title := Label.new()
	title.text = "MOSTAFA GAME TEMPLATE"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.position = Vector2(0, 140)
	title.size = Vector2(1080, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(title)

	var sub := Label.new()
	sub.text = "Godot 4.8 Mostafa Edition - mobile renderer - portrait"
	sub.add_theme_font_size_override("font_size", 34)
	sub.add_theme_color_override("font_color", Color(0.6, 0.68, 0.85))
	sub.position = Vector2(0, 250)
	sub.size = Vector2(1080, 50)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(sub)

	counter = Label.new()
	counter.text = "taps: 0"
	counter.add_theme_font_size_override("font_size", 56)
	counter.add_theme_color_override("font_color", Color(0.4, 0.85, 1.0))
	counter.position = Vector2(0, 1380)
	counter.size = Vector2(1080, 80)
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(counter)

	var btn := Button.new()
	btn.text = "TAP ME"
	btn.add_theme_font_size_override("font_size", 56)
	btn.position = Vector2(290, 1520)
	btn.size = Vector2(500, 150)
	btn.pressed.connect(_on_tap)
	layer.add_child(btn)

	print("TEMPLATE_OK ready")

func _on_tap() -> void:
	taps += 1
	counter.text = "taps: %d" % taps

func _process(delta: float) -> void:
	t += delta
	if cube:
		cube.rotation = Vector3(t * 0.4, t * 0.7, 0.0)
