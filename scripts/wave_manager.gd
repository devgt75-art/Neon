
extends Node2D
class_name WaveManager

signal wave_started(wave_number: int)
signal wave_completed(wave_number: int)

const ENEMY_SCENE = preload("res://scenes/Enemy.tscn")

const ARENA_SIZE := Vector2(1800, 1800)
const SPAWN_MARGIN := 100.0
const SPAWN_INTERVAL := 0.65
const RETRY_INTERVAL := 1.0

var wave_number: int = 0
var enemies_alive: int = 0
var enemies_pending: int = 0
var wave_active: bool = false

var spawn_timer: Timer
var next_wave_timer: Timer


func _ready() -> void:
	randomize()
	add_to_group("wave_manager")
	_create_timers()
	next_wave_timer.start(3.0)


func _create_timers() -> void:
	spawn_timer = Timer.new()
	spawn_timer.wait_time = SPAWN_INTERVAL
	spawn_timer.timeout.connect(_spawn_enemy)
	add_child(spawn_timer)

	next_wave_timer = Timer.new()
	next_wave_timer.one_shot = true
	next_wave_timer.timeout.connect(_start_wave)
	add_child(next_wave_timer)


func _start_wave() -> void:
	if wave_active:
		return

	var players := get_tree().get_nodes_in_group("player")

	if players.is_empty():
		next_wave_timer.start(RETRY_INTERVAL)
		return

	var target := players[0] as Node2D

	if not is_instance_valid(target):
		next_wave_timer.start(RETRY_INTERVAL)
		return

	if target.has_method("get_health_ratio"):
		if float(target.get_health_ratio()) <= 0.0:
			next_wave_timer.start(RETRY_INTERVAL)
			return

	wave_number += 1
	wave_active = true

	enemies_pending = 3 + wave_number * 2
	enemies_alive = 0

	wave_started.emit(wave_number)

	spawn_timer.start()


func _spawn_enemy() -> void:
	if not wave_active:
		spawn_timer.stop()
		return

	if enemies_pending <= 0:
		spawn_timer.stop()
		_check_wave_complete()
		return

	var players := get_tree().get_nodes_in_group("player")

	if players.is_empty():
		spawn_timer.start(RETRY_INTERVAL)
		return

	var target := players[0] as Node2D

	if not is_instance_valid(target):
		spawn_timer.start(RETRY_INTERVAL)
		return

	if target.has_method("get_health_ratio"):
		if float(target.get_health_ratio()) <= 0.0:
			spawn_timer.stop()
			return

	var enemy := ENEMY_SCENE.instantiate() as Enemy

	if enemy == null:
		push_error("ساخت دشمن ناموفق بود؛ تلاش مجدد انجام می‌شود")
		spawn_timer.start(RETRY_INTERVAL)
		return

	var difficulty := Difficulty.get_current_difficulty()

	enemy.speed = maxf(
		0.0,
		(105.0 + wave_number * 5.0) *
		float(difficulty.get("enemy_speed", 1.0))
	)

	enemy.max_health = maxf(
		1.0,
		(40.0 + wave_number * 12.0) *
		float(difficulty.get("enemy_health", 1.0))
	)

	enemy.contact_damage = maxf(
		0.0,
		(10.0 + wave_number * 1.5) *
		float(difficulty.get("enemy_damage", 1.0))
	)

	var angle := randf_range(0.0, TAU)
	var distance := randf_range(550.0, 700.0)

	var spawn_position := target.global_position
	spawn_position += Vector2.from_angle(angle) * distance

	var minimum := Vector2(SPAWN_MARGIN, SPAWN_MARGIN)
	var maximum := ARENA_SIZE - minimum

	spawn_position = spawn_position.clamp(
		minimum,
		maximum
	)

	add_child(enemy)
	enemy.global_position = spawn_position

	enemy.enemy_died.connect(_on_enemy_died)

	enemies_alive += 1
	enemies_pending -= 1

	if enemies_pending <= 0:
		spawn_timer.stop()


func _on_enemy_died() -> void:
	if not wave_active:
		return

	enemies_alive = maxi(0, enemies_alive - 1)
	_check_wave_complete()


func _check_wave_complete() -> void:
	if not wave_active:
		return

	if enemies_alive != 0 or enemies_pending != 0:
		return

	wave_active = false
	spawn_timer.stop()

	wave_completed.emit(wave_number)

	var managers := get_tree().get_nodes_in_group(
		"progression_manager"
	)

	if not managers.is_empty():
		var progression = managers[0]

		if progression.has_method("register_wave_completed"):
			progression.register_wave_completed(wave_number)

	next_wave_timer.start(4.0)


func get_remaining_enemies() -> int:
	return enemies_alive + enemies_pending


func get_wave_number() -> int:
	return wave_number
