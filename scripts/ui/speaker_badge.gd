extends JuiceButton
## Shows the mute state while developing; tap or press M.


func _ready() -> void:
	super()
	visible = OS.is_debug_build()
	pressed.connect(Audio.toggle_mute)
	Audio.mute_changed.connect(_show)
	_show(Audio.muted)


func _show(muted: bool) -> void:
	($Icon as Icon).kind = "speaker_off" if muted else "speaker_on"
