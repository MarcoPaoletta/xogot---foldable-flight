class_name Fader
extends ColorRect
## Soft cross fades between places. Blocks touches while covered.

var covered := false
var _tween: Tween


func _ready() -> void:
	visible = false
	modulate.a = 0.0


func cover(time: float = 0.35) -> void:
	visible = true
	covered = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	if _tween:
		_tween.kill()
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(self, "modulate:a", 1.0, time).set_trans(Tween.TRANS_SINE)
	await _tween.finished


func reveal(time: float = 0.45) -> void:
	covered = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _tween:
		_tween.kill()
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(self, "modulate:a", 0.0, time).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(hide)
