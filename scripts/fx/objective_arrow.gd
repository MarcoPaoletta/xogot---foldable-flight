class_name ObjectiveArrow
extends Node3D
## Bounces above whatever is worth doing next.

var goal := Vector3.ZERO
var _time := 0.0
var _shown := false

@onready var model: Node3D = $Model
@onready var ring: Node3D = $Ring


func point_at(at: Vector3, height: float = 2.6) -> void:
	goal = at + Vector3.UP * height
	ring.position.y = -height + 0.08
	if not _shown:
		_shown = true
		global_position = goal
		visible = true
		scale = Vector3.ONE * 0.2
		create_tween().tween_property(self, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func stop() -> void:
	_shown = false
	visible = false


func _process(delta: float) -> void:
	if not _shown:
		return
	_time += delta
	global_position = global_position.lerp(goal, 1.0 - exp(-10.0 * delta))
	model.position.y = absf(sin(_time * 3.6)) * 0.5
	model.rotation.y = _time * 2.0
	ring.scale = Vector3.ONE * (1.0 + 0.12 * sin(_time * 7.2))
