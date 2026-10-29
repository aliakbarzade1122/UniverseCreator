class_name OrbitSolver
extends RefCounted
## Kinematic two-body Keplerian ellipses, with child orbits evaluated after parents.

static func location(parent_position: Vector3, orbit: Dictionary) -> Vector3:
    var eccentricity: float = float(orbit["eccentricity"])
    var anomaly: float = deg_to_rad(float(orbit["phase"]))
    var eccentric_anomaly: float = anomaly
    for i in range(10):
        var correction: float = (eccentric_anomaly - eccentricity * sin(eccentric_anomaly) - anomaly) / (1.0 - eccentricity * cos(eccentric_anomaly))
        eccentric_anomaly -= correction
        if absf(correction) < 0.0000000001:
            break
    var semimajor: float = float(orbit["radius"])
    var flat: Vector3 = Vector3(semimajor * (cos(eccentric_anomaly) - eccentricity), 0.0,
        semimajor * sqrt(1.0 - eccentricity * eccentricity) * sin(eccentric_anomaly))
    return parent_position + flat.rotated(Vector3.RIGHT, deg_to_rad(float(orbit["inclination"])))

static func apply(bodies: Array, delta: float) -> void:
    var by_id: Dictionary = {}
    for body in bodies:
        by_id[int(body.data["id"])] = body
    var resolved: Dictionary = {}
    for body in bodies:
        _resolve(body, by_id, resolved, delta)

static func _resolve(body: CelestialBody, by_id: Dictionary, resolved: Dictionary, delta: float) -> void:
    var object_id: int = int(body.data["id"])
    if resolved.has(object_id):
        return
    var orbit: Dictionary = body.data["orbit"]
    if orbit["mode"] == "Kepler" and by_id.has(int(orbit["parent_id"])):
        var parent: CelestialBody = by_id[int(orbit["parent_id"])]
        _resolve(parent, by_id, resolved, delta)
        if delta != 0.0:
            orbit["phase"] = fposmod(float(orbit["phase"]) + 360.0 * delta / float(orbit["period"]) * float(orbit["direction"]), 360.0)
        body.position = location(parent.position, orbit)
    resolved[object_id] = true
