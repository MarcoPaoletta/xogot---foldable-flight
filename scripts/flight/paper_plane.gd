class_name PaperPlane
extends Node3D
## The plane Biscuit rides. Builds its shape from a fold history.

@export var paper_material: Material
@export var card_material: Material
@export var cardboard_material: Material
@export var line_material: Material
@export var hologram_material: Material
## Metres per sheet unit at paper size 1.
@export var base_scale: float = 2.7
@export var hologram: bool = false

var seat := Vector3.ZERO
var span := 2.0
var length := 2.0
var nose_z := -1.0
var tail_z := 1.0

@onready var body: MeshInstance3D = $Body


func set_design(data: Dictionary, size_factor: float = 1.0, hardness: int = 0) -> void:
	var sheet := FoldSheet.deserialize(data)
	var built := PaperMesh.plane(sheet, base_scale * sqrt(size_factor))
	body.mesh = built["mesh"]
	seat = built["seat"]
	span = built["span"]
	length = built["length"]
	nose_z = built["nose_z"]
	tail_z = built["tail_z"]
	var paper: Material = [paper_material, card_material, cardboard_material][clampi(hardness, 0, 2)]
	if hologram:
		body.set_surface_override_material(0, hologram_material)
		body.set_surface_override_material(1, hologram_material)
	else:
		body.set_surface_override_material(0, paper)
		body.set_surface_override_material(1, line_material)


func pop() -> void:
	var t := create_tween()
	scale = Vector3.ONE * 0.2
	t.tween_property(self, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
