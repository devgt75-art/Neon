
extends CanvasLayer
class_name PauseMenu

const MAIN_SCENE := "res://scenes/Main.tscn"
const ARENA_SCENE := "res://scenes/Arena.tscn"

var is_paused: bool = false
var pause_button: Button
var pause_panel: PanelContainer
var continue_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build_interface()


func _build_interface() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	pause_button = Button.new()
	pause_button.text = "Ⅱ"
	pause_button.position = Vector2(18, 18)
	pause_button.custom_minimum_size = Vector2(58, 58)
	pause_button.add_theme_font_size_override("font_size", 28)
	pause_button.pressed.connect(toggle_pause)
	root.add_child(pause_button)

	pause_panel = PanelContainer.new()
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_panel.custom_minimum_size = Vector2(310, 340)
	pause_panel.position = Vector2(-155, -170)
	pause_panel.visible = false
	root.add_child(pause_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 15)
	pause_panel.add_child(layout)

	var title := Label.new()
	title.text = "بازی متوقف شد"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	layout.add_child(title)

	continue_button = _make_button("ادامه بازی", _resume_game)
	layout.add_child(continue_button)

	var restart_button := _make_button("شروع دوباره", _restart_game)
	layout.add_child(restart_button)

	var settings_button := _make_button("تنظیمات", _open_settings)
	layout.add_child(settings_button)

	var exit_button := _make_button("بازگشت به منوی اصلی", _exit_to_menu)
	layout.add_child(exit_button)


func _make_button(
	text_value: String,
	callback: Callable
) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(270, 55)
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(callback)
	return button


func toggle_pause() -> void:
	if is_paused:
		_resume_game()
	else:
		_pause_game()


func _pause_game() -> void:
	is_paused = true
	pause_panel.visible = true
	pause_button.visible = false
	get_tree().paused = true


func _resume_game() -> void:
	is_paused = false
	get_tree().paused = false
	pause_panel.visible = false
	pause_button.visible = true


func _restart_game() -> void:
	get_tree().paused = false
	is_paused = false
	get_tree().change_scene_to_file(ARENA_SCENE)


func _open_settings() -> void:
	print("بخش تنظیمات در حال آماده‌سازی است")


func _exit_to_menu() -> void:
	get_tree().paused = false
	is_paused = false
	get_tree().change_scene_to_file(MAIN_SCENE)
