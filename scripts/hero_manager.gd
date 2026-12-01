
extends Node
class_name HeroManager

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

var selected_hero: String = "shadow"
var unlocked_heroes: Array[String] = ["shadow"]


func _ready() -> void:
	load_heroes()


func load_heroes() -> void:
	var config := ConfigFile.new()
	var error := config.load("user://heroes.cfg")

	if error != OK:
		return

	selected_hero = str(
		config.get_value("heroes", "selected", "shadow")
	)

	var saved: Array = config.get_value(
		"heroes",
		"unlocked",
		["shadow"]
	)

	unlocked_heroes.clear()

	for hero_id in saved:
		if HEROES.has(str(hero_id)):
			unlocked_heroes.append(str(hero_id))

	if unlocked_heroes.is_empty():
		unlocked_heroes.append("shadow")

	if not unlocked_heroes.has(selected_hero):
		selected_hero = "shadow"


func save_heroes() -> void:
	var config := ConfigFile.new()

	config.set_value("heroes", "selected", selected_hero)
	config.set_value("heroes", "unlocked", unlocked_heroes)

	config.save("user://heroes.cfg")


func unlock_hero(hero_id: String) -> bool:
	if not HEROES.has(hero_id):
		return false

	if unlocked_heroes.has(hero_id):
		return false

	var price := int(HEROES[hero_id].price)

	if not Profile.spend_coins(price):
		return false

	unlocked_heroes.append(hero_id)
	save_heroes()
	return true


func select_hero(hero_id: String) -> bool:
	if not HEROES.has(hero_id):
		return false

	if not unlocked_heroes.has(hero_id):
		return false

	selected_hero = hero_id
	save_heroes()
	return true


func get_selected_hero() -> Dictionary:
	return HEROES[selected_hero].duplicate(true)


func get_hero(hero_id: String) -> Dictionary:
	if not HEROES.has(hero_id):
		return {}

	return HEROES[hero_id].duplicate(true)


func is_unlocked(hero_id: String) -> bool:
	return unlocked_heroes.has(hero_id)


func get_all_heroes() -> Dictionary:
	return HEROES.duplicate(true)
