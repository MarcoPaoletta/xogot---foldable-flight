extends Node3D
## The director of the whole game: where we are, what the camera sees and what the screen shows.

enum State { TITLE, OPENING, ISLAND, FOLD, SHOWCASE, LOADED, FLIGHT, RESULT, ENDING, END_CARD }

@export var table_radius: float = 1.1
@export var cradle_radius: float = 1.9
@export var spawn_point: Vector3 = Vector3(1.0, 0.0, 5.8)
@export var mochi_home: Vector3 = Vector3(3.5, 0.0, -242.4)
@export var dialogue: DialogueData

var state: int = State.TITLE
var _armed_table := true
var _armed_cradle := true
var _designed := false
var _view_index := -1
var _ui_hidden := false
var _busy := false
var _focus_time := 0.0

@onready var camera: CameraDirector = $Camera
@onready var views: Node3D = $Views
@onready var biscuit: Biscuit = $Biscuit
@onready var mochi: Rabbit = $Mochi
@onready var fan: Fan = $Fan
@onready var cradle: Node3D = $Cradle
@onready var table: Node3D = $Table
@onready var pads: Node3D = $Pads
@onready var specialists: Node3D = $Specialists
@onready var flight: FlightDirector = $Flight
@onready var fold: FoldScreen = $FoldScreen
@onready var trail: CoinTrail = $Void/CoinTrail
@onready var opening: Opening = $Opening
@onready var ending: Ending = $Ending
@onready var keyart: Node3D = $KeyArtStage
@onready var arrow: ObjectiveArrow = $Arrow
@onready var ui: CanvasLayer = $UI
@onready var hud: Hud = $UI/HUD
@onready var flight_hud: FlightHud = $UI/FlightHUD
@onready var result: ResultCard = $UI/Result
@onready var title: TitleScreen = $UI/Title
@onready var pause_menu: OptionsPanel = $UI/Pause
@onready var settings: OptionsPanel = $UI/Settings
@onready var credits: OptionsPanel = $UI/Credits
@onready var end_card: EndCard = $UI/EndCard
@onready var bubble: Bubble = $UI/Bubble
@onready var letterbox: Control = $UI/Letterbox
@onready var skip_button: JuiceButton = $UI/Skip
@onready var coins_box: CoinCounter = $UI/Coins
@onready var fader: Fader = $UI/Fader
@onready var debug_panel: DebugPanel = $UI/Debug


func _ready() -> void:
	flight.trail = trail
	flight.cradle = cradle
	flight.fan = fan
	for o in $Void/Obstacles.get_children():
		flight.obstacles.append(o as Obstacle)
	trail.picked.connect(flight.on_coin)
	for s in specialists.get_children():
		(s as Specialist).player = biscuit
	for p in _pads():
		(p as ShopPad).bought.connect(_on_bought)

	opening.camera = camera
	opening.views = views
	opening.biscuit = biscuit
	opening.mochi = mochi
	opening.bubble = bubble
	opening.letterbox = letterbox
	opening.skip_button = skip_button
	opening.fader = fader
	opening.hide_in_close_up = [fan, table, pads, specialists, cradle, $Items]
	opening.rings = $Rings
	opening.mochi_hearts = $Mochi/Hearts
	ending.camera = camera
	ending.views = views
	ending.mochi = mochi
	ending.hero = $EndingBiscuit
	ending.flight = flight
	ending.bubble = bubble
	ending.letterbox = letterbox
	ending.fader = fader
	ending.hearts = $EndingFx/Hearts
	ending.petals = $EndingFx/Petals
	ending.rays = $EndingFx/Rays

	title.play_pressed.connect(_on_play)
	title.settings_pressed.connect(func() -> void: settings.open())
	settings.action.connect(_on_menu)
	pause_menu.action.connect(_on_menu)
	credits.action.connect(_on_menu)
	end_card.action.connect(_on_menu)
	skip_button.pressed.connect(opening.skip)
	hud.context_pressed.connect(_on_context)
	hud.gear_pressed.connect(_pause)
	fold.done.connect(_on_fold_done)
	fold.closed.connect(func() -> void:
		_cut(func() -> void:
			fold.close()
			_enter_island(0.0)))
	flight.splashed.connect(_on_splash)
	flight.crossing.connect(_on_crossing)
	flight.landed.connect(_on_landed)
	flight.stumbled.connect(func() -> void: camera.shake(0.5))
	flight.progressed.connect(func(d: float) -> void: flight_hud.bar.value = d)
	result.fly_again.connect(_on_again)
	result.go_back.connect(_on_back)
	debug_panel.action.connect(_on_debug)
	_enter_title()


func _enter_title() -> void:
	_show_shop(true)
	state = State.TITLE
	get_tree().paused = false
	_reset_run()
	keyart.visible = true
	biscuit.control_enabled = false
	hud.close()
	coins_box.visible = false
	flight_hud.close()
	result.close()
	end_card.close()
	title.open()
	camera.drift_amount = 0.12
	camera.to_marker(views.get_node("ConceptCam_KeyArt") as Camera3D, 0.0)
	Audio.music("music_island")
	Audio.wind(0.0)


func _reset_run() -> void:
	Game.reset()
	Game.clock_running = false
	_designed = false
	_armed_table = true
	_armed_cradle = true
	flight.unload()
	fan.calm()
	fan.set_level(0, false)
	fold.wipe()
	fold.close()
	ending.clear()
	arrow.stop()
	for p in _pads():
		(p as ShopPad).reset()
	trail.clear_taken()
	biscuit.visible = true
	biscuit.teleport(spawn_point, 0.5)
	mochi.global_position = mochi_home
	mochi.rotation.y = 0.0
	mochi.play("Idle", 0.1)


func _on_play() -> void:
	if _busy:
		return
	_busy = true
	await fader.cover(0.35)
	_reset_run()
	title.close()
	keyart.visible = false
	camera.drift_amount = 0.0
	state = State.OPENING
	_busy = false
	Game.clock_running = true
	await opening.play()
	_enter_island(0.0)


func _enter_island(blend: float = 0.8) -> void:
	_show_shop(true)
	state = State.ISLAND
	biscuit.visible = true
	biscuit.control_enabled = true
	keyart.visible = false
	camera.drift_amount = 0.0
	camera.follow(biscuit, blend)
	coins_box.visible = true
	hud.context = "none"
	hud.set_context("")
	hud.set_best(Game.best_distance)
	hud.open()
	hud.joystick.set_active(true)
	_armed_table = _flat_distance(table) > table_radius + 0.4
	_armed_cradle = _flat_distance(cradle) > cradle_radius + 0.4
	Audio.music("music_island")


func _flat_distance(node: Node3D) -> float:
	var zone := node.get_node_or_null("Zone") as Node3D
	var d := (zone if zone else node).global_position - biscuit.global_position
	d.y = 0.0
	return d.length()
var _chirp_in := 2.0


func _process(delta: float) -> void:
	# birds now and then, wherever there is open sky
	_chirp_in -= delta
	if _chirp_in <= 0.0:
		_chirp_in = randf_range(3.5, 9.0)
		if state == State.TITLE or state == State.ISLAND or state == State.FLIGHT or state == State.LOADED:
			Audio.play("chirp", 0.12, -9.0)
	match state:
		State.ISLAND:
			biscuit.camera_yaw = deg_to_rad(camera.follow_yaw_deg)
			biscuit.stick = hud.joystick.value
			_check_zones()
			_point_arrow()
			if _focus_time > 0.0:
				_focus_time -= delta
				if _focus_time <= 0.0:
					camera.follow(biscuit, 0.8)
		State.FLIGHT:
			flight.steer = flight_hud.steer
			if flight.flying:
				Audio.wind(clampf((flight.speed_now() - 5.0) / 12.0, 0.15, 1.0))


func _check_zones() -> void:
	var at_table := _flat_distance(table)
	var at_cradle := _flat_distance(cradle)
	if at_table > table_radius + 0.4:
		_armed_table = true
	if at_cradle > cradle_radius + 0.4:
		_armed_cradle = true
	if at_table < table_radius:
		# the first visit opens by itself; later ones wait for FOLD, so walking past never interrupts
		if _armed_table and not _designed:
			_open_fold()
		else:
			hud.set_context("fold")
	elif at_cradle < cradle_radius and _designed:
		if _armed_cradle:
			_load_plane()
		else:
			hud.set_context("fan")
	else:
		hud.set_context("")


## The next useful thing: the table first, then a pad you can pay, else the runway or the table.
func _point_arrow() -> void:
	if not _designed:
		arrow.point_at(table.global_position, 2.4)
		return
	var best: ShopPad = null
	for node in _pads():
		var p := node as ShopPad
		if p.available and not p.done and p.price - p.paid <= Game.coins:
			if best == null or p.price < best.price:
				best = p
	if best:
		arrow.point_at(best.global_position, 3.0)
	else:
		arrow.point_at(cradle.global_position, 2.8)


## A quick cross fade around a camera jump.
func _cut(change: Callable) -> void:
	await fader.cover(0.16)
	change.call()
	fader.reveal(0.3)


func _open_fold() -> void:
	state = State.FOLD
	_armed_table = false
	biscuit.control_enabled = false
	biscuit.rabbit.play("Idle", 0.3)
	hud.joystick.set_active(false)
	hud.close()
	coins_box.visible = false
	arrow.stop()
	Audio.play("paper", 0.05)
	_cut(func() -> void:
		camera.to_marker(fold.camera, 0.0)
		fold.open())


func _on_fold_done() -> void:
	_designed = true
	_cut(func() -> void:
		fold.close()
		coins_box.visible = true
		_load_plane(true))


func _load_plane(instant: bool = false) -> void:
	state = State.LOADED
	_armed_cradle = false
	biscuit.control_enabled = false
	hud.joystick.set_active(false)
	arrow.stop()
	coins_box.visible = true
	_aim_launch_cam(0.0 if instant else 0.9)
	biscuit.visible = false
	flight.load_plane()
	hud.context = "none"
	hud.set_context("")
	hud.open()
	hud.set_context("fan")
	Audio.play("pop", 0.04)


## The fan grows with every level, so the launch view steps back and to its open side with it.
func _aim_launch_cam(time: float) -> void:
	var marker := views.get_node("LaunchCam") as Camera3D
	var grown: float = Game.ECONOMY.fan_scale[Game.fan_level] - 1.0
	var xform := marker.global_transform
	xform.origin += (xform.basis.z * 6.5 + xform.basis.x * 2.6 + Vector3.UP * 1.8) * grown
	camera.to_view(xform, marker.fov, time)


func _on_context() -> void:
	match state:
		State.LOADED:
			_launch()
		State.ISLAND:
			if hud.context == "fold":
				_open_fold()
			elif hud.context == "fan":
				_load_plane()


func _launch() -> void:
	state = State.FLIGHT
	hud.close()
	fan.blast()
	camera.shake(0.45)
	flight_hud.reset(Game.best_distance)
	await get_tree().create_timer(fan.spin_up_time * 0.75).timeout
	if state != State.FLIGHT:
		return
	flight.launch()
	camera.chase(flight.flyer, 0.7)
	camera.shake(0.7)
	flight_hud.open()
	Audio.music("music_flight", 0.8)


func _on_splash(meters: float) -> void:
	state = State.RESULT
	flight_hud.close()
	Audio.wind(0.0)
	camera.to_view(camera.global_transform, camera.fov, 0.0)
	var bonus := int(meters / Game.ECONOMY.bonus_meters_per_coin)
	var new_best: bool = meters > Game.best_distance + 0.5
	Game.best_distance = maxf(Game.best_distance, meters)
	await get_tree().create_timer(0.8).timeout
	if state != State.RESULT:
		return
	result.show_result(meters, Game.best_distance, new_best, flight.coins_this_flight, flight.band_tally, bonus)
	Game.add_coins(bonus)


func _on_again() -> void:
	if _busy or state != State.RESULT:
		return
	_busy = true
	await fader.cover(0.25)
	result.close()
	flight.unload()
	fan.calm()
	_load_plane(true)
	_busy = false
	fader.reveal(0.35)


func _on_back() -> void:
	if _busy or state != State.RESULT:
		return
	_busy = true
	await fader.cover(0.3)
	result.close()
	flight.unload()
	fan.calm()
	biscuit.teleport(cradle.global_position + Vector3(-2.6, -cradle.global_position.y, 2.4), 2.3)
	_enter_island(0.0)
	_busy = false
	fader.reveal(0.4)


func _on_crossing() -> void:
	flight_hud.close()
	camera.to_marker(views.get_node("CineShot_Land") as Camera3D, 2.2)
	Audio.music("music_ending", 2.0)


func _on_landed() -> void:
	state = State.ENDING
	Game.best_distance = Game.ECONOMY.void_width
	Game.clock_running = false
	coins_box.visible = false
	Audio.wind(0.0)
	_show_shop(false)
	await ending.play()
	state = State.END_CARD
	end_card.show_stats()


## The shop and its people are invisible specks from her island: skip drawing them there.
func _show_shop(on: bool) -> void:
	for node in [pads, specialists, $Items]:
		(node as Node3D).visible = on


## Only the pads: coins and confetti are spawned beside them under the same node.
func _pads() -> Array[Node]:
	return pads.get_children().filter(func(n: Node) -> bool: return n is ShopPad)


func _on_bought(pad: ShopPad) -> void:
	camera.shake(0.35)
	for node in _pads():
		var other := node as ShopPad
		if other.get_node_or_null(other.requires) == pad:
			get_tree().create_timer(0.45).timeout.connect(other.rise)
	if state == State.LOADED:
		flight.load_plane()
		_aim_launch_cam(0.9)
	match pad.kind:
		"fan":
			fan.set_level(pad.level)
			hud.say("Stronger fan! It blasts to %d m" % roundi(Game.ECONOMY.fan_range[pad.level]))
			_focus_on(fan.global_position + Vector3(0, 2.2, 0))
		"size":
			hud.say("Bigger paper x%s: farther, wider coin reach" % str(Game.ECONOMY.size_factor[pad.level]))
		"hard":
			hud.say("Card: steadier and farther" if pad.level == 1 else "Cardboard: no more wobble!")
		_:
			var i := int(pad.kind.trim_prefix("bp"))
			var who := specialists.get_child(i) as Specialist
			who.cheer()
			_say_line("spec_%d" % i)


func _say_line(id: String) -> void:
	bubble.say(dialogue.speaker(id), dialogue.text(id), dialogue.color_of(id))
	await get_tree().create_timer(3.6).timeout
	if state == State.ISLAND or state == State.FOLD:
		bubble.dismiss()


## A camera beat toward something that is off screen.
func _focus_on(point: Vector3) -> void:
	var on_screen := camera.is_position_in_frustum(point)
	if on_screen:
		var screen := camera.unproject_position(point)
		var size := get_viewport().get_visible_rect().size
		on_screen = Rect2(size * 0.12, size * 0.76).has_point(screen)
	if on_screen:
		return
	var offset := Vector3(0, 6.0, 9.0).rotated(Vector3.UP, deg_to_rad(camera.follow_yaw_deg))
	camera.to_view(Transform3D(Basis.IDENTITY, point + offset).looking_at(point, Vector3.UP), 46.0, 0.6)
	_focus_time = 1.8


func _pause() -> void:
	if state != State.ISLAND and state != State.LOADED and state != State.FOLD:
		return
	pause_menu.open()
	get_tree().paused = true


func _on_menu(action: String) -> void:
	match action:
		"Resume":
			get_tree().paused = false
			pause_menu.close()
		"Restart":
			get_tree().paused = false
			pause_menu.close()
			await fader.cover(0.3)
			_reset_run()
			Game.clock_running = true
			_enter_island(0.0)
			fader.reveal(0.4)
		"Title":
			get_tree().paused = false
			pause_menu.close()
			await fader.cover(0.3)
			_enter_title()
			fader.reveal(0.4)
		"Close":
			settings.close()
			credits.close()
		"Credits":
			credits.open()
		"Keep":
			await fader.cover(0.4)
			end_card.close()
			ending.clear()
			flight.unload()
			fan.calm()
			mochi.global_position = mochi_home
			biscuit.teleport(spawn_point, 0.5)
			_enter_island(0.0)
			fader.reveal(0.5)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if get_tree().paused:
			_on_menu("Resume")
		else:
			_pause()
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and state == State.LOADED:
		pass
	elif OS.is_debug_build() and event.is_action_pressed(&"next_view"):
		_next_view()
	elif OS.is_debug_build() and event.is_action_pressed(&"hide_hud"):
		_ui_hidden = not _ui_hidden
		ui.visible = not _ui_hidden


## F2 or Tab: walk through every authored viewpoint.
func _next_view() -> void:
	# the folder also holds a fill light: only the cameras are viewpoints
	var cams := views.find_children("*", "Camera3D", false, false)
	_view_index = (_view_index + 1) % (cams.size() + 1)
	if _view_index == cams.size():
		_view_index = -1
		if state == State.TITLE:
			camera.to_marker(views.get_node("ConceptCam_KeyArt") as Camera3D, 0.4)
		else:
			camera.follow(biscuit, 0.4)
		return
	var view := cams[_view_index] as Camera3D
	keyart.visible = view.name == &"ConceptCam_KeyArt"
	camera.to_marker(view, 0.4)


func _on_debug(action: String) -> void:
	match action:
		"Coins100":
			Game.add_coins(100)
		"Coins1000":
			Game.add_coins(1000)
		"BuyFan":
			_buy_next(["fan"])
		"BuySize":
			_buy_next(["size"])
		"BuyHard":
			_buy_next(["hard"])
		"Fan0", "Fan1", "Fan2", "Fan3":
			var level := int(action.right(1))
			Game.fan_level = level
			fan.set_level(level)
			for p in _pads():
				(p as ShopPad).reset()
		"Blueprints":
			for i in 3:
				Game.blueprints_owned[i] = true
			for p in _pads():
				(p as ShopPad).reset()
		"AutoFold":
			var i := 2
			while i > 0 and not Game.blueprints_owned[i]:
				i -= 1
			Game.set_plane(Game.blueprints[i].build().serialize())
			_designed = true
			if state == State.FOLD:
				fold.close()
				coins_box.visible = true
			if state == State.ISLAND or state == State.FOLD or state == State.LOADED:
				_load_plane()
		"Launch":
			if state == State.LOADED:
				_launch()
			elif state == State.ISLAND:
				if not _designed:
					_on_debug("AutoFold")
				else:
					_load_plane()
		"Ending":
			_on_debug("Fan3")
			Game.blueprints_owned[2] = true
			Game.set_plane(Game.blueprints[2].build().serialize())
			_designed = true
			result.close()
			_load_plane()
			_launch()
			await get_tree().create_timer(1.0).timeout
			flight.jump_to(Game.ECONOMY.void_width - 55.0)
		"Cinematic":
			if state == State.ISLAND:
				state = State.OPENING
				hud.close()
				hud.joystick.set_active(false)
				arrow.stop()
				await opening.play()
				_enter_island(0.0)
		"Speed":
			Engine.time_scale = 2.0 if Engine.time_scale < 1.5 else (4.0 if Engine.time_scale < 3.0 else 1.0)
		"Erase":
			Engine.time_scale = 1.0
			DirAccess.remove_absolute(Audio.SETTINGS)
			_enter_title()
	debug_panel.visible = action != "AutoFold" and action != "Launch" and action != "Ending" and action != "Cinematic" and action != "Erase"


func _buy_next(kinds: Array) -> void:
	for node in _pads():
		var p := node as ShopPad
		if kinds.has(p.kind) and p.available and not p.done:
			p.force_buy()
			return
