## Keeps the on screen controls clear of the notch, the Dynamic Island and the home indicator.
## Each listed control keeps its authored offsets; an edge anchored to a side of the screen
## steps in by that side's inset. In the browser Safari already lays the page out inside the
## safe area, so there is nothing to do there.
extends Node

@export var targets: Array[NodePath] = []
## Left, top, right, bottom in canvas pixels. Non zero only to rehearse a device on the desktop.
@export var rehearsal: Vector4 = Vector4.ZERO

var _authored := {}


func _ready() -> void:
	get_viewport().size_changed.connect(apply)
	apply()


func insets() -> Vector4:
	if rehearsal != Vector4.ZERO or not OS.has_feature("mobile"):
		return rehearsal
	var window := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area())
	if window.x <= 0.0 or safe.size.x <= 0.0:
		return Vector4.ZERO
	var scale := get_viewport().get_visible_rect().size / window
	return Vector4(
		maxf(safe.position.x, 0.0) * scale.x,
		maxf(safe.position.y, 0.0) * scale.y,
		maxf(window.x - safe.end.x, 0.0) * scale.x,
		maxf(window.y - safe.end.y, 0.0) * scale.y)


## Slides one listed control sideways for a screen whose layout needs its corner.
func shift(control: Control, dx: float) -> void:
	if not _authored.has(control):
		apply()
	if _authored.has(control):
		_authored[control][0] += dx
		_authored[control][2] += dx
		apply()


func apply() -> void:
	var inset := insets()
	for path in targets:
		var control := get_node_or_null(path) as Control
		if control == null:
			continue
		if not _authored.has(control):
			_authored[control] = [control.offset_left, control.offset_top, control.offset_right, control.offset_bottom]
		var base: Array = _authored[control]
		control.offset_left = base[0] + _step(control.anchor_left, inset.x, inset.z)
		control.offset_top = base[1] + _step(control.anchor_top, inset.y, inset.w)
		control.offset_right = base[2] + _step(control.anchor_right, inset.x, inset.z)
		control.offset_bottom = base[3] + _step(control.anchor_bottom, inset.y, inset.w)


func _step(anchor: float, near: float, far: float) -> float:
	if anchor <= 0.01:
		return near
	if anchor >= 0.99:
		return -far
	return 0.0
