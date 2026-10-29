extends SceneTree
## Integration test: run with Godot --headless --path PROJECT --script res://tests/workflow_test.gd

var failures := 0

func _initialize() -> void:
    call_deferred("run_test")

func check(condition: bool, message: String) -> void:
    if condition:
        print("PASS: " + message)
    else:
        failures += 1
        push_error("FAIL: " + message)

func run_test() -> void:
    var main_scene: PackedScene = load("res://scenes/main/main.tscn")
    check(main_scene != null, "main scene resolves")
    if main_scene == null:
        quit(1)
        return
    var game: UniverseGame = main_scene.instantiate()
    root.add_child(game)
    await process_frame
    check(game.bodies.size() == 0, "startup universe is empty")
    game.bindings.reset_defaults()
    game.create_body("Planet")
    check(game.bodies.size() == 1, "create planet")
    var first: CelestialBody = game.get_selected()
    check(first != null, "new body selected")
    check(first.elevations.size() == TerrainTopology.vertex_count(), "sphere has editable vertices")
    var center: Vector2 = game.get_viewport().get_visible_rect().size * 0.5
    check(not game._pick(center).is_empty(), "3D camera can ray-pick the created planet")
    game.set_tool("Select")
    var original_position: Vector3 = first.position
    game._begin_primary(center)
    game._drag_primary(center + Vector2(80, 0), Vector2(80, 0))
    game._finish_primary()
    check(game.get_selected().position != original_position, "viewport drag directly moves the selected body")
    game.undo_edit()
    check(game.get_selected().position == original_position, "undo viewport movement")
    var original_mass: float = float(game.get_selected().data["mass"])
    game.apply_property("mass", 42.0)
    check(is_equal_approx(float(game.get_selected().data["mass"]), 42.0), "inspector edits mass")
    game.undo_edit()
    check(is_equal_approx(float(game.get_selected().data["mass"]), original_mass), "undo mass")
    game.redo_edit()
    check(is_equal_approx(float(game.get_selected().data["mass"]), 42.0), "redo mass")
    first = game.get_selected()
    var heights_before := first.elevations.duplicate()
    var saved_before: Dictionary = game.snapshot()
    var did_raise: bool = first.sculpt(Vector3(0,1,0), 0.38, 0.045, "Raise")
    check(did_raise and first.elevations != heights_before, "raise changes real mesh elevations")
    var raised := first.elevations.duplicate()
    var did_lower: bool = first.sculpt(Vector3(0,1,0), 0.38, 0.045, "Lower")
    check(did_lower and first.elevations != raised, "lower changes elevations")
    first.sculpt(Vector3(0,1,0), 0.4, 0.1, "Raise")
    var before_smooth := first.elevations.duplicate()
    first.sculpt(Vector3(0,1,0), 0.4, 0.06, "Smooth")
    check(first.elevations != before_smooth, "smooth changes elevations")
    game.history.commit(saved_before, game.snapshot(), "Test brush stroke")
    var edited: Dictionary = game.snapshot()
    game.undo_edit()
    check(game.get_selected().elevations == heights_before, "undo brush restores original vertices")
    game.redo_edit()
    check(game.get_selected().get_data()["terrain"] == edited["objects"][0]["terrain"], "redo brush restores edited terrain")
    game.create_body("Star")
    game.create_body("Asteroid")
    game.create_body("Moon")
    game.create_body("Comet")
    check(game.bodies.size() == 5, "multiple body types")
    var path := "user://workflow_fixture.json"
    check(game.save_universe(path), "save universe")
    var roundtrip := UniverseStore.load_file(path)
    check(roundtrip.get("ok", false), "validate saved JSON")
    game.delete_selected()
    check(game.bodies.size() == 4, "delete object")
    check(game.load_universe(path), "load universe")
    check(game.bodies.size() == 5, "restored all objects")
    check(game.bodies[0].get_data()["terrain"] == edited["objects"][0]["terrain"], "saved terrain survives JSON round trip")
    var position_before: Vector3 = game.bodies[0].position
    game.running = true
    GravitySolver.advance(game.bodies, 0.2, 2.0)
    check(game.bodies[0].position != position_before, "mass-based gravity moves objects")
    var lone: Array = [game.bodies[0]]
    lone[0].data["spin"] = 20.0
    var before_spin: Vector3 = lone[0].rotation_degrees
    GravitySolver.advance(lone, 0.2, 0.0)
    check(lone[0].rotation_degrees != before_spin, "spin works even without another body or gravity")
    var action := InputEventKey.new()
    action.keycode = KEY_P
    action.pressed = true
    check(game.bindings.matches(action, "CreatePlanet"), "default shortcut triggers named action")
    check(game.bindings.set_binding("CreatePlanet", 0, "K:66:0").is_empty(), "rebind creation action")
    check(not game.bindings.matches(action, "CreatePlanet"), "old shortcut no longer matches")
    action.keycode = KEY_B
    check(game.bindings.matches(action, "CreatePlanet"), "reassigned shortcut actually matches")
    game.running = false
    var count_before_shortcut: int = game.bodies.size()
    game._handle_key(action)
    check(game.bodies.size() == count_before_shortcut + 1, "new keybinding actually creates a planet")
    game.undo_edit()
    var reloaded := InputBindings.new()
    check(reloaded.matches(action, "CreatePlanet"), "binding persists between sessions")
    reloaded.reset_defaults()
    game.running = false
    var failed_load := game.load_universe("user://missing_file_should_not_exist.json")
    check(not failed_load and game.bodies.size() == 5, "invalid load preserves existing world")
    print("Integration workflow finished; failed checks: %d" % failures)
    quit(0 if failures == 0 else 1)
