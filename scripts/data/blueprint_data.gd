class_name BlueprintData
extends Resource
## One specialist design: a sheet shape and the folds that make it, in order.

@export var id: String = "dart"
@export var title: String = "Dart"
@export var specialist: String = "Rivet"
@export_range(1, 3) var stars: int = 1
@export var shape: String = "rect"
## Each fold drags a point (x, y) to a target (z, w) in sheet units.
@export var folds: PackedVector4Array = PackedVector4Array()
@export var glide: float = 45.0
@export var stability: float = 70.0
@export var speed: float = 85.0
@export_multiline var line: String = ""


func build(steps: int = -1) -> FoldSheet:
	var sheet := FoldSheet.new(shape)
	var n := folds.size() if steps < 0 else mini(steps, folds.size())
	for i in n:
		var f := folds[i]
		sheet.drag_fold(Vector2(f.x, f.y), Vector2(f.z, f.w), true)
	return sheet


func design_reference() -> Dictionary:
	return {"raster": FoldStats.raster(build()), "glide": glide, "stability": stability, "speed": speed, "id": id}
