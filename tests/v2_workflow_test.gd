extends SceneTree
## End-to-end v2 behavior, run only with Godot 4.7.2 Stable (standard build).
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
    var scene: PackedScene = load("res://scenes/main/main.tscn")
    check(scene != null, "main scene can be loaded")
    if scene == null:
        quit(1)
        return
    var game: UniverseGame = scene.instantiate()
    root.add_child(game)
    await process_frame
    check(game.bodies.size() == 0, "universe starts empty")
    check(not game.running and game.gravity_scale == 0.0, "no automatic simulation or gravity")
    game.create_body("Star")
    var star_id: int = game.selected_id
    var star: CelestialBody = game.get_selected()
    check(star.data["fixed"], "star fixed in free-body physics")
    game.apply_property("color", "#ffffff")
    check(star.light.light_color == Color.WHITE, "star color drives emitted light")
    game.apply_property("star_intensity", 3.0)
    check(is_equal_approx(star.light.light_energy, 3.0), "star intensity drives lighting")
    game.create_body("Planet")
    var planet_id: int = game.selected_id
    var initial_planet: Vector3 = game.get_selected().position
    game.toggle_simulation()
    game._advance_simulation(1.0)
    game.pause_simulation()
    check(game.get_selected().position == initial_planet, "no unexplained movement when no orbit/velocity/gravity")
    check(game.edit_orbit("parent_id", star_id), "link planet to star")
    check(game.edit_orbit("radius", 9.0), "set planet orbital distance")
    check(game.edit_orbit("period", 10.0), "set planet orbital period")
    check(game.edit_orbit("inclination", 22.0), "set planet orbital inclination")
    check(game.edit_orbit("eccentricity", 0.2), "set elliptic planet orbit")
    var planet_before: Vector3 = game.get_selected().position
    var phase_before: float = float(game.get_selected().data["orbit"]["phase"])
    game.step_simulation()
    check(not game.running, "step keeps simulation paused")
    check(game.get_selected().position != planet_before, "step advances visible orbit")
    check(float(game.get_selected().data["orbit"]["phase"]) > phase_before, "step advances orbital phase")
    game.reset_simulation()
    check(game.get_selected().position == planet_before, "reset restores exact pre-step coordinates")
    game.create_body("Moon")
    var moon_id: int = game.selected_id
    check(game.edit_orbit("parent_id", planet_id), "moon orbits planet")
    check(game.edit_orbit("radius", 2.5), "moon distance configurable")
    check(game.edit_orbit("period", 4.0), "moon period configurable")
    check(game.edit_orbit("direction", -1), "retrograde direction configurable")
    var moon_before: Vector3 = game.get_selected().position
    game._advance_simulation(1.0)
    check(game.get_selected().position != moon_before, "moon moves around moving parent")
    var moon_after: Vector3 = game.get_selected().position
    game.select_body(planet_id)
    check(not game.edit_orbit("parent_id", moon_id), "cycle prevented")
    check(int(game.get_selected().data["orbit"]["parent_id"]) == star_id, "failed orbit edit preserved state")
    check(game.enter_planet(), "enter planet surface editing mode")
    check(game.planet_edit_id == planet_id, "planet edit context is explicit")
    game.exit_planet()
    check(game.planet_edit_id == -1, "exit restores universe context")
    var planet: CelestialBody = game.get_selected()
    game.edit_generation("seed", 1729)
    game.edit_generation("amplitude", 0.2)
    check(game.generate_selected(false), "procedural terrain applied to mesh")
    var generated: PackedFloat32Array = planet.elevations.duplicate()
    var old_mesh: Mesh = planet.surface.mesh
    var has_relief := false
    for sample in generated:
        if absf(sample) > 0.00001:
            has_relief = true
            break
    check(has_relief, "procedural heights are non-flat")
    check(planet.surface.mesh != null and old_mesh != null, "generated terrain has a renderable mesh")
    check(game.generate_selected(true), "explicit regenerate same seed")
    check(game.get_selected().elevations == generated, "same seed reproduces bitwise-identical heights")
    planet = game.get_selected()
    var before_manual: PackedFloat32Array = planet.elevations.duplicate()
    check(planet.sculpt(Vector3.UP, 0.4, 0.04, "Raise"), "real raise brush affects stored elevations")
    check(planet.elevations != before_manual, "raise modified terrain data")
    check(not game.generate_selected(false), "generation protects manual terrain")
    check(planet.data["terrain_dirty"], "manual modifications tracked")
    check(game.generate_selected(true), "explicit replace accepts overwriting manual work")
    check(planet.elevations == generated, "replace recovers original deterministic heights")
    var before_flatten := planet.elevations.duplicate()
    check(planet.sculpt(Vector3.UP, 0.4, 0.07, "Flatten", 0.2), "flatten-to-target brush operates")
    check(planet.elevations != before_flatten, "flatten changes terrain data")
    var saved_terrain: Array = planet.get_data()["terrain"]
    game.edit_atmosphere("enabled", true)
    check(planet.atmosphere_shell.visible, "atmosphere setting changes actual visible shell")
    game.edit_atmosphere("thickness", 0.16)
    check(is_equal_approx(planet.atmosphere_shell.scale.x, 1.16), "atmosphere thickness changes 3D shell")
    game.set_theme("Amber")
    check(game.appearance.active_name == "Amber", "theme switched")
    game.edit_theme_color("accent", "#ff8800")
    var custom_accent: String = game.appearance.palette()["accent"]
    check(custom_accent == "#ff8800", "theme color changed")
    game.history.commit(game.snapshot(), game.snapshot(), "no-op")
    var saved_state: Dictionary = game.snapshot()
    var save_path := "user://v2_workflow_fixture.json"
    check(game.save_universe(save_path), "versioned v2 project saves")
    var validated: Dictionary = UniverseStore.load_file(save_path)
    check(validated["ok"] and validated["state"]["schema_version"] == 2, "saved v2 JSON validates")
    check(game.load_universe(save_path), "saved project loads")
    check(game.bodies.size() == 3, "loaded star planet moon")
    game.select_body(planet_id)
    check(game.get_selected().get_data()["terrain"] == saved_terrain, "terrain survives save/load")
    check(game.get_selected().data["atmosphere"]["enabled"], "atmosphere survives save/load")
    game.select_body(moon_id)
    check(int(game.get_selected().data["orbit"]["parent_id"]) == planet_id, "moon hierarchy survives load")
    check(game.get_selected().position == moon_after, "nested orbital coordinates survive load")
    check(game.appearance.palette()["accent"] == custom_accent, "project theme palette survives load")
    var loaded_theme := AppearanceSettings.new()
    check(loaded_theme.palette()["accent"] == custom_accent, "theme preference survives new instance")
    var before_invalid: Dictionary = game.snapshot()
    check(not game.load_universe("user://nonexistent_v2.json"), "bad file is rejected")
    check(game.snapshot() == before_invalid, "bad load preserves entire world")
    var bogus: Dictionary = game.snapshot()
    bogus["objects"][1]["id"] = bogus["objects"][0]["id"]
    check(not UniverseStore.validate_state(bogus)["ok"], "duplicate object identifiers rejected")
    bogus = game.snapshot()
    bogus["objects"][0]["orbit"]["parent_id"] = planet_id
    bogus["objects"][0]["orbit"]["mode"] = "Kepler"
    check(not UniverseStore.validate_state(bogus)["ok"], "orbital cycle rejected on load")
    var legacy: Dictionary = saved_state.duplicate(true)
    legacy["version"] = 1
    legacy.erase("schema_version")
    legacy.erase("speed")
    legacy.erase("theme")
    legacy.erase("theme_palette")
    for entry in legacy["objects"]:
        for key in ["fixed", "terrain_dirty", "orbit", "generation", "star_intensity", "atmosphere", "tags", "metadata"]:
            entry.erase(key)
    var migrated: Dictionary = UniverseStore.validate_state(legacy)
    check(migrated["ok"] and migrated["state"]["schema_version"] == 2, "v1 state migrated without dropping old terrain")
    if migrated["ok"]:
        check(migrated["state"]["objects"][1]["terrain"] == saved_state["objects"][1]["terrain"], "v1 terrain preserved during migration")
    game.select_body(planet_id)
    var undo_before: Dictionary = game.snapshot()
    game.apply_property("mass", 88.0)
    check(float(game.get_selected().data["mass"]) == 88.0, "property edited")
    game.undo_edit()
    check(game.snapshot() == undo_before, "undo restores complete state")
    game.redo_edit()
    check(float(game.get_selected().data["mass"]) == 88.0, "redo replays property edit")
    game.delete_selected()
    game.select_body(moon_id)
    check(int(game.get_selected().data["orbit"]["parent_id"]) == 0, "deleting parent safely detaches children")
    print("V2 integration finished; failures: %d" % failures)
    quit(0 if failures == 0 else 1)
