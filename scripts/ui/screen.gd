class_name Screen
extends Control
## Base of every panel and screen: it never snaps in or out.

@export var fade_time: float = 0.28
@export var slide: Vector2 = Vector2.ZERO

var is_open := false
var _fade: Tween
var _home := Vector2.ZERO
var _has_home := false


func open() -> void:
	if not _has_home:
		_home = position
		_has_home = true
	if _fade:
		_fade.kill()
	is_open = true
	visible = true
	modulate.a = 0.0
	position = _home + slide
	_fade = create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_fade.tween_property(self, "modulate:a", 1.0, fade_time)
	_fade.tween_property(self, "position", _home, fade_time * 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close() -> void:
	if not is_open:
		visible = false
		return
	is_open = false
	if _fade:
		_fade.kill()
	_fade = create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_fade.tween_property(self, "modulate:a", 0.0, fade_time)
	_fade.tween_property(self, "position", _home + slide, fade_time)
	_fade.chain().tween_callback(hide)
