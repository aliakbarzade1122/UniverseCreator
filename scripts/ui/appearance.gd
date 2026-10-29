class_name AppearanceSettings
extends RefCounted
## Persisted project theme palettes and per-user collection.

const FILE_PATH := "user://appearance.json"
const DEFAULT_PALETTE := {
    "background": "#080e1d", "panel": "#0e1623", "text": "#dbe9f3",
    "accent": "#87e2dd", "button": "#20334a", "selection": "#39bfb7",
    "border": "#32455b", "viewport_ui": "#bdd2e2"}
var themes: Dictionary = {}
var active_name := "Deep Space"

func _init() -> void:
    themes = {"Deep Space": DEFAULT_PALETTE.duplicate(true), "Amber": {
        "background": "#16120d", "panel": "#241c14", "text": "#f4e6d0",
        "accent": "#f6bc70", "button": "#493322", "selection": "#e9a34e",
        "border": "#755337", "viewport_ui": "#dbcab6"}}
    load_preferences()

func palette() -> Dictionary:
    return themes.get(active_name, DEFAULT_PALETTE).duplicate(true)

func use_theme(theme_name: String) -> bool:
    if not themes.has(theme_name):
        return false
    active_name = theme_name
    save_preferences()
    return true

func edit_color(field: String, html_color: String) -> bool:
    if not DEFAULT_PALETTE.has(field) or not valid_color(html_color):
        return false
    var selected: Dictionary = palette()
    selected[field] = html_color
    themes[active_name] = selected
    save_preferences()
    return true

func save_as(theme_name: String) -> bool:
    theme_name = theme_name.strip_edges()
    if theme_name.is_empty() or theme_name.length() > 64:
        return false
    themes[theme_name] = palette()
    active_name = theme_name
    save_preferences()
    return true

func import_palette(theme_name: String, colors: Dictionary) -> bool:
    if theme_name.length() > 64 or theme_name.is_empty() or not valid_palette(colors):
        return false
    themes[theme_name] = colors.duplicate(true)
    active_name = theme_name
    save_preferences()
    return true

static func valid_color(value: Variant) -> bool:
    return value is String and value.begins_with("#") and value.length() == 7 and value.substr(1).is_valid_hex_number(false)

static func valid_palette(value: Variant) -> bool:
    if not value is Dictionary:
        return false
    for key in DEFAULT_PALETTE.keys():
        if not valid_color(value.get(key)):
            return false
    return true

func save_preferences() -> void:
    var f := FileAccess.open(FILE_PATH, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify({"version": 1, "active": active_name, "themes": themes}, "  "))
        f.close()

func load_preferences() -> void:
    if not FileAccess.file_exists(FILE_PATH):
        return
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE_PATH))
    if not parsed is Dictionary or parsed.get("version") != 1:
        return
    var entries: Variant = parsed.get("themes", {})
    if entries is Dictionary:
        for theme_name in entries.keys():
            if theme_name is String and not theme_name.is_empty() and theme_name.length() <= 64 and valid_palette(entries[theme_name]):
                themes[theme_name] = entries[theme_name].duplicate(true)
    var requested: Variant = parsed.get("active", "Deep Space")
    if requested is String and themes.has(requested):
        active_name = requested
