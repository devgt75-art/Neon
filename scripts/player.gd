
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
var joystick: MobileJoystick
var fire_timer: float = 0.0
var is_dead: bool = false


func _ready() -> void:
	current_health = max_health
	add_to_group("player")


func set_joystick(value: MobileJoystick) -> void:
	joystick = value


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	_handle_movement()
	_handle_automatic_attack(delta)


func _handle_movement() -> void:
	var direction := Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	if is_instance_valid(joystick):
		var touch_direction := joystick.get_direction()

		if touch_direction.length() > 0.1:
			direction = touch_direction

	velocity = direction.normalized() * move_speed
	move_and_slide()


func _handle_automatic_attack(delta: float) -> void:
	fire_timer -= delta

	if fire_timer > 0.0:
		return

	var enemy := _find_nearest_enemy()

	if not is_instance_valid(enemy):
		return

	var distance := global_position.distance_to(enemy.global_position)

	if distance > attack_range:
		return

	_shoot_at(enemy)
	fire_timer = fire_rate


func _find_nearest_enemy() -> Node2D:
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var shortest_distance := attack_range

	for item in enemies:
		var enemy := item as Node2D

		if not is_instance_valid(enemy):
			continue

		var distance := global_position.distance_to(enemy.global_position)

		if distance < shortest_distance:
			shortest_distance = distance
			nearest = enemy

	return nearest


func _shoot_at(enemy: Node2D) -> void:
	var projectile := PROJECTILE_SCENE.instantiate() as Projectile

	if projectile == null:
		return

	projectile.global_position = global_position
	projectile.direction = global_position.direction_to(enemy.global_position)
	projectile.damage = projectile_damage

	get_tree().current_scene.add_child(projectile)


func take_damage(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	current_health = maxf(0.0, current_health - amount)

	if current_health <= 0.0:
		die()


func heal(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	current_health = minf(max_health, current_health + amount)


func die() -> void:
	if is_dead:
		return

	is_dead = true
	player_died.emit()
	queue_free()
