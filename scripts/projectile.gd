
extends Area2D
class_name Projectile

@export var speed: float = 650.0
@export var damage: float = 25.0
@export var lifetime: float = 2.0

var direction: Vector2 = Vector2.RIGHT
var elapsed_time: float = 0.0
var already_hit: bool = false
var trail: Line2D
const IMPACT_SCRIPT = preload("res://scripts/neon_impact.gd")


func _ready() -> void:
	speed = maxf(0.0, speed)
	damage = maxf(0.0, damage)
	lifetime = maxf(0.1, lifetime)

	direction = direction.normalized()

	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT

	body_entered.connect(_on_body_entered)
	rotation = direction.angle()
	trail = Line2D.new()
	trail.points = PackedVector2Array([Vector2(-34, 0), Vector2(-18, 0), Vector2.ZERO])
	trail.width = 6.0
	trail.default_color = Color(0.08, 0.78, 1.0, 0.72)
	trail.antialiased = true
	add_child(trail)
	move_child(trail, 0)


func _physics_process(delta: float) -> void:
	if already_hit:
		return

	elapsed_time += delta
	var visual := get_node_or_null("Visual") as Polygon2D
	if visual != null:
		var pulse := 0.88 + 0.12 * sin(elapsed_time * 26.0)
		visual.scale = Vector2(pulse, 1.0 / pulse)

	if elapsed_time >= lifetime:
		_destroy_projectile()
		return

	var movement := direction * speed * delta
	var next_position := global_position + movement

	if speed > 0.0:
		_check_path_collision(next_position)

	if not already_hit:
		global_position = next_position


func _check_path_collision(next_position: Vector2) -> void:
	var query := PhysicsRayQueryParameters2D.create(
		global_position,
		next_position,
		collision_mask,
		[get_rid()]
	)

	var result := get_world_2d().direct_space_state.intersect_ray(query)

	if result.is_empty():
		return

	var collider = result.get("collider")

	if not is_instance_valid(collider):
		return

	if not collider is Node2D:
		return

	var body := collider as Node2D

	if body.is_in_group("enemies"):
		_hit_enemy(body)


func _on_body_entered(body: Node2D) -> void:
	if already_hit:
		return

	if not is_instance_valid(body):
		return

	if not body.is_in_group("enemies"):
		return

	_hit_enemy(body)


func _hit_enemy(body: Node2D) -> void:
	if already_hit:
		return

	if not is_instance_valid(body):
		return

	if not body.is_in_group("enemies"):
		return

	already_hit = true

	if body.has_method("take_damage"):
		body.take_damage(damage)

	_spawn_impact()
	_destroy_projectile()


func _spawn_impact() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var burst := Node2D.new()
	burst.set_script(IMPACT_SCRIPT)
	burst.set("tint", Color(0.12, 0.88, 1.0, 1.0))
	scene.add_child(burst)
	burst.global_position = global_position


func _destroy_projectile() -> void:
	if is_queued_for_deletion():
		return

	already_hit = true
	set_physics_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	queue_free()
