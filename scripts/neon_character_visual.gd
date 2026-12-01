extends Node2D
class_name NeonCharacterVisual

const IMPACT_SCRIPT = preload("res://scripts/neon_impact.gd")

@export var enemy_style: bool = false

var _clock: float = 0.0
var _hit_time: float = 0.0
var _attack_time: float = 0.0
var _death_time: float = -1.0
var _aim_direction: Vector2 = Vector2.RIGHT
var _move_amount: float = 0.0


func _process(delta: float) -> void:
	_clock += delta
	_hit_time = maxf(0.0, _hit_time - delta)
	_attack_time = maxf(0.0, _attack_time - delta)

	var actor := get_parent()
	if is_instance_valid(actor):
		if actor is CharacterBody2D:
			_move_amount = clampf(actor.velocity.length() / 260.0, 0.0, 1.0)
		if actor.get("is_dead") == true and _death_time < 0.0:
			_death_time = 0.0

	if _death_time >= 0.0:
		_death_time += delta
		var fade := clampf(1.0 - _death_time / 0.42, 0.0, 1.0)
		modulate = Color(1.0, 1.0, 1.0, fade)
		scale = Vector2.ONE * (1.0 + _death_time * 0.75)
	else:
		modulate = Color.WHITE
		scale = Vector2.ONE

	queue_redraw()


func play_hit() -> void:
	_hit_time = 0.16
	_spawn_burst(Color(0.15, 0.82, 1.0, 1.0) if not enemy_style else Color(1.0, 0.08, 0.2, 1.0))


func play_attack(direction: Vector2 = Vector2.RIGHT) -> void:
	_aim_direction = direction.normalized()
	if _aim_direction == Vector2.ZERO:
		_aim_direction = Vector2.RIGHT
	_attack_time = 0.19


func play_death() -> void:
	if _death_time < 0.0:
		_death_time = 0.0
		_spawn_burst(Color(0.12, 0.8, 1.0, 1.0) if not enemy_style else Color(1.0, 0.05, 0.25, 1.0))


func _spawn_burst(tint: Color) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var burst := Node2D.new()
	burst.set_script(IMPACT_SCRIPT)
	burst.set("tint", tint)
	scene.add_child(burst)
	burst.global_position = global_position


func _draw() -> void:
	if enemy_style:
		_draw_enemy()
	else:
		_draw_player()


func _draw_player() -> void:
	var running := _move_amount
	var stride := sin(_clock * 13.0) * running
	var bob := absf(sin(_clock * 13.0)) * 3.0 * running + sin(_clock * 2.8) * 1.4
	var attack := 1.0 - clampf(_attack_time / 0.19, 0.0, 1.0)
	var hit := _hit_time > 0.0
	var body_color := Color(0.025, 0.045, 0.10) if not hit else Color(0.9, 0.95, 1.0)
	var cyan := Color(0.08, 0.86, 1.0)
	var white := Color(0.78, 0.98, 1.0)
	var scarf := Color(1.0, 0.12, 0.28)
	var y := -bob

	# Ground glow and animated shadow
	draw_circle(Vector2(0, 22), 17.0 + running * 3.0, Color(0.02, 0.72, 1.0, 0.12))
	draw_line(Vector2(-15, 23), Vector2(15, 23), Color(0.0, 0.7, 1.0, 0.22), 5.0, true)

	# Legs: two independently animated limbs
	var leg_a := Vector2(-4.0 - stride * 7.0, 12.0 + y)
	var foot_a := Vector2(-7.0 + stride * 12.0, 23.0 + y)
	var leg_b := Vector2(4.0 + stride * 7.0, 12.0 + y)
	var foot_b := Vector2(7.0 - stride * 12.0, 23.0 + y)
	_draw_bone(Vector2(-3, 8 + y), leg_a, cyan, 7.0)
	_draw_bone(leg_a, foot_a, white, 5.0)
	_draw_bone(Vector2(3, 8 + y), leg_b, cyan, 7.0)
	_draw_bone(leg_b, foot_b, white, 5.0)

	# Torso and shoulders
	draw_line(Vector2(0, -9 + y), Vector2(0, 12 + y), Color(0.0, 0.55, 1.0, 0.5), 14.0, true)
	draw_line(Vector2(0, -9 + y), Vector2(0, 12 + y), body_color, 9.0, true)
	draw_line(Vector2(-7, -6 + y), Vector2(7, -6 + y), cyan, 4.0, true)

	# Aiming arm follows the target and snaps forward on each shot
	var aim := _aim_direction
	var arm_start := Vector2(7.0, -5.0 + y)
	var arm_end := arm_start + aim * (15.0 + attack * 8.0)
	_draw_bone(arm_start, arm_end, cyan, 6.0)
	draw_circle(arm_end, 4.0, white)
	var off_arm := Vector2(-7.0, -4.0 + y)
	var off_end := off_arm + Vector2(-5.0 - stride * 3.0, 11.0 + stride * 2.0)
	_draw_bone(off_arm, off_end, white, 5.0)

	# Head and luminous eyes
	draw_circle(Vector2(0, -21 + y), 11.5, Color(0.0, 0.5, 0.95, 0.28))
	draw_circle(Vector2(0, -21 + y), 9.5, body_color)
	draw_circle(Vector2(0, -21 + y), 9.5, Color(0.1, 0.8, 1.0, 0.8), false, 1.5, true)
	draw_line(Vector2(-5, -22 + y), Vector2(-1, -21 + y), white, 2.6, true)
	draw_line(Vector2(2, -21 + y), Vector2(6, -22 + y), white, 2.6, true)

	# Signature red scarf with animated tails
	var wind := sin(_clock * 10.0) * 3.0
	draw_line(Vector2(-5, -12 + y), Vector2(-14, -8 + y), scarf, 4.0, true)
	draw_line(Vector2(-14, -8 + y), Vector2(-24 - wind, -13 + y + stride), scarf, 3.0, true)
	draw_line(Vector2(-13, -8 + y), Vector2(-22 + wind, -3 + y - stride), Color(1.0, 0.36, 0.42), 2.2, true)


func _draw_enemy() -> void:
	var bob := sin(_clock * 5.0) * 2.2
	var pulse := 0.72 + 0.28 * sin(_clock * 7.0)
	var hit := _hit_time > 0.0
	var attack := 1.0 - clampf(_attack_time / 0.19, 0.0, 1.0)
	var lunge := _aim_direction * attack * 9.0
	var red := Color(1.0, 0.08, 0.22)
	var dark := Color(0.12, 0.015, 0.055) if not hit else Color(1.0, 0.75, 0.8)
	var points := PackedVector2Array([
		Vector2(0, -25 + bob), Vector2(8, -15 + bob),
		Vector2(19, -12 + bob), Vector2(14, -2 + bob),
		Vector2(18, 12 + bob), Vector2(7, 20 + bob),
		Vector2(0, 25 + bob), Vector2(-7, 20 + bob),
		Vector2(-18, 12 + bob), Vector2(-14, -2 + bob),
		Vector2(-19, -12 + bob), Vector2(-8, -15 + bob)
	])
	draw_circle(Vector2.ZERO, 27.0, Color(1.0, 0.0, 0.2, 0.10 * pulse))
	draw_colored_polygon(points, dark)
	draw_polyline(PackedVector2Array([
		Vector2(0, -25 + bob), Vector2(8, -15 + bob),
		Vector2(19, -12 + bob), Vector2(14, -2 + bob),
		Vector2(18, 12 + bob), Vector2(7, 20 + bob),
		Vector2(0, 25 + bob), Vector2(-7, 20 + bob),
		Vector2(-18, 12 + bob), Vector2(-14, -2 + bob),
		Vector2(-19, -12 + bob), Vector2(-8, -15 + bob),
		Vector2(0, -25 + bob)
	]), red, 2.0, true)
	draw_line(Vector2(-6, 14 + bob), Vector2(-9 - sin(_clock * 8.0) * 4.0, 25 + bob), red, 5.0, true)
	draw_line(Vector2(6, 14 + bob), Vector2(9 + sin(_clock * 8.0) * 4.0, 25 + bob), red, 5.0, true)
	draw_line(Vector2(-13, -2 + bob), Vector2(-22, 8 + bob), red, 5.0, true)
	draw_line(Vector2(13, -2 + bob), Vector2(22, 8 + bob), red, 5.0, true)
	draw_line(Vector2(13, -2 + bob), Vector2(22, 8 + bob) + lunge, Color(1.0, 0.28, 0.36), 4.0 + attack * 2.0, true)
	draw_circle(Vector2(0, bob), 8.0, Color(1.0, 0.0, 0.18, 0.18 + pulse * 0.2))
	draw_line(Vector2(-7, -7 + bob), Vector2(-2, -5 + bob), Color(1.0, 0.72, 0.78), 3.0, true)
	draw_line(Vector2(2, -5 + bob), Vector2(7, -7 + bob), Color(1.0, 0.72, 0.78), 3.0, true)
	draw_line(Vector2(-12, 7 + bob), Vector2(-22, 14 + bob + sin(_clock * 8.0) * 3.0), red, 4.0, true)
	draw_line(Vector2(12, 7 + bob), Vector2(22, 14 + bob - sin(_clock * 8.0) * 3.0), red, 4.0, true)


func _draw_bone(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	draw_line(from, to, Color(color.r, color.g, color.b, 0.22), width * 2.8, true)
	draw_line(from, to, color, width, true)
	draw_circle(to, width * 0.52, color)
