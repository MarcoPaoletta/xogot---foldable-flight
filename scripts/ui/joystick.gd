class_name Joystick
extends Control
## Fixed at the bottom left; jumps under the left thumb and goes home on release.

@export var radius: float = 130.0
@export var knob_radius: float = 62.0
@export var home: Vector2 = Vector2(250, -240)

var value := Vector2.ZERO
var active := false
var _finger := -1
var _center := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func home_pos() -> Vector2:
	return Vector2(home.x, size.y + home.y)


func set_active(on: bool) -> void:
	active = on
	if not on:
		_release()
	create_tween().tween_property(self, "modulate:a", 1.0 if on else 0.0, 0.2)


func _release() -> void:
	_finger = -1
	value = Vector2.ZERO
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		var local := t.position - global_position
		if t.pressed and _finger < 0 and local.x < size.x / 3.0 and local.y > size.y * 0.3:
			_finger = t.index
			_center = local
			value = Vector2.ZERO
			queue_redraw()
		elif not t.pressed and t.index == _finger:
			_release()
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == _finger:
		var d := (event as InputEventScreenDrag).position - global_position - _center
		value = d.limit_length(radius) / radius
		queue_redraw()


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	var c := _center if _finger >= 0 else home_pos()
	draw_circle(c + Vector2(0, 6), radius, Color(0.2, 0.15, 0.35, 0.16), true, -1.0, true)
	draw_circle(c, radius, Color(1, 1, 1, 0.38), true, -1.0, true)
	draw_arc(c, radius, 0, TAU, 64, Color(1, 1, 1, 0.9), 7.0, true)
	var k := c + value * radius
	draw_circle(k + Vector2(0, 7), knob_radius, Color(0.2, 0.15, 0.35, 0.22), true, -1.0, true)
	draw_circle(k, knob_radius, Color("#ffffff"), true, -1.0, true)
	draw_circle(k, knob_radius * 0.5, Color("#c9b3f2"), true, -1.0, true)
