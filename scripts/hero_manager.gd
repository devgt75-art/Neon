
extends Node
class_name HeroManager

const SAVE_PATH := "user://heroes.cfg"
const DEFAULT_HERO := "shadow"

const HEROES := {
	"shadow": {
		"name": "سایه",
		"description": "قهرمان سریع با قدرت فرار بالا",
		"health": 100.0,
		"damage": 1.0,
		"speed": 1.30,
		"price": 0
	},
	"sniper": {
		"name": "تک‌تیرانداز",
		"description": "قدرت آسیب بیشتر برای نابودی دشمنان",
		"health": 100.0,
		"damage": 1.35,
		"speed": 1.0,
		"price": 500
	},
	"tank": {
		"name": "تانک",
		"description": "سلامتی بیشتر برای مقاومت طولانی",
		"health": 160.0,
		"damage": 1.0,
		"speed": 0.85,
		"price": 750
	}
}

var selected_hero: String = DEFAULT_HERO
var unlocked_heroes: Array[String] = [DEFAULT_HERO]


func _ready() -> void:
	load_heroes()


func load_heroes() -> void:
	selected_hero = DEFAULT_HERO
	unlocked_heroes = [DEFAULT_HERO]

	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error != OK:
		return

	var saved_selected := str(
		config.get_value(
			"heroes",
			"selected",
			DEFAULT_HERO
		)
	)

	var saved_unlocked = config.get_value(
		"heroes",
		"unlocked",
		[DEFAULT_HERO]
	)

	if saved_unlocked is Array:
		unlocked_heroes.clear()

		for hero_id in saved_unlocked:
			var id := str(hero_id)

			if HEROES.has(id) and not unlocked_heroes.has(id):
				unlocked_heroes.append(id)

	if unlocked_heroes.is_empty():
		unlocked_heroes.append(DEFAULT_HERO)

	if (
		HEROES.has(saved_selected)
		and unlocked_heroes.has(saved_selected)
	):
		selected_hero = saved_selected
	else:
		selected_hero = DEFAULT_HERO


func save_heroes() -> bool:
	var config := ConfigFile.new()

	config.set_value(
		"heroes",
		"selected",
		selected_hero
	)

	config.set_value(
		"heroes",
		"unlocked",
		unlocked_heroes
	)

	var error := config.save(SAVE_PATH)

	if error != OK:
		push_error("ذخیره قهرمان‌ها ناموفق بود")
		return false

	return true


func unlock_hero(hero_id: String) -> bool:
	if not HEROES.has(hero_id):
		return false

	if unlocked_heroes.has(hero_id):
		return false

	var price := maxi(
		0,
		int(HEROES[hero_id]["price"])
	)

	if price > 0:
		if not Profile.spend_coins(price):
			return false

	var previous_earned := Profile.total_coins_earned

	unlocked_heroes.append(hero_id)

	if not save_heroes():
		unlocked_heroes.erase(hero_id)

		if price > 0:
			Profile.add_coins(price)
			Profile.total_coins_earned = previous_earned
			Profile.save_profile()

		return false

	return true


func select_hero(hero_id: String) -> bool:
	if not HEROES.has(hero_id):
		return false

	if not unlocked_heroes.has(hero_id):
		return false

	var previous_hero := selected_hero
	selected_hero = hero_id

	if not save_heroes():
		selected_hero = previous_hero
		return false

	return true


func get_selected_hero() -> Dictionary:
	var hero_id := DEFAULT_HERO

	if HEROES.has(selected_hero):
		hero_id = selected_hero

	return HEROES[hero_id].duplicate(true)


func get_hero(hero_id: String) -> Dictionary:
	if not HEROES.has(hero_id):
		return {}

	return HEROES[hero_id].duplicate(true)


func is_unlocked(hero_id: String) -> bool:
	return unlocked_heroes.has(hero_id)


func get_all_heroes() -> Dictionary:
	return HEROES.duplicate(true)
