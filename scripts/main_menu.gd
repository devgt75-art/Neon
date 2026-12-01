
extends Control

const BG_COLOR = Color("#080B18")
const PANEL_COLOR = Color("#111A30")
const CYAN = Color("#36E5F2")
const PURPLE = Color("#9065FF")
const WHITE = Color("#F3F6FF")
const MUTED = Color("#8C9AB5")

var status_label: Label
var dialog: AcceptDialog


func _ready() -> void:
    layout_direction = Control.LAYOUT_DIRECTION_RTL
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _build_menu()


func _build_menu() -> void:
    var background := ColorRect.new()
    background.color = BG_COLOR
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var panel := PanelContainer.new()
    panel.anchor_left = 0.5
    panel.anchor_top = 0.5
    panel.anchor_right = 0.5
    panel.anchor_bottom = 0.5
    panel.offset_left = -270
    panel.offset_top = -470
    panel.offset_right = 270
    panel.offset_bottom = 470

    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = PANEL_COLOR
    panel_style.set_corner_radius_all(28)
    panel_style.set_border_width_all(2)
    panel_style.border_color = Color("#263B60")
    panel_style.content_margin_left = 28
    panel_style.content_margin_right = 28
    panel_style.content_margin_top = 35
    panel_style.content_margin_bottom = 30
    panel.add_theme_stylebox_override("panel", panel_style)
    add_child(panel)

    var margin := MarginContainer.new()
    panel.add_child(margin)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 18)
    column.alignment = BoxContainer.ALIGNMENT_CENTER
    margin.add_child(column)

    var logo := Label.new()
    logo.text = "N E O N"
    logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    logo.add_theme_font_size_override("font_size", 23)
    logo.add_theme_color_override("font_color", CYAN)
    column.add_child(logo)

    var title := Label.new()
    title.text = "آخرین بازمانده"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 39)
    title.add_theme_color_override("font_color", WHITE)
    column.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "در تاریکی زنده بمان..."
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 17)
    subtitle.add_theme_color_override("font_color", MUTED)
    column.add_child(subtitle)

    var separator := HSeparator.new()
    column.add_child(separator)

    _add_button(column, "شروع بازی", _start_game, true)
    _add_button(column, "انتخاب قهرمان", _heroes)
    _add_button(column, "مأموریت‌ها", _missions)
    _add_button(column, "ارتقای قدرت", _upgrades)
    _add_button(column, "دستاوردها", _achievements)
    _add_button(column, "تنظیمات", _settings)

    status_label = Label.new()
    status_label.text = "آماده ورود به میدان نبرد"
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 14)
    status_label.add_theme_color_override("font_color", CYAN)
    column.add_child(status_label)

    var footer := Label.new()
    footer.text = "NEONSURVIVOR  •  نسخه فارسی"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size", 11)
    footer.add_theme_color_override("font_color", MUTED)
    column.add_child(footer)

    dialog = AcceptDialog.new()
    dialog.title = "آخرین بازمانده"
    add_child(dialog)


func _add_button(parent: VBoxContainer, caption: String, action: Callable, primary := false) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(0, 62)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.add_theme_font_size_override("font_size", 21)
    button.focus_mode = Control.FOCUS_NONE

    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#17344B") if primary else Color("#1A2540")
    normal.set_corner_radius_all(13)
    normal.set_border_width_all(1)
    normal.border_color = CYAN if primary else Color("#354568")

    var hover := normal.duplicate()
    hover.bg_color = Color("#20516B") if primary else Color("#293858")

    var pressed := normal.duplicate()
    pressed.bg_color = PURPLE

    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_stylebox_override("focus", normal)
    button.add_theme_color_override("font_color", WHITE)
    button.add_theme_color_override("font_hover_color", CYAN)

    button.pressed.connect(action)
    parent.add_child(button)


func _show_message(message: String) -> void:
    status_label.text = message
    dialog.dialog_text = message
    dialog.popup_centered()


func _start_game() -> void:
    _show_message("میدان نبرد در حال آماده‌سازی است.")


func _heroes() -> void:
    _show_message("بخش انتخاب قهرمان در حال توسعه است.")


func _missions() -> void:
    _show_message("بخش مأموریت‌ها در حال توسعه است.")


func _upgrades() -> void:
    _show_message("بخش ارتقای قدرت در حال توسعه است.")


func _achievements() -> void:
    _show_message("بخش دستاوردها در حال توسعه است.")


func _settings() -> void:
    _show_message("بخش تنظیمات در حال توسعه است.")
