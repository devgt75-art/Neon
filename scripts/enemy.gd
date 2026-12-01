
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
@onready var visual: NeonCharacterVisual = get_node_or_null("Visual") as NeonCharacterVisual


func _ready() -> void:
	speed = maxf(0.0, speed)
	max_health = maxf(1.0, max_health)
	contact_damage = maxf(0.0, contact_damage)
	attack_interval = maxf(0.1, attack_interval)
	attack_range = maxf(1.0, attack_range)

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

	if not _is_target_alive():
		target = null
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


func _is_target_alive() -> bool:
	if not is_instance_valid(target):
		return false

	if not target.is_in_group("player"):
		return false

	if target.has_method("get_health_ratio"):
		return float(target.get_health_ratio()) > 0.0

	return true


func _find_target() -> void:
	target = null

	var players := get_tree().get_nodes_in_group("player")

	for candidate in players:
		if not is_instance_valid(candidate):
			continue

		if not candidate is Node2D:
			continue

		var player_node := candidate as Node2D

		if player_node.has_method("get_health_ratio"):
			if float(player_node.get_health_ratio()) <= 0.0:
				continue

		target = player_node
		return


func _attack_player() -> void:
	if is_dead:
		return

	if attack_cooldown > 0.0:
		return

	if not _is_target_alive():
		return

	if not target.has_method("take_damage"):
		return

	if contact_damage <= 0.0:
		return

	target.take_damage(contact_damage)
	if is_instance_valid(visual):
		visual.play_attack(target.global_position - global_position)

	attack_cooldown = attack_interval


func take_damage(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	current_health = maxf(
		0.0,
		current_health - amount
	)
	if is_instance_valid(visual):
		visual.play_hit()

	if current_health <= 0.0:
		die()


func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	target = null
	if is_instance_valid(visual):
		visual.play_death()

	set_physics_process(false)
	set_collision_layer(0)
	set_collision_mask(0)

	var managers := get_tree().get_nodes_in_group(
		"progression_manager"
	)

	if not managers.is_empty():
		var manager = managers[0]

		if is_instance_valid(manager):
			if manager.has_method("register_enemy_kill"):
				manager.register_enemy_kill()

	enemy_died.emit()
	await get_tree().create_timer(0.42).timeout
	queue_free()
