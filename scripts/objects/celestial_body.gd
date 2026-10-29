class_name CelestialBody
extends Node3D
## View of a serializable body. Object identity/properties live in data, not scene paths.

const Topology = preload("res://scripts/terrain/terrain_topology.gd")
var data: Dictionary = {}
var elevations := PackedFloat32Array()
var surface: MeshInstance3D
var selection_outline: MeshInstance3D
var light: OmniLight3D
var atmosphere_shell: MeshInstance3D
var is_selected := false
var maximum_elevation := 0.0

func _ready() -> void:
    surface = MeshInstance3D.new()
    surface.name = "EditableSurface"
    add_child(surface)
    selection_outline = MeshInstance3D.new()
    selection_outline.name = "SelectionRings"
    add_child(selection_outline)
    _make_selection_outline()
    light = OmniLight3D.new()
    light.name = "Starlight"
    light.light_energy = 1.8
    light.omni_range = 40.0
    light.shadow_enabled = false
    add_child(light)
    light.visible = false
    atmosphere_shell = MeshInstance3D.new()
    atmosphere_shell.name = "AtmosphereShell"
    var sphere := SphereMesh.new()
    sphere.radial_segments = 48
    sphere.rings = 24
    sphere.radius = 1.0
    sphere.height = 2.0
    atmosphere_shell.mesh = sphere
    add_child(atmosphere_shell)
    atmosphere_shell.visible = false

func _sync_appearance() -> void:
    light.visible = data["type"] == "Star"
    light.light_color = Color.from_string(str(data["color"]), Color.WHITE)
    light.light_energy = float(data.get("star_intensity", 1.8))
    var atm: Dictionary = data.get("atmosphere", {})
    atmosphere_shell.visible = (data["type"] == "Planet" or data["type"] == "Moon") and bool(atm.get("enabled", false))
    atmosphere_shell.scale = Vector3.ONE * (1.0 + float(atm.get("thickness", 0.08)))
    var mat := StandardMaterial3D.new()
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    var tint := Color.from_string(str(atm.get("color", "#65b9ec")), Color.CORNFLOWER_BLUE)
    tint.a = 0.17
    mat.albedo_color = tint
    atmosphere_shell.material_override = mat

func set_data(new_data: Dictionary) -> void:
    data = new_data.duplicate(true)
    name = str(data["name"])
    var p: Array = data["position"]
    position = Vector3(float(p[0]), float(p[1]), float(p[2]))
    var r: Array = data["rotation"]
    rotation_degrees = Vector3(float(r[0]), float(r[1]), float(r[2]))
    var heights: Array = data["terrain"]
    elevations.resize(heights.size())
    for i in range(heights.size()):
        elevations[i] = float(heights[i])
    scale = Vector3.ONE * float(data["radius"])
    _sync_appearance()
    _build_mesh()
    set_selected(is_selected)

func get_data() -> Dictionary:
    var result := data.duplicate(true)
    result["position"] = [position.x, position.y, position.z]
    result["rotation"] = [rotation_degrees.x, rotation_degrees.y, rotation_degrees.z]
    result["radius"] = scale.x
    var terrain_data: Array = []
    for height in elevations:
        terrain_data.append(float(height))
    result["terrain"] = terrain_data
    return result

func set_selected(selected: bool) -> void:
    is_selected = selected
    if selection_outline != null:
        selection_outline.visible = selected

func set_property_value(property_name: String, value: Variant) -> void:
    if property_name == "position":
        position = value
    elif property_name == "rotation":
        rotation_degrees = value
    elif property_name == "radius":
        scale = Vector3.ONE * clampf(float(value), 0.15, 30.0)
    else:
        data[property_name] = value
        if property_name in ["color", "type", "star_intensity", "atmosphere"]:
            _sync_appearance()
        if property_name in ["color", "type"]:
            _build_mesh()
    if property_name == "name":
        name = str(value)

func sculpt(direction: Vector3, angular_radius: float, strength: float, tool: String, target_height: float = 0.0) -> bool:
    var topology: Dictionary = Topology.get_geometry()
    var directions: PackedVector3Array = topology["directions"]
    var neighbors: Array = topology["neighbors"]
    var source := elevations.duplicate()
    var min_cos := cos(angular_radius)
    var changed := false
    var unit_direction := direction.normalized()
    for i in range(directions.size()):
        var dot_value := directions[i].dot(unit_direction)
        if dot_value < min_cos:
            continue
        var angle := acos(clampf(dot_value, -1.0, 1.0))
        var x := 1.0 - angle / angular_radius
        var falloff := x * x * (3.0 - 2.0 * x)
        var current := source[i]
        var new_height := current
        if tool == "Raise":
            new_height += strength * falloff
        elif tool == "Lower":
            new_height -= strength * falloff
        elif tool == "Flatten":
            new_height = lerpf(current, target_height, clampf(strength * falloff * 12.0, 0.0, 1.0))
        elif tool == "Smooth":
            var nearby: PackedInt32Array = neighbors[i]
            var mean := 0.0
            for j in nearby:
                mean += source[j]
            mean /= float(maxi(nearby.size(), 1))
            new_height = lerpf(current, mean, clampf(strength * falloff * 12.0, 0.0, 1.0))
        new_height = clampf(new_height, -0.45, 0.75)
        if absf(new_height - current) > 0.0000001:
            elevations[i] = new_height
            changed = true
    if changed:
        data["terrain_dirty"] = true
        _build_mesh()
    return changed

func height_near(direction: Vector3) -> float:
    var directions: PackedVector3Array = Topology.get_geometry()["directions"]
    var best := -2.0
    var closest := 0
    for i in range(directions.size()):
        var score: float = directions[i].dot(direction)
        if score > best:
            best = score
            closest = i
    return elevations[closest]

func generate_terrain(seed: int, amplitude: float, force: bool = false) -> bool:
    if bool(data.get("terrain_dirty", false)) and not force:
        return false
    if data["type"] == "Star":
        return false
    var random := RandomNumberGenerator.new()
    random.seed = seed
    var topology: Dictionary = Topology.get_geometry()
    var neighbors: Array = topology["neighbors"]
    var values := PackedFloat32Array()
    values.resize(elevations.size())
    for i in range(values.size()):
        values[i] = random.randf_range(-1.0, 1.0)
    # Deterministic neighborhood blending removes independent-vertex spikes.
    for pass_index in range(3):
        var source := values.duplicate()
        for i in range(values.size()):
            var total: float = source[i] * 2.0
            var adjacent: PackedInt32Array = neighbors[i]
            for neighbor in adjacent:
                total += source[neighbor]
            values[i] = total / float(2 + adjacent.size())
    for i in range(elevations.size()):
        elevations[i] = clampf(values[i] * amplitude * 2.0, -0.45, 0.75)
    data["generation"] = {"seed": seed, "amplitude": amplitude, "applied": true}
    data["terrain_dirty"] = false
    _build_mesh()
    return true

func _build_mesh() -> void:
    if surface == null:
        return
    var topology: Dictionary = Topology.get_geometry()
    var directions: PackedVector3Array = topology["directions"]
    var indices: PackedInt32Array = topology["indices"]
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var colors := PackedColorArray()
    vertices.resize(directions.size())
    normals.resize(directions.size())
    colors.resize(directions.size())
    var body_color := Color.from_string(str(data["color"]), Color(0.4, 0.8, 0.95))
    maximum_elevation = 0.0
    for i in range(directions.size()):
        var elevation := elevations[i]
        maximum_elevation = maxf(maximum_elevation, elevation)
        vertices[i] = directions[i] * (1.0 + elevation)
        var tint := 0.86 + clampf(elevation, -0.4, 0.5) * 0.65
        colors[i] = Color(clampf(body_color.r * tint, 0.0, 1.0), clampf(body_color.g * tint, 0.0, 1.0), clampf(body_color.b * tint, 0.0, 1.0), 1.0)
    for i in range(0, indices.size(), 3):
        var a := indices[i]
        var b := indices[i + 1]
        var c := indices[i + 2]
        var normal := (vertices[b] - vertices[a]).cross(vertices[c] - vertices[a]).normalized()
        normals[a] += normal
        normals[b] += normal
        normals[c] += normal
    for i in range(normals.size()):
        normals[i] = normals[i].normalized()
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_COLOR] = colors
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = float(data.get("roughness", 0.89))
    if data["type"] == "Star":
        material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        material.emission_enabled = true
        material.emission = body_color
        material.emission_energy_multiplier = 1.25
        light.light_color = body_color
    mesh.surface_set_material(0, material)
    surface.mesh = mesh

func _make_selection_outline() -> void:
    var ring_mesh := ImmediateMesh.new()
    var outline_material := StandardMaterial3D.new()
    outline_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    outline_material.albedo_color = Color(0.27, 0.94, 0.99, 0.8)
    outline_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    outline_material.no_depth_test = true
    ring_mesh.surface_begin(Mesh.PRIMITIVE_LINES, outline_material)
    var segments := 72
    for axis in range(3):
        for i in range(segments):
            var a := float(i) * TAU / float(segments)
            var b := float(i + 1) * TAU / float(segments)
            var start := Vector3(cos(a), sin(a), 0.0) * 1.13
            var end := Vector3(cos(b), sin(b), 0.0) * 1.13
            if axis == 1:
                start = Vector3(start.x, 0.0, start.y)
                end = Vector3(end.x, 0.0, end.y)
            elif axis == 2:
                start = Vector3(0.0, start.x, start.y)
                end = Vector3(0.0, end.x, end.y)
            ring_mesh.surface_add_vertex(start)
            ring_mesh.surface_add_vertex(end)
    ring_mesh.surface_end()
    selection_outline.mesh = ring_mesh
    selection_outline.visible = false
