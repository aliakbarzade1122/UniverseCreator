class_name EditorUI
extends CanvasLayer
## Compact gameplay-first desktop UI. All actions delegate to the game controller.

var game: Node
var root: Control
var object_list: ItemList
var inspector: VBoxContainer
var status_label: Label
var selected_label: Label
var sim_button: Button
var speed_spin: SpinBox
var planet_button: Button
var appearance_dialog: AcceptDialog
var appearance_fields: VBoxContainer
var theme_name_edit: LineEdit
var palette_data: Dictionary = {}
var tool_buttons: Dictionary = {}
var list_ids: Array = []
var settings_dialog: AcceptDialog
var bindings_container: VBoxContainer
var capture_action := ""
var capture_slot := -1
var settings_message: Label
var save_dialog: FileDialog
var load_dialog: FileDialog
var brush_size_slider: HSlider
var brush_strength_slider: HSlider

func setup(controller: Node) -> void:
    game = controller
    layer = 3
    _create_root()
    _build_top()
    _build_left()
    _build_right()
    _build_footer()
    _make_file_dialogs()
    _make_settings_dialog()
    _make_appearance_dialog()
    refresh_all()

func _create_root() -> void:
    root = Control.new()
    root.name = "EditorOverlay"
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _panel(parent: Node, color: Color) -> PanelContainer:
    var panel := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.border_color = Color("#32455b")
    style.set_border_width_all(1)
    style.set_corner_radius_all(12)
    style.content_margin_left = 12
    style.content_margin_top = 12
    style.content_margin_right = 12
    style.content_margin_bottom = 12
    panel.add_theme_stylebox_override("panel", style)
    parent.add_child(panel)
    return panel

func _label(text: String, size: int = 14, color: Color = Color("#dbe9f3")) -> Label:
    var result := Label.new()
    result.text = text
    result.add_theme_color_override("font_color", color)
    result.add_theme_font_size_override("font_size", size)
    return result

func _button(text: String, action: Callable) -> Button:
    var result := Button.new()
    result.text = text
    result.custom_minimum_size.y = 34.0
    result.pressed.connect(action)
    return result

func _section(parent: Node, text: String) -> void:
    parent.add_child(_label(text, 16, Color("#87e2dd")))

func _build_top() -> void:
    var panel := _panel(root, Color(0.055, 0.085, 0.135, 0.95))
    panel.anchor_left = 0.0
    panel.anchor_right = 1.0
    panel.offset_top = 0.0
    panel.offset_bottom = 96.0
    var rows := VBoxContainer.new()
    rows.add_theme_constant_override("separation", 3)
    panel.add_child(rows)
    var bar := HBoxContainer.new()
    bar.add_theme_constant_override("separation", 5)
    rows.add_child(bar)
    bar.add_child(_label("✦ UNIVERSE CREATOR", 14, Color("#8ce9e3")))
    _vertical_separator(bar)
    for kind in ["Planet", "Star", "Moon", "Asteroid", "Comet"]:
        var captured_kind: String = kind
        bar.add_child(_button("+ " + captured_kind, func() -> void: game.create_body(captured_kind)))
    _vertical_separator(bar)
    bar.add_child(_button("Undo", func() -> void: game.undo_edit()))
    bar.add_child(_button("Redo", func() -> void: game.redo_edit()))
    bar.add_child(_button("Save", func() -> void: open_save_dialog()))
    bar.add_child(_button("Load", func() -> void: open_load_dialog()))
    var controls := HBoxContainer.new()
    controls.add_theme_constant_override("separation", 9)
    rows.add_child(controls)
    sim_button = _button("▶ Play", func() -> void: game.toggle_simulation())
    controls.add_child(sim_button)
    controls.add_child(_button("Step 0.1s", func() -> void: game.step_simulation()))
    controls.add_child(_button("Reset", func() -> void: game.reset_simulation()))
    controls.add_child(_label("Time ×", 12))
    speed_spin = SpinBox.new()
    speed_spin.min_value = 0.05
    speed_spin.max_value = 20.0
    speed_spin.step = 0.05
    speed_spin.custom_minimum_size.x = 90
    speed_spin.value_changed.connect(func(v: float) -> void: game.set_simulation_speed(v))
    controls.add_child(speed_spin)
    _vertical_separator(controls)
    planet_button = _button("Enter Planet", func() -> void:
        if game.planet_edit_id > 0:
            game.exit_planet()
        else:
            game.enter_planet()
    )
    controls.add_child(planet_button)
    controls.add_child(_button("Appearance", func() -> void: open_appearance()))
    controls.add_child(_button("⚙ Keys", func() -> void: open_settings()))

func _vertical_separator(parent: Node) -> void:
    var separator := VSeparator.new()
    parent.add_child(separator)

func _build_left() -> void:
    var panel := _panel(root, Color(0.055, 0.085, 0.135, 0.90))
    panel.anchor_top = 0.0
    panel.anchor_bottom = 1.0
    panel.offset_left = 12
    panel.offset_right = 255
    panel.offset_top = 108
    panel.offset_bottom = -48
    var scroller := ScrollContainer.new()
    scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    panel.add_child(scroller)
    var column := VBoxContainer.new()
    column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    column.add_theme_constant_override("separation", 6)
    scroller.add_child(column)
    _section(column, "YOUR UNIVERSE")
    column.add_child(_label("An empty canvas. Start creating.", 11, Color("#9daec2")))
    object_list = ItemList.new()
    object_list.custom_minimum_size.y = 170
    object_list.item_selected.connect(_on_list_selection)
    column.add_child(object_list)
    _section(column, "DIRECT TOOLS")
    for mode in ["Select", "Rotate", "Scale", "Raise", "Lower", "Smooth", "Flatten"]:
        var captured_mode: String = mode
        var b := _button(mode, func() -> void: game.set_tool(captured_mode))
        tool_buttons[mode] = b
        b.custom_minimum_size.y = 29.0
        column.add_child(b)
    column.add_child(_label("Click & drag on a body to edit.", 11, Color("#a9b9cf")))
    _section(column, "SCULPT BRUSH")
    column.add_child(_label("Size"))
    brush_size_slider = HSlider.new()
    brush_size_slider.min_value = 0.05
    brush_size_slider.max_value = 0.75
    brush_size_slider.step = 0.01
    brush_size_slider.value = 0.25
    brush_size_slider.value_changed.connect(func(v: float) -> void: game.brush_size = v)
    column.add_child(brush_size_slider)
    column.add_child(_label("Strength"))
    brush_strength_slider = HSlider.new()
    brush_strength_slider.min_value = 0.002
    brush_strength_slider.max_value = 0.075
    brush_strength_slider.step = 0.001
    brush_strength_slider.value = 0.018
    brush_strength_slider.value_changed.connect(func(v: float) -> void: game.brush_strength = v)
    column.add_child(brush_strength_slider)
    column.add_child(_label("Right drag: orbit | Middle drag: pan", 11, Color("#93a7be")))
    column.add_child(_label("Wheel: zoom | F: focus", 11, Color("#93a7be")))

func _build_right() -> void:
    var panel := _panel(root, Color(0.055, 0.085, 0.135, 0.90))
    panel.anchor_left = 1.0
    panel.anchor_right = 1.0
    panel.anchor_bottom = 1.0
    panel.offset_left = -316
    panel.offset_right = -12
    panel.offset_top = 108
    panel.offset_bottom = -48
    var scroll := ScrollContainer.new()
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    panel.add_child(scroll)
    inspector = VBoxContainer.new()
    inspector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    inspector.add_theme_constant_override("separation", 9)
    scroll.add_child(inspector)

func _build_footer() -> void:
    var panel := _panel(root, Color(0.05, 0.075, 0.12, 0.95))
    panel.anchor_top = 1.0
    panel.anchor_bottom = 1.0
    panel.anchor_right = 1.0
    panel.offset_top = -42
    panel.offset_bottom = 0
    panel.offset_right = 0
    var line := HBoxContainer.new()
    panel.add_child(line)
    status_label = _label("Ready", 12, Color("#bdd2e2"))
    status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    line.add_child(status_label)
    selected_label = _label("PAUSED  •  0 objects", 12, Color("#90dad4"))
    line.add_child(selected_label)

func refresh_all() -> void:
    refresh_object_list()
    refresh_inspector()
    refresh_toolbar()

func refresh_toolbar() -> void:
    if sim_button == null:
        return
    sim_button.text = "⏸ Pause" if game.running else "▶ Play"
    if speed_spin != null:
        speed_spin.set_value_no_signal(game.simulation_speed)
    if planet_button != null:
        planet_button.text = "Exit Planet" if game.planet_edit_id > 0 else "Enter Planet"
    for mode in tool_buttons.keys():
        tool_buttons[mode].text = ("● " if game.tool_mode == mode else "○ ") + mode
    selected_label.text = "%s  •  %d bodies  •  %s" % ["PLAYING" if game.running else "PAUSED", game.bodies.size(), "PLANET" if game.planet_edit_id > 0 else "UNIVERSE"]

func refresh_object_list() -> void:
    object_list.clear()
    list_ids.clear()
    var selected_index := -1
    for body in game.bodies:
        var kind: String = body.data["type"]
        var symbol := "✦" if kind == "Star" else "◉"
        list_ids.append(body.data["id"])
        var parent: int = int(body.data["orbit"]["parent_id"])
        object_list.add_item("%s  %s%s" % [symbol, body.data["name"], " ↳ #%d" % parent if parent != 0 else ""])
        if body.data["id"] == game.selected_id:
            selected_index = list_ids.size() - 1
    if selected_index >= 0:
        object_list.select(selected_index)

func _on_list_selection(index: int) -> void:
    if index >= 0 and index < list_ids.size():
        game.select_body(list_ids[index])

func refresh_inspector() -> void:
    for control in inspector.get_children():
        inspector.remove_child(control)
        control.queue_free()
    _section(inspector, "OBJECT INSPECTOR")
    var body: CelestialBody = game.get_selected()
    if body == null:
        inspector.add_child(_label("Select a celestial body.", 12))
        if not palette_data.is_empty():
            _theme_recursive(inspector)
        return
    inspector.add_child(_label("%s  •  ID %d" % [body.data["type"], body.data["id"]], 13))
    var title := LineEdit.new()
    title.text = str(body.data["name"])
    title.placeholder_text = "Object name"
    title.text_submitted.connect(func(value: String) -> void: game.apply_property("name", value))
    title.focus_exited.connect(func() -> void:
        if title.text != str(body.data["name"]):
            game.apply_property("name", title.text)
    )
    inspector.add_child(title)
    _section(inspector, "TRANSFORM")
    if body.data["orbit"]["mode"] == "Kepler":
        inspector.add_child(_label("Position (derived from orbit): " + str(body.position), 11))
    else:
        _vector_field("Position", body.position, "position", -1000000000.0, 1000000000.0)
    _vector_field("Rotation °", body.rotation_degrees, "rotation", -360000.0, 360000.0)
    _spin("Radius (units)", body.scale.x, 0.15, 30.0, 0.05, func(v: float) -> void: game.apply_property("radius", v))
    _section(inspector, "PHYSICAL")
    _spin("Mass (fictional)", float(body.data["mass"]), 0.0, 100000.0, 0.5, func(v: float) -> void: game.apply_property("mass", v))
    _spin("Spin °/s", float(body.data["spin"]), -360.0, 360.0, 0.5, func(v: float) -> void: game.apply_property("spin", v))
    var fixed := CheckBox.new()
    fixed.text = "Fixed in free-body simulation"
    fixed.button_pressed = bool(body.data["fixed"])
    fixed.toggled.connect(func(v: bool) -> void: game.apply_property("fixed", v))
    inspector.add_child(fixed)
    if body.data["orbit"]["mode"] == "None" and not bool(body.data["fixed"]):
        var velocity_data: Array = body.data["velocity"]
        _vector_field("Free velocity (units/s)", Vector3(float(velocity_data[0]), float(velocity_data[1]), float(velocity_data[2])), "velocity", -1000.0, 1000.0)
    else:
        inspector.add_child(_label("Free velocity inactive (fixed or prescribed orbit).", 11))
    var density: float = float(body.data["mass"]) / (4.0 / 3.0 * PI * pow(body.scale.x, 3))
    inspector.add_child(_label("Derived density: %.3f mass/unit³" % density, 11))
    _section(inspector, "ORBIT / RELATIONSHIP")
    inspector.add_child(_label("Choose a parent to enable a prescribed orbit.", 11))
    var parents := OptionButton.new()
    parents.add_item("No parent (free body)", 0)
    var parent_id: int = int(body.data["orbit"]["parent_id"])
    for other in game.bodies:
        if other != body:
            parents.add_item("%s (#%d)" % [other.data["name"], other.data["id"]], int(other.data["id"]))
    for i in range(parents.item_count):
        if parents.get_item_id(i) == parent_id:
            parents.select(i)
            break
    parents.item_selected.connect(func(index: int) -> void: game.edit_orbit("parent_id", parents.get_item_id(index)))
    inspector.add_child(parents)
    var orbit: Dictionary = body.data["orbit"]
    if orbit["mode"] == "Kepler":
        _spin("Distance (a)", float(orbit["radius"]), 0.2, 1000000.0, 0.1, func(v: float) -> void: game.edit_orbit("radius", v))
        _spin("Eccentricity", float(orbit["eccentricity"]), 0.0, 0.9, 0.01, func(v: float) -> void: game.edit_orbit("eccentricity", v))
        _spin("Period (seconds)", float(orbit["period"]), 0.05, 100000000.0, 0.5, func(v: float) -> void: game.edit_orbit("period", v))
        _spin("Inclination °", float(orbit["inclination"]), -180.0, 180.0, 1.0, func(v: float) -> void: game.edit_orbit("inclination", v))
        _spin("Phase °", float(orbit["phase"]), -360000.0, 360000.0, 1.0, func(v: float) -> void: game.edit_orbit("phase", v))
        var direction := OptionButton.new()
        direction.add_item("Prograde (+)", 1)
        direction.add_item("Retrograde (-)", -1)
        direction.select(0 if int(orbit["direction"]) == 1 else 1)
        direction.item_selected.connect(func(index: int) -> void: game.edit_orbit("direction", direction.get_item_id(index)))
        inspector.add_child(direction)
    inspector.add_child(_label("Free-body gravity is opt-in; orbital motion is deterministic.", 11))
    _section(inspector, "APPEARANCE")
    var picker := ColorPickerButton.new()
    picker.text = "Surface / starlight color"
    picker.color = Color.from_string(str(body.data["color"]), Color.WHITE)
    picker.color_changed.connect(func(v: Color) -> void: game.apply_property("color", "#" + v.to_html(false)))
    inspector.add_child(picker)
    if body.data["type"] == "Star":
        _spin("Star light power", float(body.data["star_intensity"]), 0.0, 16.0, 0.1, func(v: float) -> void: game.apply_property("star_intensity", v))
    if body.data["type"] in ["Planet", "Moon"]:
        _section(inspector, "ATMOSPHERE")
        var atmosphere: Dictionary = body.data["atmosphere"]
        var enabled := CheckBox.new()
        enabled.text = "Show atmosphere shell"
        enabled.button_pressed = bool(atmosphere["enabled"])
        enabled.toggled.connect(func(v: bool) -> void: game.edit_atmosphere("enabled", v))
        inspector.add_child(enabled)
        _spin("Shell thickness", float(atmosphere["thickness"]), 0.01, 0.4, 0.01, func(v: float) -> void: game.edit_atmosphere("thickness", v))
        var atmosphere_color := ColorPickerButton.new()
        atmosphere_color.text = "Atmosphere color"
        atmosphere_color.color = Color(str(atmosphere["color"]))
        atmosphere_color.color_changed.connect(func(v: Color) -> void: game.edit_atmosphere("color", "#" + v.to_html(false)))
        inspector.add_child(atmosphere_color)
    if body.data["type"] != "Star":
        _section(inspector, "TERRAIN & GENERATION")
        inspector.add_child(_label("Raise / Lower / Smooth / Flatten work on mesh heights.", 11))
        var generator: Dictionary = body.data["generation"]
        _spin("Generator seed", float(generator["seed"]), 0.0, 2147483647.0, 1.0, func(v: float) -> void: game.edit_generation("seed", int(v)))
        _spin("Relief amplitude", float(generator["amplitude"]), 0.0, 0.45, 0.01, func(v: float) -> void: game.edit_generation("amplitude", v))
        inspector.add_child(_button("Generate (protect manual edits)", func() -> void: game.generate_selected(false)))
        inspector.add_child(_button("Replace terrain from seed (undoable)", func() -> void: game.generate_selected(true)))
        if body.data["type"] in ["Planet", "Moon"]:
            inspector.add_child(_button("Enter Planet / edit surface", func() -> void: game.enter_planet()))
    _section(inspector, "UNIVERSE PHYSICS")
    _spin("Free gravity ×", game.gravity_scale, 0.0, 25.0, 0.1, func(v: float) -> void: game.set_gravity(v))
    inspector.add_child(_label("0 = no free-body attraction. Stars are fixed by default.", 11))
    inspector.add_child(_button("Focus camera (F)", func() -> void: game.focus_selected()))
    inspector.add_child(_button("Delete object (detach orbiting children)", func() -> void: game.delete_selected()))
    if not palette_data.is_empty():
        _theme_recursive(inspector)

func _vector_field(title: String, vector: Vector3, key: String, minimum: float, maximum: float) -> void:
    inspector.add_child(_label(title, 12, Color("#b9ccdd")))
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 3)
    inspector.add_child(row)
    for axis in range(3):
        var box := SpinBox.new()
        box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        box.min_value = minimum
        box.max_value = maximum
        box.step = 0.05
        box.allow_greater = false
        box.allow_lesser = false
        box.value = vector[axis]
        box.custom_minimum_size.x = 70
        var capture_axis := axis
        box.value_changed.connect(func(value: float) -> void: game.apply_vector_component(key, capture_axis, value))
        row.add_child(box)

func _spin(title: String, value: float, minimum: float, maximum: float, step: float, action: Callable) -> void:
    var row := HBoxContainer.new()
    var label := _label(title, 12)
    label.custom_minimum_size.x = 110
    row.add_child(label)
    var box := SpinBox.new()
    box.min_value = minimum
    box.max_value = maximum
    box.step = step
    box.value = value
    box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    box.value_changed.connect(action)
    row.add_child(box)
    inspector.add_child(row)

func show_message(message: String) -> void:
    status_label.text = message

func _make_file_dialogs() -> void:
    save_dialog = FileDialog.new()
    save_dialog.title = "Save your universe"
    save_dialog.access = FileDialog.ACCESS_FILESYSTEM
    save_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
    save_dialog.add_filter("*.json", "Universe JSON")
    save_dialog.current_dir = ProjectSettings.globalize_path("user://")
    save_dialog.current_file = "my_universe.json"
    save_dialog.file_selected.connect(func(path: String) -> void: game.save_universe(path))
    add_child(save_dialog)
    load_dialog = FileDialog.new()
    load_dialog.title = "Open a universe"
    load_dialog.access = FileDialog.ACCESS_FILESYSTEM
    load_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    load_dialog.add_filter("*.json", "Universe JSON")
    load_dialog.current_dir = ProjectSettings.globalize_path("user://")
    load_dialog.file_selected.connect(func(path: String) -> void: game.load_universe(path))
    add_child(load_dialog)

func open_save_dialog() -> void:
    save_dialog.popup_centered_ratio(0.72)

func open_load_dialog() -> void:
    load_dialog.popup_centered_ratio(0.72)

func _make_settings_dialog() -> void:
    settings_dialog = AcceptDialog.new()
    settings_dialog.title = "Keybindings • click a binding, then press a key or mouse button"
    settings_dialog.min_size = Vector2i(670, 550)
    var column := VBoxContainer.new()
    settings_dialog.add_child(column)
    settings_message = _label("Choose an action to change. Esc cancels remapping.", 12)
    column.add_child(settings_message)
    var scroller := ScrollContainer.new()
    scroller.custom_minimum_size = Vector2(615, 435)
    scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    column.add_child(scroller)
    bindings_container = VBoxContainer.new()
    bindings_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroller.add_child(bindings_container)
    column.add_child(_button("Restore default bindings", func() -> void:
        game.bindings.reset_defaults()
        settings_message.text = "Default bindings restored."
        _refresh_bindings()
    ))
    settings_dialog.confirmed.connect(_cancel_capture)
    settings_dialog.close_requested.connect(_cancel_capture)
    add_child(settings_dialog)

func open_settings() -> void:
    _refresh_bindings()
    settings_message.text = "Press an action binding to replace it; Esc cancels."
    settings_dialog.popup_centered(Vector2i(700, 630))

func is_settings_open() -> bool:
    return (settings_dialog != null and settings_dialog.visible) or (appearance_dialog != null and appearance_dialog.visible)

func _refresh_bindings() -> void:
    for child in bindings_container.get_children():
        bindings_container.remove_child(child)
        child.queue_free()
    for action in InputBindings.ACTION_LABELS.keys():
        var row := HBoxContainer.new()
        bindings_container.add_child(row)
        var label := _label(InputBindings.ACTION_LABELS[action], 12)
        label.custom_minimum_size.x = 190
        row.add_child(label)
        for slot in range(2):
            var binding := ""
            var active_bindings: Array = game.bindings.bindings.get(action, [])
            if slot < active_bindings.size():
                binding = active_bindings[slot]
            var action_name: String = action
            var index := slot
            var b := _button(game.bindings.binding_name(binding), func() -> void: _begin_capture(action_name, index))
            b.custom_minimum_size.x = 145
            b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            row.add_child(b)
            row.add_child(_button("×", func() -> void:
                var error: String = game.bindings.set_binding(action_name, index, "")
                settings_message.text = "Binding removed." if error.is_empty() else error
                _refresh_bindings()
            ))

func _begin_capture(action: String, slot: int) -> void:
    capture_action = action
    capture_slot = slot
    settings_message.text = "Listening for %s. Press Esc to cancel." % InputBindings.ACTION_LABELS[action]

func consume_capture(event: InputEvent) -> bool:
    if capture_action.is_empty():
        return false
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        _cancel_capture()
        settings_message.text = "Rebinding canceled."
        return true
    var encoded: String = game.bindings.event_to_binding(event)
    if encoded.is_empty():
        return true
    var error: String = game.bindings.set_binding(capture_action, capture_slot, encoded)
    settings_message.text = "Binding updated." if error.is_empty() else error
    _cancel_capture()
    _refresh_bindings()
    return true

func _cancel_capture() -> void:
    capture_action = ""
    capture_slot = -1

func _make_appearance_dialog() -> void:
    appearance_dialog = AcceptDialog.new()
    appearance_dialog.title = "Appearance • palettes apply immediately and persist"
    appearance_dialog.min_size = Vector2i(480, 560)
    var scroller := ScrollContainer.new()
    scroller.custom_minimum_size = Vector2(450, 480)
    appearance_dialog.add_child(scroller)
    appearance_fields = VBoxContainer.new()
    appearance_fields.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroller.add_child(appearance_fields)
    add_child(appearance_dialog)

func open_appearance() -> void:
    _refresh_appearance()
    appearance_dialog.popup_centered(Vector2i(520, 600))

func _refresh_appearance() -> void:
    for child in appearance_fields.get_children():
        appearance_fields.remove_child(child)
        child.queue_free()
    _section(appearance_fields, "PROJECT / USER THEMES")
    var choice := OptionButton.new()
    var names: Array = game.appearance.themes.keys()
    names.sort()
    for title in names:
        choice.add_item(str(title))
        if title == game.appearance.active_name:
            choice.select(choice.item_count - 1)
    choice.item_selected.connect(func(index: int) -> void:
        game.set_theme(choice.get_item_text(index))
        _refresh_appearance()
    )
    appearance_fields.add_child(choice)
    _section(appearance_fields, "PREVIEW & EDIT COLORS")
    var palette: Dictionary = game.appearance.palette()
    for field in AppearanceSettings.DEFAULT_PALETTE.keys():
        var row := HBoxContainer.new()
        appearance_fields.add_child(row)
        var l := _label(str(field).capitalize(), 12)
        l.custom_minimum_size.x = 135
        row.add_child(l)
        var color_button := ColorPickerButton.new()
        color_button.color = Color(str(palette[field]))
        color_button.text = str(palette[field])
        color_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        var field_name: String = str(field)
        color_button.color_changed.connect(func(color: Color) -> void:
            game.edit_theme_color(field_name, "#" + color.to_html(false))
            color_button.text = "#" + color.to_html(false)
        )
        row.add_child(color_button)
    _section(appearance_fields, "SAVE CUSTOM THEME")
    theme_name_edit = LineEdit.new()
    theme_name_edit.placeholder_text = "New theme name"
    appearance_fields.add_child(theme_name_edit)
    appearance_fields.add_child(_button("Save current palette as theme", func() -> void:
        if game.save_theme_as(theme_name_edit.text):
            _refresh_appearance()
        else:
            game.ui.show_message("Theme needs a name of 1–64 characters.")
    ))

func apply_palette(palette: Dictionary) -> void:
    palette_data = palette.duplicate(true)
    if root == null:
        return
    _theme_recursive(root)

func _theme_recursive(node: Node) -> void:
    if node is PanelContainer:
        var panel: PanelContainer = node as PanelContainer
        var style := StyleBoxFlat.new()
        style.bg_color = Color(str(palette_data["panel"]))
        style.border_color = Color(str(palette_data["border"]))
        style.set_border_width_all(1)
        style.set_corner_radius_all(12)
        style.set_content_margin_all(12)
        panel.add_theme_stylebox_override("panel", style)
    elif node is Button:
        var button: Button = node as Button
        for state in ["normal", "hover", "pressed"]:
            var box := StyleBoxFlat.new()
            box.bg_color = Color(str(palette_data["selection"] if state == "pressed" else palette_data["button"]))
            box.set_corner_radius_all(5)
            box.set_content_margin_all(5)
            button.add_theme_stylebox_override(state, box)
        button.add_theme_color_override("font_color", Color(str(palette_data["text"])))
    elif node is Label:
        var label: Label = node as Label
        var ink: String = str(palette_data["text"])
        if label == selected_label or label == status_label:
            ink = str(palette_data["viewport_ui"])
        elif label.get_theme_font_size("font_size") >= 15:
            ink = str(palette_data["accent"])
        label.add_theme_color_override("font_color", Color(ink))
    elif node is ItemList:
        var list_control: ItemList = node as ItemList
        list_control.add_theme_color_override("font_color", Color(str(palette_data["text"])))
        list_control.add_theme_color_override("font_selected_color", Color(str(palette_data["selection"])))
    for child in node.get_children():
        _theme_recursive(child)
