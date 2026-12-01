
extends Node2D

const PLAYER_SCENE = preload("res://scenes/Player.tscn")
const JOYSTICK_SCENE = preload("res://scenes/MobileJoystick.tscn")

const ARENA_SIZE := Vector2(1800, 1800)
const WALL_THICKNESS := 80.0

var player: Player
var joystick: MobileJoystick
var joystick_layer: CanvasLayer

var progression: ProgressionManager
var hud: GameHUD
var pause_menu: PauseMenu
var game_over: GameOver
var wave_manager: WaveManager

var game_has_ended: bool = false


func _ready() -> void:
	randomize()
	queue_redraw()

	_create_arena()
	_create_player()

	if not is_instance_valid(player):
		push_error("ساخت بازیکن ناموفق بود")
		return

	_create_camera()
	_create_joystick()
	_create_progression()
	_connect_wave_manager()
	_create_hud()
	_create_pause_menu()
	_create_game_over()


func _draw() -> void:
	draw_rect(
		Rect2(Vector2.ZERO, ARENA_SIZE),
		Color(0.025, 0.02, 0.055)
	)

	var grid_color := Color(0.12, 0.09, 0.2, 0.45)

	for x in range(0, int(ARENA_SIZE.x) + 1, 100):
		draw_line(
			Vector2(x, 0),
			Vector2(x, ARENA_SIZE.y),
			grid_color,
			2.0
		)

	for y in range(0, int(ARENA_SIZE.y) + 1, 100):
		draw_line(
			Vector2(0, y),
			Vector2(ARENA_SIZE.x, y),
			grid_color,
			2.0
		)


func _create_arena() -> void:
	_create_wall(
		Vector2(ARENA_SIZE.x + WALL_THICKNESS * 2, WALL_THICKNESS),
		Vector2(ARENA_SIZE.x / 2.0, -WALL_THICKNESS / 2.0)
	)

	_create_wall(
		Vector2(ARENA_SIZE.x + WALL_THICKNESS * 2, WALL_THICKNESS),
		Vector2(ARENA_SIZE.x / 2.0, ARENA_SIZE.y + WALL_THICKNESS / 2.0)
	)

	_create_wall(
		Vector2(WALL_THICKNESS, ARENA_SIZE.y),
		Vector2(-WALL_THICKNESS / 2.0, ARENA_SIZE.y / 2.0)
	)

	_create_wall(
		Vector2(WALL_THICKNESS, ARENA_SIZE.y),
		Vector2(ARENA_SIZE.x + WALL_THICKNESS / 2.0, ARENA_SIZE.y / 2.0)
	)


func _create_wall(wall_size: Vector2, wall_position: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = wall_position
	wall.collision_layer = 1
	wall.collision_mask = 0

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = wall_size
	collision.shape = shape

	wall.add_child(collision)
	add_child(wall)


func _create_player() -> void:
	player = PLAYER_SCENE.instantiate() as Player

	if player == null:
		push_error("ساخت بازیکن ناموفق بود")
		return

	player.position = ARENA_SIZE / 2.0
	add_child(player)

	player.player_died.connect(_on_player_died)


func _create_camera() -> void:
	if not is_instance_valid(player):
		return

	var camera := Camera2D.new()
	camera.position = Vector2.ZERO
	camera.zoom = Vector2(1.0, 1.0)

	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(ARENA_SIZE.x)
	camera.limit_bottom = int(ARENA_SIZE.y)

	player.add_child(camera)
	camera.make_current()


func _create_joystick() -> void:
	if not is_instance_valid(player):
		return

	joystick_layer = CanvasLayer.new()
	joystick_layer.layer = 10
	add_child(joystick_layer)

	joystick = JOYSTICK_SCENE.instantiate() as MobileJoystick

	if joystick == null:
		push_error("ساخت جوی‌استیک ناموفق بود")
		return

	joystick_layer.add_child(joystick)
	player.set_joystick(joystick)


func _create_progression() -> void:
	progression = ProgressionManager.new()
	add_child(progression)


func _create_hud() -> void:
	hud = GameHUD.new()
	add_child(hud)
	hud.setup(player, progression, wave_manager)


func _create_pause_menu() -> void:
	pause_menu = PauseMenu.new()
	add_child(pause_menu)


func _create_game_over() -> void:
	game_over = GameOver.new()
	add_child(game_over)


func _connect_wave_manager() -> void:
	wave_manager = get_node_or_null("WaveManager") as WaveManager

	if wave_manager == null:
		push_error("WaveManager در صحنه Arena پیدا نشد")
		return

	wave_manager.wave_started.connect(_on_wave_started)
	wave_manager.wave_completed.connect(_on_wave_completed)


func _on_wave_started(number: int) -> void:
	if game_has_ended:
		return

	if is_instance_valid(hud):
		hud.set_wave(number)


func _on_wave_completed(number: int) -> void:
	if game_has_ended:
		return

	print("موج %d با موفقیت تمام شد" % number)


func _on_player_died() -> void:
	if game_has_ended:
		return

	game_has_ended = true

	if is_instance_valid(wave_manager):
		wave_manager.stop_run()

	if is_instance_valid(pause_menu):
		pause_menu.hide_for_game_over()

	if is_instance_valid(progression):
		progression.register_run_finished()

	if not is_instance_valid(game_over):
		push_error("صفحه پایان بازی پیدا نشد")
		get_tree().paused = true
		return

	var final_wave := 0

	if is_instance_valid(wave_manager):
		final_wave = wave_manager.get_wave_number()

	var final_kills := 0
	var final_level := Profile.level

	if is_instance_valid(progression):
		final_kills = progression.get_current_run_kills()
		final_level = progression.get_level()

	var final_coins := Profile.coins

	game_over.show_results(
		final_wave,
		final_kills,
		final_level,
		final_coins
	)

	get_tree().paused = true
