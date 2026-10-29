class_name UniverseStore
extends RefCounted
## Schema v2. Strict validation occurs before mutating a live universe.

const Topology = preload("res://scripts/terrain/terrain_topology.gd")
const VERSION := 2
const MAX_OBJECTS := 128
const VALID_TYPES := ["Planet", "Star", "Moon", "Asteroid", "Comet"]
const ORBIT_MODES := ["None", "Kepler"]

static func default_orbit() -> Dictionary:
    return {"mode": "None", "parent_id": 0, "radius": 6.0, "eccentricity": 0.0,
        "inclination": 0.0, "phase": 0.0, "period": 30.0, "direction": 1}

static func new_body(kind: String, object_id: int, position: Vector3) -> Dictionary:
    var defaults: Dictionary = {
        "Planet": ["#4ccab9", 14.0, 1.0], "Star": ["#ffcb6b", 190.0, 1.75],
        "Moon": ["#c4cede", 2.5, 0.5], "Asteroid": ["#aa9ec8", 0.9, 0.38],
        "Comet": ["#8be3f6", 0.6, 0.42]}
    if not defaults.has(kind):
        kind = "Planet"
    var preset: Array = defaults[kind]
    var heights: Array = []
    heights.resize(Topology.vertex_count())
    heights.fill(0.0)
    return {
        "id": object_id, "name": "%s %d" % [kind, object_id], "type": kind,
        "tags": [], "metadata": {}, "position": [position.x, position.y, position.z],
        "rotation": [0.0, 0.0, 0.0], "radius": preset[2], "mass": preset[1],
        "color": preset[0], "terrain": heights, "terrain_dirty": false,
        "velocity": [0.0, 0.0, 0.0], "spin": 0.0, "fixed": kind == "Star",
        "orbit": default_orbit(), "generation": {"seed": object_id, "amplitude": 0.12, "applied": false},
        "star_intensity": 1.8, "atmosphere": {"enabled": false, "color": "#65b9ec", "thickness": 0.08}}

static func empty_state() -> Dictionary:
    return {"schema_version": VERSION, "objects": [], "running": false, "gravity": 0.0,
        "speed": 1.0, "next_id": 1, "theme": "Deep Space", "theme_palette": {}}

static func save_file(path: String, state: Dictionary) -> String:
    var validated: Dictionary = validate_state(state)
    if not validated["ok"]:
        return str(validated["error"])
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file == null:
        return "Could not open file for writing (error %d)." % FileAccess.get_open_error()
    file.store_string(JSON.stringify(validated["state"], "  ", true, true))
    file.close()
    return ""

static func load_file(path: String) -> Dictionary:
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return _invalid("Could not read the selected file.")
    var parser := JSON.new()
    var err: Error = parser.parse(file.get_as_text())
    file.close()
    if err != OK:
        return _invalid("Malformed JSON, line %d: %s" % [parser.get_error_line(), parser.get_error_message()])
    return validate_state(parser.data)

static func validate_state(raw: Variant) -> Dictionary:
    if not raw is Dictionary:
        return _invalid("Root must be a JSON object.")
    var schema: int = int(raw.get("schema_version", raw.get("version", -1)))
    if schema != 1 and schema != VERSION:
        return _invalid("Unsupported schema version %d." % schema)
    var objects: Variant = raw.get("objects")
    if not objects is Array or objects.size() > MAX_OBJECTS:
        return _invalid("Object list missing or exceeds %d entries." % MAX_OBJECTS)
    var clean: Array = []
    var ids: Dictionary = {}
    var highest_id := 0
    for source in objects:
        if not source is Dictionary:
            return _invalid("Object entry is not a dictionary.")
        if not _numeric_range(source.get("id"), 1.0, 1000000000.0) or float(source["id"]) != float(int(source["id"])):
            return _invalid("Invalid object ID.")
        var object_id: int = int(source["id"])
        if ids.has(object_id):
            return _invalid("Duplicate object ID: %d." % object_id)
        ids[object_id] = true
        highest_id = maxi(highest_id, object_id)
        var kind: Variant = source.get("type")
        if not kind is String or not VALID_TYPES.has(kind):
            return _invalid("Unsupported celestial object type.")
        var title: Variant = source.get("name")
        if not title is String or title.strip_edges().is_empty() or title.length() > 80:
            return _invalid("Object name missing or too long.")
        var pos: Array = _validated_vector(source.get("position"), 1000000000.0)
        var rot: Array = _validated_vector(source.get("rotation"), 1000000000.0)
        var vel: Array = _validated_vector(source.get("velocity"), 100000.0)
        if pos.is_empty() or rot.is_empty() or vel.is_empty():
            return _invalid("Invalid position, rotation or velocity for %s." % title)
        if not _numeric_range(source.get("radius"), 0.15, 30.0) or not _numeric_range(source.get("mass"), 0.0, 100000.0) or not _numeric_range(source.get("spin", 0.0), -360.0, 360.0):
            return _invalid("Invalid radius, mass or spin for %s." % title)
        if not _valid_color(source.get("color")):
            return _invalid("Invalid color for %s." % title)
        var heights: Variant = source.get("terrain")
        if not heights is Array or heights.size() != Topology.vertex_count():
            return _invalid("Terrain resolution mismatch for %s." % title)
        var clean_terrain: Array = []
        for h in heights:
            if not _numeric_range(h, -0.45, 0.75):
                return _invalid("Invalid terrain height for %s." % title)
            clean_terrain.append(float(h))
        var data: Dictionary = new_body(kind, object_id, Vector3(pos[0], pos[1], pos[2]))
        for key in ["name", "type", "position", "rotation", "velocity", "color"]:
            data[key] = source[key]
        data["position"] = pos
        data["rotation"] = rot
        data["velocity"] = vel
        data["radius"] = float(source["radius"])
        data["mass"] = float(source["mass"])
        data["spin"] = float(source.get("spin", 0.0))
        data["terrain"] = clean_terrain
        if schema == VERSION:
            if not source.get("fixed", false) is bool or not source.get("terrain_dirty", false) is bool:
                return _invalid("Invalid flags for %s." % title)
            data["fixed"] = source.get("fixed", kind == "Star")
            data["terrain_dirty"] = source.get("terrain_dirty", false)
            var orbit: Variant = source.get("orbit", default_orbit())
            if not _valid_orbit(orbit):
                return _invalid("Invalid orbit for %s." % title)
            data["orbit"] = orbit.duplicate(true)
            var generation: Variant = source.get("generation", data["generation"])
            if not generation is Dictionary or not _numeric_range(generation.get("seed"), 0.0, 2147483647.0) or not _numeric_range(generation.get("amplitude"), 0.0, 0.45) or not generation.get("applied", false) is bool:
                return _invalid("Invalid generator configuration for %s." % title)
            data["generation"] = {"seed": int(generation["seed"]), "amplitude": float(generation["amplitude"]), "applied": generation.get("applied", false)}
            var atm: Variant = source.get("atmosphere", data["atmosphere"])
            if not atm is Dictionary or not atm.get("enabled", false) is bool or not _valid_color(atm.get("color")) or not _numeric_range(atm.get("thickness"), 0.01, 0.4):
                return _invalid("Invalid atmosphere for %s." % title)
            data["atmosphere"] = {"enabled": atm["enabled"], "color": atm["color"], "thickness": float(atm["thickness"])}
            if not _numeric_range(source.get("star_intensity", 1.8), 0.0, 16.0):
                return _invalid("Invalid star light intensity.")
            data["star_intensity"] = float(source.get("star_intensity", 1.8))
            var tags: Variant = source.get("tags", [])
            var metadata: Variant = source.get("metadata", {})
            if not tags is Array or tags.size() > 32 or not metadata is Dictionary:
                return _invalid("Invalid tags or metadata for %s." % title)
            for tag in tags:
                if not tag is String or tag.length() > 80:
                    return _invalid("Invalid tag for %s." % title)
            data["tags"] = tags.duplicate(true)
            data["metadata"] = metadata.duplicate(true)
        clean.append(data)
    for data in clean:
        var parent_id: int = int(data["orbit"]["parent_id"])
        if parent_id != 0 and (not ids.has(parent_id) or parent_id == int(data["id"])):
            return _invalid("Missing or self-referencing orbital parent for %s." % data["name"])
        if data["orbit"]["mode"] == "Kepler" and parent_id == 0:
            return _invalid("Orbit requires a parent for %s." % data["name"])
    var lookup: Dictionary = {}
    for data in clean:
        lookup[int(data["id"])] = data
    for data in clean:
        var visited: Dictionary = {}
        var parent: int = int(data["orbit"]["parent_id"])
        while parent != 0:
            if visited.has(parent) or parent == int(data["id"]):
                return _invalid("Orbital parent cycle detected.")
            visited[parent] = true
            parent = int(lookup[parent]["orbit"]["parent_id"])
    if not _numeric_range(raw.get("gravity", 0.0), 0.0, 25.0) or not _numeric_range(raw.get("speed", 1.0), 0.05, 20.0):
        return _invalid("Invalid gravity or simulation speed.")
    if not raw.get("running", false) is bool:
        return _invalid("Simulation state must be a boolean.")
    var theme: Variant = raw.get("theme", "Deep Space")
    if not theme is String or theme.length() > 64:
        return _invalid("Invalid theme selection.")
    var palette: Variant = raw.get("theme_palette", {})
    if not palette is Dictionary:
        return _invalid("Invalid theme palette.")
    if not palette.is_empty():
        for key in ["background", "panel", "text", "accent", "button", "selection", "border", "viewport_ui"]:
            if not _valid_color(palette.get(key)):
                return _invalid("Theme palette contains invalid color: " + key)
    var next_id: int = maxi(int(raw.get("next_id", highest_id + 1)), highest_id + 1)
    return {"ok": true, "state": {"schema_version": VERSION, "objects": clean,
        "running": bool(raw.get("running", false)), "gravity": float(raw.get("gravity", 0.0)),
        "speed": float(raw.get("speed", 1.0)), "next_id": next_id, "theme": theme,
        "theme_palette": palette.duplicate(true)}}

static func _valid_orbit(value: Variant) -> bool:
    if not value is Dictionary:
        return false
    if not ORBIT_MODES.has(value.get("mode")):
        return false
    if not _numeric_range(value.get("parent_id"), 0.0, 1000000000.0):
        return false
    if int(value["parent_id"]) != float(value["parent_id"]):
        return false
    return _numeric_range(value.get("radius"), 0.2, 1000000.0) and _numeric_range(value.get("eccentricity"), 0.0, 0.9) and _numeric_range(value.get("inclination"), -180.0, 180.0) and _numeric_range(value.get("phase"), -360000.0, 360000.0) and _numeric_range(value.get("period"), 0.05, 100000000.0) and (value.get("direction") == 1 or value.get("direction") == -1)

static func _valid_color(value: Variant) -> bool:
    return value is String and value.begins_with("#") and (value.length() == 7 or value.length() == 9) and value.substr(1).is_valid_hex_number(false)

static func _validated_vector(raw: Variant, limit: float) -> Array:
    if not raw is Array or raw.size() != 3:
        return []
    for item in raw:
        if not _numeric_range(item, -limit, limit):
            return []
    return [float(raw[0]), float(raw[1]), float(raw[2])]

static func _numeric_range(value: Variant, minimum: float, maximum: float) -> bool:
    return (value is int or value is float) and is_finite(float(value)) and float(value) >= minimum and float(value) <= maximum

static func _invalid(message: String) -> Dictionary:
    return {"ok": false, "error": message}
