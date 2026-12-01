
extends Control

var status_label: Label
var shop_instance: UpgradeShop
var settings_instance: SettingsMenu
var mission_instance: MissionScreen
var achievement_instance: AchievementScreen
var hero_instance: HeroScreen
var difficulty_instance: DifficultyScreen
var statistics_instance: StatisticsScreen


func _ready() -> void:
	_build_menu()


func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color(0.012, 0.008, 0.035, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var decoration := ColorRect.new()
	decoration.color = Color(0.04, 0.015, 0.12, 1.0)
	decoration.anchor_right = 1.0
	decoration.offset_bottom = 300
	background.add_child(decoration)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.add_child(center)

	var layout := VBoxContainer.new()
	layout.custom_minimum_size = Vector2(330, 0)
	layout.add_theme_constant_override("separation", 13)
	center.add_child(layout)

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

	var profile_label := Label.new()
	profile_label.text = "سطح %d     |     سکه %d" % [
		Profile.level,
		Profile.coins
	]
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


func _add_menu_button(
	container: VBoxContainer,
	button_text: String,
	callback: Callable
) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 52)
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(callback)
	container.add_child(button)


func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/Arena.tscn")


func _open_statistics() -> void:
	if is_instance_valid(statistics_instance):
		return

	statistics_instance = StatisticsScreen.new()
	get_tree().root.add_child(statistics_instance)
	statistics_instance.tree_exited.connect(_on_statistics_closed)


func _on_statistics_closed() -> void:
	statistics_instance = null


func _open_shop() -> void:
	if is_instance_valid(shop_instance):
		return

	shop_instance = UpgradeShop.new()
	get_tree().root.add_child(shop_instance)
	shop_instance.tree_exited.connect(_on_shop_closed)


func _on_shop_closed() -> void:
	shop_instance = null


func _open_settings() -> void:
	if is_instance_valid(settings_instance):
		return

	settings_instance = SettingsMenu.new()
	get_tree().root.add_child(settings_instance)
	settings_instance.tree_exited.connect(_on_settings_closed)


func _on_settings_closed() -> void:
	settings_instance = null


func _open_missions() -> void:
	if is_instance_valid(mission_instance):
		return

	mission_instance = MissionScreen.new()
	get_tree().root.add_child(mission_instance)
	mission_instance.tree_exited.connect(_on_missions_closed)


func _on_missions_closed() -> void:
	mission_instance = null


func _open_heroes() -> void:
	if is_instance_valid(hero_instance):
		return

	hero_instance = HeroScreen.new()
	get_tree().root.add_child(hero_instance)
	hero_instance.tree_exited.connect(_on_heroes_closed)


func _on_heroes_closed() -> void:
	hero_instance = null


func _open_achievements() -> void:
	if is_instance_valid(achievement_instance):
		return

	achievement_instance = AchievementScreen.new()
	get_tree().root.add_child(achievement_instance)
	achievement_instance.tree_exited.connect(_on_achievements_closed)


func _on_achievements_closed() -> void:
	achievement_instance = null


func _open_difficulty() -> void:
	if is_instance_valid(difficulty_instance):
		return

	difficulty_instance = DifficultyScreen.new()
	get_tree().root.add_child(difficulty_instance)
	difficulty_instance.tree_exited.connect(_on_difficulty_closed)


func _on_difficulty_closed() -> void:
	difficulty_instance = null
