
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

	master_volume = clampf(
		float(config.get_value("audio", "master", 1.0)),
		0.0, 1.0
	)

	music_volume = clampf(
		float(config.get_value("audio", "music", 0.7)),
		0.0, 1.0
	)

	sfx_volume = clampf(
		float(config.get_value("audio", "sfx", 1.0)),
		0.0, 1.0
	)

	vibration_enabled = bool(
		config.get_value("gameplay", "vibration", true)
	)

	quality_level = clampi(
		int(config.get_value("graphics", "quality", 2)),
		0, 2
	)

	language = str(
		config.get_value("general", "language", "fa")
	)

	if language not in ["fa", "en"]:
		language = "fa"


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
		push_warning("کانال صوتی پیدا نشد: " + bus_name)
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
	var viewport := get_viewport()

	if viewport == null:
		return

	match quality_level:
		0:
			viewport.scaling_3d_scale = 0.75
		1:
			viewport.scaling_3d_scale = 0.90
		2:
			viewport.scaling_3d_scale = 1.0


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	_apply_audio("Master", master_volume)
	save_settings()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_audio("Music", music_volume)
	save_settings()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_audio("SFX", sfx_volume)
	save_settings()


func set_vibration_enabled(value: bool) -> void:
	vibration_enabled = value
	save_settings()


func vibrate(duration_ms: int = 100) -> void:
	if not vibration_enabled:
		return

	var safe_duration := clampi(duration_ms, 1, 1000)
	Input.vibrate_handheld(safe_duration)


func set_quality_level(value: int) -> void:
	quality_level = clampi(value, 0, 2)
	apply_graphics_settings()
	save_settings()


func set_language(value: String) -> void:
	if value not in ["fa", "en"]:
		return

	language = value
	save_settings()


func reset_settings() -> void:
	master_volume = 1.0
	music_volume = 0.7
	sfx_volume = 1.0
	vibration_enabled = true
	quality_level = 2
	language = "fa"

	apply_audio_settings()
	apply_graphics_settings()
	save_settings()
