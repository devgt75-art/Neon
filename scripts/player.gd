
extends CharacterBody2D
class_name Player

signal player_died

const PROJECTILE_SCENE = preload("res://scenes/Projectile.tscn")

@export var move_speed: float = 300.0
@export var max_health: float = 100.0
@export var attack_range: float = 650.0
@export var fire_rate: float = 0.55
@export var projectile_damage: float = 25.0

var current_health: float
var shoot_timer: float = 0.0
var is_alive: bool = true

var joystick: MobileJoystick


func _ready() -> void:
    current_health = max_health
    add_to_group("player")


func set_joystick(joystick_node: MobileJoystick) -> void:
    joystick = joystick_node


func _physics_process(delta: float) -> void:
    if not is_alive:
        return

    _handle_movement()
    _handle_shooting(delta)


func _handle_movement() -> void:
    var direction := Input.get_vector(
        "ui_left", "ui_right", "ui_up", "ui_down"
    )

    if is_instance_valid(joystick):
        if joystick.get_direction().length() > 0.1:
            direction = joystick.get_direction()

    velocity = direction * move_speed
    move_and_slide()


func _handle_shooting(delta: float) -> void:
    shoot_timer -= delta

    if shoot_timer > 0.0:
        return

    var target := _find_nearest_enemy()

    if target == null:
        return

    if global_position.distance_to(target.global_position) > attack_range:
        return

    _fire_projectile(target)
    shoot_timer = fire_rate


func _find_nearest_enemy() -> Node2D:
    var enemies := get_tree().get_nodes_in_group("enemies")
    var nearest: Node2D = null
    var nearest_distance := attack_range

    for enemy in enemies:
        if not is_instance_valid(enemy) or not enemy is Node2D:
            continue

        var enemy_node := enemy as Node2D
        var distance := global_position.distance_to(
            enemy_node.global_position
        )

        if distance < nearest_distance:
            nearest_distance = distance
            nearest = enemy_node

    return nearest


func _fire_projectile(target: Node2D) -> void:
    var projectile := PROJECTILE_SCENE.instantiate() as Projectile

    if projectile == null:
        return

    var scene := get_tree().current_scene

    if scene == null:
        return

    scene.add_child(projectile)
    projectile.global_position = global_position
    projectile.damage = projectile_damage

    projectile.set_direction(
        global_position.direction_to(target.global_position)
    )


func take_damage(amount: float) -> void:
    if not is_alive or amount <= 0.0:
        return

    current_health = maxf(0.0, current_health - amount)

    if current_health <= 0.0:
        die()


func heal(amount: float) -> void:
    if not is_alive or amount <= 0.0:
        return

    current_health = minf(max_health, current_health + amount)


func die() -> void:
    if not is_alive:
        return

    is_alive = false
    velocity = Vector2.ZERO

    player_died.emit()
    queue_free()
