
extends Control

var status_label: Label
var profile_label: Label

var shop_instance: UpgradeShop
var settings_instance: SettingsScreen
var mission_instance: MissionScreen
var achievement_instance: AchievementScreen
var hero_instance: HeroScreen
var difficulty_instance: DifficultyScreen
var statistics_instance: StatisticsScreen

var is_transitioning: bool = false


func _ready() -> void:
	_build_menu()
	_refresh_profile()


func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color(0.012, 0.008, 0.035, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var decoration := ColorRect.new()
	decoration.color = Color(0.04, 0.015, 0.12, 1.0)
	decoration.anchor_right = 1.0
	decoration.offset_bottom = 300
	decoration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.add_child(decoration)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 20
	scroll.offset_top = 20
	scroll.offset_right = -20
	scroll.offset_bottom = -20
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	add_child(scroll)

	var layout := VBoxContainer.new()
	layout.custom_minimum_size = Vector2(330, 0)
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 13)
	scroll.add_child(layout)

	var title := Label.new()
	title.text = "NEON SURVIVOR"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "آخرین بازمانده"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 23)
	layout.add_child(subtitle)

	profile_label = Label.new()
	profile_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(profile_label)

	_add_menu_button(layout, "شروع بازی", _start_game)
	_add_menu_button(layout, "آمار بازیکن", _open_statistics)
	_add_menu_button(layout, "فروشگاه ارتقا", _open_shop)
	_add_menu_button(layout, "قهرمان‌ها", _open_heroes)
	_add_menu_button(layout, "مأموریت‌ها", _open_missions)
	_add_menu_button(layout, "دستاوردها", _open_achievements)
	_add_menu_button(layout, "درجه سختی", _open_difficulty)
	_add_menu_button(layout, "تنظیمات", _open_settings)

	status_label = Label.new()
	status_label.text = "برای بقا آماده شو"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)

	var footer := Label.new()
	footer.text = "NEON SURVIVOR"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	layout.add_child(footer)


func _refresh_profile() -> void:
	if not is_instance_valid(profile_label):
		return

	profile_label.text = "سطح %d     |     سکه %d" % [
		maxi(1, int(Profile.level)),
		maxi(0, int(Profile.coins))
	]


func _add_menu_button(
	container: VBoxContainer,
	button_text: String,
	callback: Callable
) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 52)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(callback)
	container.add_child(button)


func _start_game() -> void:
	if is_transitioning:
		return

	is_transitioning = true
	status_label.text = "در حال آماده‌سازی میدان نبرد..."

	var error := get_tree().change_scene_to_file(
		"res://scenes/Arena.tscn"
	)

	if error != OK:
		is_transitioning = false
		status_label.text = "خطا در بازکردن صحنه بازی"


func _open_statistics() -> void:
	if is_transitioning or is_instance_valid(statistics_instance):
		return

	statistics_instance = StatisticsScreen.new()
	add_child(statistics_instance)
	statistics_instance.tree_exited.connect(_on_statistics_closed)


func _on_statistics_closed() -> void:
	statistics_instance = null
	_refresh_profile()


func _open_shop() -> void:
	if is_transitioning or is_instance_valid(shop_instance):
		return

	shop_instance = UpgradeShop.new()
	add_child(shop_instance)
	shop_instance.tree_exited.connect(_on_shop_closed)


func _on_shop_closed() -> void:
	shop_instance = null
	_refresh_profile()


func _open_settings() -> void:
	if is_transitioning or is_instance_valid(settings_instance):
		return

	settings_instance = SettingsScreen.new()
	add_child(settings_instance)
	settings_instance.tree_exited.connect(_on_settings_closed)
	settings_instance.open()


func _on_settings_closed() -> void:
	settings_instance = null
	_refresh_profile()


func _open_missions() -> void:
	if is_transitioning or is_instance_valid(mission_instance):
		return

	mission_instance = MissionScreen.new()
	add_child(mission_instance)
	mission_instance.tree_exited.connect(_on_missions_closed)


func _on_missions_closed() -> void:
	mission_instance = null
	_refresh_profile()


func _open_heroes() -> void:
	if is_transitioning or is_instance_valid(hero_instance):
		return

	hero_instance = HeroScreen.new()
	add_child(hero_instance)
	hero_instance.tree_exited.connect(_on_heroes_closed)


func _on_heroes_closed() -> void:
	hero_instance = null
	_refresh_profile()


func _open_achievements() -> void:
	if is_transitioning or is_instance_valid(achievement_instance):
		return

	achievement_instance = AchievementScreen.new()
	add_child(achievement_instance)
	achievement_instance.tree_exited.connect(_on_achievements_closed)


func _on_achievements_closed() -> void:
	achievement_instance = null
	_refresh_profile()


func _open_difficulty() -> void:
	if is_transitioning or is_instance_valid(difficulty_instance):
		return

	difficulty_instance = DifficultyScreen.new()
	add_child(difficulty_instance)
	difficulty_instance.tree_exited.connect(_on_difficulty_closed)


func _on_difficulty_closed() -> void:
	difficulty_instance = null
	_refresh_profile()
