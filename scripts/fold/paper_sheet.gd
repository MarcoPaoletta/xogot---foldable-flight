class_name PaperSheetView
extends Node3D
## The sheet on the mat: draws the folded state, the lifted flap, the crease and the ghost.

signal fold_landed

@export var sheet_scale: float = 1.7
@export var layer_step: float = 0.006
@export var flip_time: float = 0.35

@onready var paper: MeshInstance3D = $Paper
@onready var pivot: Node3D = $Pivot
@onready var flap: MeshInstance3D = $Pivot/Flap
@onready var preview: MeshInstance3D = $Preview
@onready var crease_line: MeshInstance3D = $Crease
@onready var ghost_outline: MeshInstance3D = $GhostOutline
@onready var ghost_line: MeshInstance3D = $GhostLine
@onready var sparkle: CPUParticles3D = $Sparkle
@onready var dust: CPUParticles3D = $Dust
@export var preview_material: Material
@export var paper_material: Material
@export var line_material: Material

var busy := false
var _pulse := 0.0
var _squash: Tween


func _process(delta: float) -> void:
	_pulse += delta
	if ghost_line.visible:
		ghost_line.transparency = 0.25 + 0.25 * sin(_pulse * 5.0)


func show_sheet(sheet: FoldSheet) -> void:
	paper.mesh = _skin(PaperMesh.flat(sheet.facets, sheet_scale, layer_step))
	flap.visible = false
	preview.visible = false
	crease_line.visible = false


func top_z(sheet: FoldSheet) -> float:
	return (sheet.max_layer() + 1) * layer_step + 0.012


## Lifted, see through flap over the rest of the sheet, plus the dashed crease.
func show_preview(sheet: FoldSheet, plan: Dictionary, on_snap: bool) -> void:
	var z := top_z(sheet)
	var ghosts: Array = []
	for f in plan["moving"]:
		var line: Array = plan["lines"][f["line"]]
		var r := FoldSheet.reflection(line[0], line[1])
		ghosts.append({"src": f["src"], "xf": r * (f["xf"] as Transform2D), "layer": 0})
	preview.mesh = PaperMesh.flat(ghosts, sheet_scale, 0.0, 0.01)
	preview.position.z = z + 0.02
	preview.material_override = preview_material
	preview.visible = true
	var color := Color("#43d6a0") if on_snap else Color("#8b7fb0")
	var pts := PackedVector2Array()
	if plan["creases"].size() > 0:
		var mesh := ArrayMesh.new()
		for seg in plan["creases"]:
			pass
		for li in plan["lines"].size():
			var line: Array = plan["lines"][li]
			var p: Vector2 = line[0]
			var d := Vector2(-(line[1] as Vector2).y, (line[1] as Vector2).x)
			var lo := 99.0
			var hi := -99.0
			for f in plan["moving"]:
				if f["line"] != li:
					continue
				for q in FoldSheet.apply(f["xf"], f["src"]):
					if absf((q - p).dot(line[1])) < 0.004:
						lo = minf(lo, (q - p).dot(d))
						hi = maxf(hi, (q - p).dot(d))
			if hi > lo:
				pts.append_array(PackedVector2Array([p + d * lo, p + d * hi]))
		if pts.size() >= 2:
			var st := SurfaceTool.new()
			for i in range(0, pts.size(), 2):
				var part := PaperMesh.path(PackedVector2Array([pts[i], pts[i + 1]]), sheet_scale, z + 0.03, 0.018, color, 0.05)
				if part.get_surface_count() > 0:
					st.append_from(part, 0, Transform3D.IDENTITY)
			mesh = st.commit()
		crease_line.mesh = mesh
		crease_line.visible = true


func hide_preview() -> void:
	preview.visible = false
	crease_line.visible = false


## Flips the moving facets around their crease, then calls back when the flap lands.
func animate_fold(sheet_before: FoldSheet, plan: Dictionary, sheet_after: FoldSheet) -> void:
	busy = true
	hide_preview()
	paper.mesh = _skin(PaperMesh.flat(plan["staying"], sheet_scale, layer_step))
	var flaps: Array[Node3D] = []
	for li in plan["lines"].size():
		var moving: Array = []
		for f in plan["moving"]:
			if f["line"] == li:
				moving.append(f)
		if moving.is_empty():
			continue
		var line: Array = plan["lines"][li]
		var p: Vector2 = line[0]
		var n: Vector2 = line[1]
		var node: MeshInstance3D = flap if li == 0 else flap.duplicate()
		if li > 0:
			pivot.add_child(node)
		var holder := PaperMesh.flat(moving, sheet_scale, layer_step)
		node.mesh = _skin(holder)
		node.visible = true
		var origin := Vector3(p.x * sheet_scale, p.y * sheet_scale, top_z(sheet_before) * 0.5)
		var axis := Vector3(n.y, -n.x, 0).normalized()
		var tween := create_tween()
		tween.tween_method(func(angle: float) -> void:
			var turn := Basis(axis, angle)
			node.transform = Transform3D(turn, origin - turn * origin)
		, 0.0, PI, flip_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		flaps.append(node)
	await get_tree().create_timer(flip_time * 0.78).timeout
	Audio.play("fold", 0.0)
	var center := Vector3.ZERO
	var line0: Array = plan["lines"][0]
	center = Vector3((line0[0] as Vector2).x * sheet_scale, (line0[0] as Vector2).y * sheet_scale, top_z(sheet_after))
	dust.position = center
	dust.restart()
	await get_tree().create_timer(flip_time * 0.22).timeout
	for node in flaps:
		node.transform = Transform3D.IDENTITY
		if node != flap:
			node.queue_free()
	show_sheet(sheet_after)
	squash()
	busy = false
	fold_landed.emit()


func squash() -> void:
	if _squash:
		_squash.kill()
	_squash = create_tween()
	_squash.tween_property(self, "scale", Vector3(1.04, 0.96, 1.0), 0.07)
	_squash.tween_property(self, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func shake() -> void:
	var t := create_tween()
	for x in [0.05, -0.045, 0.03, -0.02, 0.0]:
		t.tween_property(self, "position:x", x, 0.045)


func ding(at: Vector2) -> void:
	sparkle.position = Vector3(at.x * sheet_scale, at.y * sheet_scale, 0.12)
	sparkle.restart()


## Target outline and the next fold of a blueprint.
func show_ghost(target: FoldSheet, next: Vector4, has_next: bool, current: FoldSheet) -> void:
	var st := SurfaceTool.new()
	var z := top_z(current) + 0.008
	for f in target.facets:
		var part := PaperMesh.path(FoldSheet.apply(f["xf"], f["src"]), sheet_scale, z, 0.014, Color(0.33, 0.72, 1.0, 0.85), 0.0, true)
		if part.get_surface_count() > 0:
			st.append_from(part, 0, Transform3D.IDENTITY)
	ghost_outline.mesh = st.commit()
	ghost_outline.visible = true
	ghost_line.visible = has_next
	if not has_next:
		return
	var from := Vector2(next.x, next.y)
	var to := Vector2(next.z, next.w)
	var mid := (from + to) * 0.5
	var n := (from - to).normalized()
	var d := Vector2(-n.y, n.x)
	var line := SurfaceTool.new()
	var crease := PaperMesh.path(PackedVector2Array([mid - d * 0.42, mid + d * 0.42]), sheet_scale, z + 0.02, 0.022, Color("#2f9bff"), 0.06)
	line.append_from(crease, 0, Transform3D.IDENTITY)
	var arc := PackedVector2Array()
	var bend := d * from.distance_to(to) * 0.28
	if bend.y < 0.0:
		bend = -bend
	for i in 13:
		var t := i / 12.0
		arc.append(from.lerp(from.lerp(to, 0.92), t) + bend * sin(t * PI))
	line.append_from(PaperMesh.path(arc, sheet_scale, z + 0.05, 0.022, Color("#27c48c"), 0.055, false, true), 0, Transform3D.IDENTITY)
	ghost_line.mesh = line.commit()


func hide_ghost() -> void:
	ghost_outline.visible = false
	ghost_line.visible = false


## Generated sheets arrive bare: white paper on the facets, ink on the edges.
func _skin(mesh: ArrayMesh) -> ArrayMesh:
	for i in mesh.get_surface_count():
		mesh.surface_set_material(i, paper_material if i == 0 else line_material)
	return mesh
