
extends Node

const SAVE_PATH := "user://player_profile.cfg"

var player_name: String = "بازمانده"
var level: int = 1
var experience: int = 0
var coins: int = 0
var total_kills: int = 0
var total_runs: int = 0
var best_wave: int = 0

var total_waves_completed: int = 0
var total_coins_earned: int = 0
var best_run_kills: int = 0
var last_save_time: String = ""

var stats: Dictionary = {}


func _ready() -> void:
	load_profile()


func load_profile() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error != OK:
		return

	player_name = str(
		config.get_value("player", "name", "بازمانده")
	)

	if player_name.strip_edges().is_empty():
		player_name = "بازمانده"

	level = maxi(
		1,
		int(config.get_value("player", "level", 1))
	)

	experience = maxi(
		0,
		int(config.get_value("player", "experience", 0))
	)

	coins = maxi(
		0,
		int(config.get_value("player", "coins", 0))
	)

	total_kills = maxi(
		0,
		int(config.get_value("player", "total_kills", 0))
	)

	total_runs = maxi(
		0,
		int(config.get_value("player", "total_runs", 0))
	)

	best_wave = maxi(
		0,
		int(config.get_value("player", "best_wave", 0))
	)

	total_waves_completed = maxi(
		0,
		int(config.get_value("player", "total_waves_completed", 0))
	)

	total_coins_earned = maxi(
		0,
		int(config.get_value("player", "total_coins_earned", 0))
	)

	best_run_kills = maxi(
		0,
		int(config.get_value("player", "best_run_kills", 0))
	)

	last_save_time = str(
		config.get_value("player", "last_save_time", "")
	)

	var saved_stats = config.get_value("player", "stats", {})

	if saved_stats is Dictionary:
		stats = saved_stats.duplicate(true)
	else:
		stats = {}


func save_profile() -> bool:
	var previous_save_time := last_save_time

	last_save_time = Time.get_datetime_string_from_system()

	var config := ConfigFile.new()

	config.set_value("player", "name", player_name)
	config.set_value("player", "level", level)
	config.set_value("player", "experience", experience)
	config.set_value("player", "coins", coins)
	config.set_value("player", "total_kills", total_kills)
	config.set_value("player", "total_runs", total_runs)
	config.set_value("player", "best_wave", best_wave)

	config.set_value(
		"player",
		"total_waves_completed",
		total_waves_completed
	)

	config.set_value(
		"player",
		"total_coins_earned",
		total_coins_earned
	)

	config.set_value(
		"player",
		"best_run_kills",
		best_run_kills
	)

	config.set_value(
		"player",
		"last_save_time",
		last_save_time
	)

	config.set_value("player", "stats", stats)

	var error := config.save(SAVE_PATH)

	if error != OK:
		last_save_time = previous_save_time
		push_error("ذخیره اطلاعات بازیکن ناموفق بود: %s" % error)
		return false

	return true


func add_coins(amount: int) -> void:
	if amount <= 0:
		return

	var previous_coins := coins
	var previous_total := total_coins_earned

	coins += amount
	total_coins_earned += amount

	if not save_profile():
		coins = previous_coins
		total_coins_earned = previous_total


func spend_coins(amount: int) -> bool:
	if amount <= 0 or coins < amount:
		return false

	var previous_coins := coins

	coins -= amount

	if not save_profile():
		coins = previous_coins
		return false

	return true


func update_best_wave(wave: int) -> void:
	if wave <= best_wave or wave < 0:
		return

	var previous_wave := best_wave
	best_wave = wave

	if not save_profile():
		best_wave = previous_wave


func register_run() -> void:
	total_runs += 1

	if not save_profile():
		total_runs -= 1


func register_wave_completed() -> void:
	total_waves_completed += 1

	if not save_profile():
		total_waves_completed -= 1


func register_run_kills(kills: int) -> void:
	if kills < 0 or kills <= best_run_kills:
		return

	var previous_kills := best_run_kills
	best_run_kills = kills

	if not save_profile():
		best_run_kills = previous_kills


func get_player_statistics() -> Dictionary:
	return {
		"name": player_name,
		"level": level,
		"experience": experience,
		"coins": coins,
		"total_kills": total_kills,
		"total_runs": total_runs,
		"best_wave": best_wave,
		"total_waves_completed": total_waves_completed,
		"total_coins_earned": total_coins_earned,
		"best_run_kills": best_run_kills,
		"last_save_time": last_save_time
	}


func reset_profile() -> bool:
	var previous_data := {
		"player_name": player_name,
		"level": level,
		"experience": experience,
		"coins": coins,
		"total_kills": total_kills,
		"total_runs": total_runs,
		"best_wave": best_wave,
		"total_waves_completed": total_waves_completed,
		"total_coins_earned": total_coins_earned,
		"best_run_kills": best_run_kills,
		"last_save_time": last_save_time,
		"stats": stats.duplicate(true)
	}

	player_name = "بازمانده"
	level = 1
	experience = 0
	coins = 0
	total_kills = 0
	total_runs = 0
	best_wave = 0
	total_waves_completed = 0
	total_coins_earned = 0
	best_run_kills = 0
	last_save_time = ""
	stats.clear()

	if save_profile():
		return true

	player_name = previous_data["player_name"]
	level = previous_data["level"]
	experience = previous_data["experience"]
	coins = previous_data["coins"]
	total_kills = previous_data["total_kills"]
	total_runs = previous_data["total_runs"]
	best_wave = previous_data["best_wave"]
	total_waves_completed = previous_data["total_waves_completed"]
	total_coins_earned = previous_data["total_coins_earned"]
	best_run_kills = previous_data["best_run_kills"]
	last_save_time = previous_data["last_save_time"]
	stats = previous_data["stats"]

	return false
