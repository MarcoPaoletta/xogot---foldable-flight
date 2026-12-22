class_name PortraitView
extends TextureRect
## Biscuit cheering in a little round window: frames rendered from our own 3D rabbit.

const FRAMES := {
	"Idle": [preload("res://assets/own/ui/portrait/idle_0.png"), preload("res://assets/own/ui/portrait/idle_1.png")],
	"Yes": [preload("res://assets/own/ui/portrait/yes_0.png"), preload("res://assets/own/ui/portrait/yes_1.png"),
		preload("res://assets/own/ui/portrait/yes_2.png"), preload("res://assets/own/ui/portrait/yes_3.png")],
	"Wave": [preload("res://assets/own/ui/portrait/wave_0.png"), preload("res://assets/own/ui/portrait/wave_1.png"),
		preload("res://assets/own/ui/portrait/wave_2.png"), preload("res://assets/own/ui/portrait/wave_3.png")],
}

@export var idle_rate: float = 1.6
@export var cheer_rate: float = 8.0

var clip := "Idle"
var _time := 0.0
var _hop: Tween


func _ready() -> void:
	texture = FRAMES["Idle"][0]
	pivot_offset = size * 0.5


func _process(delta: float) -> void:
	_time += delta
	var frames: Array = FRAMES[clip]
	var rate := idle_rate if clip == "Idle" else cheer_rate
	texture = frames[int(_time * rate) % frames.size()]


func play(name_in: String, _blend: float = 0.0) -> void:
	if clip == name_in or not FRAMES.has(name_in):
		return
	clip = name_in
	_time = 0.0


## A happy bounce of the whole window, with the wave.
func hop(height: float = 0.5) -> void:
	play("Wave")
	pivot_offset = size * 0.5
	if _hop:
		_hop.kill()
	scale = Vector2.ONE
	_hop = create_tween()
	_hop.tween_property(self, "scale", Vector2.ONE * (1.0 + 0.18 * height), 0.14).set_trans(Tween.TRANS_SINE)
	_hop.tween_property(self, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
