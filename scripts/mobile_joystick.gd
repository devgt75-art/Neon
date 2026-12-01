
extends Control
class_name MobileJoystick

@export var joystick_radius: float = 85.0
@export var knob_radius: float = 35.0
@export var dead_zone: float = 0.08

var direction: Vector2 = Vector2.ZERO
var is_dragging: bool = false
var touch_index: int = -1

var joystick_center: Vector2 = Vector2.ZERO
var knob_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2(200, 200)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = false

	joystick_radius = maxf(20.0, joystick_radius)
	knob_radius = clampf(knob_radius, 5.0, joystick_radius)

	_update_center()
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_center()


func _update_center() -> void:
	joystick_center = size / 2.0

	if not is_dragging:
		knob_position = joystick_center

	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if is_dragging:
				return

			is_dragging = true
			touch_index = event.index

			_update_joystick(event.position)
			accept_event()

		elif event.index == touch_index:
			_release_joystick()
			accept_event()

	elif event is InputEventScreenDrag:
		if is_dragging and event.index == touch_index:
			_update_joystick(event.position)
			accept_event()

	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if not is_dragging:
					is_dragging = true
					touch_index = -2
					_update_joystick(event.position)
			elif touch_index == -2:
				_release_joystick()
			accept_event()

	elif event is InputEventMouseMotion:
		if is_dragging and touch_index == -2:
			_update_joystick(event.position)
			accept_event()


func _update_joystick(position: Vector2) -> void:
	if joystick_radius <= 0.0:
		return

	var offset := position - joystick_center

	offset = offset.limit_length(joystick_radius)

	knob_position = joystick_center + offset

	var normalized_direction := offset / joystick_radius

	if normalized_direction.length() < dead_zone:
		direction = Vector2.ZERO
	else:
		direction = normalized_direction.limit_length(1.0)

	queue_redraw()


func _release_joystick() -> void:
	is_dragging = false
	touch_index = -1

	direction = Vector2.ZERO
	knob_position = joystick_center

	queue_redraw()


func get_direction() -> Vector2:
	return direction


func _draw() -> void:
	draw_circle(
		joystick_center,
		joystick_radius,
		Color(0.1, 0.75, 0.95, 0.16)
	)

	draw_arc(
		joystick_center,
		joystick_radius,
		0.0,
		TAU,
		64,
		Color(0.2, 0.85, 1.0, 0.8),
		3.0
	)

	draw_circle(
		knob_position,
		knob_radius,
		Color(0.1, 0.75, 1.0, 0.8)
	)

	draw_arc(
		knob_position,
		knob_radius,
		0.0,
		TAU,
		48,
		Color(0.75, 0.95, 1.0, 1.0),
		2.5
	)
