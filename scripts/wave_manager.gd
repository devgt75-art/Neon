
extends Node2D
class_name WaveManager

signal wave_started(wave_number: int)
signal wave_completed(wave_number: int)

const ENEMY_SCENE = preload("res://scenes/Enemy.tscn")

const ARENA_SIZE := Vector2(1800, 1800)
const SPAWN_MARGIN := 100.0
const SPAWN_INTERVAL := 0.65
const RETRY_INTERVAL := 1.0
const MAX_WAVE_ENEMIES := 100
const MAX_ENEMY_SPEED := 350.0
const MAX_ENEMY_HEALTH := 2500.0
const MAX_ENEMY_DAMAGE := 150.0

var wave_number: int = 0
var enemies_alive: int = 0
var enemies_pending: int = 0
var wave_active: bool = false
var run_ended: bool = false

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
	if wave_active or run_ended:
		return

	var target := _get_valid_player()

	if target == null:
		next_wave_timer.start(RETRY_INTERVAL)
		return

	wave_number += 1
	wave_active = true

	enemies_pending = mini(
		3 + wave_number * 2,
		MAX_WAVE_ENEMIES
	)
	enemies_alive = 0

	wave_started.emit(wave_number)
	spawn_timer.start()


func _spawn_enemy() -> void:
	if not wave_active or run_ended:
		spawn_timer.stop()
		return

	if enemies_pending <= 0:
		spawn_timer.stop()
		_check_wave_complete()
		return

	var target := _get_valid_player()

	if target == null:
		spawn_timer.stop()
		return

	var enemy := ENEMY_SCENE.instantiate() as Enemy

	if enemy == null:
		push_error("ساخت دشمن ناموفق بود؛ تلاش مجدد انجام می‌شود")
		spawn_timer.start(RETRY_INTERVAL)
		return

	var difficulty: Dictionary = Difficulty.get_current_difficulty()

	var speed_multiplier := maxf(
		0.1,
		float(difficulty.get("enemy_speed", 1.0))
	)

	var health_multiplier := maxf(
		0.1,
		float(difficulty.get("enemy_health", 1.0))
	)

	var damage_multiplier := maxf(
		0.0,
		float(difficulty.get("enemy_damage", 1.0))
	)

	enemy.speed = minf(
		MAX_ENEMY_SPEED,
		(105.0 + wave_number * 5.0) * speed_multiplier
	)

	enemy.max_health = minf(
		MAX_ENEMY_HEALTH,
		(40.0 + wave_number * 12.0) * health_multiplier
	)

	enemy.contact_damage = minf(
		MAX_ENEMY_DAMAGE,
		(10.0 + wave_number * 1.5) * damage_multiplier
	)

	var angle := randf_range(0.0, TAU)
	var distance := randf_range(550.0, 700.0)

	var spawn_position := target.global_position
	spawn_position += Vector2.from_angle(angle) * distance

	var minimum := Vector2(SPAWN_MARGIN, SPAWN_MARGIN)
	var maximum := ARENA_SIZE - minimum

	spawn_position = spawn_position.clamp(minimum, maximum)

	add_child(enemy)
	enemy.global_position = spawn_position

	enemy.enemy_died.connect(_on_enemy_died)

	enemies_alive += 1
	enemies_pending -= 1

	if enemies_pending <= 0:
		spawn_timer.stop()


func _get_valid_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")

	for candidate in players:
		if not is_instance_valid(candidate):
			continue

		if not candidate is Node2D:
			continue

		if candidate.has_method("get_health_ratio"):
			if float(candidate.get_health_ratio()) <= 0.0:
				continue

		return candidate as Node2D

	return null


func _on_enemy_died() -> void:
	if not wave_active or run_ended:
		return

	enemies_alive = maxi(0, enemies_alive - 1)
	_check_wave_complete()


func _check_wave_complete() -> void:
	if not wave_active or run_ended:
		return

	if enemies_alive > 0 or enemies_pending > 0:
		return

	wave_active = false
	spawn_timer.stop()

	wave_completed.emit(wave_number)

	var managers := get_tree().get_nodes_in_group(
		"progression_manager"
	)

	if not managers.is_empty():
		var progression = managers[0]

		if is_instance_valid(progression):
			if progression.has_method("register_wave_completed"):
				progression.register_wave_completed(wave_number)

	next_wave_timer.start(4.0)


func stop_run() -> void:
	if run_ended:
		return

	run_ended = true
	wave_active = false
	enemies_pending = 0

	spawn_timer.stop()
	next_wave_timer.stop()


func get_remaining_enemies() -> int:
	return enemies_alive + enemies_pending


func get_wave_number() -> int:
	return wave_number
