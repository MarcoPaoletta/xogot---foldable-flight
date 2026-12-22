class_name CameraDirector
extends Camera3D
## The one camera of the game. It follows, chases and tweens between the authored viewpoints.

enum Mode { FIXED, FOLLOW, FLIGHT, FOLD }

@export var follow_offset: Vector3 = Vector3(0, 8.2, 10.5)
@export var follow_yaw_deg: float = 27.0
@export var follow_fov: float = 44.0
@export var chase_offset: Vector3 = Vector3(0, 2.0, 4.7)

var mode: int = Mode.FIXED
var target: Node3D
var trauma := 0.0
var drift_amount := 0.0

var _tween: Tween
var _blend := 1.0
var _from := Transform3D.IDENTITY
var _from_fov := 44.0
var _to := Transform3D.IDENTITY
var _to_fov := 44.0
var _time := 0.0
var _noise := FastNoiseLite.new()


func _ready() -> void:
	_noise.frequency = 2.2


func follow_transform() -> Transform3D:
	var yaw := deg_to_rad(follow_yaw_deg)
	var at := target.global_position + Vector3.UP * 1.0
	var pos := at + follow_offset.rotated(Vector3.UP, yaw)
	return Transform3D(Basis.IDENTITY, pos).looking_at(at, Vector3.UP)


## Glides to a viewpoint. time 0 cuts.
func to_view(xform: Transform3D, view_fov: float, time: float = 1.0) -> void:
	mode = Mode.FIXED
	_start_blend(time)
	_to = xform
	_to_fov = view_fov
	if time <= 0.0:
		global_transform = xform
		fov = view_fov


func to_marker(marker: Camera3D, time: float = 1.0) -> void:
	to_view(marker.global_transform, marker.fov, time)


func follow(node: Node3D, time: float = 0.8) -> void:
	target = node
	_start_blend(time)
	mode = Mode.FOLLOW


func chase(node: Node3D, time: float = 0.7) -> void:
	target = node
	_start_blend(time)
	mode = Mode.FLIGHT


func _start_blend(time: float) -> void:
	if _tween:
		_tween.kill()
	_from = global_transform
	_from_fov = fov
	_blend = 0.0 if time > 0.0 else 1.0
	if time > 0.0:
		_tween = create_tween()
		_tween.tween_property(self, "_blend", 1.0, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func shake(amount: float) -> void:
	trauma = minf(1.0, trauma + amount)


func _process(delta: float) -> void:
	_time += delta
	var goal := _to
	var goal_fov := _to_fov
	match mode:
		Mode.FOLLOW:
			goal = follow_transform()
			goal_fov = follow_fov
		Mode.FLIGHT:
			var pos := target.global_position
			var lane: float = pos.x * 0.82 + target.get_parent().global_position.x * 0.18
			var eye := Vector3(lane, pos.y + chase_offset.y, pos.z + chase_offset.z)
			goal = Transform3D(Basis.IDENTITY, eye).looking_at(pos + Vector3(0, 0.35, -4.2), Vector3.UP)
			var director := target.get_parent() as FlightDirector
			goal_fov = 56.0 + clampf((director.speed_now() - 8.0) / 10.0, 0.0, 1.0) * 12.0 if director.flying else 56.0
	if _blend < 1.0:
		global_transform = _from.interpolate_with(goal, _blend)
		fov = lerpf(_from_fov, goal_fov, _blend)
	else:
		global_transform = goal
		fov = goal_fov
	if drift_amount > 0.0:
		h_offset = sin(_time * 0.31) * drift_amount
		v_offset = sin(_time * 0.23) * drift_amount * 0.6
	else:
		h_offset = 0.0
		v_offset = 0.0
	if trauma > 0.0:
		trauma = maxf(0.0, trauma - delta * 1.8)
		var k := trauma * trauma * 0.35
		h_offset += _noise.get_noise_1d(_time * 40.0) * k
		v_offset += _noise.get_noise_1d(_time * 40.0 + 50.0) * k
