
extends Area2D
class_name Projectile

@export var speed: float = 650.0
@export var damage: float = 25.0
@export var lifetime: float = 2.0

var direction: Vector2 = Vector2.RIGHT
var elapsed_time: float = 0.0
var already_hit: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if already_hit:
		return

	global_position += direction.normalized() * speed * delta

	elapsed_time += delta

	if elapsed_time >= lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if already_hit:
		return

	if not body.is_in_group("enemies"):
		return

	already_hit = true

	if body.has_method("take_damage"):
		body.take_damage(damage)

	queue_free()
