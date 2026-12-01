
extends Node2D

const ENEMY_SCENE = preload("res://scenes/Enemy.tscn")

var wave_number := 0
var enemies_alive := 0
var enemies_pending := 0
var wave_active := false

var spawn_timer: Timer
var next_wave_timer: Timer
var wave_label: Label


func _ready() -> void:
    randomize()
    _create_hud()
    _create_timers()
    next_wave_timer.start(3.0)


func _create_timers() -> void:
    spawn_timer = Timer.new()
    spawn_timer.wait_time = 0.65
    spawn_timer.timeout.connect(_spawn_enemy)
    add_child(spawn_timer)

    next_wave_timer = Timer.new()
    next_wave_timer.one_shot = true
    next_wave_timer.timeout.connect(_start_wave)
    add_child(next_wave_timer)


func _create_hud() -> void:
    var canvas := CanvasLayer.new()
    add_child(canvas)

    wave_label = Label.new()
    wave_label.anchor_left = 0.5
    wave_label.anchor_right = 0.5
    wave_label.offset_left = -180
    wave_label.offset_right = 180
    wave_label.offset_top = 30
    wave_label.offset_bottom = 90

    wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    wave_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    wave_label.layout_direction = Control.LAYOUT_DIRECTION_RTL
    wave_label.add_theme_font_size_override("font_size", 25)
    wave_label.add_theme_color_override(
        "font_color", Color("#36E5F2")
    )

    canvas.add_child(wave_label)
    _update_hud()


func _start_wave() -> void:
    wave_number += 1
    wave_active = true

    enemies_pending = 3 + wave_number * 2

    _update_hud()
    spawn_timer.start()


func _spawn_enemy() -> void:
    if enemies_pending <= 0:
        spawn_timer.stop()
        _check_wave_complete()
        return

    var players := get_tree().get_nodes_in_group("player")

    if players.is_empty():
        spawn_timer.stop()
        return

    var player := players[0] as Node2D

    var enemy := ENEMY_SCENE.instantiate() as Enemy

    enemy.move_speed = 105.0 + wave_number * 5.0
    enemy.max_health = 40.0 + wave_number * 12.0
    enemy.contact_damage = 10.0 + wave_number * 1.5

    var angle := randf_range(0.0, TAU)
    var distance := randf_range(550.0, 700.0)

    var offset := Vector2.from_angle(angle) * distance

    add_child(enemy)
    enemy.global_position = player.global_position + offset

    enemy.enemy_died.connect(_on_enemy_died)

    enemies_alive += 1
    enemies_pending -= 1

    _update_hud()

    if enemies_pending <= 0:
        spawn_timer.stop()
        _check_wave_complete()


func _on_enemy_died(_enemy: Enemy) -> void:
    enemies_alive = maxi(0, enemies_alive - 1)
    _update_hud()
    _check_wave_complete()


func _check_wave_complete() -> void:
    if not wave_active:
        return

    if enemies_alive == 0 and enemies_pending == 0:
        wave_active = false
        wave_label.text = "موج %d پاکسازی شد!" % wave_number
        next_wave_timer.start(4.0)


func _update_hud() -> void:
    if wave_label == null:
        return

    wave_label.text = "موج %d  |  دشمنان: %d" % [
        wave_number,
        enemies_alive + enemies_pending
    ]
