class_name Obstacle
extends Node3D
## A bird flock or a floating rock in the flight lane. A touch costs speed, never the flight.

@export var radius: float = 1.3
## Sideways sweep in metres and its speed. Zero for rocks.
@export var sweep: float = 0.0
@export var sweep_speed: float = 0.7
@export var bob: float = 0.3
@export var burst: PackedScene
@export var sound: String = "boing"

var hit := false
var _home := Vector3.ZERO
var _time := 0.0


func _ready() -> void:
	_home = position
	# a flock is two dozen small parts: no shadows, and nothing drawn until it is close enough to read
	for node in find_children("*", "GeometryInstance3D", true, false):
		var part := node as GeometryInstance3D
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.visibility_range_end = 70.0
	_time = position.z * 0.31


## Sets the obstacle on the altitude of the coming flight.
func arrange(y: float) -> void:
	_home.y = y
	hit = false


func _process(delta: float) -> void:
	_time += delta
	var x := _home.x + sin(_time * sweep_speed) * sweep
	position = Vector3(x, _home.y + sin(_time * 1.9) * bob, _home.z)
	var heading := 1.0 if cos(_time * sweep_speed) >= 0.0 else -1.0
	for child in get_children():
		var bird := child as Node3D
		if bird and bird.has_node("Model"):
			bird.rotation.y = lerp_angle(bird.rotation.y, heading * PI * 0.5, 1.0 - exp(-6.0 * delta))
			var model := bird.get_node("Model")
			var flap := sin(_time * 14.0 + bird.position.x * 3.0) * 0.7
			var wl := model.find_child("WingL", true, false) as Node3D
			var wr := model.find_child("WingR", true, false) as Node3D
			if wl:
				wl.rotation.z = -flap
			if wr:
				wr.rotation.z = flap
