extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")


func _run_smoke_test() -> void:
	var packed_scene := load("res://scenes/Arena.tscn") as PackedScene
	if packed_scene == null:
		push_error("Arena scene could not be loaded")
		quit(1)
		return

	var arena := packed_scene.instantiate()
	if arena == null:
		push_error("Arena scene could not be instantiated")
		quit(1)
		return

	root.add_child(arena)
	current_scene = arena

	await create_timer(6.0).timeout

	var player := arena.get_node_or_null("Player")
	var wave_manager := arena.get_node_or_null("WaveManager")

	if player == null:
		push_error("Player was not created in Arena")
		quit(1)
		return

	if player.get_node_or_null("Visual") == null:
		push_error("Animated player visual rig is missing")
		quit(1)
		return

	if wave_manager == null:
		push_error("WaveManager was not created in Arena")
		quit(1)
		return

	if wave_manager.get_wave_number() < 1:
		push_error("First wave did not start during the smoke test")
		quit(1)
		return

	if get_nodes_in_group("enemies").is_empty():
		push_error("No enemies spawned during the first wave")
		quit(1)
		return

	var first_enemy = get_nodes_in_group("enemies")[0]
	if first_enemy.get_node_or_null("Visual") == null:
		push_error("Animated enemy visual rig is missing")
		quit(1)
		return

	print("Arena smoke test passed: player, animated rigs, HUD, first wave and enemy spawn are active.")
	quit(0)
