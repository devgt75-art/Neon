
extends Node
class_name MissionManager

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
	var error := config.load("user://missions.cfg")

	for mission_id in MISSIONS.keys():
		progress[mission_id] = 0
		claimed[mission_id] = false

	if error != OK:
		return

	for mission_id in MISSIONS.keys():
		progress[mission_id] = int(
			config.get_value("progress", mission_id, 0)
		)
		claimed[mission_id] = bool(
			config.get_value("claimed", mission_id, false)
		)


func save_missions() -> void:
	var config := ConfigFile.new()

	for mission_id in MISSIONS.keys():
		config.set_value("progress", mission_id, progress[mission_id])
		config.set_value("claimed", mission_id, claimed[mission_id])

	config.save("user://missions.cfg")


func add_progress(mission_id: String, amount: int = 1) -> void:
	if not MISSIONS.has(mission_id):
		return

	if bool(claimed[mission_id]):
		return

	var target := int(MISSIONS[mission_id].target)

	progress[mission_id] = mini(
		int(progress[mission_id]) + amount,
		target
	)

	save_missions()


func register_kill() -> void:
	add_progress("kill_10")
	add_progress("kill_50")


func register_run() -> void:
	add_progress("play_3")


func register_wave(wave_number: int) -> void:
	if wave_number >= 5:
		progress["reach_wave_5"] = 5
		save_missions()


func is_completed(mission_id: String) -> bool:
	if not MISSIONS.has(mission_id):
		return false

	return int(progress[mission_id]) >= int(MISSIONS[mission_id].target)


func claim_reward(mission_id: String) -> bool:
	if not is_completed(mission_id):
		return false

	if bool(claimed[mission_id]):
		return false

	var reward := int(MISSIONS[mission_id].reward)

	if Profile.has_method("add_coins"):
		Profile.add_coins(reward)
	else:
		return false

	claimed[mission_id] = true
	save_missions()

	return true


func get_all_missions() -> Dictionary:
	return MISSIONS.duplicate(true)


func get_progress(mission_id: String) -> int:
	return int(progress.get(mission_id, 0))
