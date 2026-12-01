
extends CanvasLayer
class_name PauseMenu

var pause_panel: PanelContainer
var pause_button: Button
var background: ColorRect
var settings_menu: SettingsScreen

var game_over: bool = false
var is_transitioning: bool = false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()


func _build_interface() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	pause_button = Button.new()
	pause_button.text = "Ⅱ"
	pause_button.anchor_left = 1.0
	pause_button.anchor_right = 1.0
	pause_button.offset_left = -76.0
	pause_button.offset_top = 18.0
	pause_button.offset_right = -18.0
	pause_button.offset_bottom = 76.0
	pause_button.custom_minimum_size = Vector2(58, 58)
	pause_button.add_theme_font_size_override("font_size", 25)
	pause_button.pressed.connect(_open_pause)
	root.add_child(pause_button)

	background = ColorRect.new()
	background.name = "PauseBackground"
	background.color = Color(0.01, 0.005, 0.03, 0.92)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.visible = false
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(background)

	pause_panel = PanelContainer.new()
	pause_panel.custom_minimum_size = Vector2(300, 330)
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_panel.position = Vector2(-150, -165)
	pause_panel.visible = false
	root.add_child(pause_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	pause_panel.add_child(layout)

	var title := Label.new()
	title.text = "بازی متوقف شد"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	layout.add_child(title)

	_add_button(layout, "ادامه بازی", _resume_game)
	_add_button(layout, "تنظیمات", _open_settings)
	_add_button(layout, "شروع مجدد", _restart_game)
	_add_button(layout, "بازگشت به منو", _main_menu)


func _add_button(
	container: VBoxContainer,
	button_text: String,
	callback: Callable
) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 48)
	button.pressed.connect(callback)
	container.add_child(button)


func _open_pause() -> void:
	if game_over or is_transitioning:
		return

	if is_instance_valid(settings_menu):
		return

	if pause_panel.visible or get_tree().paused:
		return

	pause_panel.visible = true
	background.visible = true
	pause_button.disabled = true
	get_tree().paused = true


func _resume_game() -> void:
	if game_over or is_transitioning:
		return

	if is_instance_valid(settings_menu):
		return

	pause_panel.visible = false
	background.visible = false
	pause_button.disabled = false
	get_tree().paused = false


func _open_settings() -> void:
	if game_over or is_transitioning:
		return

	if is_instance_valid(settings_menu):
		return

	settings_menu = SettingsScreen.new()
	settings_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(settings_menu)
	settings_menu.open()
	settings_menu.tree_exited.connect(_on_settings_closed)


func _on_settings_closed() -> void:
	settings_menu = null


func hide_for_game_over() -> void:
	if game_over:
		return

	game_over = true

	pause_button.visible = false
	pause_panel.visible = false
	background.visible = false

	if is_instance_valid(settings_menu):
		settings_menu.queue_free()

	get_tree().paused = false


func _restart_game() -> void:
	if is_transitioning:
		return

	is_transitioning = true
	get_tree().paused = false
	get_tree().reload_current_scene()


func _main_menu() -> void:
	if is_transitioning:
		return

	is_transitioning = true
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
