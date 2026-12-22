class_name JuiceButton
extends Button
## Every button of the game: grows on hover, squashes on press, pops.

@export var press_sound: String = "ui"
@export var hover_scale: float = 1.06
@export var press_scale: float = 0.94

var _tween: Tween


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	resized.connect(_center)
	_center()
	mouse_entered.connect(_to.bind(hover_scale, 0.12))
	mouse_exited.connect(_to.bind(1.0, 0.15))
	button_down.connect(_to.bind(press_scale, 0.07))
	button_up.connect(_to.bind(1.0, 0.22))
	pressed.connect(func() -> void: Audio.play(press_sound, 0.04))


func _center() -> void:
	pivot_offset = size * 0.5


func _to(value: float, time: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(self, "scale", Vector2.ONE * value, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func nudge() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ONE * 1.14, 0.12)
	t.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
