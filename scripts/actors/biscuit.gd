class_name Biscuit
extends CharacterBody3D
## The player: camera relative walking inside the island's edge.

@export var speed: float = 6.2
@export var turn_rate: float = 14.0
## Walkable outline of the island in world X and Z.
@export var walk_area: PackedVector2Array = PackedVector2Array([])

var control_enabled := false
var stick := Vector2.ZERO
var camera_yaw := 0.0
var auto_target := Vector3.INF
var _step_time := 0.0

@onready var rabbit: Rabbit = $Rabbit


func _ready() -> void:
	# the scene may turn this node to pose Biscuit; facing lives on the rabbit, so yaw means world yaw
	rabbit.rotation.y += rotation.y
	rotation.y = 0.0


func _physics_process(delta: float) -> void:
	var input := Vector2.ZERO
	if control_enabled:
		input = stick
		var keys := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
		if keys.length() > input.length():
			input = keys
	var dir := Vector3(input.x, 0, input.y).rotated(Vector3.UP, camera_yaw)
	if auto_target != Vector3.INF:
		var to := auto_target - global_position
		to.y = 0.0
		if to.length() < 0.25:
			auto_target = Vector3.INF
		else:
			dir = to.normalized()
	var want := dir * speed
	velocity.x = lerpf(velocity.x, want.x, 1.0 - exp(-12.0 * delta))
	velocity.z = lerpf(velocity.z, want.z, 1.0 - exp(-12.0 * delta))
	velocity.y = velocity.y - 22.0 * delta if not is_on_floor() else -0.1
	move_and_slide()
	_keep_on_island()
	var flat := Vector2(velocity.x, velocity.z).length()
	if dir.length() > 0.1:
		var yaw := atan2(dir.x, dir.z)
		rabbit.rotation.y = lerp_angle(rabbit.rotation.y, yaw, 1.0 - exp(-turn_rate * delta))
	if control_enabled or auto_target != Vector3.INF:
		if flat > 0.6:
			rabbit.play("Run", 0.25, clampf(flat / speed, 0.6, 1.1))
			_step_time -= delta
			if _step_time <= 0.0:
				_step_time = 0.28
				Audio.play("step", 0.12, -8.0)
		else:
			rabbit.play("Idle", 0.35)


func _keep_on_island() -> void:
	if walk_area.size() < 3:
		return
	var p := Vector2(global_position.x, global_position.z)
	if Geometry2D.is_point_in_polygon(p, walk_area):
		return
	var best := p
	var dist := 1e9
	for i in walk_area.size():
		var q := Geometry2D.get_closest_point_to_segment(p, walk_area[i], walk_area[(i + 1) % walk_area.size()])
		if p.distance_to(q) < dist:
			dist = p.distance_to(q)
			best = q
	global_position.x = best.x
	global_position.z = best.y


func teleport(pos: Vector3, yaw: float) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	auto_target = Vector3.INF
	rabbit.rotation.y = yaw
	reset_physics_interpolation()


func face(point: Vector3) -> void:
	var to := point - global_position
	rabbit.rotation.y = atan2(to.x, to.z)
