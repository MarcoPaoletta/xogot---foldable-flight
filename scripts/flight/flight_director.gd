class_name FlightDirector
extends Node3D
## Flies the loaded plane: fan blast, glide, one finger steering, coins, stumbles and the splash.

signal coin_picked(value: int, at: Vector3)
signal progressed(distance: float)
signal stumbled
signal splashed(distance: float)
signal crossing
signal landed

@export var max_lateral: float = 9.5
@export var pop_scene: PackedScene
@export var sparkle_scene: PackedScene
@export var poof_scene: PackedScene

var flying := false
var loaded := false
## -1 to 1, set by the input layer.
var steer := 0.0
var reach := 0.0
var distance := 0.0
var coins_this_flight := 0
var band_tally := [0, 0, 0]
var time := 0.0

var trail: CoinTrail
var obstacles: Array[Obstacle] = []
var cradle: Node3D
var fan: Fan

var _energy := 0.0
var _stats: Dictionary = {}
var _vx := 0.0
var _slow := 0.0
var _chain := 0
var _chain_time := 0.0
var _roll := 0.0
var _announced := false
var _launch := Vector3.ZERO
var _sinking := false

@onready var flyer: Node3D = $Flyer
@onready var bank: Node3D = $Flyer/Bank
@onready var plane: PaperPlane = $Flyer/Bank/Plane
@onready var rider: Rabbit = $Flyer/Bank/Rider
@onready var trail_fx: CPUParticles3D = $Flyer/Bank/Streaks


func _ready() -> void:
	flyer.visible = false
	trail_fx.emitting = false


## Puts the finished plane on the cradle with Biscuit about to climb on.
func load_plane() -> void:
	_stats = Game.plane_stats
	plane.set_design(Game.plane, Game.ECONOMY.size_factor[Game.size_level], Game.hard_level)
	_launch = cradle.global_position + Vector3(0, FlightMath.START_Y - cradle.global_position.y, 0)
	flyer.global_position = _launch
	flyer.rotation = Vector3.ZERO
	bank.rotation = Vector3.ZERO
	bank.position = Vector3.ZERO
	rider.position = plane.seat
	rider.play("Sitting_Idle", 0.1)
	flyer.visible = true
	loaded = true
	_sinking = false
	plane.pop()
	rider.position = plane.seat + Vector3(0, 1.4, 0.3)
	rider.visible = true
	var t := create_tween()
	t.tween_property(rider, "position", plane.seat, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(rider.squash.bind(0.15, 0.35))
	reach = Game.distance_for(_stats["efficiency"])
	trail.arrange(reach, _launch.z)
	_arrange_obstacles()


func unload() -> void:
	flyer.visible = false
	loaded = false
	flying = false
	trail_fx.emitting = false


func _arrange_obstacles() -> void:
	for o in obstacles:
		var x := _launch.z - o.global_position.z
		var y := FlightMath.altitude(minf(x, reach * 0.93), reach)
		o.arrange(y - global_position.y + 0.3)


func launch() -> void:
	if not loaded or flying:
		return
	reach = Game.distance_for(_stats["efficiency"])
	trail.arrange(reach, _launch.z)
	_arrange_obstacles()
	flying = true
	time = 0.0
	distance = 0.0
	_energy = 0.0
	_vx = 0.0
	_slow = 0.0
	_chain = 0
	steer = 0.0
	coins_this_flight = 0
	band_tally = [0, 0, 0]
	_announced = false
	trail_fx.emitting = true
	Game.flights += 1
	Audio.play("whoosh", 0.0)
	Audio.buzz(60)


## Presenter shortcut: move a running flight forward.
func jump_to(meters: float) -> void:
	if flying:
		distance = meters
		_energy = meters


func speed_now() -> float:
	return FlightMath.speed_at(time, reach, _stats.get("speed", 50.0))


func _process(delta: float) -> void:
	if not flying:
		return
	time += delta
	_chain_time -= delta
	if _chain_time <= 0.0:
		_chain = 0
	_slow = maxf(0.0, _slow - delta)
	var nominal := speed_now()
	var actual := nominal * (0.85 if _slow > 0.0 else 1.0)
	distance += actual * delta
	_energy += nominal * delta
	var crosses: bool = reach >= Game.ECONOMY.void_width
	if crosses:
		distance = minf(distance, Game.ECONOMY.void_width + 6.0)
		_energy = distance
	var y := FlightMath.altitude(_energy, reach)

	var drift: float = clampf(_stats.get("drift", 0.0) * 30.0, -2.0, 2.0) if _stats.get("symmetry", 1.0) < 0.97 else 0.0
	var control := steer
	var x := flyer.global_position.x - _launch.x
	if crosses and distance > Game.ECONOMY.void_width - 45.0:
		if not _announced:
			_announced = true
			crossing.emit()
		control = clampf(-x * 0.3, -1.0, 1.0)
		drift = 0.0
	var want := control * max_lateral + drift
	var half: float = Game.ECONOMY.steer_half_width
	if absf(x) > half - 2.0 and signf(want) == signf(x):
		want *= clampf((half - absf(x)) / 2.0, 0.0, 1.0)
	if absf(x) > half:
		want = -signf(x) * 3.0
	_vx = lerpf(_vx, want, 1.0 - exp(-6.0 * delta))

	var prev_y := flyer.global_position.y
	flyer.global_position = Vector3(flyer.global_position.x + _vx * delta, y, _launch.z - distance)
	var climb := (y - prev_y) / maxf(actual * delta, 0.0001)
	var stab: float = _stats.get("stability", 50.0)
	var shaky: float = (1.0 - clampf((stab - 20.0) / 65.0, 0.0, 1.0)) * [1.0, 0.5, 0.0][Game.hard_level]
	var wobble: float = sin(time * 5.3) * deg_to_rad(12.0) * shaky
	_roll = lerpf(_roll, -_vx / max_lateral * deg_to_rad(25.0), 1.0 - exp(-7.0 * delta))
	bank.rotation = Vector3(clampf(atan(climb), -0.45, 0.4) + sin(time * 3.7) * 0.05 * shaky, -_vx * 0.012, _roll + wobble)
	rider.rotation.z = _roll * 0.35

	trail.collect(flyer.global_position + Vector3(0, 0.5, -0.3), Game.ECONOMY.size_radius[Game.size_level], _launch.z, delta)
	for o in obstacles:
		if o.hit:
			continue
		var d := o.global_position - flyer.global_position
		if absf(d.z) < o.radius and Vector2(d.x, d.y * 0.6).length() < o.radius + 0.5:
			_stumble(o)
	progressed.emit(distance)

	if crosses:
		if distance >= Game.ECONOMY.void_width:
			flying = false
			trail_fx.emitting = false
			landed.emit()
	elif y <= FlightMath.CLOUD_Y + 0.6:
		_splash()


func on_coin(value: int, at: Vector3) -> void:
	Game.add_coins(value)
	coins_this_flight += value
	band_tally[[1, 3, 5].find(value)] += 1
	_chain += 1
	_chain_time = 1.0
	Audio.play_pitched("coin", minf(2.0, 1.0 + 0.05 * (_chain - 1)))
	if _chain % 10 == 0:
		Audio.buzz(25)
	FxOnce.spawn(sparkle_scene, self, at)
	var pop := pop_scene.instantiate() as PopNumber
	add_child(pop)
	# off to one side, so the number never covers the rider
	pop.global_position = at + Vector3((1.0 if _chain % 2 == 0 else -1.0) * randf_range(1.0, 1.6), 1.0, -2.4)
	pop.show_value("+%d" % value, Color("#ffd23f") if value == 5 else (Color("#e6eeff") if value == 3 else Color("#ffb27a")))
	coin_picked.emit(value, at)


func _stumble(o: Obstacle) -> void:
	o.hit = true
	_slow = 1.3
	Audio.play(o.sound, 0.08)
	Audio.buzz(35)
	if o.burst:
		FxOnce.spawn(o.burst, self, o.global_position)
	var t := create_tween()
	bank.scale = Vector3(1.2, 0.75, 1.2)
	t.tween_property(bank, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	stumbled.emit()


func _splash() -> void:
	flying = false
	trail_fx.emitting = false
	_sinking = true
	Audio.play("splash", 0.03)
	Audio.buzz(80)
	FxOnce.spawn(poof_scene, self, flyer.global_position, 1.3)
	var t := create_tween().set_parallel()
	t.tween_property(flyer, "global_position:y", flyer.global_position.y - 5.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(bank, "rotation:x", -0.7, 0.8)
	splashed.emit(distance)
