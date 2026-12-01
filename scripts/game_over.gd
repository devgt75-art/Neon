
extends CanvasLayer
class_name GameOver

var final_wave: int = 0
var final_kills: int = 0
var final_level: int = 1
var final_coins: int = 0

var best_wave: int = 0
var best_run_kills: int = 0

var result_panel: PanelContainer
var results_container: VBoxContainer

var retry_button: Button
var menu_button: Button

var results_visible: bool = false
var changing_scene: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 30
	visible = false
	_build_screen()


func show_results(
	wave: int,
	kills: int,
	level: int,
	coins: int
) -> void:
	if results_visible:
		return

	results_visible = true

	final_wave = maxi(0, wave)
	final_kills = maxi(0, kills)
	final_level = maxi(1, level)
	final_coins = maxi(0, coins)

	best_wave = Profile.best_wave
	best_run_kills = Profile.best_run_kills

	_update_results()

	visible = true

	retry_button.disabled = false
	menu_button.disabled = false


func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color(0.015, 0.01, 0.04, 0.97)
	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(background)

	result_panel = PanelContainer.new()
	result_panel.anchor_left = 0.06
	result_panel.anchor_right = 0.94
	result_panel.anchor_top = 0.12
	result_panel.anchor_bottom = 0.88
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

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	result_panel.add_child(margin)

	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 13)
	margin.add_child(content)

	var title := Label.new()
	title.text = "پایان بازی"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override(
		"font_color",
		Color(1.0, 0.25, 0.4)
	)
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "هر شکست، تجربه‌ای برای پیروزی بعدی است"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 15)
	content.add_child(subtitle)

	content.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)

	results_container = VBoxContainer.new()
	results_container.name = "Results"
	results_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	results_container.add_theme_constant_override("separation", 12)
	scroll.add_child(results_container)

	retry_button = Button.new()
	retry_button.text = "شروع دوباره"
	retry_button.custom_minimum_size = Vector2(0, 52)
	retry_button.pressed.connect(_restart_game)
	content.add_child(retry_button)

	menu_button = Button.new()
	menu_button.text = "بازگشت به منوی اصلی"
	menu_button.custom_minimum_size = Vector2(0, 52)
	menu_button.pressed.connect(_return_to_menu)
	content.add_child(menu_button)


func _update_results() -> void:
	if not is_instance_valid(results_container):
		return

	for child in results_container.get_children():
		child.queue_free()

	_add_result(results_container, "موج نهایی", str(final_wave))
	_add_result(results_container, "کشتار این مسابقه", str(final_kills))
	_add_result(results_container, "سطح بازیکن", str(final_level))
	_add_result(results_container, "سکه‌های فعلی", str(final_coins))
	_add_result(results_container, "بهترین رکورد موج", str(best_wave))

	_add_result(
		results_container,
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
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 17)
	container.add_child(label)


func _restart_game() -> void:
	if changing_scene:
		return

	changing_scene = true
	retry_button.disabled = true
	menu_button.disabled = true

	get_tree().paused = false

	var error := get_tree().change_scene_to_file(
		"res://scenes/Arena.tscn"
	)

	if error != OK:
		changing_scene = false
		retry_button.disabled = false
		menu_button.disabled = false
		push_error("شروع دوباره بازی ناموفق بود")


func _return_to_menu() -> void:
	if changing_scene:
		return

	changing_scene = true
	retry_button.disabled = true
	menu_button.disabled = true

	get_tree().paused = false

	var error := get_tree().change_scene_to_file(
		"res://scenes/Main.tscn"
	)

	if error != OK:
		changing_scene = false
		retry_button.disabled = false
		menu_button.disabled = false
		push_error("بازگشت به منوی اصلی ناموفق بود")
