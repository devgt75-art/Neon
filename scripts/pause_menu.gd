
extends CanvasLayer
class_name PauseMenu

var is_open := false
var pause_button: Button
var menu_panel: PanelContainer


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _build_menu()


func _build_menu() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)

    pause_button = Button.new()
    pause_button.text = "Ⅱ"
    pause_button.position = Vector2(620, 35)
    pause_button.size = Vector2(65, 65)
    pause_button.add_theme_font_size_override("font_size", 28)
    pause_button.pressed.connect(toggle_pause)
    root.add_child(pause_button)

    menu_panel = PanelContainer.new()
    menu_panel.set_anchors_preset(Control.PRESET_CENTER)
    menu_panel.position = Vector2(-190, -250)
    menu_panel.size = Vector2(380, 500)
    menu_panel.visible = false
    menu_panel.add_theme_stylebox_override(
        "panel",
        _panel_style()
    )
    root.add_child(menu_panel)

    var layout := VBoxContainer.new()
    layout.alignment = BoxContainer.ALIGNMENT_CENTER
    layout.add_theme_constant_override("separation", 18)
    menu_panel.add_child(layout)

    var title := Label.new()
    title.text = "بازی متوقف شد"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    title.add_theme_color_override(
        "font_color",
        Color("#36E5F2")
    )
    layout.add_child(title)

    _add_button(layout, "ادامه بازی", _resume)
    _add_button(layout, "تنظیمات", _settings)
    _add_button(layout, "شروع مجدد", _restart)
    _add_button(layout, "خروج از مسابقه", _exit_game)


func _panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#10152B")
    style.border_color = Color("#20CFE8")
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
    button.custom_minimum_size = Vector2(290, 58)
    button.add_theme_font_size_override("font_size", 20)
    button.pressed.connect(callback)
    parent.add_child(button)


func toggle_pause() -> void:
    if is_open:
        _resume()
    else:
        _pause()


func _pause() -> void:
    is_open = true
    menu_panel.visible = true
    get_tree().paused = true


func _resume() -> void:
    is_open = false
    menu_panel.visible = false
    get_tree().paused = false


func _settings() -> void:
    print("تنظیمات بازی")


func _restart() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()


func _exit_game() -> void:
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/Main.tscn")
