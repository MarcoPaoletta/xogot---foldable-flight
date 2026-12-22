class_name Fan
extends Node3D
## The giant fan: idles, spins up on launch and grows with every level.

@export var idle_turns: float = 0.2
@export var launch_turns: float = 4.0
@export var spin_up_time: float = 0.6
@export var base_scale: float = 4.4
@export var cage_bright: Material

var turns := 0.2
var _spin: Tween

@onready var head: Node3D = $Head
@onready var model: Node3D = $Head/Model
@onready var blur: MeshInstance3D = $Head/Model/Blur
@onready var ring2: Node3D = $Head/Model/OuterRing
@onready var gold: Node3D = $Head/Model/GoldRim
@onready var sparkles: CPUParticles3D = $Head/Model/Sparkles
@onready var wind: CPUParticles3D = $Head/Wind
@onready var leaves: CPUParticles3D = $Head/Leaves
var _blades: Node3D
var _cage: MeshInstance3D


func _ready() -> void:
	turns = idle_turns
	_blades = model.find_child("Blades", true, false)
	_cage = model.find_child("Cage", true, false)
	set_level(0, false)
	calm()
	RenderingServer.global_shader_parameter_set(&"wind_origin", global_position)


func _process(delta: float) -> void:
	_blades.rotate_object_local(Vector3.BACK, -turns * TAU * delta)
	var gust := clampf((turns - idle_turns) / (launch_turns - idle_turns), 0.0, 1.0)
	RenderingServer.global_shader_parameter_set(&"wind_strength", gust)


func set_level(level: int, celebrate: bool = true) -> void:
	var s: float = base_scale * Game.ECONOMY.fan_scale[level]
	ring2.visible = level >= 2
	gold.visible = level >= 3
	sparkles.emitting = level >= 3
	_cage.material_override = cage_bright if level >= 1 else null
	var y := s * 0.47
	if celebrate:
		var t := create_tween().set_parallel()
		t.tween_property(model, "scale", Vector3.ONE * s, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(head, "position:y", y, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		model.scale = Vector3.ONE * s
		head.position.y = y


func blast() -> void:
	if _spin:
		_spin.kill()
	_spin = create_tween().set_parallel()
	_spin.tween_property(self, "turns", launch_turns, spin_up_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	blur.visible = true
	blur.transparency = 1.0
	_spin.tween_property(blur, "transparency", 0.35, spin_up_time)
	wind.emitting = true
	leaves.emitting = true
	Audio.play("fan", 0.0)


func calm() -> void:
	if _spin:
		_spin.kill()
	wind.emitting = false
	leaves.emitting = false
	_spin = create_tween().set_parallel()
	_spin.tween_property(self, "turns", idle_turns, 1.2)
	_spin.tween_property(blur, "transparency", 1.0, 0.6)
