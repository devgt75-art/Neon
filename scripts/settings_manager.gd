
extends Node
class_name GameSettings

const SAVE_PATH := "user://settings.cfg"

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0
var vibration_enabled: bool = true
var graphics_quality: int = 2

func _ready() -> void:
    load_settings()
    apply_settings()

func save_settings() -> void:
    var config := ConfigFile.new()

    config.set_value("audio", "master", master_volume)
    config.set_value("audio", "music", music_volume)
    config.set_value("audio", "sfx", sfx_volume)

    config.set_value("game", "vibration", vibration_enabled)
    config.set_value("game", "quality", graphics_quality)

    var error := config.save(SAVE_PATH)

    if error != OK:
        push_error("ذخیره تنظیمات انجام نشد: %s" % error)

func load_settings() -> void:
    var config := ConfigFile.new()
    var error := config.load(SAVE_PATH)

    if error != OK:
        return

    master_volume = clampf(
        float(config.get_value("audio", "master", 1.0)), 0.0, 1.0
    )
    music_volume = clampf(
        float(config.get_value("audio", "music", 0.8)), 0.0, 1.0
    )
    sfx_volume = clampf(
        float(config.get_value("audio", "sfx", 1.0)), 0.0, 1.0
    )

    vibration_enabled = bool(
        config.get_value("game", "vibration", true)
    )

    graphics_quality = clampi(
        int(config.get_value("game", "quality", 2)), 0, 2
    )

func apply_settings() -> void:
    _set_bus_volume("Master", master_volume)
    _set_bus_volume("Music", music_volume)
    _set_bus_volume("SFX", sfx_volume)

func _set_bus_volume(bus_name: String, value: float) -> void:
    var index := AudioServer.get_bus_index(bus_name)

    if index < 0:
        return

    if value <= 0.001:
        AudioServer.set_bus_volume_db(index, -80.0)
    else:
        AudioServer.set_bus_volume_db(
            index, linear_to_db(value)
        )

func set_master_volume(value: float) -> void:
    master_volume = clampf(value, 0.0, 1.0)
    apply_settings()
    save_settings()

func set_music_volume(value: float) -> void:
    music_volume = clampf(value, 0.0, 1.0)
    apply_settings()
    save_settings()

func set_sfx_volume(value: float) -> void:
    sfx_volume = clampf(value, 0.0, 1.0)
    apply_settings()
    save_settings()

func set_vibration(value: bool) -> void:
    vibration_enabled = value
    save_settings()

func vibrate() -> void:
    if vibration_enabled and OS.has_feature("mobile"):
        Input.vibrate_handheld(40)

func set_graphics_quality(value: int) -> void:
    graphics_quality = clampi(value, 0, 2)
    save_settings()
