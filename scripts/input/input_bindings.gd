class_name InputBindings
extends RefCounted
## Centralized action bindings saved to user://. No editor shortcut reads raw keycodes.

const FILE_PATH := "user://bindings.json"
const ACTION_LABELS := {
    "CreatePlanet": "Create planet", "CreateStar": "Create star",
    "CreateMoon": "Create moon", "CreateAsteroid": "Create asteroid",
    "CreateComet": "Create comet",
    "DeleteObject": "Delete selection", "Undo": "Undo", "Redo": "Redo",
    "FocusObject": "Focus on selection", "SelectTool": "Select / move",
    "RotateTool": "Rotate tool", "ScaleTool": "Scale tool",
    "RaiseTool": "Raise brush", "LowerTool": "Lower brush", "SmoothTool": "Smooth brush",
    "IncreaseBrush": "Larger brush", "DecreaseBrush": "Smaller brush",
    "ToggleSimulation": "Run / pause", "SaveUniverse": "Save as",
    "LoadUniverse": "Load", "OrbitCamera": "Orbit camera (hold)",
    "PanCamera": "Pan camera (hold)", "PrimaryAction": "Select / sculpt / drag",
    "ZoomIn": "Zoom in", "ZoomOut": "Zoom out"
}
var bindings: Dictionary = {}

func _init() -> void:
    reset_defaults(false)
    load_preferences()

func reset_defaults(save: bool = true) -> void:
    bindings = {
        "CreatePlanet": [_key(KEY_P)], "CreateStar": [_key(KEY_T)],
        "CreateMoon": [_key(KEY_M)], "CreateAsteroid": [_key(KEY_A)],
        "CreateComet": [_key(KEY_C)],
        "DeleteObject": [_key(KEY_DELETE)], "Undo": [_key(KEY_Z, 1)],
        "Redo": [_key(KEY_Y, 1), _key(KEY_Z, 3)],
        "FocusObject": [_key(KEY_F)], "SelectTool": [_key(KEY_Q)],
        "RotateTool": [_key(KEY_R)], "ScaleTool": [_key(KEY_S)],
        "RaiseTool": [_key(KEY_1)], "LowerTool": [_key(KEY_2)],
        "SmoothTool": [_key(KEY_3)], "IncreaseBrush": [_key(KEY_EQUAL)],
        "DecreaseBrush": [_key(KEY_MINUS)], "ToggleSimulation": [_key(KEY_SPACE)],
        "SaveUniverse": [_key(KEY_S, 1)], "LoadUniverse": [_key(KEY_O, 1)],
        "OrbitCamera": ["M:2"], "PanCamera": ["M:3"],
        "PrimaryAction": ["M:1"], "ZoomIn": ["M:4"], "ZoomOut": ["M:5"]
    }
    if save:
        save_preferences()

static func _key(keycode: int, modifiers: int = 0) -> String:
    return "K:%d:%d" % [keycode, modifiers]

func event_to_binding(event: InputEvent) -> String:
    if event is InputEventKey:
        if not event.pressed or event.echo:
            return ""
        var k: int = event.keycode
        if k == KEY_CTRL or k == KEY_SHIFT or k == KEY_ALT or k == KEY_META:
            return ""
        if k == 0:
            return ""
        var mods := (1 if event.ctrl_pressed else 0) + (2 if event.shift_pressed else 0) + (4 if event.alt_pressed else 0) + (8 if event.meta_pressed else 0)
        return _key(k, mods)
    if event is InputEventMouseButton and event.pressed:
        return "M:%d" % event.button_index
    return ""

func matches(event: InputEvent, action: String) -> bool:
    if not bindings.has(action):
        return false
    var encoded := event_to_binding(event)
    return not encoded.is_empty() and bindings[action].has(encoded)

func has_mouse_binding(event: InputEventMouseButton, action: String) -> bool:
    return matches(event, action)

func binding_name(encoded: String) -> String:
    if encoded.is_empty():
        return "Unbound"
    var components := encoded.split(":")
    if components.size() == 3 and components[0] == "K":
        var mods := int(components[2])
        var text := ""
        if mods & 1:
            text += "Ctrl+"
        if mods & 2:
            text += "Shift+"
        if mods & 4:
            text += "Alt+"
        if mods & 8:
            text += "Meta+"
        return text + OS.get_keycode_string(int(components[1]))
    if components.size() == 2 and components[0] == "M":
        var index := int(components[1])
        var names := {1:"Left mouse", 2:"Right mouse", 3:"Middle mouse", 4:"Wheel up", 5:"Wheel down"}
        return names.get(index, "Mouse %d" % index)
    return encoded

func set_binding(action: String, slot: int, encoded: String) -> String:
    if not ACTION_LABELS.has(action) or slot < 0 or slot > 1:
        return "Invalid action or slot."
    if not encoded.is_empty() and not _valid_encoded(encoded):
        return "Unsupported key or mouse binding."
    if not encoded.is_empty():
        for other in bindings.keys():
            for n in range(bindings[other].size()):
                if bindings[other][n] == encoded and (other != action or n != slot):
                    return "Conflict: %s already uses %s." % [ACTION_LABELS[other], binding_name(encoded)]
    var list: Array = bindings[action].duplicate()
    while list.size() <= slot:
        list.append("")
    list[slot] = encoded
    bindings[action] = list
    save_preferences()
    return ""

func save_preferences() -> void:
    var file := FileAccess.open(FILE_PATH, FileAccess.WRITE)
    if file != null:
        file.store_string(JSON.stringify({"version": 1, "bindings": bindings}, "  "))
        file.close()

func load_preferences() -> void:
    if not FileAccess.file_exists(FILE_PATH):
        return
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE_PATH))
    if not parsed is Dictionary or parsed.get("version") != 1:
        return
    var saved: Variant = parsed.get("bindings")
    if not saved is Dictionary:
        return
    var merged := bindings.duplicate(true)
    var occupied: Dictionary = {}
    for action in ACTION_LABELS.keys():
        var candidate: Variant = saved.get(action)
        if not candidate is Array or candidate.size() > 2:
            continue
        var clean: Array = []
        var valid := true
        for encoded in candidate:
            if not encoded is String or (not encoded.is_empty() and not _valid_encoded(encoded)):
                valid = false
                break
            if not encoded.is_empty() and occupied.has(encoded):
                valid = false
                break
            clean.append(encoded)
        if valid:
            merged[action] = clean
            for encoded in clean:
                if not encoded.is_empty():
                    occupied[encoded] = true
    # Validate the complete map, including untouched defaults: a partial or
    # corrupted preference file must never create duplicate live shortcuts.
    var all_used: Dictionary = {}
    for action in ACTION_LABELS.keys():
        for encoded in merged[action]:
            if not encoded.is_empty():
                if all_used.has(encoded):
                    return
                all_used[encoded] = action
    bindings = merged

func _valid_encoded(encoded: String) -> bool:
    var parts := encoded.split(":")
    if parts.size() == 3 and parts[0] == "K":
        return parts[1].is_valid_int() and parts[2].is_valid_int() and int(parts[1]) > 0 and int(parts[2]) >= 0 and int(parts[2]) <= 15
    if parts.size() == 2 and parts[0] == "M":
        return parts[1].is_valid_int() and int(parts[1]) >= 1 and int(parts[1]) <= 9
    return false
