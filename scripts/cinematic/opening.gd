class_name Opening
extends Node
## The 35 second story: Biscuit, the void, Mochi, the island reveal. Skippable from any shot.

signal finished

@export var dialogue: DialogueData
## Where Biscuit sighs, with only trees behind him.
@export var biscuit_spot: Vector3 = Vector3(-13.2, 0, -4.9)
@export var mochi_spot: Vector3 = Vector3(3.5, 0, -242.4)
@export var line_hold: float = 2.6

var running := false
var skipped := false
var camera: CameraDirector
var views: Node3D
var biscuit: Biscuit
var mochi: Rabbit
var bubble: Bubble
var letterbox: Control
var skip_button: JuiceButton
var fader: Fader
## Things that must not appear behind Biscuit in the first shot.
var hide_in_close_up: Array[Node3D] = []
var rings: Node3D
var mochi_hearts: CPUParticles3D

var _tapped := false


func _unhandled_input(event: InputEvent) -> void:
	if not running:
		return
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		_tapped = true


func skip() -> void:
	if running:
		skipped = true


func _wait(time: float) -> void:
	var t := 0.0
	while t < time and not skipped:
		await get_tree().process_frame
		t += get_process_delta_time()


## Types a line, holds it, and lets a tap finish or advance it.
func _say(id: String, hold: float = -1.0) -> void:
	if skipped:
		return
	bubble.say(dialogue.speaker(id), dialogue.text(id), dialogue.color_of(id))
	_tapped = false
	while bubble.typing and not skipped:
		if _tapped:
			_tapped = false
			bubble.finish()
		await get_tree().process_frame
	var t := 0.0
	var limit := line_hold if hold < 0.0 else hold
	_tapped = false
	while t < limit and not skipped and not _tapped:
		await get_tree().process_frame
		t += get_process_delta_time()
	_tapped = false
	bubble.dismiss()


func _view(name_in: String) -> Camera3D:
	return views.get_node(name_in) as Camera3D


## Swings the camera around a pivot from one authored view to another.
func _orbit(from: Camera3D, to: Camera3D, pivot: Vector3, time: float, ease_out: bool = false) -> void:
	var a := from.global_position - pivot
	var b := to.global_position - pivot
	var a0 := atan2(a.x, a.z)
	var a1 := atan2(b.x, b.z)
	var sweep := wrapf(a1 - a0, -PI, PI)
	var look_a := from.global_position - from.global_basis.z * 8.0
	var look_b := to.global_position - to.global_basis.z * 8.0
	var t := 0.0
	while t < time and not skipped:
		await get_tree().process_frame
		t += get_process_delta_time()
		var u := clampf(t / time, 0.0, 1.0)
		var k := 1.0 - pow(1.0 - u, 3.0) if ease_out else u * u * (3.0 - 2.0 * u)
		var angle := a0 + sweep * k
		var radius := lerpf(Vector2(a.x, a.z).length(), Vector2(b.x, b.z).length(), k) + sin(k * PI) * 1.6
		var pos := pivot + Vector3(sin(angle) * radius, lerpf(a.y, b.y, k) + sin(k * PI) * 0.6, cos(angle) * radius)
		var look := look_a.lerp(look_b, k)
		camera.to_view(Transform3D(Basis.IDENTITY, pos).looking_at(look, Vector3.UP), lerpf(from.fov, to.fov, k), 0.0)


## Flies a smooth arc between two views, rising over the void.
func _fly(from: Camera3D, to: Camera3D, lift: float, time: float) -> void:
	var p0 := from.global_position
	var p2 := to.global_position
	var p1 := (p0 + p2) * 0.5 + Vector3.UP * lift * 2.0
	var t := 0.0
	while t < time and not skipped:
		await get_tree().process_frame
		t += get_process_delta_time()
		var u := clampf(t / time, 0.0, 1.0)
		var k := u * u * (3.0 - 2.0 * u)
		var pos := p0.lerp(p1, k).lerp(p1.lerp(p2, k), k)
		var pitch := deg_to_rad(-6.0) - deg_to_rad(9.0) * sin(k * PI)
		var basis := Basis.from_euler(Vector3(pitch, lerp_angle(from.global_rotation.y, to.global_rotation.y, k), 0))
		camera.to_view(Transform3D(basis, pos), lerpf(from.fov, to.fov, k) + sin(k * PI) * 8.0, 0.0)


func play() -> void:
	running = true
	skipped = false
	biscuit.control_enabled = false
	biscuit.teleport(biscuit_spot, PI)
	mochi.global_position = mochi_spot
	mochi.rotation.y = -1.75
	mochi.play("Idle", 0.0)
	for n in hide_in_close_up:
		n.visible = false
	var shot1 := _view("CineShot_1")
	camera.to_marker(shot1, 0.0)
	var fill := views.get_node("HeroFill") as OmniLight3D
	fill.visible = true
	_expose(shot1)
	create_tween().tween_property(letterbox, "modulate:a", 1.0, 0.4)
	letterbox.call("show_bars", true)
	skip_button.visible = true
	Audio.music("music_island")
	fader.reveal(0.6)

	# shot 1: the sigh, with a slow push in
	var pushed := shot1.global_transform.translated_local(Vector3(0, 0, -0.4))
	camera.to_view(pushed, shot1.fov, 5.5)
	biscuit.rabbit.play("Idle", 0.2)
	await _wait(0.6)
	biscuit.rabbit.play("No", 0.5, 0.6)
	biscuit.rabbit.squash(0.14, 1.1)
	await _say("intro_1", 2.6)

	# shot 2: around his shoulder, the void opens
	for n in hide_in_close_up:
		n.visible = not skipped or n.visible
	for n in hide_in_close_up:
		n.visible = true
	var shot2 := _view("CineShot_2")
	fill.visible = false
	_expose(shot2)
	biscuit.rabbit.play("Idle", 0.6)
	Audio.play("whoosh", 0.0, -8.0)
	await _orbit(shot1, shot2, biscuit_spot + Vector3.UP * 1.0, 2.6)
	await _wait(1.3)

	# shot 3: over the void to her forest
	var shot4 := _view("CineShot_4")
	_expose(shot4)
	if not skipped:
		Audio.wind(0.5)
	await _fly(shot2, shot4, 14.0, 5.0)
	Audio.wind(0.0)

	# shot 4: Mochi
	if not skipped:
		camera.to_marker(shot4, 0.0)
		mochi.play("Idle_Holding", 0.5)
		mochi_hearts.emitting = true
		await _wait(0.4)
		mochi.squash(0.08, 0.8)
		await _say("intro_2")
		mochi.play("Wave", 0.5)
		await _say("intro_3")
		mochi_hearts.emitting = false

	# shot 5: back to him, determined
	var shot5 := _view("CineShot_5")
	_expose(shot5)
	if not skipped:
		Audio.play("whoosh", 0.05, -6.0)
	await _orbit(shot4, shot5, (biscuit_spot + mochi_spot) * 0.5 + Vector3(-16, 1, 0), 1.2, true)
	if not skipped:
		camera.to_marker(shot5, 0.0)
		biscuit.teleport(biscuit_spot, 0.77)
		biscuit.rabbit.play("Yes", 0.4)
		biscuit.rabbit.hop(0.5)
		await _say("intro_4")

	# shot 6: the island and everything on it
	var shot6 := _view("CineShot_6")
	_expose(shot6)
	if not skipped:
		camera.to_marker(shot6, 1.8)
		# move him once the camera has left, never in front of it
		await _wait(1.2)
		biscuit.teleport(Vector3(1.0, 0, 5.8), 0.6)
		biscuit.rabbit.play("Idle", 0.3)
		await _wait(0.4)
	if not skipped:
		_pop_rings()
		var turned := _orbited(shot6, Vector3(-1.0, 0.0, 2.0), deg_to_rad(12.0))
		camera.to_view(turned, shot6.fov, 7.0)
		await _say("intro_5")
		await _say("intro_6", 2.0)

	# shot 7: down to the player
	_end()


func _orbited(view: Camera3D, pivot: Vector3, angle: float) -> Transform3D:
	var rel := view.global_position - pivot
	var pos := pivot + rel.rotated(Vector3.UP, angle)
	var basis := Basis(Vector3.UP, angle) * view.global_basis
	return Transform3D(basis, pos)


func _pop_rings() -> void:
	var i := 0
	for ring in rings.get_children():
		var node := ring as MeshInstance3D
		node.visible = true
		node.scale = Vector3.ONE * 0.2
		node.transparency = 1.0
		var t := node.create_tween()
		t.tween_interval(0.35 * i)
		t.tween_callback(func() -> void: Audio.play_pitched("pop_soft", 1.0 + 0.08 * node.get_index(), -4.0))
		t.tween_property(node, "transparency", 0.1, 0.25)
		t.parallel().tween_property(node, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_interval(1.2)
		t.tween_property(node, "transparency", 1.0, 0.5)
		t.tween_callback(node.hide)
		i += 1


func _end() -> void:
	_expose(null)
	(views.get_node("HeroFill") as OmniLight3D).visible = false
	for n in hide_in_close_up:
		n.visible = true
	bubble.dismiss()
	Audio.wind(0.0)
	mochi_hearts.emitting = false
	mochi.play("Idle", 0.3)
	biscuit.teleport(Vector3(1.0, 0, 5.8), 0.5)
	biscuit.rabbit.play("Idle", 0.2)
	skip_button.visible = false
	letterbox.call("show_bars", false)
	camera.follow(biscuit, 1.0)
	running = false
	finished.emit()


## Close ups under the trees are metered brighter: each view says by how much.
func _expose(view: Node) -> void:
	var env := (get_parent().get_node("World") as WorldEnvironment).environment
	env.tonemap_exposure = float(view.get_meta("exposure", 1.0)) if view else 1.0
