extends JuiceButton
## Shows the mute state while developing; tap or press M.


var _aside := false


## The fold screen keeps its portrait in this corner.
func step_aside(on: bool) -> void:
	if on == _aside:
		return
	_aside = on
	get_parent().get_node("SafeArea").call("shift", self, -180.0 if on else 180.0)


func _ready() -> void:
	add_to_group("speaker_badge")
	super()
	visible = OS.is_debug_build()
	pressed.connect(Audio.toggle_mute)
	Audio.mute_changed.connect(_show)
	_show(Audio.muted)


func _show(muted: bool) -> void:
	($Icon as Icon).kind = "speaker_off" if muted else "speaker_on"
