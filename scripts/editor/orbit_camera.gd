class_name OrbitCamera
extends Node3D
## Camera motion deliberately independent of gameplay and UI controls.

var camera: Camera3D
var focus_point := Vector3.ZERO
var yaw := 0.55
var pitch := -0.27
var distance := 17.0

func _ready() -> void:
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 58.0
    camera.near = 0.04
    camera.far = 100000.0
    add_child(camera)
    update_camera()

func update_camera() -> void:
    var offset := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch))
    camera.position = focus_point + offset * distance
    camera.look_at(focus_point, Vector3.UP)

func orbit(mouse_motion: Vector2) -> void:
    yaw -= mouse_motion.x * 0.005
    pitch = clampf(pitch - mouse_motion.y * 0.005, -1.48, 1.48)
    update_camera()

func pan(mouse_motion: Vector2) -> void:
    var scale_factor := distance * 0.00135
    focus_point += (camera.global_transform.basis.x * -mouse_motion.x + camera.global_transform.basis.y * mouse_motion.y) * scale_factor
    update_camera()

func zoom(direction: float) -> void:
    distance = clampf(distance * pow(0.85, direction), 0.5, 8000.0)
    update_camera()

func focus_on(target: Vector3, radius: float) -> void:
    focus_point = target
    distance = maxf(radius * 4.8, 2.5)
    update_camera()

func project_cursor(screen_pos: Vector2) -> Dictionary:
    return {"origin": camera.project_ray_origin(screen_pos), "direction": camera.project_ray_normal(screen_pos).normalized()}
