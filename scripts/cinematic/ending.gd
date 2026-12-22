class_name Ending
extends Node
## Touchdown in her meadow, the run into each other's arms, and the hug.

signal finished

@export var dialogue: DialogueData
@export var mochi_spot: Vector3 = Vector3(5.7, 0, -256.0)
@export var confetti_scene: PackedScene
@export var poof_scene: PackedScene

const DUSK := {
	"top_color": Color(0.55, 0.52, 0.86), "mid_color": Color(0.90, 0.62, 0.70), "horizon_color": Color(1.0, 0.72, 0.46),
	"cloud_light": Color(1.0, 0.80, 0.54), "cloud_shade": Color(0.82, 0.50, 0.62),
}

var _day := {}
var running := false
var camera: CameraDirector
var views: Node3D
var mochi: Rabbit
var hero: Rabbit
var flight: FlightDirector
var bubble: Bubble
var letterbox: Control
var fader: Fader
var hearts: CPUParticles3D
var petals: CPUParticles3D
var rays: Node3D

var _tapped := false


func _unhandled_input(event: InputEvent) -> void:
	if running and event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		_tapped = true


func _wait(time: float) -> void:
	await get_tree().create_timer(time).timeout


func _say(id: String, hold: float) -> void:
	bubble.say(dialogue.speaker(id), dialogue.text(id), dialogue.color_of(id))
	_tapped = false
	while bubble.typing:
		if _tapped:
			_tapped = false
			bubble.finish()
		await get_tree().process_frame
	var t := 0.0
	_tapped = false
	while t < hold and not _tapped:
		await get_tree().process_frame
		t += get_process_delta_time()
	bubble.dismiss()


func play() -> void:
	running = true
	_golden_hour(true, 3.0)
	letterbox.call("show_bars", true)
	mochi.global_position = mochi_spot
	mochi.rotation.y = 0.0
	mochi.play("Idle", 0.0)
	var flyer := flight.flyer
	var start := flyer.global_position
	start.y = maxf(start.y, FlightMath.LAND_Y)
	var touch := Vector3(start.x * 0.3 + mochi_spot.x * 0.7, FlightMath.LAND_Y, start.z - 3.0)
	var rest := Vector3(mochi_spot.x + 0.2, FlightMath.LAND_Y - 0.1, mochi_spot.z + 5.4)
	camera.to_marker(views.get_node("CineShot_Land") as Camera3D, 1.2)
	# two bounces and a slide
	var t := create_tween()
	t.tween_property(flyer, "global_position", touch, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	for hop in [[0.36, 1.3, 0.55], [0.66, 0.55, 0.4]]:
		var a: Vector3 = touch.lerp(rest, float(hop[0]))
		var mid: Vector3 = a + Vector3.UP * float(hop[1])
		t.tween_callback(func() -> void:
			Audio.play("paper", 0.15)
			FxOnce.spawn(poof_scene, self, flyer.global_position, 0.6))
		t.tween_property(flyer, "global_position", mid, hop[2] * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(flyer, "global_position", a, hop[2] * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(flyer, "global_position", rest, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	create_tween().tween_property(flight.bank, "rotation", Vector3.ZERO, 0.8)
	await t.finished
	Audio.play("crinkle", 0.05)
	var crumple := create_tween()
	crumple.tween_property(flight.plane, "scale", Vector3(0.92, 0.55, 0.8), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	crumple.parallel().tween_property(flight.plane, "rotation", Vector3(-0.12, 0.25, 0.18), 0.25)
	await _wait(0.5)

	# Biscuit hops off and they run to each other
	var from := flight.rider.global_position
	flight.rider.visible = false
	hero.visible = true
	hero.global_position = from
	var side := Vector3(mochi_spot.x + 0.42, 0, mochi_spot.z + 1.6)
	var hug_hero := Vector3(mochi_spot.x + 0.36, 0, mochi_spot.z + 0.55)
	var hug_mochi := Vector3(mochi_spot.x - 0.36, 0, mochi_spot.z + 0.55)
	hero.rotation.y = PI
	hero.play("Jump", 0.2)
	var j := create_tween()
	j.tween_method(func(u: float) -> void:
		hero.global_position = from.lerp(side + Vector3(0.6, 0, 1.6), u) + Vector3.UP * sin(u * PI) * 1.2
	, 0.0, 1.0, 0.55)
	await j.finished
	hero.squash(0.15, 0.35)
	await _wait(0.3)
	hero.play("Run", 0.25)
	mochi.play("Run", 0.25)
	var run := create_tween().set_parallel()
	run.tween_property(hero, "global_position", hug_hero, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	run.tween_property(mochi, "global_position", hug_mochi, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await run.finished

	# the cut: the hug
	await fader.cover(0.18)
	var shot := views.get_node("CineShot_End") as Camera3D
	camera.to_marker(shot, 0.0)
	hero.rotation.y = -PI * 0.32
	mochi.rotation.y = PI * 0.32
	hero.play("Idle_Holding", 0.0)
	mochi.play("Idle_Holding", 0.0)
	flight.flyer.global_position = Vector3(mochi_spot.x + 2.1, 0.25, mochi_spot.z + 0.9)
	flight.flyer.rotation.y = 0.9
	hearts.global_position = mochi_spot + Vector3(0, 1.8, 0.55)
	hearts.emitting = true
	petals.emitting = true
	rays.visible = true
	Audio.play("sparkle", 0.0)
	camera.to_view(shot.global_transform.translated_local(Vector3(0, 0, -0.5)), shot.fov, 9.0)
	fader.reveal(0.3)
	hero.squash(0.12, 0.7)
	mochi.squash(0.12, 0.7)
	FxOnce.spawn(confetti_scene, self, mochi_spot + Vector3(0, 3.2, 0))
	await _wait(0.9)
	await _say("end_1", 2.8)
	await _say("end_2", 3.2)
	await _wait(0.6)
	letterbox.call("show_bars", false)
	running = false
	finished.emit()


## The concept's reunion happens at sunset: warm the sun, the sky and the haze while they meet.
func _golden_hour(on: bool, time: float) -> void:
	var sun := get_parent().get_node("Sun") as DirectionalLight3D
	var env := (get_parent().get_node("World") as WorldEnvironment).environment
	var sky := env.sky.sky_material as ShaderMaterial
	if _day.is_empty():
		_day = {"sun": sun.light_color, "ambient": env.ambient_light_color, "fog": env.fog_light_color}
		for key in DUSK:
			var value: Variant = sky.get_shader_parameter(key)
			_day[key] = value if value != null else RenderingServer.shader_get_parameter_default(sky.shader.get_rid(), key)
	var tween := create_tween().set_parallel()
	tween.tween_property(sun, "light_color", Color("#ffb968") if on else _day["sun"], time)
	tween.tween_property(env, "ambient_light_color", Color(0.80, 0.58, 0.68) if on else _day["ambient"], time)
	tween.tween_property(env, "fog_light_color", Color(0.93, 0.64, 0.54) if on else _day["fog"], time)
	for key in DUSK:
		var from: Color = sky.get_shader_parameter(key) if sky.get_shader_parameter(key) != null else _day[key]
		var to: Color = DUSK[key] if on else _day[key]
		tween.tween_method(func(c: Color) -> void: sky.set_shader_parameter(key, c), from, to, time)


func clear() -> void:
	if not _day.is_empty():
		_golden_hour(false, 0.05)
	hearts.emitting = false
	petals.emitting = false
	rays.visible = false
	hero.visible = false
