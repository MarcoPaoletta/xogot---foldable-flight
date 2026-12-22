class_name CoinTrail
extends Node3D
## The coins over the void: spin them, lay them on the flight path, hand them to the plane.

signal picked(value: int, at: Vector3)

@export var magnet_time: float = 0.15
@export var spin_speed: float = 2.6

var coins: Array[Node3D] = []
var _flying: Array = []
var _time := 0.0
## One MultiMesh per coin kind draws every coin of that kind in a few calls.
var _kinds: Array = []


func _ready() -> void:
	for c in get_node("Coins").get_children():
		coins.append(c as Node3D)
	_instance_coins()


func _instance_coins() -> void:
	var groups := {}
	for c in coins:
		if not groups.has(c.scene_file_path):
			groups[c.scene_file_path] = []
		(groups[c.scene_file_path] as Array).append(c)
	for path in groups:
		var group: Array = groups[path]
		var first := group[0] as Node3D
		var tools := {}
		for node in first.find_children("*", "MeshInstance3D", true, false):
			var part := node as MeshInstance3D
			var xform := first.global_transform.affine_inverse() * part.global_transform
			for surface in part.mesh.get_surface_count():
				var material := part.get_active_material(surface)
				if not tools.has(material):
					tools[material] = SurfaceTool.new()
				(tools[material] as SurfaceTool).append_from(part.mesh, surface, xform)
		var mesh := ArrayMesh.new()
		for material in tools:
			(tools[material] as SurfaceTool).commit(mesh)
			mesh.surface_set_material(mesh.get_surface_count() - 1, material)
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		multi.instance_count = group.size()
		var drawer := MultiMeshInstance3D.new()
		drawer.multimesh = multi
		drawer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(drawer)
		for c in group:
			for node in (c as Node3D).find_children("*", "MeshInstance3D", true, false):
				(node as MeshInstance3D).layers = 0
				(node as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_kinds.append({"drawer": drawer, "coins": group})


func _draw_coins() -> void:
	for kind in _kinds:
		var drawer := kind["drawer"] as MultiMeshInstance3D
		var inverse := drawer.global_transform.affine_inverse()
		var group: Array = kind["coins"]
		for i in group.size():
			var c := group[i] as Node3D
			var xform := inverse * c.global_transform if c.visible else Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO)
			drawer.multimesh.set_instance_transform(i, xform)


## Coins sit on the altitude curve of the plane that is about to fly, and respawn.
func arrange(reach: float, launch_z: float) -> void:
	_flying.clear()
	for c in coins:
		var x := launch_z - c.global_position.z
		var y := FlightMath.altitude(x, reach) if x < reach * 0.97 else FlightMath.altitude(reach * 0.97, reach)
		c.global_position.y = y + 0.55
		c.scale = Vector3.ONE * c.get_meta("base_scale", 1.0)
		c.visible = true


static func value_at(x: float) -> int:
	var e: EconomyData = Game.ECONOMY
	for i in e.band_ends.size():
		if x <= e.band_ends[i]:
			return e.band_values[i]
	return e.band_values[e.band_values.size() - 1]


func _process(delta: float) -> void:
	_time += delta
	for i in coins.size():
		if coins[i].visible:
			coins[i].rotation.y = _time * spin_speed + i * 0.5
	_draw_coins()


## Magnetises any coin within radius of the plane.
func collect(at: Vector3, radius: float, launch_z: float, delta: float) -> void:
	for c in coins:
		if not c.visible or c.has_meta("taken"):
			continue
		var d := c.global_position - at
		if absf(d.z) < radius + 0.4 and Vector2(d.x, d.y * 0.5).length() < radius + 0.35:
			c.set_meta("taken", true)
			_flying.append({"node": c, "t": 0.0, "from": c.global_position})
	for i in range(_flying.size() - 1, -1, -1):
		var f: Dictionary = _flying[i]
		f["t"] += delta / magnet_time
		var c: Node3D = f["node"]
		var u := minf(1.0, f["t"])
		c.global_position = (f["from"] as Vector3).lerp(at, u) + Vector3.UP * sin(u * PI) * 0.6
		if u >= 1.0:
			c.visible = false
			c.remove_meta("taken")
			var x := launch_z - (f["from"] as Vector3).z
			picked.emit(value_at(x), at)
			c.global_position = f["from"]
			_flying.remove_at(i)


func clear_taken() -> void:
	for f in _flying:
		(f["node"] as Node3D).global_position = f["from"]
		(f["node"] as Node3D).remove_meta("taken")
	_flying.clear()
