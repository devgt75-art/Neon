
extends CanvasLayer
class_name GameHUD

var health_label: Label
var coins_label: Label
var level_label: Label
var wave_label: Label
var enemies_label: Label
var health_bar: ProgressBar
var experience_bar: ProgressBar

var player: Player
var progression: ProgressionManager


func _ready() -> void:
    _build_interface()


func setup(
    player_node: Player,
    progression_node: ProgressionManager
) -> void:
    player = player_node
    progression = progression_node


func _build_interface() -> void:
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
    panel.offset_bottom = 165
    panel.add_theme_stylebox_override(
        "panel",
        _make_panel_style()
    )
    add_child(panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 8)
    panel.add_child(layout)

    var top := HBoxContainer.new()
    layout.add_child(top)

    level_label = _make_label("سطح ۱", 20)
    wave_label = _make_label("موج ۰", 20)

    top.add_child(level_label)
    top.add_spacer(false)
    top.add_child(wave_label)

    health_label = _make_label("سلامتی: ۱۰۰ / ۱۰۰", 16)
    layout.add_child(health_label)

    health_bar = ProgressBar.new()
    health_bar.max_value = 100
    health_bar.value = 100
    health_bar.show_percentage = false
    health_bar.custom_minimum_size.y = 14
    layout.add_child(health_bar)

    experience_bar = ProgressBar.new()
    experience_bar.max_value = 100
    experience_bar.value = 0
    experience_bar.show_percentage = false
    experience_bar.custom_minimum_size.y = 10
    layout.add_child(experience_bar)

    var bottom := HBoxContainer.new()
    layout.add_child(bottom)

    coins_label = _make_label("سکه: ۰", 16)
    enemies_label = _make_label("دشمنان: ۰", 16)

    bottom.add_child(coins_label)
    bottom.add_spacer(false)
    bottom.add_child(enemies_label)


func _make_label(
    content: String,
    font_size: int
) -> Label:
    var label := Label.new()
    label.text = content
    label.add_theme_font_size_override(
        "font_size",
        font_size
    )
    label.add_theme_color_override(
        "font_color",
        Color("#EAFBFF")
    )
    label.layout_direction = Control.LAYOUT_DIRECTION_RTL
    return label


func _make_panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.035, 0.09, 0.92)
    style.border_color = Color("#20CFE8")
    style.set_border_width_all(2)
    style.set_corner_radius_all(12)
    style.content_margin_left = 18
    style.content_margin_right = 18
    style.content_margin_top = 12
    style.content_margin_bottom = 12
    return style


func update_display() -> void:
    if is_instance_valid(player):
        health_label.text = "سلامتی: %d / %d" % [
            roundi(player.current_health),
            roundi(player.max_health)
        ]

        health_bar.max_value = player.max_health
        health_bar.value = player.current_health

    if is_instance_valid(progression):
        level_label.text = "سطح %d" % progression.get_level()

        experience_bar.max_value = progression.required_experience
        experience_bar.value = progression.current_experience

    coins_label.text = "سکه: %d" % PlayerProfile.coins

    var enemies := get_tree().get_nodes_in_group("enemies")
    enemies_label.text = "دشمنان: %d" % enemies.size()


func set_wave(value: int) -> void:
    wave_label.text = "موج %d" % value


func _process(_delta: float) -> void:
    update_display()
