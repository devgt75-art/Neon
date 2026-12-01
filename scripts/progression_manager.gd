
extends Node
class_name ProgressionManager

var current_experience: int = 0
var required_experience: int = 100
var player_level: int = 1
var total_kills: int = 0


func _ready() -> void:
	add_to_group("progression_manager")

	player_level = Profile.level
	current_experience = Profile.experience
	total_kills = Profile.total_kills

	Missions.register_run()

	Achievements.register_level(player_level)
	Achievements.register_kill(total_kills)


func register_enemy_kill() -> void:
	total_kills += 1
	Profile.total_kills = total_kills

	var reward_multiplier := Difficulty.get_reward_multiplier()
	var coin_reward := roundi(10.0 * reward_multiplier)

	Profile.add_coins(coin_reward)

	Missions.register_kill()
	Achievements.register_kill(total_kills)

	var experience_reward := roundi(20.0 * reward_multiplier)
	add_experience(experience_reward)

	Profile.save_profile()


func add_experience(amount: int) -> void:
	if amount <= 0:
		return

	current_experience += amount

	while current_experience >= required_experience:
		current_experience -= required_experience
		player_level += 1
		required_experience = 100 + (player_level - 1) * 50

		Profile.level = player_level
		Achievements.register_level(player_level)

	Profile.experience = current_experience
	Profile.save_profile()


func register_wave_completed(wave_number: int) -> void:
	Missions.register_wave(wave_number)
	Achievements.register_wave(wave_number)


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


func get_current_experience() -> int:
	return current_experience


func get_required_experience_value() -> int:
	return required_experience
