class_name FlightHud
extends Screen
## Coins, the road to the heart, and one finger steering anywhere on the lower part.

var steer := 0.0
var _finger := -1
var _start := 0.0

@onready var bar: DistanceBar = $Distance
@onready var hint: Control = $SteerHint


func reset(best: float) -> void:
	steer = 0.0
	_finger = -1
	bar.reset(best)
	hint.visible = true
	hint.modulate.a = 1.0
	var t := create_tween()
	t.tween_interval(2.6)
	t.tween_property(hint, "modulate:a", 0.0, 0.5)


func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and _finger < 0 and t.position.y > size.y * 0.3:
			_finger = t.index
			_start = t.position.x
		elif not t.pressed and t.index == _finger:
			_finger = -1
			steer = 0.0
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == _finger:
		var d := (event as InputEventScreenDrag).position.x - _start
		steer = clampf(d / (size.x * 0.25), -1.0, 1.0)


func _process(_delta: float) -> void:
	if not is_open:
		return
	var keys := Input.get_axis(&"move_left", &"move_right")
	if _finger < 0:
		steer = keys
