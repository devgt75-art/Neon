
extends CanvasLayer
class_name GameHUD

var player: Node
var progression: Node
var wave_manager: Node

var health_label: Label
var level_label: Label
var wave_label: Label
var coins_label: Label
var enemies_label: Label

var health_bar: ProgressBar
var experience_bar: ProgressBar

var panel: PanelContainer
var update_timer: float = 0.0


func _ready() -> void:
	layer = 5
	_build_interface()


func setup(
	player_node: Node,
	progression_node: Node,
	wave_manager_node: Node = null
) -> void:
	player = player_node
	progression = progression_node
	wave_manager = wave_manager_node

	update_display()


func _build_interface() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	panel = PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(330, 0)
	root.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "آخرین بازمانده"
	title.add_theme_font_size_override("font_size", 23)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)

	health_label = _make_label("سلامتی: 100 / 100")
	layout.add_child(health_label)

	health_bar = ProgressBar.new()
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.show_percentage = false
	health_bar.custom_minimum_size.y = 13
	layout.add_child(health_bar)

	level_label = _make_label("سطح: 1")
	layout.add_child(level_label)

	experience_bar = ProgressBar.new()
	experience_bar.max_value = 100
	experience_bar.value = 0
	experience_bar.show_percentage = false
	experience_bar.custom_minimum_size.y = 10
	layout.add_child(experience_bar)

	wave_label = _make_label("موج: 0")
	layout.add_child(wave_label)

	enemies_label = _make_label("دشمنان باقی‌مانده: 0")
	layout.add_child(enemies_label)

	coins_label = _make_label("سکه: 0")
	layout.add_child(coins_label)


func _make_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 17)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return label


func set_wave(value: int) -> void:
	if is_instance_valid(wave_label):
		wave_label.text = "موج: %d" % maxi(0, value)


func update_display() -> void:
	if not is_instance_valid(player):
		return

	if not is_instance_valid(health_label):
		return

	var current_health := float(
		player.get("current_health")
	)

	var maximum_health := maxf(
		float(player.get("max_health")),
		1.0
	)

	current_health = clampf(
		current_health,
		0.0,
		maximum_health
	)

	health_label.text = "سلامتی: %d / %d" % [
		int(current_health),
		int(maximum_health)
	]

	health_bar.max_value = maximum_health
	health_bar.value = current_health

	if is_instance_valid(progression):
		var current_level := int(progression.get_level())

		var current_xp := float(
			progression.get_current_experience()
		)

		var required_xp := maxf(
			float(progression.get_required_experience_value()),
			1.0
		)

		level_label.text = "سطح: %d" % current_level

		experience_bar.max_value = required_xp
		experience_bar.value = clampf(
			current_xp,
			0.0,
			required_xp
		)

	if is_instance_valid(wave_manager):
		wave_label.text = "موج: %d" % wave_manager.get_wave_number()

		enemies_label.text = "دشمنان باقی‌مانده: %d" % (
			wave_manager.get_remaining_enemies()
		)

	coins_label.text = "سکه: %d" % Profile.coins


func _process(delta: float) -> void:
	update_timer += delta

	if update_timer >= 0.2:
		update_timer = 0.0
		update_display()
