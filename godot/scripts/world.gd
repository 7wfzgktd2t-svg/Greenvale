extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")

func _ready() -> void:
	_build_environment()
	_build_hud()
	_build_player()

func _build_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.49, 0.69, 0.76)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.82, 0.88)
	env.ambient_light_energy = 0.65
	world_env.environment = env
	add_child(world_env)
	_box("Meadow", Vector3(0, -0.35, 0), Vector3(42, 0.6, 42), Color(0.31, 0.53, 0.28), true)
	_box("Path", Vector3(0, 0.0, 1.5), Vector3(5.0, 0.08, 34), Color(0.67, 0.55, 0.37), false)
	_box("PathCrossing", Vector3(-7.0, 0.01, -4.0), Vector3(19, 0.09, 3.5), Color(0.67, 0.55, 0.37), false)
	for p in [Vector3(-12, 0, -10), Vector3(-9, 0, -13), Vector3(10, 0, -12), Vector3(13, 0, -8), Vector3(-14, 0, 7), Vector3(13, 0, 10), Vector3(8, 0, 14), Vector3(-10, 0, 14), Vector3(5, 0, -17), Vector3(-16, 0, -2)]:
		_tree(p)
	for p in [Vector3(-4, 0, -7), Vector3(6, 0, -4), Vector3(-8, 0, 5), Vector3(9, 0, 5), Vector3(3, 0, 11)]:
		_rock(p)
	for p in [Vector3(-5.8, 0.05, -1.5), Vector3(6.2, 0.05, 2.8), Vector3(-9.5, 0.05, 8.0)]:
		_grass_patch(p)
	_sign(Vector3(0, 0, -7.5))

func _box(label: String, pos: Vector3, dimensions: Vector3, color: Color, solid: bool) -> void:
	var body: Node3D
	if solid:
		var static_body := StaticBody3D.new()
		body = static_body
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = dimensions
		shape.shape = box_shape
		static_body.add_child(shape)
	else:
		body = Node3D.new()
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
	body.name = label
	body.position = pos
	body.add_child(mesh_instance)
	add_child(body)

func _tree(pos: Vector3) -> void:
	var trunk := StaticBody3D.new()
	trunk.position = pos
	var trunk_mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.22
	cylinder.bottom_radius = 0.32
	cylinder.height = 1.8
	trunk_mesh.mesh = cylinder
	trunk_mesh.position.y = 0.9
	trunk_mesh.material_override = _material(Color(0.35, 0.22, 0.13))
	trunk.add_child(trunk_mesh)
	var trunk_shape := CollisionShape3D.new()
	var capsule := CylinderShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.9
	trunk_shape.shape = capsule
	trunk_shape.position.y = 0.95
	trunk.add_child(trunk_shape)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.35
	sphere.height = 2.2
	crown.mesh = sphere
	crown.position.y = 2.5
	crown.material_override = _material(Color(0.19, 0.39, 0.22))
	trunk.add_child(crown)
	add_child(trunk)

func _rock(pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.72
	mesh.height = 0.95
	mesh_instance.mesh = mesh
	mesh_instance.scale = Vector3(1.2, 0.72, 0.9)
	mesh_instance.position.y = 0.35
	mesh_instance.material_override = _material(Color(0.42, 0.45, 0.43))
	body.add_child(mesh_instance)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.72
	shape.shape = sphere
	shape.position.y = 0.4
	body.add_child(shape)
	add_child(body)

func _grass_patch(pos: Vector3) -> void:
	var patch := Node3D.new()
	patch.position = pos
	for i in range(17):
		var blade := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.12, randf_range(0.45, 0.85), 0.12)
		blade.mesh = mesh
		blade.position = Vector3(randf_range(-1.25, 1.25), mesh.size.y / 2.0, randf_range(-1.0, 1.0))
		blade.rotation_degrees.z = randf_range(-18, 18)
		blade.material_override = _material(Color(0.43, randf_range(0.55, 0.72), 0.25))
		patch.add_child(blade)
	add_child(patch)

func _sign(pos: Vector3) -> void:
	var sign := Node3D.new()
	sign.name = "TrailSign"
	sign.position = pos
	sign.add_to_group("interactables")
	var post := MeshInstance3D.new()
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.16, 1.8, 0.16)
	post.mesh = post_mesh
	post.position.y = 0.9
	post.material_override = _material(Color(0.31, 0.19, 0.11))
	sign.add_child(post)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(1.7, 0.8, 0.16)
	board.mesh = board_mesh
	board.position.y = 1.65
	board.material_override = _material(Color(0.55, 0.35, 0.19))
	sign.add_child(board)
	add_child(sign)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	return mat

func _build_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0.1, 5)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var status_label := Label.new()
	status_label.text = "Welcome to Greenvale"
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	status_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	status_label.add_theme_constant_override("shadow_offset_x", 2)
	status_label.add_theme_constant_override("shadow_offset_y", 2)
	status_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	status_label.offset_left = 24
	status_label.offset_top = 18
	status_label.offset_right = -24
	status_label.offset_bottom = 58
	layer.add_child(status_label)
	status_label.add_to_group("greenvale_status")
	var joystick := Control.new()
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.name = "VirtualJoystick"
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.offset_left = 28
	joystick.offset_top = -210
	joystick.offset_right = 208
	joystick.offset_bottom = -30
	joystick.add_to_group("mobile_joystick")
	layer.add_child(joystick)
	var interact := Button.new()
	interact.text = "Interact"
	interact.custom_minimum_size = Vector2(132, 64)
	interact.add_theme_font_size_override("font_size", 20)
	interact.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact.offset_left = -164
	interact.offset_top = -104
	interact.offset_right = -28
	interact.offset_bottom = -30
	layer.add_child(interact)
	interact.pressed.connect(func():
		var p := get_node_or_null("Player")
		if p:
			p.try_interact()
	)
