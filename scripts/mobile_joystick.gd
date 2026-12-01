
extends Control
class_name MobileJoystick

var joystick_center := Vector2.ZERO
var knob_position := Vector2.ZERO
var output_vector := Vector2.ZERO

var is_pressed := false

@export var base_radius: float = 75.0
@export var knob_radius: float = 30.0


func _ready() -> void:
    custom_minimum_size = Vector2(180, 180)
    mouse_filter = Control.MOUSE_FILTER_STOP


func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and _is_inside(event.position):
            is_pressed = true
            _update_joystick(event.position)

        elif not event.pressed and is_pressed:
            is_pressed = false
            output_vector = Vector2.ZERO
            queue_redraw()

    elif event is InputEventScreenDrag and is_pressed:
        _update_joystick(event.position)


func _is_inside(screen_position: Vector2) -> bool:
    var local_position := get_global_transform_with_canvas().affine_inverse() * screen_position

    return Rect2(Vector2.ZERO, size).has_point(local_position)


func _update_joystick(screen_position: Vector2) -> void:
    var local_position := get_global_transform_with_canvas().affine_inverse() * screen_position

    joystick_center = size / 2.0

    var offset := local_position - joystick_center

    if offset.length() > base_radius:
        offset = offset.normalized() * base_radius

    knob_position = joystick_center + offset

    output_vector = offset / base_radius

    queue_redraw()


func get_direction() -> Vector2:
    return output_vector


func _draw() -> void:
    joystick_center = size / 2.0

    draw_circle(
        joystick_center,
        base_radius,
        Color(0.03, 0.12, 0.2, 0.65)
    )

    draw_arc(
        joystick_center,
        base_radius,
        0,
        TAU,
        64,
        Color("#20CFE8"),
        3.0
    )

    var current_knob := knob_position

    if not is_pressed:
        current_knob = joystick_center

    draw_circle(
        current_knob,
        knob_radius,
        Color("#36E5F2", 0.9)
    )

    draw_arc(
        current_knob,
        knob_radius,
        0,
        TAU,
        48,
        Color.WHITE,
        2.0
    )
