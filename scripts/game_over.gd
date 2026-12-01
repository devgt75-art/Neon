
extends CanvasLayer
class_name GameOver

var panel: PanelContainer
var title_label: Label
var result_label: Label

var is_visible := false


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _build_interface()
    hide_screen()


func _build_interface() -> void:
    var background := ColorRect.new()
    background.color = Color(0.01, 0.015, 0.04, 0.88)
    background.set_anchors_and_offsets_preset(
        Control.PRESET_FULL_RECT
    )
    add_child(background)

    panel = PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-190, -240)
    panel.size = Vector2(380, 480)
    panel.add_theme_stylebox_override(
        "panel",
        _create_style()
    )
    background.add_child(panel)

    var layout := VBoxContainer.new()
    layout.alignment = BoxContainer.ALIGNMENT_CENTER
    layout.add_theme_constant_override("separation", 20)
    panel.add_child(layout)

    title_label = Label.new()
    title_label.text = "پایان بازی"
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_label.add_theme_font_size_override("font_size", 34)
    title_label.add_theme_color_override(
        "font_color",
        Color("#FF426D")
    )
    layout.add_child(title_label)

    result_label = Label.new()
    result_label.text = "شما شکست خوردید"
    result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    result_label.add_theme_font_size_override("font_size", 19)
    result_label.add_theme_color_override(
        "font_color",
        Color.WHITE
    )
    layout.add_child(result_label)

    _add_button(layout, "تلاش دوباره", _restart)
    _add_button(layout, "بازگشت به منوی اصلی", _main_menu)


func _create_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#10152B")
    style.border_color = Color("#FF426D")
    style.set_border_width_all(3)
    style.set_corner_radius_all(20)
    style.content_margin_left = 25
    style.content_margin_right = 25
    style.content_margin_top = 30
    style.content_margin_bottom = 30
    return style


func _add_button(
    parent: VBoxContainer,
    caption: String,
    callback: Callable
) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(290, 60)
    button.add_theme_font_size_override("font_size", 19)
    button.pressed.connect(callback)
    parent.add_child(button)


func show_screen() -> void:
    is_visible = true
    visible = true
    get_tree().paused = true


func hide_screen() -> void:
    is_visible = false
    visible = false


func _restart() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()


func _main_menu() -> void:
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/Main.tscn")
