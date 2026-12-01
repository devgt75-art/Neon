
extends Area2D
class_name Projectile

@export var speed: float = 650.0
@export var damage: float = 25.0
@export var lifetime: float = 2.0

var direction: Vector2 = Vector2.RIGHT
var elapsed_time: float = 0.0
var already_hit: bool = false


func _ready() -> void:
	speed = maxf(0.0, speed)
	damage = maxf(0.0, damage)
	lifetime = maxf(0.1, lifetime)

	direction = direction.normalized()

	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT

	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if already_hit:
		return

	global_position += direction * speed * delta

	elapsed_time += delta

	if elapsed_time >= lifetime:
		_destroy_projectile()


func _on_body_entered(body: Node2D) -> void:
	if already_hit:
		return

	if not is_instance_valid(body):
		return

	if not body.is_in_group("enemies"):
		return

	already_hit = true

	if body.has_method("take_damage"):
		body.take_damage(damage)

	_destroy_projectile()


func _destroy_projectile() -> void:
	if already_hit and is_queued_for_deletion():
		return

	already_hit = true
	set_physics_process(false)
	set_deferred("monitoring", false)
	queue_free()
