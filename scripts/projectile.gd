
extends Area2D
class_name Projectile

@export var speed: float = 650.0
@export var damage: float = 25.0
@export var lifetime: float = 2.0

var direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
    body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta

    lifetime -= delta

    if lifetime <= 0.0:
        queue_free()


func set_direction(new_direction: Vector2) -> void:
    direction = new_direction.normalized()
    rotation = direction.angle()


func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("enemies"):
        if body.has_method("take_damage"):
            body.take_damage(damage)

        queue_free()
