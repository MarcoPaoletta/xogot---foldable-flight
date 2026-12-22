class_name Specialist
extends Node3D
## A paper engineer: idles, waves when Biscuit is near, and shows a hologram of their plane.

@export_range(0, 2) var index: int = 0
@export var blend_time: float = 0.75
@export var near_distance: float = 4.5

var _anim: AnimationPlayer
var _cooldown := 0.0
var _time := 0.0

@onready var model: Node3D = $Model
@onready var hologram: PaperPlane = $Hologram
var player: Node3D


func _ready() -> void:
	_anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for n in ["Idle", "Walk", "Run"]:
		_anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_anim.play("Idle")
	_anim.seek(index * 0.7, true)
	_anim.animation_finished.connect(func(_n: StringName) -> void: _anim.play("Idle", blend_time))
	_show_design.call_deferred()


func _show_design() -> void:
	hologram.set_design(Game.blueprints[index].build().serialize())


func _process(delta: float) -> void:
	_time += delta
	_cooldown -= delta
	hologram.position.y = 2.9 + sin(_time * 1.7 + index) * 0.12
	hologram.rotation.y += delta * 0.7
	if player and _cooldown <= 0.0 and player.global_position.distance_to(global_position) < near_distance:
		_cooldown = 6.0
		cheer()


func cheer() -> void:
	_anim.play("Special", 0.3)
