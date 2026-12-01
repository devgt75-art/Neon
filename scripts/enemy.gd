
extends CharacterBody2D
class_name Enemy

signal enemy_died(enemy: Enemy)

@export var move_speed: float = 115.0
@export var max_health: float = 40.0
@export var contact_damage: float = 10.0
@export var attack_interval: float = 1.0

var current_health: float
var target: Node2D
var attack_timer: float = 0.0
var is_alive: bool = true


func _ready() -> void:
    current_health = max_health
    add_to_group("enemies")


func _physics_process(delta: float) -> void:
    if not is_alive:
        return

    if not is_instance_valid(target):
        var players := get_tree().get_nodes_in_group("player")

        if players.size() > 0:
            target = players[0] as Node2D

    if not is_instance_valid(target):
        velocity = Vector2.ZERO
        return

    var direction := global_position.direction_to(
        target.global_position
    )

    velocity = direction * move_speed
    move_and_slide()

    _handle_contact_damage(delta)


func _handle_contact_damage(delta: float) -> void:
    attack_timer -= delta

    if attack_timer > 0.0:
        return

    for body in $AttackArea.get_overlapping_bodies():
        if body.is_in_group("player") and body.has_method("take_damage"):
            body.take_damage(contact_damage)
            attack_timer = attack_interval
            return


func take_damage(amount: float) -> void:
    if not is_alive or amount <= 0.0:
        return

    current_health = maxf(
        0.0,
        current_health - amount
    )

    if current_health <= 0.0:
        die()


func die() -> void:
    if not is_alive:
        return

    is_alive = false
    enemy_died.emit(self)

    var managers := get_tree().get_nodes_in_group(
        "progression_manager"
    )

    if not managers.is_empty():
        managers[0].register_enemy_kill()

    queue_free()
