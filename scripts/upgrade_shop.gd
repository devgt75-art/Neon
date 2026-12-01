
extends CanvasLayer
class_name UpgradeShop

var coin_label: Label
var status_label: Label
var upgrade_container: VBoxContainer
var is_processing: bool = false


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	_refresh_shop()


func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.008, 0.005, 0.025, 0.96)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	title.text = "فروشگاه ارتقا"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 29)
	layout.add_child(title)

	coin_label = Label.new()
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin_label.add_theme_font_size_override("font_size", 21)
	layout.add_child(coin_label)

	var subtitle := Label.new()
	subtitle.text = "قهرمانت را قدرتمندتر کن"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	upgrade_container = VBoxContainer.new()
	upgrade_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upgrade_container.add_theme_constant_override("separation", 12)
	scroll.add_child(upgrade_container)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	var close_button := Button.new()
	close_button.text = "بازگشت"
	close_button.custom_minimum_size.y = 52
	close_button.pressed.connect(_close_shop)
	layout.add_child(close_button)


func _refresh_shop() -> void:
	coin_label.text = "سکه‌های شما: %d" % Profile.coins

	for child in upgrade_container.get_children():
		upgrade_container.remove_child(child)
		child.queue_free()

	var upgrades: Dictionary = Upgrades.get_all_upgrades()

	for upgrade_id in upgrades.keys():
		var data: Dictionary = upgrades[upgrade_id]
		var level: int = Upgrades.get_upgrade_level(upgrade_id)
		var cost: int = Upgrades.get_upgrade_cost(upgrade_id)
		var max_level: int = int(data["max_level"])

		var card := PanelContainer.new()
		card.custom_minimum_size.y = 125
		upgrade_container.add_child(card)

		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 7)
		card.add_child(content)

		var name_label := Label.new()
		name_label.text = "%s  |  سطح %d از %d" % [
			str(data["name"]),
			level,
			max_level
		]
		name_label.add_theme_font_size_override("font_size", 18)
		content.add_child(name_label)

		var description := Label.new()
		description.text = str(data["description"])
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(description)

		var buy_button := Button.new()
		buy_button.custom_minimum_size.y = 42

		if level >= max_level:
			buy_button.text = "حداکثر سطح"
			buy_button.disabled = true
		elif cost < 0:
			buy_button.text = "غیرقابل خرید"
			buy_button.disabled = true
		else:
			buy_button.text = "ارتقا - %d سکه" % cost
			buy_button.disabled = is_processing
			buy_button.pressed.connect(
				_buy_upgrade.bind(str(upgrade_id))
			)

		content.add_child(buy_button)


func _buy_upgrade(upgrade_id: String) -> void:
	if is_processing:
		return

	is_processing = true
	_refresh_shop()

	var success: bool = Upgrades.purchase_upgrade(upgrade_id)

	if success:
		status_label.text = "ارتقا با موفقیت خریداری شد!"
	else:
		status_label.text = "خرید انجام نشد؛ سکه یا ذخیره‌سازی را بررسی کن."

	is_processing = false
	_refresh_shop()


func _close_shop() -> void:
	if is_processing:
		return

	queue_free()
