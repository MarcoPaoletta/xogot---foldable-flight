class_name CoinTrail
extends Node3D
## The coins over the void: spin them, lay them on the flight path, hand them to the plane.

signal picked(value: int, at: Vector3)

@export var magnet_time: float = 0.15
@export var spin_speed: float = 2.6

var coins: Array[Node3D] = []
var _flying: Array = []
var _time := 0.0


func _ready() -> void:
	for c in get_node("Coins").get_children():
		coins.append(c as Node3D)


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
