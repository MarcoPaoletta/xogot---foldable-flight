class_name FxOnce
extends Node3D
## A one shot effect scene: starts every emitter and frees itself.

@export var life: float = 1.4


func _ready() -> void:
	for c in get_children():
		if c is CPUParticles3D:
			(c as CPUParticles3D).restart()
	get_tree().create_timer(life).timeout.connect(queue_free)


static func spawn(scene: PackedScene, parent: Node, at: Vector3, scale_by: float = 1.0) -> Node3D:
	var n := scene.instantiate() as Node3D
	parent.add_child(n)
	n.global_position = at
	n.scale = Vector3.ONE * scale_by
	return n
