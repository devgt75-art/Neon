
extends Control

const ARENA_SCENE := "res://scenes/Arena.tscn"

var main_layout: VBoxContainer
var status_label: Label


func _ready() -> void:
	_build_menu()


func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color(0.025, 0.018, 0.065, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var decoration := ColorRect.new()
	decoration.color = Color(0.08, 0.025, 0.16, 1.0)
	decoration.position = Vector2(0, 0)
	decoration.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	decoration.offset_bottom = 300
	background.add_child(decoration)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	main_layout = VBoxContainer.new()
	main_layout.custom_minimum_size = Vector2(330, 0)
	main_layout.add_theme_constant_override("separation", 14)
	center.add_child(main_layout)

	_add_title()
	_add_subtitle()
	_add_separator()

	_add_button("شروع بازی", _start_game, true)
	_add_button("قهرمان‌ها", _heroes)
	_add_button("ارتقای قدرت", _upgrades)
	_add_button("مأموریت‌ها", _missions)
	_add_button("دستاوردها", _achievements)
	_add_button("تنظیمات", _settings)

	status_label = Label.new()
	status_label.text = "برای بقا آماده شو..."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override(
		"font_color",
		Color(0.55, 0.75, 0.95)
	)
	main_layout.add_child(status_label)

	var footer := Label.new()
	footer.text = "NEON SURVIVOR  |  آخرین بازمانده"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override(
		"font_color",
		Color(0.4, 0.4, 0.55)
	)
	main_layout.add_child(footer)


func _add_title() -> void:
	var title := Label.new()
	title.text = "NEON SURVIVOR"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override(
		"font_color",
		Color(0.2, 0.9, 1.0)
	)
	main_layout.add_child(title)


func _add_subtitle() -> void:
	var subtitle := Label.new()
	subtitle.text = "آخرین بازمانده"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 25)
	subtitle.add_theme_color_override(
		"font_color",
		Color(0.95, 0.85, 1.0)
	)
	main_layout.add_child(subtitle)


func _add_separator() -> void:
	var line := HSeparator.new()
	main_layout.add_child(line)


func _add_button(
	button_text: String,
	callback: Callable,
	primary: bool = false
) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(300, 58)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 20)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.07, 0.16, 1.0)
	normal.border_width_left = 2
	normal.border_width_right = 2
	normal.border_width_top = 2
	normal.border_width_bottom = 2
	normal.border_color = Color(0.1, 0.65, 0.85, 1.0)
	normal.corner_radius_top_left = 10
	normal.corner_radius_top_right = 10
	normal.corner_radius_bottom_left = 10
	normal.corner_radius_bottom_right = 10

	if primary:
		normal.bg_color = Color(0.02, 0.28, 0.4, 1.0)
		normal.border_color = Color(0.15, 0.95, 1.0, 1.0)

	button.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.12, 0.18, 0.3, 1.0)
	button.add_theme_stylebox_override("hover", hover)

	button.add_theme_color_override(
		"font_color",
		Color(0.9, 0.97, 1.0)
	)

	button.pressed.connect(callback)
	main_layout.add_child(button)


func _start_game() -> void:
	status_label.text = "در حال ورود به میدان نبرد..."

	var error := get_tree().change_scene_to_file(ARENA_SCENE)

	if error != OK:
		status_label.text = "خطا در باز کردن میدان نبرد"


func _heroes() -> void:
	status_label.text = "بخش قهرمان‌ها به‌زودی فعال می‌شود"


func _upgrades() -> void:
	status_label.text = "بخش ارتقا در حال توسعه است"


func _missions() -> void:
	status_label.text = "مأموریت‌ها به‌زودی فعال می‌شوند"


func _achievements() -> void:
	status_label.text = "دستاوردها به‌زودی فعال می‌شوند"


func _settings() -> void:
	status_label.text = "تنظیمات در مرحله تکمیل قرار دارد"
