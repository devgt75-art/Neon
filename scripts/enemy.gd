
extends CharacterBody2D
class_name Enemy

signal enemy_died

@export var speed: float = 105.0
@export var max_health: float = 40.0
@export var contact_damage: float = 10.0
@export var attack_interval: float = 0.8

var current_health: float
var attack_cooldown: float = 0.0
var target: Node2D
var is_dead: bool = false


func _ready() -> void:
	current_health = max_health
	add_to_group("enemies")

	var attack_area := get_node_or_null("AttackArea")

	if attack_area is Area2D:
		attack_area.body_entered.connect(_on_attack_area_body_entered)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)

	if not is_instance_valid(target):
		_find_target()

	if is_instance_valid(target):
		var direction := global_position.direction_to(target.global_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()


func _find_target() -> void:
	var players := get_tree().get_nodes_in_group("player")

	if players.is_empty():
		target = null
		return

	target = players[0] as Node2D


func _on_attack_area_body_entered(body: Node2D) -> void:
	if is_dead:
		return

	if body.is_in_group("player"):
		_attack_player(body)


func _attack_player(body: Node2D) -> void:
	if attack_cooldown > 0.0:
		return

	if not body.has_method("take_damage"):
		return

	body.take_damage(contact_damage)
	attack_cooldown = attack_interval


func take_damage(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	current_health -= amount

	if current_health <= 0.0:
		die()


func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO

	var managers := get_tree().get_nodes_in_group("progression_manager")

	if not managers.is_empty():
		if managers[0].has_method("register_enemy_kill"):
			managers[0].register_enemy_kill()

	enemy_died.emit()
	queue_free()
