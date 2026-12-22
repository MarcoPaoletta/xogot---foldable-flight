@tool
class_name Rabbit
extends Node3D
## A plush rabbit: blended clips from its pack and a few body gestures.

const PREFIX := "CharacterArmature|CharacterArmature|CharacterArmature|"
const LOOPED := ["Idle", "Walk", "Run", "Wave", "Sitting_Idle", "Idle_Holding", "Jump_Idle"]

@export var blend_time: float = 0.75
@export var start_clip: String = "Idle"
## Recolour of the outfit; empty keeps the pack texture.
@export var body_material: Material

var clip := ""
var _anim: AnimationPlayer
var _gesture: Tween

@onready var model: Node3D = $Model


func _ready() -> void:
	if body_material:
		var body := model.find_child("Rabbit", true, false) as MeshInstance3D
		if body:
			body.material_override = body_material
	if Engine.is_editor_hint():
		return
	_anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for n in LOOPED:
		if _anim.has_animation(PREFIX + n):
			_anim.get_animation(PREFIX + n).loop_mode = Animation.LOOP_LINEAR
	play(start_clip, 0.0)


func play(name_in: String, blend: float = -1.0, speed: float = 1.0) -> void:
	if not _anim:
		return
	_anim.speed_scale = speed
	if clip == name_in and _anim.is_playing():
		return
	clip = name_in
	_anim.play(PREFIX + name_in, blend_time if blend < 0.0 else blend)


## A soft squash, for sighs, landings and surprises.
func squash(amount: float = 0.12, time: float = 0.5) -> void:
	if _gesture:
		_gesture.kill()
	_gesture = create_tween()
	_gesture.tween_property(self, "scale", Vector3(1.0 + amount * 0.6, 1.0 - amount, 1.0 + amount * 0.6), time * 0.35).set_trans(Tween.TRANS_SINE)
	_gesture.tween_property(self, "scale", Vector3.ONE, time * 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hop(height: float = 0.5, time: float = 0.45) -> void:
	var t := create_tween()
	t.tween_property(model, "position:y", height, time * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(model, "position:y", 0.0, time * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(squash.bind(0.1, 0.3))
