
extends CanvasLayer
class_name GameOver

var final_wave: int = 0
var final_kills: int = 0
var final_level: int = 1
var final_coins: int = 0
var best_wave: int = 0
var best_run_kills: int = 0

var result_panel: PanelContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	visible = false
	_build_screen()


func show_results(
	wave: int,
	kills: int,
	level: int,
	coins: int
) -> void:
	final_wave = wave
	final_kills = kills
	final_level = level
	final_coins = coins

	var managers := get_tree().get_nodes_in_group(
		"progression_manager"
	)

	if not managers.is_empty():
		var progression = managers[0]

		if progression.has_method("register_run_finished"):
			progression.register_run_finished()

	best_wave = Profile.best_wave
	best_run_kills = Profile.best_run_kills

	_update_results()
	visible = true


func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color(0.015, 0.01, 0.04, 0.96)
	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	add_child(background)

	result_panel = PanelContainer.new()
	result_panel.anchor_left = 0.06
	result_panel.anchor_right = 0.94
	result_panel.anchor_top = 0.15
	result_panel.anchor_bottom = 0.85
	add_child(result_panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.035, 0.09, 1)
	style.border_color = Color(0.0, 0.85, 1.0, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(20)

	result_panel.add_theme_stylebox_override(
		"panel",
		style
	)

	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 16)
	result_panel.add_child(content)

	var title := Label.new()
	title.text = "پایان بازی"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override(
		"font_color",
		Color(1.0, 0.25, 0.4)
	)
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "هر شکست، تجربه‌ای برای پیروزی بعدی است"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	content.add_child(subtitle)

	content.add_child(HSeparator.new())

	var results := VBoxContainer.new()
	results.name = "Results"
	results.add_theme_constant_override("separation", 12)
	content.add_child(results)

	var retry_button := Button.new()
	retry_button.text = "شروع دوباره"
	retry_button.custom_minimum_size = Vector2(0, 54)
	retry_button.pressed.connect(_restart_game)
	content.add_child(retry_button)

	var menu_button := Button.new()
	menu_button.text = "بازگشت به منوی اصلی"
	menu_button.custom_minimum_size = Vector2(0, 54)
	menu_button.pressed.connect(_return_to_menu)
	content.add_child(menu_button)


func _update_results() -> void:
	var results := result_panel.get_node_or_null(
		"Content/Results"
	)

	if results == null:
		return

	for child in results.get_children():
		child.queue_free()

	_add_result(results, "موج نهایی", str(final_wave))
	_add_result(results, "کشتار این مسابقه", str(final_kills))
	_add_result(results, "سطح بازیکن", str(final_level))
	_add_result(results, "سکه‌های فعلی", str(final_coins))
	_add_result(results, "بهترین رکورد موج", str(best_wave))
	_add_result(
		results,
		"بیشترین کشتار در یک مسابقه",
		str(best_run_kills)
	)


func _add_result(
	container: VBoxContainer,
	title_text: String,
	value_text: String
) -> void:
	var label := Label.new()
	label.text = title_text + " : " + value_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	container.add_child(label)


func _restart_game() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/Arena.tscn")


func _return_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
