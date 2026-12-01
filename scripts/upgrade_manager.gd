
extends Node
class_name UpgradeManager

const SAVE_PATH := "user://upgrades.cfg"

const UPGRADES := {
	"damage": {
		"name": "قدرت حمله",
		"description": "افزایش آسیب گلوله‌ها",
		"base_price": 150,
		"price_growth": 1.65,
		"max_level": 10,
		"bonus_per_level": 0.12
	},
	"fire_rate": {
		"name": "سرعت شلیک",
		"description": "شلیک سریع‌تر به دشمنان",
		"base_price": 200,
		"price_growth": 1.7,
		"max_level": 10,
		"bonus_per_level": 0.08
	},
	"health": {
		"name": "سلامتی",
		"description": "افزایش حداکثر سلامتی",
		"base_price": 150,
		"price_growth": 1.6,
		"max_level": 10,
		"bonus_per_level": 0.10
	},
	"speed": {
		"name": "سرعت حرکت",
		"description": "افزایش سرعت حرکت قهرمان",
		"base_price": 175,
		"price_growth": 1.65,
		"max_level": 10,
		"bonus_per_level": 0.06
	}
}

var levels: Dictionary = {}


func _ready() -> void:
	load_upgrades()


func load_upgrades() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	for upgrade_id in UPGRADES.keys():
		levels[upgrade_id] = 0

	if error != OK:
		return

	for upgrade_id in UPGRADES.keys():
		var maximum := int(UPGRADES[upgrade_id]["max_level"])

		levels[upgrade_id] = clampi(
			int(config.get_value("levels", upgrade_id, 0)),
			0,
			maximum
		)


func save_upgrades() -> void:
	var config := ConfigFile.new()

	for upgrade_id in UPGRADES.keys():
		config.set_value(
			"levels",
			upgrade_id,
			int(levels.get(upgrade_id, 0))
		)

	var error := config.save(SAVE_PATH)

	if error != OK:
		push_error("ذخیره ارتقاها ناموفق بود")


func get_upgrade_price(upgrade_id: String) -> int:
	if not UPGRADES.has(upgrade_id):
		return -1

	var data: Dictionary = UPGRADES[upgrade_id]
	var current_level := get_upgrade_level(upgrade_id)

	if current_level >= int(data["max_level"]):
		return -1

	return int(
		float(data["base_price"]) *
		pow(float(data["price_growth"]), current_level)
	)


func get_upgrade_cost(upgrade_id: String) -> int:
	return get_upgrade_price(upgrade_id)


func purchase_upgrade(upgrade_id: String) -> bool:
	if not UPGRADES.has(upgrade_id):
		return false

	var price := get_upgrade_price(upgrade_id)

	if price < 0:
		return false

	if not Profile.spend_coins(price):
		return false

	levels[upgrade_id] = get_upgrade_level(upgrade_id) + 1

	save_upgrades()
	return true


func get_upgrade_level(upgrade_id: String) -> int:
	return int(levels.get(upgrade_id, 0))


func get_player_bonuses() -> Dictionary:
	return {
		"damage": 1.0 + get_upgrade_level("damage") * 0.12,
		"fire_rate": 1.0 + get_upgrade_level("fire_rate") * 0.08,
		"health": 1.0 + get_upgrade_level("health") * 0.10,
		"speed": 1.0 + get_upgrade_level("speed") * 0.06
	}


func get_all_upgrades() -> Dictionary:
	return UPGRADES.duplicate(true)
