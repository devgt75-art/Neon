
extends Node
class_name UpgradeManager

const UPGRADES := {
	"damage": {
		"name": "قدرت حمله",
		"description": "افزایش آسیب گلوله‌ها",
		"base_cost": 50,
		"max_level": 10
	},
	"fire_rate": {
		"name": "سرعت شلیک",
		"description": "افزایش سرعت شلیک",
		"base_cost": 60,
		"max_level": 10
	},
	"range": {
		"name": "برد حمله",
		"description": "افزایش برد شلیک",
		"base_cost": 45,
		"max_level": 10
	},
	"health": {
		"name": "سلامتی",
		"description": "افزایش حداکثر سلامتی",
		"base_cost": 55,
		"max_level": 10
	}
}

var upgrade_levels: Dictionary = {
	"damage": 0,
	"fire_rate": 0,
	"range": 0,
	"health": 0
}


func get_upgrade_cost(upgrade_id: String) -> int:
	if not UPGRADES.has(upgrade_id):
		return -1

	var data: Dictionary = UPGRADES[upgrade_id]
	var level: int = int(upgrade_levels.get(upgrade_id, 0))

	return int(data["base_cost"]) * (level + 1)


func purchase_upgrade(upgrade_id: String) -> bool:
	if not UPGRADES.has(upgrade_id):
		return false

	var data: Dictionary = UPGRADES[upgrade_id]
	var current_level: int = int(upgrade_levels.get(upgrade_id, 0))

	if current_level >= int(data["max_level"]):
		return false

	var cost := get_upgrade_cost(upgrade_id)

	if Profile.coins < cost:
		return false

	Profile.coins -= cost
	upgrade_levels[upgrade_id] = current_level + 1

	Profile.save_profile()
	return true


func get_upgrade_level(upgrade_id: String) -> int:
	return int(upgrade_levels.get(upgrade_id, 0))


func get_upgrade_name(upgrade_id: String) -> String:
	if not UPGRADES.has(upgrade_id):
		return ""

	return str(UPGRADES[upgrade_id]["name"])


func get_upgrade_description(upgrade_id: String) -> String:
	if not UPGRADES.has(upgrade_id):
		return ""

	return str(UPGRADES[upgrade_id]["description"])


func get_all_upgrades() -> Dictionary:
	return UPGRADES.duplicate(true)
