class_name TerrainTopology
extends RefCounted
## Shared normalized icosphere geometry; each body stores only per-vertex elevations.
## Fixed topology in v0.1 allows forward-compatible per-vertex terrain serialization.

const SUBDIVISIONS := 3
static var _geometry: Dictionary = {}

static func get_geometry() -> Dictionary:
    if not _geometry.is_empty():
        return _geometry
    var t := (1.0 + sqrt(5.0)) / 2.0
    var verts: Array[Vector3] = [
        Vector3(-1,t,0), Vector3(1,t,0), Vector3(-1,-t,0), Vector3(1,-t,0),
        Vector3(0,-1,t), Vector3(0,1,t), Vector3(0,-1,-t), Vector3(0,1,-t),
        Vector3(t,0,-1), Vector3(t,0,1), Vector3(-t,0,-1), Vector3(-t,0,1)
    ]
    for i in range(verts.size()):
        verts[i] = verts[i].normalized()
    var indices := PackedInt32Array([
        0,11,5, 0,5,1, 0,1,7, 0,7,10, 0,10,11,
        1,5,9, 5,11,4, 11,10,2, 10,7,6, 7,1,8,
        3,9,4, 3,4,2, 3,2,6, 3,6,8, 3,8,9,
        4,9,5, 2,4,11, 6,2,10, 8,6,7, 9,8,1
    ])
    for level in range(SUBDIVISIONS):
        var mids: Dictionary = {}
        var refined := PackedInt32Array()
        for face in range(0, indices.size(), 3):
            var a := indices[face]
            var b := indices[face + 1]
            var c := indices[face + 2]
            var ab := _midpoint(a, b, verts, mids)
            var bc := _midpoint(b, c, verts, mids)
            var ca := _midpoint(c, a, verts, mids)
            refined.append_array(PackedInt32Array([
                a, ab, ca, b, bc, ab, c, ca, bc, ab, bc, ca
            ]))
        indices = refined
    var links: Array = []
    for i in range(verts.size()):
        links.append({})
    for face in range(0, indices.size(), 3):
        var a := indices[face]
        var b := indices[face + 1]
        var c := indices[face + 2]
        links[a][b] = true
        links[a][c] = true
        links[b][a] = true
        links[b][c] = true
        links[c][a] = true
        links[c][b] = true
    var neighbors: Array = []
    for link in links:
        var adjacent := PackedInt32Array()
        for index in link.keys():
            adjacent.append(index)
        neighbors.append(adjacent)
    _geometry = {"directions": PackedVector3Array(verts), "indices": indices, "neighbors": neighbors}
    return _geometry

static func vertex_count() -> int:
    return get_geometry()["directions"].size()

static func _midpoint(a: int, b: int, verts: Array[Vector3], mids: Dictionary) -> int:
    var key := "%d:%d" % [mini(a,b), maxi(a,b)]
    if mids.has(key):
        return mids[key]
    var index := verts.size()
    verts.append((verts[a] + verts[b]).normalized())
    mids[key] = index
    return index
