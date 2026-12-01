
extends CharacterBody2D
class_name Player

signal health_changed(current: float, maximum: float)
signal player_died

@export var move_speed: float = 260.0
@export var max_health: float = 100.0

var current_health: float
var is_alive := true
var can_take_damage := true

func _ready() -> void:
    current_health = max_health
    add_to_group("player")
    health_changed.emit(current_health, max_health)


func _physics_process(_delta: float) -> void:
    if not is_alive:
        velocity = Vector2.ZERO
        return

    var direction := Input.get_vector(
        "ui_left",
        "ui_right",
        "ui_up",
        "ui_down"
    )

    velocity = direction * move_speed
    move_and_slide()


func take_damage(amount: float) -> void:
    if not is_alive or not can_take_damage:
        return

    if amount <= 0.0:
        return

    current_health = maxf(0.0, current_health - amount)
    health_changed.emit(current_health, max_health)

    if current_health <= 0.0:
        die()


func heal(amount: float) -> void:
    if not is_alive or amount <= 0.0:
        return

    current_health = minf(
        max_health,
        current_health + amount
    )

    health_changed.emit(current_health, max_health)


func die() -> void:
    if not is_alive:
        return

    is_alive = false
    velocity = Vector2.ZERO
    player_died.emit()
