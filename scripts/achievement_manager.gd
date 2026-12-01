
extends Node
class_name AchievementManager

const SAVE_PATH := "user://achievements.cfg"

const ACHIEVEMENTS := {
	"first_kill": {
		"title": "اولین شکار",
		"description": "اولین دشمن را شکست بده",
		"target": 1,
		"reward": 50
	},
	"kill_100": {
		"title": "شکارچی سایه‌ها",
		"description": "۱۰۰ دشمن را شکست بده",
		"target": 100,
		"reward": 250
	},
	"kill_500": {
		"title": "ماشین نابودی",
		"description": "۵۰۰ دشمن را شکست بده",
		"target": 500,
		"reward": 750
	},
	"reach_wave_5": {
		"title": "بازمانده واقعی",
		"description": "به موج پنجم برس",
		"target": 5,
		"reward": 200
	},
	"reach_wave_10": {
		"title": "افسانه میدان",
		"description": "به موج دهم برس",
		"target": 10,
		"reward": 500
	},
	"reach_level_5": {
		"title": "قهرمان در حال رشد",
		"description": "به سطح پنجم برس",
		"target": 5,
		"reward": 300
	}
}

var progress: Dictionary = {}
var unlocked: Dictionary = {}
var claimed: Dictionary = {}


func _ready() -> void:
	load_achievements()


func load_achievements() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	progress.clear()
	unlocked.clear()
	claimed.clear()

	for achievement_id in ACHIEVEMENTS.keys():
		progress[achievement_id] = 0
		unlocked[achievement_id] = false
		claimed[achievement_id] = false

	if error != OK:
		return

	for achievement_id in ACHIEVEMENTS.keys():
		var target := int(
			ACHIEVEMENTS[achievement_id]["target"]
		)

		var saved_progress := clampi(
			int(config.get_value("progress", achievement_id, 0)),
			0,
			target
		)

		progress[achievement_id] = saved_progress

		unlocked[achievement_id] = (
			bool(config.get_value("unlocked", achievement_id, false))
			or saved_progress >= target
		)

		claimed[achievement_id] = bool(
			config.get_value("claimed", achievement_id, false)
		)


func save_achievements() -> bool:
	var config := ConfigFile.new()

	for achievement_id in ACHIEVEMENTS.keys():
		config.set_value(
			"progress",
			achievement_id,
			int(progress.get(achievement_id, 0))
		)

		config.set_value(
			"unlocked",
			achievement_id,
			bool(unlocked.get(achievement_id, false))
		)

		config.set_value(
			"claimed",
			achievement_id,
			bool(claimed.get(achievement_id, false))
		)

	var error := config.save(SAVE_PATH)

	if error != OK:
		push_error("ذخیره دستاوردها ناموفق بود: %s" % error)
		return false

	return true


func add_progress(
	achievement_id: String,
	amount: int = 1
) -> void:
	if not ACHIEVEMENTS.has(achievement_id):
		return

	if amount <= 0:
		return

	if bool(unlocked.get(achievement_id, false)):
		return

	var target := int(
		ACHIEVEMENTS[achievement_id]["target"]
	)

	var previous_progress := int(
		progress.get(achievement_id, 0)
	)

	var previous_unlocked := bool(
		unlocked.get(achievement_id, false)
	)

	progress[achievement_id] = mini(
		previous_progress + amount,
		target
	)

	if int(progress[achievement_id]) >= target:
		unlocked[achievement_id] = true

	if not save_achievements():
		progress[achievement_id] = previous_progress
		unlocked[achievement_id] = previous_unlocked


func register_kill(total_kills: int) -> void:
	if total_kills < 0:
		return

	_set_progress("first_kill", total_kills)
	_set_progress("kill_100", total_kills)
	_set_progress("kill_500", total_kills)


func register_wave(wave_number: int) -> void:
	if wave_number < 0:
		return

	_set_progress("reach_wave_5", wave_number)
	_set_progress("reach_wave_10", wave_number)


func register_level(level: int) -> void:
	if level < 1:
		return

	_set_progress("reach_level_5", level)


func _set_progress(
	achievement_id: String,
	value: int
) -> void:
	if not ACHIEVEMENTS.has(achievement_id):
		return

	if value < 0:
		return

	if bool(unlocked.get(achievement_id, false)):
		return

	var target := int(
		ACHIEVEMENTS[achievement_id]["target"]
	)

	var previous_progress := int(
		progress.get(achievement_id, 0)
	)

	var previous_unlocked := bool(
		unlocked.get(achievement_id, false)
	)

	progress[achievement_id] = clampi(
		value,
		0,
		target
	)

	if value >= target:
		unlocked[achievement_id] = true

	if not save_achievements():
		progress[achievement_id] = previous_progress
		unlocked[achievement_id] = previous_unlocked


func claim_reward(achievement_id: String) -> bool:
	if not ACHIEVEMENTS.has(achievement_id):
		return false

	if not is_unlocked(achievement_id):
		return false

	if is_claimed(achievement_id):
		return false

	var reward := int(
		ACHIEVEMENTS[achievement_id]["reward"]
	)

	claimed[achievement_id] = true

	if not save_achievements():
		claimed[achievement_id] = false
		return false

	var previous_coins := Profile.coins

	Profile.add_coins(reward)

	if Profile.coins != previous_coins + reward:
		claimed[achievement_id] = false

		if not save_achievements():
			push_error("بازگردانی دستاورد ناموفق بود")

		return false

	return true


func get_all_achievements() -> Dictionary:
	return ACHIEVEMENTS.duplicate(true)


func get_progress(achievement_id: String) -> int:
	return int(progress.get(achievement_id, 0))


func is_unlocked(achievement_id: String) -> bool:
	return bool(unlocked.get(achievement_id, false))


func is_claimed(achievement_id: String) -> bool:
	return bool(claimed.get(achievement_id, false))
