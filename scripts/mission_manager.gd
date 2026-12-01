
extends Node
class_name MissionManager

const SAVE_PATH := "user://missions.cfg"

const MISSIONS := {
	"kill_10": {
		"title": "شکارچی تازه‌کار",
		"description": "۱۰ دشمن را شکست بده",
		"target": 10,
		"reward": 100
	},
	"kill_50": {
		"title": "شکارچی حرفه‌ای",
		"description": "۵۰ دشمن را شکست بده",
		"target": 50,
		"reward": 350
	},
	"play_3": {
		"title": "تسلیم نشو",
		"description": "۳ بار وارد میدان نبرد شو",
		"target": 3,
		"reward": 150
	},
	"reach_wave_5": {
		"title": "بازمانده",
		"description": "به موج پنجم برس",
		"target": 5,
		"reward": 250
	}
}

var progress: Dictionary = {}
var claimed: Dictionary = {}


func _ready() -> void:
	load_missions()


func load_missions() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	progress.clear()
	claimed.clear()

	for mission_id in MISSIONS.keys():
		progress[mission_id] = 0
		claimed[mission_id] = false

	if error != OK:
		return

	for mission_id in MISSIONS.keys():
		var target := int(MISSIONS[mission_id]["target"])

		progress[mission_id] = clampi(
			int(config.get_value("progress", mission_id, 0)),
			0,
			target
		)

		claimed[mission_id] = bool(
			config.get_value("claimed", mission_id, false)
		)


func save_missions() -> bool:
	var config := ConfigFile.new()

	for mission_id in MISSIONS.keys():
		config.set_value(
			"progress",
			mission_id,
			int(progress.get(mission_id, 0))
		)

		config.set_value(
			"claimed",
			mission_id,
			bool(claimed.get(mission_id, false))
		)

	var error := config.save(SAVE_PATH)

	if error != OK:
		push_error("ذخیره مأموریت‌ها ناموفق بود: %s" % error)
		return false

	return true


func add_progress(mission_id: String, amount: int = 1) -> void:
	if not MISSIONS.has(mission_id):
		return

	if amount <= 0:
		return

	if bool(claimed.get(mission_id, false)):
		return

	var target := int(MISSIONS[mission_id]["target"])
	var previous_progress := int(progress.get(mission_id, 0))

	var new_progress := mini(
		previous_progress + amount,
		target
	)

	if new_progress == previous_progress:
		return

	progress[mission_id] = new_progress

	if not save_missions():
		progress[mission_id] = previous_progress


func register_kill() -> void:
	add_progress("kill_10")
	add_progress("kill_50")


func register_run() -> void:
	add_progress("play_3")


func register_wave(wave_number: int) -> void:
	if wave_number < 5:
		return

	if bool(claimed.get("reach_wave_5", false)):
		return

	var previous_progress := int(
		progress.get("reach_wave_5", 0)
	)

	progress["reach_wave_5"] = 5

	if not save_missions():
		progress["reach_wave_5"] = previous_progress


func is_completed(mission_id: String) -> bool:
	if not MISSIONS.has(mission_id):
		return false

	return int(progress.get(mission_id, 0)) >= int(
		MISSIONS[mission_id]["target"]
	)


func claim_reward(mission_id: String) -> bool:
	if not MISSIONS.has(mission_id):
		return false

	if not is_completed(mission_id):
		return false

	if bool(claimed.get(mission_id, false)):
		return false

	var reward := int(MISSIONS[mission_id]["reward"])

	claimed[mission_id] = true

	if not save_missions():
		claimed[mission_id] = false
		return false

	var previous_coins := Profile.coins

	Profile.add_coins(reward)

	if Profile.coins != previous_coins + reward:
		claimed[mission_id] = false

		if not save_missions():
			push_error("بازگردانی وضعیت مأموریت ناموفق بود")

		return false

	return true


func get_all_missions() -> Dictionary:
	return MISSIONS.duplicate(true)


func get_progress(mission_id: String) -> int:
	return int(progress.get(mission_id, 0))


func is_claimed(mission_id: String) -> bool:
	return bool(claimed.get(mission_id, false))


func get_reward(mission_id: String) -> int:
	if not MISSIONS.has(mission_id):
		return 0

	return int(MISSIONS[mission_id]["reward"])
