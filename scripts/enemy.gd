
extends CharacterBody2D
class_name Enemy

signal enemy_died

@export var speed: float = 105.0
@export var max_health: float = 40.0
@export var contact_damage: float = 10.0
@export var attack_interval: float = 0.8
@export var attack_range: float = 48.0

var current_health: float = 40.0
var attack_cooldown: float = 0.0
var target: Node2D
var is_dead: bool = false


func _ready() -> void:
	max_health = maxf(1.0, max_health)
	speed = maxf(0.0, speed)
	contact_damage = maxf(0.0, contact_damage)
	attack_interval = maxf(0.1, attack_interval)

	current_health = max_health
	add_to_group("enemies")


func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return

	attack_cooldown = maxf(
		0.0,
		attack_cooldown - delta
	)

	if not is_instance_valid(target):
		_find_target()

	if not is_instance_valid(target):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if target.is_in_group("player") and target.has_method("get_health_ratio"):
		if float(target.get_health_ratio()) <= 0.0:
			velocity = Vector2.ZERO
			move_and_slide()
			return

	var distance := global_position.distance_to(
		target.global_position
	)

	if distance > attack_range:
		var direction := global_position.direction_to(
			target.global_position
		)

		velocity = direction * speed
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		move_and_slide()
		_attack_player()


func _find_target() -> void:
	var players := get_tree().get_nodes_in_group("player")

	target = null

	for candidate in players:
		if not is_instance_valid(candidate):
			continue

		if not candidate is Node2D:
			continue

		if candidate.has_method("get_health_ratio"):
			if float(candidate.get_health_ratio()) <= 0.0:
				continue

		target = candidate as Node2D
		return


func _attack_player() -> void:
	if is_dead or attack_cooldown > 0.0:
		return

	if not is_instance_valid(target):
		return

	if not target.has_method("take_damage"):
		return

	target.take_damage(contact_damage)
	attack_cooldown = attack_interval


func take_damage(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	current_health = maxf(
		0.0,
		current_health - amount
	)

	if current_health <= 0.0:
		die()


func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO

	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0

	var managers := get_tree().get_nodes_in_group(
		"progression_manager"
	)

	if not managers.is_empty():
		var manager = managers[0]

		if manager.has_method("register_enemy_kill"):
			manager.register_enemy_kill()

	enemy_died.emit()
	queue_free()
