
extends CanvasLayer
class_name HeroScreen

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
	title.text = "انتخاب قهرمان"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	layout.add_child(title)

	coins_label = Label.new()
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coins_label.add_theme_font_size_override("font_size", 20)
	layout.add_child(coins_label)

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
	content.add_theme_constant_override("separation", 14)
	scroll.add_child(content)

	close_button = Button.new()
	close_button.text = "بازگشت"
	close_button.custom_minimum_size = Vector2(0, 52)
	close_button.pressed.connect(_close_screen)
	layout.add_child(close_button)

	_refresh_heroes()


func _refresh_heroes() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()

	coins_label.text = "سکه‌های شما: %d" % Profile.coins

	var heroes: Dictionary = Heroes.get_all_heroes()

	for hero_id in heroes.keys():
		var data: Dictionary = heroes[hero_id]

		if not data is Dictionary:
			continue

		if not data.has_all([
			"name",
			"description",
			"health",
			"damage",
			"speed",
			"price"
		]):
			continue

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 180)
		content.add_child(card)

		var card_layout := VBoxContainer.new()
		card_layout.add_theme_constant_override("separation", 7)
		card.add_child(card_layout)

		var hero_name := Label.new()
		hero_name.text = str(data["name"])
		hero_name.add_theme_font_size_override("font_size", 23)
		card_layout.add_child(hero_name)

		var description := Label.new()
		description.text = str(data["description"])
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_layout.add_child(description)

		var stats := Label.new()
		stats.text = "سلامتی: %d  |  آسیب: %.2f  |  سرعت: %.2f" % [
			int(data["health"]),
			float(data["damage"]),
			float(data["speed"])
		]
		stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_layout.add_child(stats)

		var action_button := Button.new()
		action_button.custom_minimum_size = Vector2(0, 44)

		if Heroes.is_unlocked(hero_id):
			if Heroes.selected_hero == hero_id:
				action_button.text = "قهرمان انتخاب‌شده"
				action_button.disabled = true
			else:
				action_button.text = "انتخاب قهرمان"
				action_button.disabled = is_processing
				action_button.pressed.connect(
					_select_hero.bind(str(hero_id))
				)
		else:
			var price := maxi(0, int(data["price"]))
			action_button.text = "خرید با %d سکه" % price
			action_button.disabled = is_processing
			action_button.pressed.connect(
				_unlock_hero.bind(str(hero_id))
			)

		card_layout.add_child(action_button)

	close_button.disabled = is_processing


func _select_hero(hero_id: String) -> void:
	if is_processing:
		return

	is_processing = true
	_refresh_heroes()

	var success: bool = Heroes.select_hero(hero_id)

	if success:
		status_label.text = "قهرمان با موفقیت انتخاب شد"
	else:
		status_label.text = "انتخاب قهرمان ناموفق بود"

	is_processing = false
	_refresh_heroes()


func _unlock_hero(hero_id: String) -> void:
	if is_processing:
		return

	is_processing = true
	_refresh_heroes()

	var success: bool = Heroes.unlock_hero(hero_id)

	if success:
		status_label.text = "قهرمان جدید آزاد شد"
	else:
		status_label.text = "خرید ناموفق بود؛ سکه یا ذخیره‌سازی را بررسی کن"

	is_processing = false
	_refresh_heroes()


func _close_screen() -> void:
	if is_processing:
		return

	queue_free()
