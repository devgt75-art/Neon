
extends RefCounted
class_name GameLocalization

const LANGUAGE := "fa"

const TEXTS := {
    "game_title": "آخرین بازمانده",
    "start": "شروع بازی",
    "heroes": "انتخاب قهرمان",
    "missions": "مأموریت‌ها",
    "upgrades": "ارتقای قدرت",
    "achievements": "دستاوردها",
    "settings": "تنظیمات",
    "exit": "خروج از بازی",
    "back": "بازگشت",
    "continue": "ادامه",
    "pause": "توقف بازی",
    "resume": "ادامه بازی",
    "game_over": "پایان بازی",
    "victory": "پیروزی",
    "health": "سلامتی",
    "experience": "تجربه",
    "level": "سطح",
    "gold": "سکه",
    "damage": "قدرت آسیب",
    "speed": "سرعت",
    "confirm": "تأیید",
    "cancel": "انصراف",
    "sound": "موسیقی و صدا",
    "music": "موسیقی",
    "language": "زبان",
    "loading": "در حال بارگذاری..."
}


static func get_text(key: String) -> String:
    return str(TEXTS.get(key, key))


static func configure_rtl(control: Control) -> void:
    control.layout_direction = Control.LAYOUT_DIRECTION_RTL


static func set_persian_text(label: Label, key: String) -> void:
    label.text = get_text(key)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    configure_rtl(label)
