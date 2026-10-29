class_name UniverseGame
extends Node3D
## One orchestration point; data, terrain, camera, physics, UI, and inputs are separate modules.

const Body = preload("res://scripts/objects/celestial_body.gd")
const Store = preload("res://scripts/universe/universe_store.gd")
const History = preload("res://scripts/editor/edit_history.gd")
const Bindings = preload("res://scripts/input/input_bindings.gd")
const CameraRig = preload("res://scripts/editor/orbit_camera.gd")
const Solver = preload("res://scripts/simulation/gravity_solver.gd")
const Orbits = preload("res://scripts/simulation/orbit_solver.gd")
const Appearance = preload("res://scripts/ui/appearance.gd")
const UserInterface = preload("res://scripts/ui/editor_ui.gd")

var bodies: Array = []
var selected_id := -1
var next_id := 1
var gravity_scale := 0.0
var simulation_speed := 1.0
var simulation_origin: Dictionary = {}
var appearance: AppearanceSettings
var planet_edit_id := -1
var pre_planet_focus := Vector3.ZERO
var pre_planet_distance := 17.0
var flatten_target := 0.0
var running := false
var tool_mode := "Select"
var brush_size := 0.25
var brush_strength := 0.018
var bindings: InputBindings
var history: EditHistory
var orbit_camera: OrbitCamera
var ui: EditorUI
var body_root: Node3D
var orbit_button := -1
var pan_button := -1
var primary_button := -1
var editing := false
var changed_during_edit := false
var before_edit: Dictionary = {}
var drag_plane: Plane
var drag_offset := Vector3.ZERO
var brush_preview: MeshInstance3D

func _ready() -> void:
    bindings = Bindings.new()
    history = History.new()
    appearance = Appearance.new()
    _create_lighting()
    body_root = Node3D.new()
    body_root.name = "CelestialBodies"
    add_child(body_root)
    brush_preview = MeshInstance3D.new()
    brush_preview.name = "SculptBrushPreview"
    brush_preview.visible = false
    body_root.add_child(brush_preview)
    orbit_camera = CameraRig.new()
    orbit_camera.name = "CreativeCamera"
    add_child(orbit_camera)
    ui = UserInterface.new()
    add_child(ui)
    ui.setup(self)
    apply_appearance()
    ui.show_message("Empty universe • Create a celestial body to begin")

func _create_lighting() -> void:
    var world := WorldEnvironment.new()
    world.name = "DeepSpace"
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color("#080e1d")
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("#8eabd8")
    environment.ambient_light_energy = 0.35
    world.environment = environment
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.name = "EditorLighting"
    sun.rotation_degrees = Vector3(-35.0, 35.0, -15.0)
    sun.light_energy = 1.4
    sun.shadow_enabled = false
    add_child(sun)

func create_body(kind: String) -> void:
    if bodies.size() >= Store.MAX_OBJECTS:
        ui.show_message("Object limit reached (%d)." % Store.MAX_OBJECTS)
        return
    if not Store.VALID_TYPES.has(kind):
        ui.show_message("Unsupported body type.")
        return
    if planet_edit_id > 0:
        exit_planet()
    _pause_for_edit()
    var before := snapshot()
    var placement := orbit_camera.focus_point
    if not bodies.is_empty():
        placement += Vector3(3.7 + bodies.size() * 2.4, 0.0, 0.0)
    var data: Dictionary = Store.new_body(kind, next_id, placement)
    next_id += 1
    var body := _add_body(data)
    orbit_camera.focus_on(body.position, body.scale.x)
    selected_id = body.data["id"]
    _update_selection()
    history.commit(before, snapshot(), "Create " + kind)
    ui.refresh_all()
    ui.show_message("Created %s. Drag to move or choose a sculpting brush." % data["name"])

func _add_body(data: Dictionary) -> CelestialBody:
    var body: CelestialBody = Body.new()
    body_root.add_child(body)
    body.set_data(data)
    bodies.append(body)
    _apply_body_selection_material(body)
    return body

func get_selected() -> CelestialBody:
    for body in bodies:
        if body.data["id"] == selected_id:
            return body
    return null

func select_body(id: int) -> void:
    if planet_edit_id > 0 and id != planet_edit_id:
        ui.show_message("Exit Planet before selecting another object.")
        return
    selected_id = id
    _update_selection()
    ui.refresh_object_list()
    ui.refresh_inspector()

func _update_selection() -> void:
    for body in bodies:
        body.set_selected(body.data["id"] == selected_id)

func delete_selected() -> void:
    var target := get_selected()
    if target == null:
        return
    _pause_for_edit()
    var before := snapshot()
    if planet_edit_id == int(target.data["id"]):
        exit_planet()
    for child in bodies:
        if int(child.data["orbit"]["parent_id"]) == int(target.data["id"]):
            child.data["orbit"]["mode"] = "None"
            child.data["orbit"]["parent_id"] = 0
    bodies.erase(target)
    body_root.remove_child(target)
    target.queue_free()
    selected_id = -1
    editing = false
    before_edit.clear()
    history.commit(before, snapshot(), "Delete object")
    ui.refresh_all()
    ui.show_message("Object deleted. Undo restores it and its terrain.")

func apply_property(property_name: String, value: Variant) -> void:
    var body := get_selected()
    if body == null:
        return
    if property_name == "name" and (str(value).strip_edges().is_empty() or str(value).length() > 80):
        ui.show_message("Object name must contain 1–80 characters.")
        return
    _pause_for_edit()
    var before := snapshot()
    body.set_property_value(property_name, value)
    history.commit(before, snapshot(), "Edit " + property_name)
    if property_name == "name":
        ui.refresh_object_list()
    ui.refresh_toolbar()

func apply_vector_component(property_name: String, component: int, value: float) -> void:
    var body := get_selected()
    if body == null or component < 0 or component > 2 or not is_finite(value):
        return
    if property_name == "position" and body.data["orbit"]["mode"] == "Kepler":
        ui.show_message("Position is derived from the orbit. Edit distance/phase instead.")
        return
    _pause_for_edit()
    var before := snapshot()
    if property_name == "position":
        var p := body.position
        p[component] = value
        body.position = p
    elif property_name == "rotation":
        var r := body.rotation_degrees
        r[component] = value
        body.rotation_degrees = r
    elif property_name == "velocity":
        var v: Array = body.data["velocity"].duplicate()
        v[component] = value
        body.data["velocity"] = v
    history.commit(before, snapshot(), "Change " + property_name)

func set_gravity(value: float) -> void:
    _pause_for_edit()
    var before := snapshot()
    gravity_scale = clampf(value, 0.0, 25.0)
    history.commit(before, snapshot(), "Adjust gravity")

func set_tool(mode: String) -> void:
    if not ["Select", "Rotate", "Scale", "Raise", "Lower", "Smooth", "Flatten"].has(mode):
        return
    tool_mode = mode
    brush_preview.visible = false
    ui.refresh_toolbar()
    ui.show_message("%s tool • %s" % [mode, "Drag on the selected surface" if _is_sculpt_mode() else "Drag a body in the viewport"])

func _is_sculpt_mode() -> bool:
    return tool_mode in ["Raise", "Lower", "Smooth", "Flatten"]

func focus_selected() -> void:
    var body := get_selected()
    if body != null:
        orbit_camera.focus_on(body.position, body.scale.x)
        ui.show_message("Camera focused on %s." % body.data["name"])

func toggle_simulation() -> void:
    if not running:
        simulation_origin = snapshot()
    running = not running
    ui.refresh_toolbar()
    ui.show_message("Simulation playing." if running else "Simulation paused.")
    if not running:
        ui.refresh_inspector()

func pause_simulation() -> void:
    running = false
    ui.refresh_toolbar()

func step_simulation() -> void:
    running = false
    if simulation_origin.is_empty():
        simulation_origin = snapshot()
    _advance_simulation(0.1 * simulation_speed)
    ui.refresh_toolbar()
    ui.refresh_inspector()
    ui.show_message("Advanced by a single 0.1-second step × speed.")

func reset_simulation() -> void:
    if simulation_origin.is_empty():
        ui.show_message("No simulation checkpoint to restore.")
        return
    var original: Dictionary = simulation_origin.duplicate(true)
    original["running"] = false
    restore_state(original)
    simulation_origin.clear()
    ui.show_message("Simulation reset to its pre-play checkpoint.")

func set_simulation_speed(value: float) -> void:
    simulation_speed = clampf(value, 0.05, 20.0)
    ui.refresh_toolbar()

func _pause_for_edit() -> void:
    if running:
        running = false
        ui.refresh_toolbar()
    simulation_origin.clear()

func _advance_simulation(delta: float) -> void:
    # Orbits are explicit, deterministic relations. Free-body gravity is opt-in.
    Solver.advance(bodies, delta, gravity_scale)
    Orbits.apply(bodies, delta)
    if planet_edit_id > 0:
        var body := get_body(planet_edit_id)
        if body != null:
            orbit_camera.focus_point = body.position
            orbit_camera.update_camera()

func _physics_process(delta: float) -> void:
    if running:
        _advance_simulation(minf(delta, 0.05) * simulation_speed)

func get_body(id: int) -> CelestialBody:
    for body in bodies:
        if int(body.data["id"]) == id:
            return body
    return null

func edit_orbit(field: String, value: Variant) -> bool:
    var body := get_selected()
    if body == null:
        return false
    var candidate: Dictionary = snapshot()
    for data in candidate["objects"]:
        if int(data["id"]) == selected_id:
            var orbit: Dictionary = data["orbit"]
            if field == "parent_id":
                orbit["parent_id"] = int(value)
                orbit["mode"] = "Kepler" if int(value) != 0 else "None"
            elif orbit.has(field):
                orbit[field] = value
            else:
                return false
    var validated: Dictionary = Store.validate_state(candidate)
    if not validated["ok"]:
        ui.show_message("Orbit rejected: " + str(validated["error"]))
        return false
    _pause_for_edit()
    var before := snapshot()
    for data in candidate["objects"]:
        if int(data["id"]) == selected_id:
            body.data["orbit"] = data["orbit"].duplicate(true)
            break
    Orbits.apply(bodies, 0.0)
    history.commit(before, snapshot(), "Edit orbit " + field)
    ui.refresh_inspector()
    return true

func generate_selected(force: bool = false) -> bool:
    var body := get_selected()
    if body == null or body.data["type"] == "Star":
        return false
    _pause_for_edit()
    var before := snapshot()
    var config: Dictionary = body.data["generation"]
    if not body.generate_terrain(int(config["seed"]), float(config["amplitude"]), force):
        ui.show_message("Manual terrain exists. Use explicit Replace Terrain to overwrite it.")
        return false
    history.commit(before, snapshot(), "Generate planet terrain")
    ui.refresh_inspector()
    ui.show_message("Generated reproducible terrain from seed %d." % config["seed"])
    return true

func edit_generation(field: String, value: Variant) -> void:
    var body := get_selected()
    if body == null or not body.data["generation"].has(field):
        return
    _pause_for_edit()
    var before := snapshot()
    body.data["generation"][field] = value
    history.commit(before, snapshot(), "Edit terrain generator")

func edit_atmosphere(field: String, value: Variant) -> void:
    var body := get_selected()
    if body == null or not body.data["atmosphere"].has(field):
        return
    _pause_for_edit()
    var before := snapshot()
    var atmosphere: Dictionary = body.data["atmosphere"].duplicate(true)
    atmosphere[field] = value
    body.set_property_value("atmosphere", atmosphere)
    history.commit(before, snapshot(), "Edit atmosphere")

func enter_planet() -> bool:
    var body := get_selected()
    if body == null or not (body.data["type"] in ["Planet", "Moon"]):
        ui.show_message("Planet editor is available for planets and moons.")
        return false
    if planet_edit_id == -1:
        pre_planet_focus = orbit_camera.focus_point
        pre_planet_distance = orbit_camera.distance
    planet_edit_id = selected_id
    orbit_camera.focus_on(body.position, body.scale.x)
    orbit_camera.distance = maxf(body.scale.x * 2.4, 0.5)
    orbit_camera.update_camera()
    set_tool("Raise")
    ui.refresh_toolbar()
    ui.show_message("Planet surface mode: sculpt the selected world; Exit Planet returns to the universe.")
    return true

func exit_planet() -> void:
    if planet_edit_id == -1:
        return
    planet_edit_id = -1
    orbit_camera.focus_point = pre_planet_focus
    orbit_camera.distance = pre_planet_distance
    orbit_camera.update_camera()
    set_tool("Select")
    ui.refresh_toolbar()

func set_theme(theme_name: String) -> void:
    if appearance.use_theme(theme_name):
        apply_appearance()

func edit_theme_color(field: String, color: String) -> void:
    if appearance.edit_color(field, color):
        apply_appearance()

func save_theme_as(name_value: String) -> bool:
    if appearance.save_as(name_value):
        apply_appearance()
        return true
    return false

func apply_appearance() -> void:
    var palette: Dictionary = appearance.palette()
    var env := get_node_or_null("DeepSpace") as WorldEnvironment
    if env != null:
        env.environment.background_color = Color(palette["background"])
    if ui != null:
        ui.apply_palette(palette)
    for body in bodies:
        _apply_body_selection_material(body)

func _apply_body_selection_material(body: CelestialBody) -> void:
    if appearance == null or body.selection_outline == null:
        return
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.albedo_color = Color(str(appearance.palette()["selection"]))
    material.no_depth_test = true
    body.selection_outline.material_override = material

func snapshot() -> Dictionary:
    var data: Array = []
    for body in bodies:
        data.append(body.get_data())
    return {
        "schema_version": Store.VERSION, "objects": data, "running": running,
        "gravity": gravity_scale, "speed": simulation_speed,
        "theme": appearance.active_name, "theme_palette": appearance.palette(),
        "next_id": next_id, "selected_id": selected_id
    }

func restore_state(state: Dictionary) -> void:
    editing = false
    brush_preview.visible = false
    primary_button = -1
    for body in bodies:
        body_root.remove_child(body)
        body.queue_free()
    bodies.clear()
    next_id = int(state.get("next_id", 1))
    gravity_scale = float(state.get("gravity", 0.0))
    simulation_speed = float(state.get("speed", 1.0))
    running = bool(state.get("running", false))
    planet_edit_id = -1
    var palette: Dictionary = state.get("theme_palette", {})
    if not palette.is_empty():
        appearance.import_palette(str(state.get("theme", "Deep Space")), palette)
    else:
        appearance.use_theme(str(state.get("theme", "Deep Space")))
    apply_appearance()
    for data in state.get("objects", []):
        _add_body(data)
    selected_id = int(state.get("selected_id", -1))
    _update_selection()
    ui.refresh_all()

func undo_edit() -> void:
    var previous := history.undo()
    if previous.is_empty():
        ui.show_message("Nothing to undo.")
        return
    restore_state(previous)
    ui.show_message("Undone.")

func redo_edit() -> void:
    var next := history.redo()
    if next.is_empty():
        ui.show_message("Nothing to redo.")
        return
    restore_state(next)
    ui.show_message("Redone.")

func save_universe(path: String) -> bool:
    var state := snapshot()
    state.erase("selected_id")
    state["running"] = false
    var error: String = Store.save_file(path, state)
    if not error.is_empty():
        ui.show_message("Save failed: " + error)
        return false
    ui.show_message("Saved universe to " + path)
    return true

func load_universe(path: String) -> bool:
    var result: Dictionary = Store.load_file(path)
    if not result.get("ok", false):
        ui.show_message("Load failed: " + str(result.get("error", "Unknown error")))
        return false
    var loaded: Dictionary = result["state"]
    loaded["running"] = false
    simulation_origin.clear()
    restore_state(loaded)
    history.clear()
    if not bodies.is_empty():
        var center: CelestialBody = bodies[0]
        orbit_camera.focus_on(center.position, center.scale.x * 2.0)
    ui.show_message("Loaded %d objects from %s" % [bodies.size(), path])
    return true

func _input(event: InputEvent) -> void:
    if ui != null and ui.consume_capture(event):
        get_viewport().set_input_as_handled()
        return
    # Releases must end interactions even when the pointer moves over UI controls.
    if event is InputEventMouseButton and not event.pressed:
        if event.button_index == primary_button:
            primary_button = -1
            _finish_primary()
        if event.button_index == orbit_button:
            orbit_button = -1
        if event.button_index == pan_button:
            pan_button = -1

func _unhandled_input(event: InputEvent) -> void:
    if ui.is_settings_open() or ui.save_dialog.visible or ui.load_dialog.visible:
        return
    if event is InputEventKey and event.pressed and not event.echo:
        var focused := get_viewport().gui_get_focus_owner()
        if focused is LineEdit or focused is TextEdit or focused is SpinBox:
            return
        _handle_key(event)
    elif event is InputEventMouseButton:
        _handle_mouse_button(event)
    elif event is InputEventMouseMotion:
        _handle_mouse_motion(event)

func _handle_key(event: InputEventKey) -> void:
    if bindings.matches(event, "CreatePlanet"):
        create_body("Planet")
    elif bindings.matches(event, "CreateStar"):
        create_body("Star")
    elif bindings.matches(event, "CreateMoon"):
        create_body("Moon")
    elif bindings.matches(event, "CreateAsteroid"):
        create_body("Asteroid")
    elif bindings.matches(event, "CreateComet"):
        create_body("Comet")
    elif bindings.matches(event, "DeleteObject"):
        delete_selected()
    elif bindings.matches(event, "Undo"):
        undo_edit()
    elif bindings.matches(event, "Redo"):
        redo_edit()
    elif bindings.matches(event, "FocusObject"):
        focus_selected()
    elif bindings.matches(event, "SelectTool"):
        set_tool("Select")
    elif bindings.matches(event, "RotateTool"):
        set_tool("Rotate")
    elif bindings.matches(event, "ScaleTool"):
        set_tool("Scale")
    elif bindings.matches(event, "RaiseTool"):
        set_tool("Raise")
    elif bindings.matches(event, "LowerTool"):
        set_tool("Lower")
    elif bindings.matches(event, "SmoothTool"):
        set_tool("Smooth")
    elif bindings.matches(event, "IncreaseBrush"):
        brush_size = minf(brush_size + 0.04, 0.75)
        ui.brush_size_slider.value = brush_size
    elif bindings.matches(event, "DecreaseBrush"):
        brush_size = maxf(brush_size - 0.04, 0.05)
        ui.brush_size_slider.value = brush_size
    elif bindings.matches(event, "ToggleSimulation"):
        toggle_simulation()
    elif bindings.matches(event, "SaveUniverse"):
        ui.open_save_dialog()
    elif bindings.matches(event, "LoadUniverse"):
        ui.open_load_dialog()

func _handle_mouse_button(event: InputEventMouseButton) -> void:
    if event.pressed:
        if bindings.matches(event, "ZoomIn"):
            orbit_camera.zoom(1.0)
        elif bindings.matches(event, "ZoomOut"):
            orbit_camera.zoom(-1.0)
        elif bindings.matches(event, "OrbitCamera"):
            orbit_button = event.button_index
        elif bindings.matches(event, "PanCamera"):
            pan_button = event.button_index
        elif bindings.matches(event, "PrimaryAction"):
            primary_button = event.button_index
            _begin_primary(event.position)
    else:
        if event.button_index == orbit_button:
            orbit_button = -1
        if event.button_index == pan_button:
            pan_button = -1
        if event.button_index == primary_button:
            primary_button = -1
            _finish_primary()

func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
    if _is_sculpt_mode() and not editing:
        _preview_brush(event.position)
    if orbit_button >= 0:
        orbit_camera.orbit(event.relative)
    elif pan_button >= 0:
        orbit_camera.pan(event.relative)
    elif editing and primary_button >= 0:
        _drag_primary(event.position, event.relative)

func _begin_primary(screen_pos: Vector2) -> void:
    var hit := _pick(screen_pos)
    if hit.is_empty():
        if not _is_sculpt_mode():
            select_body(-1)
        return
    var hit_body: CelestialBody = hit["body"]
    if hit_body.data["id"] != selected_id:
        select_body(int(hit_body.data["id"]))
    if planet_edit_id > 0 and hit_body.data["id"] != planet_edit_id:
        return
    _pause_for_edit()
    before_edit = snapshot()
    changed_during_edit = false
    editing = true
    if tool_mode == "Select" and hit_body.data["orbit"]["mode"] == "Kepler":
        editing = false
        before_edit.clear()
        ui.show_message("Orbiting bodies follow their orbit; use Orbit controls to reposition.")
        return
    if _is_sculpt_mode():
        if tool_mode == "Flatten":
            flatten_target = hit_body.height_near(hit["direction"])
        _apply_brush(screen_pos)
    elif tool_mode == "Select":
        _setup_move_plane(screen_pos)

func _setup_move_plane(screen_pos: Vector2) -> void:
    var body := get_selected()
    if body == null:
        return
    var normal: Vector3 = orbit_camera.camera.global_transform.basis.z
    drag_plane = Plane(normal, normal.dot(body.position))
    var ray: Dictionary = orbit_camera.project_cursor(screen_pos)
    var p: Variant = drag_plane.intersects_ray(ray["origin"], ray["direction"])
    drag_offset = body.position - p if p is Vector3 else Vector3.ZERO

func _drag_primary(screen_pos: Vector2, mouse_delta: Vector2) -> void:
    var body := get_selected()
    if body == null:
        return
    if _is_sculpt_mode():
        _apply_brush(screen_pos)
    elif tool_mode == "Select":
        var ray: Dictionary = orbit_camera.project_cursor(screen_pos)
        var p: Variant = drag_plane.intersects_ray(ray["origin"], ray["direction"])
        if p is Vector3:
            body.position = p + drag_offset
            changed_during_edit = true
    elif tool_mode == "Rotate":
        body.rotation_degrees += Vector3(-mouse_delta.y * 0.48, mouse_delta.x * 0.48, 0.0)
        changed_during_edit = true
    elif tool_mode == "Scale":
        var new_radius := clampf(body.scale.x * exp(mouse_delta.x * 0.009), 0.15, 30.0)
        body.set_property_value("radius", new_radius)
        changed_during_edit = true

func _apply_brush(screen_pos: Vector2) -> void:
    var hit := _pick(screen_pos)
    if hit.is_empty():
        return
    var body: CelestialBody = hit["body"]
    if body.data["id"] != selected_id:
        return
    var center_direction: Vector3 = hit["direction"]
    _preview_brush(screen_pos)
    var modified := body.sculpt(center_direction, brush_size, brush_strength, tool_mode, flatten_target)
    if modified:
        changed_during_edit = true

func _finish_primary() -> void:
    if not editing:
        return
    editing = false
    if changed_during_edit:
        history.commit(before_edit, snapshot(), "Sculpt stroke" if _is_sculpt_mode() else "Transform object")
        ui.refresh_inspector()
        ui.refresh_toolbar()
        var finished_body := get_selected()
        if finished_body != null:
            ui.show_message("Edited %s • Undo available." % finished_body.data["name"])
    before_edit.clear()

func _preview_brush(screen_pos: Vector2) -> void:
    var hit := _pick(screen_pos)
    if hit.is_empty() or hit["body"].data["id"] != selected_id:
        brush_preview.visible = false
        return
    var body: CelestialBody = hit["body"]
    var normal: Vector3 = hit["direction"]
    var tangent := normal.cross(Vector3.UP)
    if tangent.length_squared() < 0.01:
        tangent = normal.cross(Vector3.RIGHT)
    tangent = tangent.normalized()
    var bitangent := normal.cross(tangent).normalized()
    var mesh := ImmediateMesh.new()
    var mat := StandardMaterial3D.new()
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color = Color(str(appearance.palette()["viewport_ui"]))
    mat.no_depth_test = true
    mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
    var segments := 48
    for k in range(segments):
        var a := TAU * float(k) / float(segments)
        var b := TAU * float(k + 1) / float(segments)
        var pa := (normal * cos(brush_size) + (tangent * cos(a) + bitangent * sin(a)) * sin(brush_size)) * 1.025
        var pb := (normal * cos(brush_size) + (tangent * cos(b) + bitangent * sin(b)) * sin(brush_size)) * 1.025
        mesh.surface_add_vertex(pa)
        mesh.surface_add_vertex(pb)
    mesh.surface_end()
    brush_preview.mesh = mesh
    brush_preview.transform = body.transform
    brush_preview.visible = true

func _pick(screen_pos: Vector2) -> Dictionary:
    var ray: Dictionary = orbit_camera.project_cursor(screen_pos)
    var start: Vector3 = ray["origin"]
    var forward: Vector3 = ray["direction"]
    var best_distance := INF
    var found: CelestialBody = null
    var surface_dir := Vector3.ZERO
    for body in bodies:
        var offset: Vector3 = start - body.position
        # A slightly enlarged picking sphere accommodates sculpted peaks without
        # requiring an expensive regenerated triangle collision mesh per brush dab.
        var radius: float = body.scale.x * (1.0 + body.maximum_elevation)
        var projection := offset.dot(forward)
        var discriminant := projection * projection - (offset.length_squared() - radius * radius)
        if discriminant < 0.0:
            continue
        var t := -projection - sqrt(discriminant)
        if t <= 0.0:
            t = -projection + sqrt(discriminant)
        if t > 0.0 and t < best_distance:
            best_distance = t
            found = body
            var direction_world: Vector3 = (start + forward * t - body.position).normalized()
            surface_dir = body.global_transform.basis.inverse() * direction_world
    if found == null:
        return {}
    return {"body": found, "direction": surface_dir.normalized(), "distance": best_distance}
