
extends RefCounted
class_name GameTheme

const BACKGROUND := Color("#080B18")
const SURFACE := Color("#111A30")
const SURFACE_LIGHT := Color("#1A2540")

const PRIMARY := Color("#36E5F2")
const SECONDARY := Color("#9065FF")
const TEXT := Color("#F3F6FF")
const TEXT_MUTED := Color("#8C9AB5")

const SUCCESS := Color("#42D995")
const WARNING := Color("#FFB84D")
const DANGER := Color("#FF5577")

const CORNER_RADIUS := 14
const BUTTON_HEIGHT := 62

static func create_panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = SURFACE
    style.set_corner_radius_all(CORNER_RADIUS)
    style.set_border_width_all(1)
    style.border_color = Color("#263B60")
    style.content_margin_left = 18
    style.content_margin_right = 18
    style.content_margin_top = 18
    style.content_margin_bottom = 18
    return style

static func create_button_style(
    color: Color = SURFACE_LIGHT,
    border: Color = PRIMARY
) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(CORNER_RADIUS)
    style.set_border_width_all(1)
    style.border_color = border
    return style
