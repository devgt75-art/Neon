
extends CanvasLayer
class_name DifficultyScreen

var content: VBoxContainer
var status_label: Label
var close_button: Button
var is_processing: bool = false


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_screen()


func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color(0.008, 0.006, 0.025, 0.97)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 25)
	margin.add_theme_constant_override("margin_bottom", 25)
	background.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	margin.add_child(layout)

	var title := Label.new()
	title.text = "انتخاب درجه سختی"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 29)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "چالش موردنظر خود را انتخاب کن"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	scroll.add_child(content)

	close_button = Button.new()
	close_button.text = "بازگشت"
	close_button.custom_minimum_size = Vector2(0, 52)
	close_button.pressed.connect(_close_screen)
	layout.add_child(close_button)

	_refresh_difficulties()


func _refresh_difficulties() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()

	var difficulties: Dictionary = Difficulty.get_all_difficulties()

	for difficulty_id in difficulties.keys():
		var data: Dictionary = difficulties[difficulty_id]

		if not data.has_all([
			"name",
			"description",
			"enemy_health",
			"enemy_damage",
			"enemy_speed",
			"reward_multiplier"
		]):
			continue

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 180)
		content.add_child(card)

		var card_layout := VBoxContainer.new()
		card_layout.add_theme_constant_override("separation", 9)
		card.add_child(card_layout)

		var difficulty_name := Label.new()
		difficulty_name.text = str(data["name"])
		difficulty_name.add_theme_font_size_override("font_size", 24)
		card_layout.add_child(difficulty_name)

		var description := Label.new()
		description.text = str(data["description"])
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_layout.add_child(description)

		var stats := Label.new()
		stats.text = "سلامتی دشمن: %.0f%% | آسیب دشمن: %.0f%%" % [
			float(data["enemy_health"]) * 100.0,
			float(data["enemy_damage"]) * 100.0
		]
		stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_layout.add_child(stats)

		var speed := Label.new()
		speed.text = "سرعت دشمن: %.0f%%" % (
			float(data["enemy_speed"]) * 100.0
		)
		card_layout.add_child(speed)

		var reward := Label.new()
		reward.text = "ضریب پاداش: %.1f برابر" % float(
			data["reward_multiplier"]
		)
		card_layout.add_child(reward)

		var select_button := Button.new()
		select_button.custom_minimum_size = Vector2(0, 44)

		if Difficulty.selected_difficulty == difficulty_id:
			select_button.text = "درجه سختی انتخاب‌شده"
			select_button.disabled = true
		else:
			select_button.text = "انتخاب این درجه"
			select_button.disabled = is_processing
			select_button.pressed.connect(
				_select_difficulty.bind(str(difficulty_id))
			)

		card_layout.add_child(select_button)

	close_button.disabled = is_processing


func _select_difficulty(difficulty_id: String) -> void:
	if is_processing:
		return

	is_processing = true
	_refresh_difficulties()

	var success: bool = Difficulty.select_difficulty(difficulty_id)

	if success:
		status_label.text = "درجه سختی با موفقیت تغییر کرد"
	else:
		status_label.text = "تغییر درجه سختی ناموفق بود؛ ذخیره‌سازی را بررسی کن"

	is_processing = false
	_refresh_difficulties()


func _close_screen() -> void:
	if is_processing:
		return

	queue_free()
