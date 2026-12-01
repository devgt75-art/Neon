
extends Node
class_name SettingsManager

const SETTINGS_PATH := "user://settings.cfg"

var master_volume: float = 1.0
var music_volume: float = 0.7
var sfx_volume: float = 1.0

var vibration_enabled: bool = true
var quality_level: int = 2
var language: String = "fa"


func _ready() -> void:
	load_settings()
	apply_audio_settings()
	apply_graphics_settings()


func load_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)

	if error != OK:
		return

	var master_value = config.get_value("audio", "master", 1.0)
	var music_value = config.get_value("audio", "music", 0.7)
	var sfx_value = config.get_value("audio", "sfx", 1.0)

	var vibration_value = config.get_value(
		"gameplay",
		"vibration",
		true
	)

	var quality_value = config.get_value(
		"graphics",
		"quality",
		2
	)

	var language_value = config.get_value(
		"general",
		"language",
		"fa"
	)

	if master_value is float or master_value is int:
		master_volume = clampf(float(master_value), 0.0, 1.0)

	if music_value is float or music_value is int:
		music_volume = clampf(float(music_value), 0.0, 1.0)

	if sfx_value is float or sfx_value is int:
		sfx_volume = clampf(float(sfx_value), 0.0, 1.0)

	if vibration_value is bool:
		vibration_enabled = vibration_value

	if quality_value is int:
		quality_level = clampi(quality_value, 0, 2)

	if language_value is String:
		if language_value in ["fa", "en"]:
			language = language_value


func save_settings() -> bool:
	var config := ConfigFile.new()

	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "sfx", sfx_volume)

	config.set_value("gameplay", "vibration", vibration_enabled)
	config.set_value("graphics", "quality", quality_level)
	config.set_value("general", "language", language)

	var error := config.save(SETTINGS_PATH)

	if error != OK:
		push_error("ذخیره تنظیمات ناموفق بود")
		return false

	return true


func apply_audio_settings() -> void:
	_apply_audio("Master", master_volume)
	_apply_audio("Music", music_volume)
	_apply_audio("SFX", sfx_volume)


func _apply_audio(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index < 0:
		return

	var safe_value := clampf(value, 0.0, 1.0)

	AudioServer.set_bus_mute(
		bus_index,
		safe_value <= 0.001
	)

	if safe_value > 0.001:
		AudioServer.set_bus_volume_db(
			bus_index,
			linear_to_db(safe_value)
		)


func apply_graphics_settings() -> void:
	# این بازی دوبعدی است؛ کیفیت سه‌بعدی فعلاً کاربردی ندارد.
	pass


func set_master_volume(value: float) -> void:
	var previous := master_volume
	master_volume = clampf(value, 0.0, 1.0)
	_apply_audio("Master", master_volume)

	if not save_settings():
		master_volume = previous
		_apply_audio("Master", master_volume)


func set_music_volume(value: float) -> void:
	var previous := music_volume
	music_volume = clampf(value, 0.0, 1.0)
	_apply_audio("Music", music_volume)

	if not save_settings():
		music_volume = previous
		_apply_audio("Music", music_volume)


func set_sfx_volume(value: float) -> void:
	var previous := sfx_volume
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_audio("SFX", sfx_volume)

	if not save_settings():
		sfx_volume = previous
		_apply_audio("SFX", sfx_volume)


func set_vibration_enabled(value: bool) -> void:
	var previous := vibration_enabled
	vibration_enabled = value

	if not save_settings():
		vibration_enabled = previous


func vibrate(duration_ms: int = 100) -> void:
	if not vibration_enabled:
		return

	var safe_duration := clampi(duration_ms, 1, 1000)
	Input.vibrate_handheld(safe_duration)


func set_quality_level(value: int) -> void:
	var previous := quality_level
	quality_level = clampi(value, 0, 2)
	apply_graphics_settings()

	if not save_settings():
		quality_level = previous
		apply_graphics_settings()


func set_language(value: String) -> void:
	if value not in ["fa", "en"]:
		return

	var previous := language
	language = value

	if not save_settings():
		language = previous


func reset_settings() -> void:
	var previous_master := master_volume
	var previous_music := music_volume
	var previous_sfx := sfx_volume
	var previous_vibration := vibration_enabled
	var previous_quality := quality_level
	var previous_language := language

	master_volume = 1.0
	music_volume = 0.7
	sfx_volume = 1.0
	vibration_enabled = true
	quality_level = 2
	language = "fa"

	apply_audio_settings()
	apply_graphics_settings()

	if not save_settings():
		master_volume = previous_master
		music_volume = previous_music
		sfx_volume = previous_sfx
		vibration_enabled = previous_vibration
		quality_level = previous_quality
		language = previous_language

		apply_audio_settings()
		apply_graphics_settings()
