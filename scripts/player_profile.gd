
extends Node
class_name PlayerProfile

signal profile_changed

const SAVE_PATH := "user://player_profile.cfg"

var player_name := "بازمانده"
var level := 1
var experience := 0
var coins := 0

var total_runs := 0
var victories := 0
var best_survival_time := 0.0


func _ready() -> void:
    load_profile()


func experience_required() -> int:
    return 100 + (level - 1) * 50


func add_experience(amount: int) -> void:
    if amount <= 0:
        return

    experience += amount

    while experience >= experience_required():
        experience -= experience_required()
        level += 1

    save_profile()
    profile_changed.emit()


func add_coins(amount: int) -> void:
    if amount <= 0:
        return

    coins += amount
    save_profile()
    profile_changed.emit()


func spend_coins(amount: int) -> bool:
    if amount <= 0 or coins < amount:
        return false

    coins -= amount
    save_profile()
    profile_changed.emit()
    return true


func record_run(survival_time: float, won: bool) -> void:
    total_runs += 1

    if won:
        victories += 1

    best_survival_time = maxf(
        best_survival_time, survival_time
    )

    save_profile()
    profile_changed.emit()


func set_player_name(new_name: String) -> void:
    var cleaned_name := new_name.strip_edges()

    if cleaned_name.is_empty():
        return

    if cleaned_name.length() > 20:
        cleaned_name = cleaned_name.substr(0, 20)

    player_name = cleaned_name
    save_profile()
    profile_changed.emit()


func save_profile() -> void:
    var config := ConfigFile.new()

    config.set_value("player", "name", player_name)
    config.set_value("player", "level", level)
    config.set_value("player", "experience", experience)
    config.set_value("player", "coins", coins)

    config.set_value("statistics", "total_runs", total_runs)
    config.set_value("statistics", "victories", victories)
    config.set_value(
        "statistics", "best_survival_time",
        best_survival_time
    )

    var error := config.save(SAVE_PATH)

    if error != OK:
        push_error("خطا در ذخیره پروفایل بازیکن")


func load_profile() -> void:
    var config := ConfigFile.new()

    if config.load(SAVE_PATH) != OK:
        save_profile()
        return

    player_name = str(
        config.get_value("player", "name", "بازمانده")
    )

    level = maxi(
        1, int(config.get_value("player", "level", 1))
    )

    experience = maxi(
        0, int(config.get_value("player", "experience", 0))
    )

    coins = maxi(
        0, int(config.get_value("player", "coins", 0))
    )

    total_runs = maxi(
        0, int(config.get_value("statistics", "total_runs", 0))
    )

    victories = maxi(
        0, int(config.get_value("statistics", "victories", 0))
    )

    best_survival_time = maxf(
        0.0,
        float(config.get_value(
            "statistics", "best_survival_time", 0.0
        ))
    )

    while experience >= experience_required():
        experience -= experience_required()
        level += 1

    profile_changed.emit()
