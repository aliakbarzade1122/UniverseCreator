class_name GravitySolver
extends RefCounted
## Opt-in soft-body gravity for free entities only. Prescribed orbital paths use OrbitSolver.

const G := 0.12
const SOFTENING_SQUARED := 0.35
const MAX_SPEED := 50.0

static func advance(bodies: Array, delta: float, gravity_scale: float) -> void:
    if delta <= 0.0:
        return
    var accelerations: Array = []
    for body in bodies:
        accelerations.append(Vector3.ZERO)
    if gravity_scale > 0.0:
        for i in range(bodies.size()):
            var first: CelestialBody = bodies[i]
            for j in range(i + 1, bodies.size()):
                var second: CelestialBody = bodies[j]
                var separation: Vector3 = second.position - first.position
                var r_sq: float = separation.length_squared() + SOFTENING_SQUARED
                var factor: float = G * gravity_scale * delta / (r_sq * sqrt(r_sq))
                if not bool(first.data["fixed"]) and first.data["orbit"]["mode"] == "None":
                    accelerations[i] += separation * factor * float(second.data["mass"])
                if not bool(second.data["fixed"]) and second.data["orbit"]["mode"] == "None":
                    accelerations[j] -= separation * factor * float(first.data["mass"])
    for i in range(bodies.size()):
        var body: CelestialBody = bodies[i]
        if not bool(body.data["fixed"]) and body.data["orbit"]["mode"] == "None":
            var velocity_data: Array = body.data["velocity"]
            var velocity: Vector3 = Vector3(float(velocity_data[0]), float(velocity_data[1]), float(velocity_data[2])) + accelerations[i]
            velocity = velocity.limit_length(MAX_SPEED)
            body.position += velocity * delta
            body.data["velocity"] = [velocity.x, velocity.y, velocity.z]
        var spin_speed: float = float(body.data.get("spin", 0.0))
        if not is_zero_approx(spin_speed):
            body.rotate_y(deg_to_rad(spin_speed * delta))
