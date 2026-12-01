
extends Node

const SAVE_PATH := "user://player_profile.cfg"

var player_name: String = "بازمانده"
var level: int = 1
var experience: int = 0
var coins: int = 0
var total_kills: int = 0
var total_runs: int = 0
var best_wave: int = 0

var stats: Dictionary = {}


func _ready() -> void:
	load_profile()


func load_profile() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error != OK:
		return

	player_name = str(config.get_value("player", "name", "بازمانده"))
	level = int(config.get_value("player", "level", 1))
	experience = int(config.get_value("player", "experience", 0))
	coins = int(config.get_value("player", "coins", 0))
	total_kills = int(config.get_value("player", "total_kills", 0))
	total_runs = int(config.get_value("player", "total_runs", 0))
	best_wave = int(config.get_value("player", "best_wave", 0))
	stats = config.get_value("player", "stats", {})


func save_profile() -> void:
	var config := ConfigFile.new()

	config.set_value("player", "name", player_name)
	config.set_value("player", "level", level)
	config.set_value("player", "experience", experience)
	config.set_value("player", "coins", coins)
	config.set_value("player", "total_kills", total_kills)
	config.set_value("player", "total_runs", total_runs)
	config.set_value("player", "best_wave", best_wave)
	config.set_value("player", "stats", stats)

	var error := config.save(SAVE_PATH)

	if error != OK:
		push_error("ذخیره اطلاعات بازیکن ناموفق بود: %s" % error)


func add_coins(amount: int) -> void:
	if amount <= 0:
		return

	coins += amount
	save_profile()


func spend_coins(amount: int) -> bool:
	if amount <= 0 or coins < amount:
		return false

	coins -= amount
	save_profile()
	return true


func update_best_wave(wave: int) -> void:
	if wave > best_wave:
		best_wave = wave
		save_profile()


func reset_profile() -> void:
	player_name = "بازمانده"
	level = 1
	experience = 0
	coins = 0
	total_kills = 0
	total_runs = 0
	best_wave = 0
	stats.clear()
	save_profile()
