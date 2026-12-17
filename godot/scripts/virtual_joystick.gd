extends Control

const RADIUS := 72.0
const KNOB_RADIUS := 27.0

var finger_id := -1
var mouse_down := false
var value := Vector2.ZERO
var knob_position := Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(180, 180)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func get_value() -> Vector2:
	return value

func _gui_input(event: InputEvent) -> void:
	var center := size / 2.0
	if event is InputEventScreenTouch:
		if event.pressed and finger_id == -1:
			finger_id = event.index
			_update_value(event.position, center)
		elif not event.pressed and event.index == finger_id:
			finger_id = -1
			value = Vector2.ZERO
			knob_position = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == finger_id:
		_update_value(event.position, center)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_down = event.pressed
		if mouse_down:
			_update_value(event.position, center)
		else:
			value = Vector2.ZERO
			knob_position = Vector2.ZERO
			queue_redraw()
	elif event is InputEventMouseMotion and mouse_down:
		_update_value(event.position, center)

func _update_value(point: Vector2, center: Vector2) -> void:
	var offset := (point - center).limit_length(RADIUS)
	knob_position = offset
	value = offset / RADIUS
	queue_redraw()

func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, RADIUS, Color(0.06, 0.10, 0.12, 0.42))
	draw_arc(center, RADIUS, 0, TAU, 64, Color(0.88, 0.91, 0.84, 0.72), 3.0)
	draw_circle(center + knob_position, KNOB_RADIUS, Color(0.91, 0.91, 0.82, 0.88))
	draw_arc(center + knob_position, KNOB_RADIUS, 0, TAU, 48, Color(0.25, 0.31, 0.27, 0.85), 2.0)
