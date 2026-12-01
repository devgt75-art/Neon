
extends CanvasLayer
class_name SettingsMenu

var master_slider: HSlider
var music_slider: HSlider
var sfx_slider: HSlider
var vibration_check: CheckButton
var quality_option: OptionButton
var status_label: Label


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()


func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.01, 0.005, 0.03, 0.92)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(330, 550)
	center.add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(310, 520)
	panel.add_child(scroll)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	scroll.add_child(layout)

	var title := Label.new()
	title.text = "تنظیمات بازی"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 27)
	layout.add_child(title)

	master_slider = _add_slider(
		layout, "صدای اصلی", Settings.master_volume
	)
	music_slider = _add_slider(
		layout, "موسیقی", Settings.music_volume
	)
	sfx_slider = _add_slider(
		layout, "افکت‌های صوتی", Settings.sfx_volume
	)

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	vibration_check = CheckButton.new()
	vibration_check.text = "لرزش موبایل"
	vibration_check.button_pressed = Settings.vibration_enabled
	vibration_check.toggled.connect(_on_vibration_changed)
	layout.add_child(vibration_check)

	var quality_label := Label.new()
	quality_label.text = "کیفیت گرافیکی"
	layout.add_child(quality_label)

	quality_option = OptionButton.new()
	quality_option.add_item("اقتصادی", 0)
	quality_option.add_item("متعادل", 1)
	quality_option.add_item("بالا", 2)
	quality_option.select(clampi(Settings.quality_level, 0, 2))
	quality_option.item_selected.connect(_on_quality_changed)
	layout.add_child(quality_option)

	status_label = Label.new()
	status_label.text = "تنظیمات ذخیره می‌شوند"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	var close_button := Button.new()
	close_button.text = "ذخیره و بازگشت"
	close_button.custom_minimum_size.y = 52
	close_button.pressed.connect(close_menu)
	layout.add_child(close_button)


func _add_slider(
	container: VBoxContainer,
	title_text: String,
	initial_value: float
) -> HSlider:
	var label := Label.new()
	label.text = title_text
	container.add_child(label)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = initial_value
	slider.custom_minimum_size.y = 30
	container.add_child(slider)

	return slider


func _on_master_changed(value: float) -> void:
	Settings.set_master_volume(value)
	_apply_audio("Master", value)


func _on_music_changed(value: float) -> void:
	Settings.set_music_volume(value)
	_apply_audio("Music", value)


func _on_sfx_changed(value: float) -> void:
	Settings.set_sfx_volume(value)
	_apply_audio("SFX", value)


func _apply_audio(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index < 0:
		return

	if value <= 0.001:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(
			bus_index,
			linear_to_db(value)
		)


func _on_vibration_changed(value: bool) -> void:
	Settings.set_vibration_enabled(value)


func _on_quality_changed(index: int) -> void:
	Settings.set_quality_level(index)


func close_menu() -> void:
	queue_free()
