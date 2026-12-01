
extends CanvasLayer
class_name MissionScreen

var mission_container: VBoxContainer
var coin_label: Label
var status_label: Label
var is_processing: bool = false


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	_refresh_missions()


func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.008, 0.004, 0.025, 0.97)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 35)
	margin.add_theme_constant_override("margin_bottom", 25)
	background.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	margin.add_child(layout)

	var title := Label.new()
	title.text = "مأموریت‌ها"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	layout.add_child(title)

	coin_label = Label.new()
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin_label.add_theme_font_size_override("font_size", 20)
	layout.add_child(coin_label)

	var description := Label.new()
	description.text = "هدف‌ها را کامل کن و جایزه بگیر"
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(description)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	mission_container = VBoxContainer.new()
	mission_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mission_container.add_theme_constant_override("separation", 12)
	scroll.add_child(mission_container)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	var close_button := Button.new()
	close_button.text = "بازگشت"
	close_button.custom_minimum_size.y = 52
	close_button.pressed.connect(_close_screen)
	layout.add_child(close_button)


func _refresh_missions() -> void:
	coin_label.text = "سکه‌های شما: %d" % Profile.coins

	for child in mission_container.get_children():
		mission_container.remove_child(child)
		child.queue_free()

	var all_missions: Dictionary = Missions.get_all_missions()

	for mission_id in all_missions.keys():
		var data: Dictionary = all_missions[mission_id]
		var progress: int = Missions.get_progress(mission_id)
		var target: int = int(data["target"])
		var completed: bool = Missions.is_completed(mission_id)
		var claimed: bool = Missions.is_claimed(mission_id)

		var card := PanelContainer.new()
		card.custom_minimum_size.y = 145
		mission_container.add_child(card)

		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 7)
		card.add_child(content)

		var name_label := Label.new()
		name_label.text = str(data["title"])
		name_label.add_theme_font_size_override("font_size", 19)
		content.add_child(name_label)

		var detail := Label.new()
		detail.text = str(data["description"])
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(detail)

		var progress_label := Label.new()
		progress_label.text = "پیشرفت: %d / %d" % [
			progress,
			target
		]
		content.add_child(progress_label)

		var progress_bar := ProgressBar.new()
		progress_bar.max_value = maxf(float(target), 1.0)
		progress_bar.value = clampf(float(progress), 0.0, float(target))
		progress_bar.show_percentage = false
		progress_bar.custom_minimum_size.y = 13
		content.add_child(progress_bar)

		var reward_button := Button.new()
		reward_button.custom_minimum_size.y = 42

		if claimed:
			reward_button.text = "جایزه دریافت شده"
			reward_button.disabled = true
		elif completed:
			reward_button.text = "دریافت %d سکه" % int(data["reward"])
			reward_button.disabled = is_processing
			reward_button.pressed.connect(
				_claim_reward.bind(str(mission_id))
			)
		else:
			reward_button.text = "جایزه: %d سکه" % int(data["reward"])
			reward_button.disabled = true

		content.add_child(reward_button)


func _claim_reward(mission_id: String) -> void:
	if is_processing:
		return

	is_processing = true
	_refresh_missions()

	var success: bool = Missions.claim_reward(mission_id)

	if success:
		status_label.text = "جایزه با موفقیت دریافت شد!"
	else:
		status_label.text = "دریافت جایزه ناموفق بود؛ ذخیره‌سازی را بررسی کن."

	is_processing = false
	_refresh_missions()


func _close_screen() -> void:
	if is_processing:
		return

	queue_free()
