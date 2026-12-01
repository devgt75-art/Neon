
extends Node
class_name DifficultyManager

const SAVE_PATH := "user://difficulty.cfg"
const DEFAULT_DIFFICULTY := "normal"

const DIFFICULTIES := {
	"easy": {
		"name": "آسان",
		"description": "مناسب بازیکنان تازه‌کار",
		"enemy_health": 0.70,
		"enemy_damage": 0.70,
		"enemy_speed": 0.85,
		"reward_multiplier": 0.80
	},
	"normal": {
		"name": "عادی",
		"description": "تجربه متعادل و استاندارد",
		"enemy_health": 1.0,
		"enemy_damage": 1.0,
		"enemy_speed": 1.0,
		"reward_multiplier": 1.0
	},
	"hard": {
		"name": "سخت",
		"description": "چالش جدی برای بازماندگان حرفه‌ای",
		"enemy_health": 1.50,
		"enemy_damage": 1.35,
		"enemy_speed": 1.20,
		"reward_multiplier": 1.50
	}
}

var selected_difficulty: String = DEFAULT_DIFFICULTY


func _ready() -> void:
	load_difficulty()


func load_difficulty() -> void:
	selected_difficulty = DEFAULT_DIFFICULTY

	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error != OK:
		return

	var saved_value = config.get_value(
		"difficulty",
		"selected",
		DEFAULT_DIFFICULTY
	)

	if not saved_value is String:
		return

	var saved := saved_value as String

	if DIFFICULTIES.has(saved):
		selected_difficulty = saved


func save_difficulty() -> bool:
	if not DIFFICULTIES.has(selected_difficulty):
		push_error("درجه سختی انتخاب‌شده معتبر نیست")
		return false

	var config := ConfigFile.new()

	config.set_value(
		"difficulty",
		"selected",
		selected_difficulty
	)

	var error := config.save(SAVE_PATH)

	if error != OK:
		push_error("ذخیره درجه سختی ناموفق بود")
		return false

	return true


func select_difficulty(difficulty_id: String) -> bool:
	if not DIFFICULTIES.has(difficulty_id):
		return false

	if selected_difficulty == difficulty_id:
		return true

	var previous_difficulty := selected_difficulty
	selected_difficulty = difficulty_id

	if not save_difficulty():
		selected_difficulty = previous_difficulty
		return false

	return true


func get_current_difficulty() -> Dictionary:
	var difficulty_id := DEFAULT_DIFFICULTY

	if DIFFICULTIES.has(selected_difficulty):
		difficulty_id = selected_difficulty

	return DIFFICULTIES[difficulty_id].duplicate(true)


func get_enemy_health_multiplier() -> float:
	return float(get_current_difficulty()["enemy_health"])


func get_enemy_damage_multiplier() -> float:
	return float(get_current_difficulty()["enemy_damage"])


func get_enemy_speed_multiplier() -> float:
	return float(get_current_difficulty()["enemy_speed"])


func get_reward_multiplier() -> float:
	return float(get_current_difficulty()["reward_multiplier"])


func get_all_difficulties() -> Dictionary:
	return DIFFICULTIES.duplicate(true)
