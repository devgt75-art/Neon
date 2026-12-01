
extends Node
class_name UpgradeManager

const UPGRADES := {
	"damage": {
		"name": "قدرت حمله",
		"description": "افزایش آسیب گلوله‌ها",
		"base_cost": 100,
		"max_level": 10
	},
	"fire_rate": {
		"name": "سرعت شلیک",
		"description": "افزایش سرعت شلیک",
		"base_cost": 120,
		"max_level": 10
	},
	"health": {
		"name": "سلامتی",
		"description": "افزایش جان قهرمان",
		"base_cost": 100,
		"max_level": 10
	},
	"range": {
		"name": "برد حمله",
		"description": "افزایش محدوده هدف‌گیری",
		"base_cost": 90,
		"max_level": 10
	}
}

var upgrade_levels: Dictionary = {
	"damage": 0,
	"fire_rate": 0,
	"health": 0,
	"range": 0
}


func _ready() -> void:
	load_upgrades()


func load_upgrades() -> void:
	var config := ConfigFile.new()
	var error := config.load("user://upgrades.cfg")

	if error != OK:
		return

	for upgrade_id in UPGRADES.keys():
		upgrade_levels[upgrade_id] = int(
			config.get_value("upgrades", upgrade_id, 0)
		)


func save_upgrades() -> void:
	var config := ConfigFile.new()

	for upgrade_id in UPGRADES.keys():
		config.set_value(
			"upgrades",
			upgrade_id,
			upgrade_levels[upgrade_id]
		)

	config.save("user://upgrades.cfg")


func get_upgrade_cost(upgrade_id: String) -> int:
	if not UPGRADES.has(upgrade_id):
		return -1

	var data: Dictionary = UPGRADES[upgrade_id]
	var level := int(upgrade_levels[upgrade_id])

	return int(data.base_cost * pow(1.45, level))


func purchase_upgrade(upgrade_id: String) -> bool:
	if not UPGRADES.has(upgrade_id):
		return false

	var data: Dictionary = UPGRADES[upgrade_id]
	var level := int(upgrade_levels[upgrade_id])

	if level >= int(data.max_level):
		return false

	var cost := get_upgrade_cost(upgrade_id)

	if not Profile.spend_coins(cost):
		return false

	upgrade_levels[upgrade_id] = level + 1
	save_upgrades()

	return true


func get_upgrade_level(upgrade_id: String) -> int:
	return int(upgrade_levels.get(upgrade_id, 0))


func get_upgrade_name(upgrade_id: String) -> String:
	if not UPGRADES.has(upgrade_id):
		return ""

	return str(UPGRADES[upgrade_id].name)


func get_upgrade_description(upgrade_id: String) -> String:
	if not UPGRADES.has(upgrade_id):
		return ""

	return str(UPGRADES[upgrade_id].description)


func get_all_upgrades() -> Dictionary:
	return UPGRADES.duplicate(true)


func get_player_bonuses() -> Dictionary:
	var damage_level := get_upgrade_level("damage")
	var fire_level := get_upgrade_level("fire_rate")
	var health_level := get_upgrade_level("health")
	var range_level := get_upgrade_level("range")

	return {
		"damage_multiplier": 1.0 + damage_level * 0.15,
		"fire_rate_multiplier": 1.0 + fire_level * 0.08,
		"health_bonus": health_level * 10,
		"range_bonus": range_level * 40
	}
