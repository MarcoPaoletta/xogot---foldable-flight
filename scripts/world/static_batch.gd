class_name StaticBatch
extends Node3D
## Merges the still scenery under some nodes into one mesh per material when the game starts.
## The editor keeps every tree, bush and rock as its own movable node; the phone draws a handful.

## Nodes (relative to the parent of this one) whose meshes never move.
@export var groups: Array[NodePath] = []
## Groups too low to cast a shadow worth drawing.
@export var no_shadow: Array[String] = ["Bushes", "Rocks", "Mushrooms"]


## Side of the square cells the merge is split into, so what is off screen is still skipped. 0 keeps one.
@export var cell_size: float = 0.0
## Build lighter versions of each merged mesh for when it is far away.
@export var lods: bool = false
## Below 1 the lighter versions take over sooner: for scenery only ever seen from afar.
@export var lod_bias: float = 1.0


func _ready() -> void:
	var buckets := {}
	var root := get_parent() as Node3D
	for path in groups:
		var group := root.get_node(path)
		var meshes := group.find_children("*", "MeshInstance3D", true, false)
		if group is MeshInstance3D:
			meshes.append(group)
		for node in meshes:
			var instance := node as MeshInstance3D
			if not instance.visible or instance.skin != null:
				continue
			var xform := global_transform.affine_inverse() * instance.global_transform
			for surface in instance.mesh.get_surface_count():
				var material := instance.get_active_material(surface)
				var shadow: GeometryInstance3D.ShadowCastingSetting = instance.cast_shadow
				if no_shadow.has(String(path)):
					shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				# trunks are heavy and their shadows are thin lines: the crowns cast the shade
				if material and material.resource_path.ends_with("_Bark.tres"):
					shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var cell := Vector2i.ZERO
				if cell_size > 0.0:
					cell = Vector2i((Vector2(instance.global_position.x, instance.global_position.z) / cell_size).floor())
				var key := [material, shadow, cell]
				if not buckets.has(key):
					buckets[key] = SurfaceTool.new()
				(buckets[key] as SurfaceTool).append_from(instance.mesh, surface, xform)
			instance.layers = 0
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for key in buckets:
		var merged := MeshInstance3D.new()
		merged.mesh = _with_lods(buckets[key]) if lods else (buckets[key] as SurfaceTool).commit()
		merged.material_override = key[0]
		merged.cast_shadow = key[1]
		merged.lod_bias = lod_bias
		add_child(merged)


func _with_lods(tool: SurfaceTool) -> ArrayMesh:
	tool.index()
	var importer := ImporterMesh.new()
	importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, tool.commit_to_arrays())
	importer.generate_lods(60.0, 25.0, [])
	return importer.get_mesh()
