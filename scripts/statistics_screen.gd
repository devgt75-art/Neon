
extends CanvasLayer
class_name StatisticsScreen

const BACKGROUND_COLOR := Color(0.015, 0.01, 0.04, 0.96)
const PANEL_COLOR := Color(0.045, 0.035, 0.09, 1)
const NEON_COLOR := Color(0.0, 0.85, 1.0)

var statistics_container: VBoxContainer
var close_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 30
	_build_screen()


func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = BACKGROUND_COLOR
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(background)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.06
	panel.anchor_right = 0.94
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	panel.offset_left = 0
	panel.offset_right = 0
	panel.offset_top = 0
	panel.offset_bottom = 0
	add_child(panel)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL_COLOR
	panel_style.border_color = NEON_COLOR
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(20)

	panel.add_theme_stylebox_override("panel", panel_style)

	var main_column := VBoxContainer.new()
	main_column.add_theme_constant_override("separation", 14)
	panel.add_child(main_column)

	var title := Label.new()
	title.text = "آمار بازمانده"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", NEON_COLOR)
	main_column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "گزارش عملکرد و پیشرفت شما"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	main_column.add_child(subtitle)

	main_column.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_column.add_child(scroll)

	statistics_container = VBoxContainer.new()
	statistics_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	statistics_container.add_theme_constant_override("separation", 12)
	scroll.add_child(statistics_container)

	_refresh_statistics()

	close_button = Button.new()
	close_button.text = "بازگشت"
	close_button.custom_minimum_size = Vector2(0, 52)
	close_button.pressed.connect(_close_screen)
	main_column.add_child(close_button)


func _refresh_statistics() -> void:
	for child in statistics_container.get_children():
		statistics_container.remove_child(child)
		child.queue_free()

	var data: Dictionary = Profile.get_player_statistics()

	_add_stat("نام بازیکن", str(data.get("name", "بازمانده")))
	_add_stat("سطح بازیکن", str(maxi(1, int(data.get("level", 1)))))
	_add_stat("تجربه فعلی", str(maxi(0, int(data.get("experience", 0)))))
	_add_stat("موجودی سکه", str(maxi(0, int(data.get("coins", 0)))))

	_add_separator()

	_add_stat(
		"مجموع دشمنان کشته‌شده",
		str(maxi(0, int(data.get("total_kills", 0))))
	)
	_add_stat(
		"تعداد مسابقات",
		str(maxi(0, int(data.get("total_runs", 0))))
	)
	_add_stat(
		"بهترین موج",
		str(maxi(0, int(data.get("best_wave", 0))))
	)
	_add_stat(
		"مجموع موج‌های تکمیل‌شده",
		str(maxi(0, int(data.get("total_waves_completed", 0))))
	)

	_add_separator()

	_add_stat(
		"مجموع سکه‌های کسب‌شده",
		str(maxi(0, int(data.get("total_coins_earned", 0))))
	)

	_add_stat(
		"رکورد کشتار در یک مسابقه",
		str(maxi(0, int(data.get("best_run_kills", 0))))
	)

	var save_time := str(data.get("last_save_time", ""))

	if save_time.is_empty():
		save_time = "هنوز ذخیره‌ای ثبت نشده است"

	_add_separator()
	_add_stat("آخرین ذخیره اطلاعات", save_time)


func _add_stat(title_text: String, value_text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	statistics_container.add_child(row)

	var title_label := Label.new()
	title_label.text = title_text
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 15)
	row.add_child(title_label)

	var value_label := Label.new()
	value_label.text = value_text
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	value_label.add_theme_font_size_override("font_size", 15)
	value_label.add_theme_color_override("font_color", NEON_COLOR)
	row.add_child(value_label)


func _add_separator() -> void:
	statistics_container.add_child(HSeparator.new())


func _close_screen() -> void:
	if is_instance_valid(close_button):
		close_button.disabled = true

	queue_free()
