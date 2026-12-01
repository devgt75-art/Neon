
extends CanvasLayer
class_name SettingsScreen

signal closed

var panel: PanelContainer
var master_slider: HSlider
var music_slider: HSlider
var sfx_slider: HSlider
var vibration_check: CheckButton
var quality_option: OptionButton
var language_option: OptionButton
var status_label: Label


func _ready() -> void:
	layer = 20
	_build_screen()
	_load_values()
	hide()


func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color(0.01, 0.01, 0.04, 0.88)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 18
	panel.offset_top = 45
	panel.offset_right = -18
	panel.offset_bottom = -45
	add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 18)
	scroll.add_child(content)

	var title := Label.new()
	title.text = "تنظیمات بازی"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	content.add_child(title)

	_add_separator(content)

	master_slider = _add_slider(content, "صدای اصلی")
	music_slider = _add_slider(content, "صدای موسیقی")
	sfx_slider = _add_slider(content, "صدای جلوه‌ها")

	_add_separator(content)

	vibration_check = CheckButton.new()
	vibration_check.text = "لرزش هنگام رویدادها"
	vibration_check.toggled.connect(_on_vibration_changed)
	content.add_child(vibration_check)

	var quality_label := Label.new()
	quality_label.text = "کیفیت گرافیک"
	content.add_child(quality_label)

	quality_option = OptionButton.new()
	quality_option.add_item("اقتصادی", 0)
	quality_option.add_item("متعادل", 1)
	quality_option.add_item("بالا", 2)
	quality_option.item_selected.connect(_on_quality_selected)
	content.add_child(quality_option)

	var language_label := Label.new()
	language_label.text = "زبان"
	content.add_child(language_label)

	language_option = OptionButton.new()
	language_option.add_item("فارسی", 0)
	language_option.add_item("English", 1)
	language_option.item_selected.connect(_on_language_selected)
	content.add_child(language_option)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(status_label)

	var reset_button := Button.new()
	reset_button.text = "بازگردانی تنظیمات"
	reset_button.custom_minimum_size.y = 58
	reset_button.pressed.connect(_on_reset_pressed)
	content.add_child(reset_button)

	var close_button := Button.new()
	close_button.text = "ذخیره و بازگشت"
	close_button.custom_minimum_size.y = 64
	close_button.pressed.connect(_on_close_pressed)
	content.add_child(close_button)


func _add_slider(parent: VBoxContainer, title_text: String) -> HSlider:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 6)
	parent.add_child(group)

	var title := Label.new()
	title.text = title_text
	group.add_child(title)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.custom_minimum_size.y = 36
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	group.add_child(slider)

	slider.value_changed.connect(_on_volume_changed.bind(slider))
	return slider


func _add_separator(parent: VBoxContainer) -> void:
	var separator := HSeparator.new()
	parent.add_child(separator)


func _load_values() -> void:
	if not is_instance_valid(Settings):
		status_label.text = "مدیر تنظیمات در دسترس نیست"
		return

	master_slider.set_value_no_signal(Settings.master_volume)
	music_slider.set_value_no_signal(Settings.music_volume)
	sfx_slider.set_value_no_signal(Settings.sfx_volume)

	vibration_check.set_pressed_no_signal(Settings.vibration_enabled)
	quality_option.select(clampi(Settings.quality_level, 0, 2))
	language_option.select(0 if Settings.language == "fa" else 1)


func _on_volume_changed(value: float, slider: HSlider) -> void:
	if slider == master_slider:
		Settings.set_master_volume(value)
	elif slider == music_slider:
		Settings.set_music_volume(value)
	elif slider == sfx_slider:
		Settings.set_sfx_volume(value)

	status_label.text = "تنظیمات صدا اعمال شد"


func _on_vibration_changed(enabled: bool) -> void:
	Settings.set_vibration_enabled(enabled)


func _on_quality_selected(index: int) -> void:
	Settings.set_quality_level(index)
	status_label.text = "کیفیت تغییر کرد"


func _on_language_selected(index: int) -> void:
	Settings.set_language("fa" if index == 0 else "en")
	status_label.text = "زبان ذخیره شد؛ ممکن است نیاز به راه‌اندازی مجدد باشد"


func _on_reset_pressed() -> void:
	Settings.reset_settings()
	_load_values()
	status_label.text = "تنظیمات بازنشانی شد"


func _on_close_pressed() -> void:
	if Settings.save_settings():
		status_label.text = "تنظیمات ذخیره شد"
		closed.emit()
		queue_free()
	else:
		status_label.text = "ذخیره تنظیمات ناموفق بود"


func open() -> void:
	_load_values()
	show()


func close() -> void:
	closed.emit()
	queue_free()
