
extends CharacterBody2D
class_name Player

signal health_changed(current_health: float, maximum_health: float)
signal player_died

@export var base_speed: float = 260.0
@export var base_max_health: float = 100.0
@export var base_damage: float = 20.0
@export var base_fire_rate: float = 0.45

var speed: float = 260.0
var max_health: float = 100.0
var current_health: float = 100.0
var damage: float = 20.0
var fire_rate: float = 0.45
var fire_timer: float = 0.0

var is_dead: bool = false

var joystick: MobileJoystick
var projectile_scene = preload("res://scenes/Projectile.tscn")
@onready var visual: NeonCharacterVisual = get_node_or_null("Visual") as NeonCharacterVisual


func _ready() -> void:
	add_to_group("player")

	_apply_hero_bonuses()
	_apply_upgrade_bonuses()

	speed = maxf(1.0, speed)
	max_health = maxf(1.0, max_health)
	damage = maxf(1.0, damage)
	fire_rate = maxf(0.08, fire_rate)

	current_health = max_health

	health_changed.emit(current_health, max_health)


func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return

	fire_timer = maxf(0.0, fire_timer - delta)

	var input_direction := _get_movement_input()

	velocity = input_direction * speed
	move_and_slide()

	_update_auto_attack()


func _apply_hero_bonuses() -> void:
	speed = base_speed
	max_health = base_max_health
	damage = base_damage
	fire_rate = base_fire_rate

	var hero := Heroes.get_selected_hero()

	if hero.is_empty():
		return

	speed *= float(hero.get("speed", 1.0))
	max_health *= float(hero.get("health", 100.0)) / 100.0
	damage *= float(hero.get("damage", 1.0))


func _apply_upgrade_bonuses() -> void:
	var bonuses: Dictionary = Upgrades.get_player_bonuses()

	damage *= float(bonuses.get("damage", 1.0))
	speed *= float(bonuses.get("speed", 1.0))
	max_health *= float(bonuses.get("health", 1.0))

	var fire_rate_bonus := float(bonuses.get("fire_rate", 1.0))

	fire_rate = base_fire_rate / maxf(0.1, fire_rate_bonus)


func _get_movement_input() -> Vector2:
	var direction := Vector2.ZERO

	if joystick != null and is_instance_valid(joystick):
		direction = joystick.get_direction()

	if direction.length() < 0.1:
		direction = Input.get_vector(
			"move_left",
			"move_right",
			"move_up",
			"move_down"
		)

	return direction.limit_length(1.0)


func set_joystick(value: MobileJoystick) -> void:
	joystick = value


func _update_auto_attack() -> void:
	if is_dead or fire_timer > 0.0:
		return

	var enemies := get_tree().get_nodes_in_group("enemies")

	if enemies.is_empty():
		return

	var nearest_enemy: Node2D = null
	var nearest_distance := INF

	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue

		if not enemy is Enemy:
			continue

		var enemy_node := enemy as Enemy

		if enemy_node.is_dead:
			continue

		var distance := global_position.distance_squared_to(
			enemy_node.global_position
		)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy_node

	if not is_instance_valid(nearest_enemy):
		return

	var direction := (
		nearest_enemy.global_position - global_position
	).normalized()

	if direction == Vector2.ZERO:
		return

	_fire_projectile(direction)


func _fire_projectile(direction: Vector2) -> void:
	if is_dead:
		return

	var current_scene := get_tree().current_scene

	if current_scene == null:
		return

	var projectile := projectile_scene.instantiate() as Projectile

	if projectile == null:
		push_error("ساخت گلوله ناموفق بود")
		return

	projectile.damage = damage
	projectile.direction = direction

	current_scene.add_child(projectile)
	projectile.global_position = global_position
	if is_instance_valid(visual):
		visual.play_attack(direction)

	fire_timer = maxf(0.08, fire_rate)


func take_damage(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	current_health = maxf(0.0, current_health - amount)
	if is_instance_valid(visual):
		visual.play_hit()

	if is_instance_valid(Settings):
		Settings.vibrate(100)

	health_changed.emit(current_health, max_health)

	if current_health <= 0.0:
		_die()


func heal(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	current_health = minf(max_health, current_health + amount)
	health_changed.emit(current_health, max_health)


func _die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	if is_instance_valid(visual):
		visual.process_mode = Node.PROCESS_MODE_ALWAYS
		visual.play_death()

	set_physics_process(false)

	collision_layer = 0
	collision_mask = 0

	player_died.emit()


func get_health_ratio() -> float:
	if max_health <= 0.0:
		return 0.0

	return clampf(current_health / max_health, 0.0, 1.0)
