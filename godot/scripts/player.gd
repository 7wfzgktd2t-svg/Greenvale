extends CharacterBody3D

const SPEED := 5.2
const ACCELERATION := 18.0

var joystick: Control
var status: Label

func _ready() -> void:
	_add_keyboard_actions()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.65
	var visual := MeshInstance3D.new()
	visual.mesh = capsule
	visual.position.y = 0.85
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.32, 0.48, 0.72)
	visual.material_override = material
	add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 9.5, 11.5)
	camera.rotation_degrees = Vector3(-39, 0, 0)
	camera.current = true
	camera.fov = 48
	add_child(camera)
	joystick = get_tree().get_first_node_in_group("mobile_joystick")
	status = get_tree().get_first_node_in_group("greenvale_status")

func _add_keyboard_actions() -> void:
	var actions := {"move_left": KEY_A, "move_right": KEY_D, "move_up": KEY_W, "move_down": KEY_S}
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.keycode = actions[action]
		InputMap.action_add_event(action, event)

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var arrows := Vector2(Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"), Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up"))
	if arrows.length() > input_vector.length():
		input_vector = arrows
	if joystick and joystick.has_method("get_value"):
		var touch_value: Vector2 = joystick.get_value()
		if touch_value.length() > 0.12:
			input_vector = touch_value
	input_vector = input_vector.limit_length(1.0)
	var desired := Vector3(input_vector.x, 0, input_vector.y) * SPEED
	velocity.x = move_toward(velocity.x, desired.x, ACCELERATION * delta)
	velocity.z = move_toward(velocity.z, desired.z, ACCELERATION * delta)
	if input_vector.length() > 0.08:
		rotation.y = lerp_angle(rotation.y, atan2(-input_vector.x, -input_vector.y), 12.0 * delta)
	velocity.y -= 22.0 * delta
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		try_interact()

func try_interact() -> void:
	var closest: Node3D
	var best_distance := 2.8
	for candidate in get_tree().get_nodes_in_group("interactables"):
		if candidate is Node3D:
			var distance := global_position.distance_to(candidate.global_position)
			if distance < best_distance:
				best_distance = distance
				closest = candidate
	if closest:
		_set_status("The trail sign reads: Welcome to Greenvale!")
	else:
		_set_status("Nothing nearby to interact with.")

func _set_status(message: String) -> void:
	if status:
		status.text = message
