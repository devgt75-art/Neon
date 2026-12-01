
extends CanvasLayer
class_name AchievementScreen

var content: VBoxContainer
var coins_label: Label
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
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)

	var title := Label.new()
	title.text = "دستاوردها"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	layout.add_child(title)

	coins_label = Label.new()
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coins_label.add_theme_font_size_override("font_size", 19)
	layout.add_child(coins_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	close_button = Button.new()
	close_button.text = "بازگشت"
	close_button.custom_minimum_size = Vector2(0, 52)
	close_button.pressed.connect(_close_screen)
	layout.add_child(close_button)

	_refresh_achievements()


func _refresh_achievements() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()

	coins_label.text = "سکه‌های شما: %d" % Profile.coins

	var achievements: Dictionary = Achievements.get_all_achievements()

	for achievement_id in achievements.keys():
		var data: Dictionary = achievements[achievement_id]

		if not data.has_all([
			"title",
			"description",
			"target",
			"reward"
		]):
			continue

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 125)
		content.add_child(card)

		var card_layout := VBoxContainer.new()
		card_layout.add_theme_constant_override("separation", 6)
		card.add_child(card_layout)

		var achievement_title := Label.new()
		achievement_title.text = str(data["title"])
		achievement_title.add_theme_font_size_override("font_size", 19)
		card_layout.add_child(achievement_title)

		var description := Label.new()
		description.text = str(data["description"])
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_layout.add_child(description)

		var target: int = maxi(1, int(data["target"]))
		var progress: int = Achievements.get_progress(achievement_id)
		var unlocked: bool = Achievements.is_unlocked(achievement_id)
		var claimed: bool = Achievements.is_claimed(achievement_id)

		var progress_label := Label.new()
		progress_label.text = "پیشرفت: %d / %d" % [
			clampi(progress, 0, target),
			target
		]
		card_layout.add_child(progress_label)

		var progress_bar := ProgressBar.new()
		progress_bar.max_value = target
		progress_bar.value = clampf(float(progress), 0.0, float(target))
		progress_bar.show_percentage = false
		progress_bar.custom_minimum_size = Vector2(0, 12)
		card_layout.add_child(progress_bar)

		var reward_label := Label.new()
		reward_label.text = "جایزه: %d سکه" % maxi(0, int(data["reward"]))
		card_layout.add_child(reward_label)

		var reward_button := Button.new()
		reward_button.custom_minimum_size = Vector2(0, 42)

		if claimed:
			reward_button.text = "جایزه دریافت شده"
			reward_button.disabled = true
		elif unlocked:
			reward_button.text = "دریافت جایزه"
			reward_button.disabled = is_processing
			reward_button.pressed.connect(
				_claim_reward.bind(str(achievement_id))
			)
		else:
			reward_button.text = "هنوز باز نشده"
			reward_button.disabled = true

		card_layout.add_child(reward_button)

	close_button.disabled = is_processing


func _claim_reward(achievement_id: String) -> void:
	if is_processing:
		return

	is_processing = true
	_refresh_achievements()

	var success: bool = Achievements.claim_reward(achievement_id)

	if success:
		status_label.text = "جایزه با موفقیت دریافت شد!"
	else:
		status_label.text = "دریافت جایزه ناموفق بود؛ ذخیره‌سازی را بررسی کن."

	is_processing = false
	_refresh_achievements()


func _close_screen() -> void:
	if is_processing:
		return

	queue_free()
