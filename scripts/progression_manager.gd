
extends Node
class_name ProgressionManager

var current_experience: int = 0
var required_experience: int = 100
var player_level: int = 1
var total_kills: int = 0


func _ready() -> void:
	player_level = Profile.level
	current_experience = Profile.experience
	total_kills = Profile.total_kills
	required_experience = get_required_experience(player_level)


func register_enemy_kill() -> void:
	total_kills += 1
	Profile.total_kills = total_kills

	Profile.coins += 10
	Profile.save_profile()

	add_experience(20)


func add_experience(amount: int) -> void:
	if amount <= 0:
		return

	current_experience += amount

	while current_experience >= required_experience:
		current_experience -= required_experience
		player_level += 1
		required_experience = get_required_experience(player_level)

	Profile.level = player_level
	Profile.experience = current_experience
	Profile.save_profile()


func get_required_experience(level: int) -> int:
	return 100 + (level - 1) * 50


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
