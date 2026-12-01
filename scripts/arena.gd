
extends Node2D

const PLAYER_SCENE = preload("res://scenes/Player.tscn")

const ARENA_SIZE := Vector2(1800, 1800)
const WALL_THICKNESS := 80.0
const GRID_SIZE := 100.0

var player: Player


func _ready() -> void:
    queue_redraw()
    _create_walls()
    _spawn_player()


func _draw() -> void:
    draw_rect(
        Rect2(-ARENA_SIZE / 2, ARENA_SIZE),
        Color("#080D1C")
    )

    var half := ARENA_SIZE / 2

    for x in range(-900, 901, int(GRID_SIZE)):
        draw_line(
            Vector2(x, -900),
            Vector2(x, 900),
            Color("#14253B"),
            2.0
        )

    for y in range(-900, 901, int(GRID_SIZE)):
        draw_line(
            Vector2(-900, y),
            Vector2(900, y),
            Color("#14253B"),
            2.0
        )

    draw_rect(
        Rect2(-half, ARENA_SIZE),
        Color("#36E5F2"),
        false,
        5.0
    )


func _create_walls() -> void:
    var half := ARENA_SIZE / 2

    _create_wall(
        Vector2(0, -half.y),
        Vector2(ARENA_SIZE.x, WALL_THICKNESS)
    )

    _create_wall(
        Vector2(0, half.y),
        Vector2(ARENA_SIZE.x, WALL_THICKNESS)
    )

    _create_wall(
        Vector2(-half.x, 0),
        Vector2(WALL_THICKNESS, ARENA_SIZE.y)
    )

    _create_wall(
        Vector2(half.x, 0),
        Vector2(WALL_THICKNESS, ARENA_SIZE.y)
    )


func _create_wall(pos: Vector2, dimensions: Vector2) -> void:
    var wall := StaticBody2D.new()
    wall.position = pos
    wall.collision_layer = 1
    wall.collision_mask = 0

    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()

    shape.size = dimensions
    collision.shape = shape

    wall.add_child(collision)
    add_child(wall)


func _spawn_player() -> void:
    player = PLAYER_SCENE.instantiate() as Player
    player.position = Vector2.ZERO
    add_child(player)

    var camera := Camera2D.new()
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    camera.zoom = Vector2(1.0, 1.0)

    player.add_child(camera)
    camera.make_current()
