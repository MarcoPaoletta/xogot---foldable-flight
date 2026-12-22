extends Control
## Portrait phones get a friendly nudge.

@onready var icon: Control = $Icon


func _process(_delta: float) -> void:
	var s := get_viewport_rect().size
	visible = s.y > s.x
	if visible:
		icon.pivot_offset = icon.size * 0.5
		icon.rotation = -PI * 0.5 * clampf(sin(Time.get_ticks_msec() * 0.002) * 1.6 + 0.5, 0.0, 1.0)
