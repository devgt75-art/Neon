
extends Node
class_name ProgressionManager

signal experience_changed(current: int, required: int)
signal level_up(new_level: int)
signal reward_received(coins: int)

var current_experience: int = 0
var required_experience: int = 100
var player_level: int = 1

var total_kills: int = 0


func _ready() -> void:
    player_level = PlayerProfile.level
    current_experience = PlayerProfile.experience


func register_enemy_kill() -> void:
    total_kills += 1

    var reward := 10 + player_level * 2

    PlayerProfile.coins += reward
    add_experience(20)

    reward_received.emit(reward)

    PlayerProfile.save_profile()


func add_experience(amount: int) -> void:
    if amount <= 0:
        return

    current_experience += amount

    while current_experience >= required_experience:
        current_experience -= required_experience
        _level_up()

    PlayerProfile.experience = current_experience
    experience_changed.emit(
        current_experience,
        required_experience
    )

    PlayerProfile.save_profile()


func _level_up() -> void:
    player_level += 1

    required_experience = int(
        required_experience * 1.35
    )

    PlayerProfile.level = player_level

    level_up.emit(player_level)

    PlayerProfile.save_profile()


func get_progress_ratio() -> float:
    if required_experience <= 0:
        return 0.0

    return clampf(
        float(current_experience) / float(required_experience),
        0.0,
        1.0
    )


func get_level() -> int:
    return player_level


func get_total_kills() -> int:
    return total_kills
