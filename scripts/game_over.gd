
extends CanvasLayer
class_name GameOver

const MAIN_SCENE := "res://scenes/Main.tscn"
const ARENA_SCENE := "res://scenes/Arena.tscn"

var background: ColorRect
var result_panel: PanelContainer
var result_label: Label
var stats_label: Label

var final_wave: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 30
	_build_interface()


func _build_interface() -> void:
	background = ColorRect.new()
	background.color = Color(0.01, 0.005, 0.025, 0.92)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.visible = false
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.add_child(center)

	result_panel = PanelContainer.new()
	result_panel.custom_minimum_size = Vector2(320, 380)
	center.add_child(result_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	result_panel.add_child(layout)

	result_label = Label.new()
	result_label.text = "پایان بازی"
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.add_theme_font_size_override("font_size", 32)
	result_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.2, 0.35)
	)
	layout.add_child(result_label)

	stats_label = Label.new()
	stats_label.text = "این بار شکست خوردی، اما هنوز فرصت داری."
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(stats_label)

	var retry_button := _make_button("تلاش دوباره", _restart)
	layout.add_child(retry_button)

	var menu_button := _make_button("بازگشت به منوی اصلی", _main_menu)
	layout.add_child(menu_button)


func _make_button(
	text_value: String,
	callback: Callable
) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(280, 58)
	button.add_theme_font_size_override("font_size", 19)
	button.pressed.connect(callback)
	return button


func show_screen() -> void:
	final_wave = 0

	var wave_managers := get_tree().get_nodes_in_group("wave_manager")

	if not wave_managers.is_empty():
		final_wave = wave_managers[0].wave_number

	Profile.update_best_wave(final_wave)
	Profile.total_runs += 1
	Profile.save_profile()

	stats_label.text = (
		"موج نهایی: %d\n" % final_wave
		+ "بالاترین موج: %d\n" % Profile.best_wave
		+ "دشمنان شکست‌خورده: %d\n" % Profile.total_kills
		+ "هر شکست، شروع یک تلاش تازه است."
	)

	background.visible = true
	get_tree().paused = true


func _restart() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(ARENA_SCENE)


func _main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_SCENE)
