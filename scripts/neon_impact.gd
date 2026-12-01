extends Node2D

var tint: Color = Color(0.1, 0.85, 1.0, 1.0)
var age: float = 0.0
var duration: float = 0.28


func _process(delta: float) -> void:
	age += delta
	queue_redraw()
	if age >= duration:
		queue_free()


func _draw() -> void:
	var progress := clampf(age / duration, 0.0, 1.0)
	var alpha := 1.0 - progress
	var inner := 3.0 + progress * 5.0
	var outer := 10.0 + progress * 27.0
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var direction := Vector2.RIGHT.rotated(angle)
		var color := Color(tint.r, tint.g, tint.b, alpha)
		draw_line(direction * inner, direction * outer, color, 3.0 * alpha + 0.5, true)
	draw_circle(Vector2.ZERO, 3.0 + progress * 5.0, Color(1.0, 1.0, 1.0, alpha * 0.8))
