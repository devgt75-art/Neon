
extends Node2D

const PLAYER_SCENE = preload("res://scenes/Player.tscn")
const JOYSTICK_SCENE = preload("res://scenes/MobileJoystick.tscn")

const ARENA_SIZE := Vector2(1800, 1800)

var player: Player
var joystick: MobileJoystick
var pause_menu: PauseMenu
var game_over: GameOver
var hud: GameHUD
var progression: ProgressionManager
var wave_manager: WaveManager


func _ready() -> void:
    _create_arena()
    _create_player()
    _create_camera()
    _create_joystick()
    _create_progression()
    _create_hud()
    _create_pause_menu()
    _create_game_over()
    _connect_wave_manager()


func _create_arena() -> void:
    queue_redraw()
    _create_walls()


func _create_walls() -> void:
    var thickness := 40.0
    var half_size := ARENA_SIZE / 2.0

    _add_wall(Vector2(0, -half_size.y), Vector2(ARENA_SIZE.x, thickness))
    _add_wall(Vector2(0, half_size.y), Vector2(ARENA_SIZE.x, thickness))
    _add_wall(Vector2(-half_size.x, 0), Vector2(thickness, ARENA_SIZE.y))
    _add_wall(Vector2(half_size.x, 0), Vector2(thickness, ARENA_SIZE.y))


func _add_wall(wall_position: Vector2, wall_size: Vector2) -> void:
    var body := StaticBody2D.new()
    body.position = wall_position
    body.collision_layer = 1

    var shape := RectangleShape2D.new()
    shape.size = wall_size

    var collision := CollisionShape2D.new()
    collision.shape = shape
    body.add_child(collision)

    var visual := Polygon2D.new()
    visual.polygon = PackedVector2Array([
        Vector2(-wall_size.x / 2, -wall_size.y / 2),
        Vector2(wall_size.x / 2, -wall_size.y / 2),
        Vector2(wall_size.x / 2, wall_size.y / 2),
        Vector2(-wall_size.x / 2, wall_size.y / 2)
    ])
    visual.color = Color("#17213B")
    body.add_child(visual)

    add_child(body)


func _create_player() -> void:
    player = PLAYER_SCENE.instantiate() as Player
    add_child(player)
    player.position = Vector2.ZERO
    player.player_died.connect(_on_player_died)


func _create_camera() -> void:
    var camera := Camera2D.new()
    player.add_child(camera)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    camera.enabled = true


func _create_joystick() -> void:
    joystick = JOYSTICK_SCENE.instantiate() as MobileJoystick

    var canvas := CanvasLayer.new()
    add_child(canvas)
    canvas.add_child(joystick)

    player.set_joystick(joystick)


func _create_progression() -> void:
    progression = ProgressionManager.new()
    add_child(progression)
    progression.add_to_group("progression_manager")


func _create_hud() -> void:
    hud = GameHUD.new()
    add_child(hud)
    hud.setup(player, progression)


func _create_pause_menu() -> void:
    pause_menu = PauseMenu.new()
    add_child(pause_menu)


func _create_game_over() -> void:
    game_over = GameOver.new()
    add_child(game_over)


func _connect_wave_manager() -> void:
    wave_manager = get_node_or_null("WaveManager") as WaveManager

    if wave_manager == null:
        push_warning("مدیر موج دشمنان در Arena پیدا نشد.")
        return

    if wave_manager.has_signal("wave_started"):
        wave_manager.wave_started.connect(_on_wave_started)


func _on_wave_started(number: int) -> void:
    if is_instance_valid(hud):
        hud.set_wave(number)


func _on_player_died() -> void:
    if is_instance_valid(game_over):
        game_over.show_screen()


func _draw() -> void:
    var half_size := ARENA_SIZE / 2.0

    for x in range(-900, 901, 100):
        draw_line(
            Vector2(x, -900),
            Vector2(x, 900),
            Color(0.08, 0.18, 0.28, 0.5),
            1.0
        )

    for y in range(-900, 901, 100):
        draw_line(
            Vector2(-900, y),
            Vector2(900, y),
            Color(0.08, 0.18, 0.28, 0.5),
            1.0
        )

    draw_rect(
        Rect2(-half_size, ARENA_SIZE),
        Color("#20CFE8"),
        false,
        4.0
    )
