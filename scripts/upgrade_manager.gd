
extends Node
class_name UpgradeManager

signal upgrade_purchased(upgrade_id: String)
signal upgrade_failed(message: String)

var player: Player

var upgrades := {
    "damage": {
        "name": "قدرت گلوله",
        "description": "افزایش آسیب هر گلوله",
        "level": 0,
        "max_level": 10,
        "base_cost": 50
    },
    "fire_rate": {
        "name": "سرعت شلیک",
        "description": "افزایش سرعت تیراندازی",
        "level": 0,
        "max_level": 10,
        "base_cost": 75
    },
    "range": {
        "name": "برد حمله",
        "description": "افزایش محدوده هدف گیری",
        "level": 0,
        "max_level": 10,
        "base_cost": 60
    },
    "health": {
        "name": "سلامتی",
        "description": "افزایش حداکثر سلامتی",
        "level": 0,
        "max_level": 10,
        "base_cost": 80
    }
}


func setup(player_node: Player) -> void:
    player = player_node


func get_upgrade_cost(upgrade_id: String) -> int:
    if not upgrades.has(upgrade_id):
        return -1

    var data: Dictionary = upgrades[upgrade_id]

    return int(
        data["base_cost"] * pow(1.65, data["level"])
    )


func purchase_upgrade(upgrade_id: String) -> bool:
    if not upgrades.has(upgrade_id):
        upgrade_failed.emit("ارتقای موردنظر پیدا نشد")
        return false

    if not is_instance_valid(player):
        upgrade_failed.emit("بازیکن در دسترس نیست")
        return false

    var data: Dictionary = upgrades[upgrade_id]

    if data["level"] >= data["max_level"]:
        upgrade_failed.emit("این ارتقا به حداکثر رسیده است")
        return false

    var cost := get_upgrade_cost(upgrade_id)

    if PlayerProfile.coins < cost:
        upgrade_failed.emit("سکه کافی ندارید")
        return false

    PlayerProfile.coins -= cost
    data["level"] += 1

    upgrades[upgrade_id] = data

    _apply_upgrade(upgrade_id)

    PlayerProfile.save_profile()
    upgrade_purchased.emit(upgrade_id)

    return true


func _apply_upgrade(upgrade_id: String) -> void:
    match upgrade_id:
        "damage":
            player.projectile_damage += 8.0

        "fire_rate":
            player.fire_rate = maxf(
                0.12,
                player.fire_rate - 0.06
            )

        "range":
            player.attack_range += 75.0

        "health":
            player.max_health += 20.0
            player.current_health += 20.0
