
extends Node
class_name ProgressionManager

var current_experience: int = 0
var required_experience: int = 100
var player_level: int = 1

var total_kills: int = 0
var best_wave: int = 0

var current_run_kills: int = 0
var run_finished: bool = false
var last_registered_wave: int = 0


func _ready() -> void:
	add_to_group("progression_manager")

	player_level = maxi(1, Profile.level)
	current_experience = maxi(0, Profile.experience)

	total_kills = maxi(0, Profile.total_kills)
	best_wave = maxi(0, Profile.best_wave)

	required_experience = _get_experience_requirement(player_level)

	current_run_kills = 0
	last_registered_wave = 0
	run_finished = false

	Profile.register_run()
	Missions.register_run()

	Achievements.register_level(player_level)
	Achievements.register_kill(total_kills)


func _get_experience_requirement(level: int) -> int:
	return 100 + (maxi(1, level) - 1) * 50


func register_enemy_kill() -> void:
	if run_finished:
		return

	current_run_kills += 1
	total_kills += 1

	Profile.total_kills = total_kills

	var multiplier := maxf(
		0.0,
		Difficulty.get_reward_multiplier()
	)

	var coin_reward := maxi(
		0,
		roundi(10.0 * multiplier)
	)

	var experience_reward := maxi(
		0,
		roundi(20.0 * multiplier)
	)

	Profile.add_coins(coin_reward)

	Missions.register_kill()
	Achievements.register_kill(total_kills)

	add_experience(experience_reward)

	Profile.save_profile()


func add_experience(amount: int) -> void:
	if amount <= 0 or run_finished:
		return

	current_experience += amount

	while current_experience >= required_experience:
		current_experience -= required_experience

		player_level += 1
		required_experience = _get_experience_requirement(player_level)

		Profile.level = player_level

		Achievements.register_level(player_level)

	Profile.experience = current_experience
	Profile.save_profile()


func register_wave_completed(wave_number: int) -> void:
	if run_finished:
		return

	if wave_number <= last_registered_wave:
		return

	if wave_number <= 0:
		return

	last_registered_wave = wave_number

	var multiplier := maxf(
		0.0,
		Difficulty.get_reward_multiplier()
	)

	var coin_reward := maxi(
		0,
		roundi(25.0 * wave_number * multiplier)
	)

	var experience_reward := maxi(
		0,
		roundi(15.0 * wave_number * multiplier)
	)

	Profile.add_coins(coin_reward)

	add_experience(experience_reward)

	Profile.register_wave_completed()

	if wave_number > best_wave:
		best_wave = wave_number
		Profile.update_best_wave(wave_number)

	Missions.register_wave(wave_number)
	Achievements.register_wave(wave_number)

	Profile.save_profile()


func register_run_finished() -> void:
	if run_finished:
		return

	run_finished = true

	Profile.register_run_kills(current_run_kills)
	Profile.save_profile()


func get_current_run_kills() -> int:
	return current_run_kills


func get_progress_ratio() -> float:
	if required_experience <= 0:
		return 0.0

	return clampf(
		float(current_experience) / float(required_experience),
		0.0,
		1.0
	)


func get_level() -> int:
	return player_level


func get_total_kills() -> int:
	return total_kills


func get_best_wave() -> int:
	return best_wave


func get_current_experience() -> int:
	return current_experience


func get_required_experience_value() -> int:
	return required_experience
