class_name FoldScreen
extends Node3D
## The signature screen: drag to fold, watch the bars, tap the plane.

const FACES: Array[Texture2D] = [
	preload("res://assets/own/ui/face_rivet.png"),
	preload("res://assets/own/ui/face_ruler.png"),
	preload("res://assets/own/ui/face_skye.png"),
]

signal done
signal closed

const SHAPES: Array[String] = ["square", "rect", "circle", "hexagon", "polygon"]

## How close a fold must be to the ghost line to snap onto it.
@export var ghost_angle_deg: float = 8.0
@export var ghost_offset: float = 0.06
## How far from the outline a finger can grab the paper, in sheet units.
@export var grab_distance: float = 0.17

var sheet := FoldSheet.new("square")
var active := false
var mirror := true
var blueprint := -1
var busy := false

var _finger := -1
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _plan: Dictionary = {}
var _snap: Dictionary = {}
var _ghost_hit := false
var _matched: Array[bool] = []
var _stamped := false
var _idle := 0.0
var _was_snapped := false
var _flat_match := 0.0
var _target: FoldSheet

@onready var view: PaperSheetView = $Stage/Sheet
@onready var camera: Camera3D = $Stage/FoldCam
@onready var plane: PaperPlane = $Stage/ShowPlane
@onready var layer: CanvasLayer = $UI
@onready var root: Screen = $UI/Root
@onready var shape_buttons: Control = $UI/Root/Shapes
@onready var stepper: Control = $UI/Root/Stepper
@onready var sides_label: Label = $UI/Root/Stepper/Row/Sides
@onready var drawer: Control = $UI/Root/Drawer
@onready var glide: StatBar = $UI/Root/Bars/Glide
@onready var stability: StatBar = $UI/Root/Bars/Stability
@onready var speed: StatBar = $UI/Root/Bars/Speed
@onready var undo_button: JuiceButton = $UI/Root/Tools/Undo
@onready var reset_button: JuiceButton = $UI/Root/Tools/Reset
@onready var mirror_button: JuiceButton = $UI/Root/Tools/Mirror
@onready var fold_count: Label = $UI/Root/Folds/Count
@onready var done_button: JuiceButton = $UI/Root/Done
@onready var close_button: JuiceButton = $UI/Root/Close
@onready var toast: Label = $UI/Root/Toast
@onready var hint: Label = $UI/Root/Hint
@onready var sticker: Control = $UI/Root/Sticker
@onready var stamp: Control = $UI/Root/Stamp
@onready var portrait: PortraitView = $UI/Root/PortraitFrame
@onready var portrait_frame: Control = $UI/Root/PortraitFrame


func _ready() -> void:
	for i in SHAPES.size():
		(shape_buttons.get_child(i) as JuiceButton).pressed.connect(choose_shape.bind(SHAPES[i]))
	($UI/Root/Stepper/Row/Minus as JuiceButton).pressed.connect(_step_sides.bind(-1))
	($UI/Root/Stepper/Row/Plus as JuiceButton).pressed.connect(_step_sides.bind(1))
	for i in 3:
		(drawer.get_child(i) as JuiceButton).pressed.connect(choose_blueprint.bind(i))
	undo_button.pressed.connect(undo)
	reset_button.pressed.connect(restart)
	mirror_button.pressed.connect(_toggle_mirror)
	done_button.pressed.connect(finish)
	close_button.pressed.connect(_leave)
	view.fold_landed.connect(_on_landed)
	visible = false
	layer.visible = false


func open() -> void:
	active = true
	busy = false
	visible = true
	layer.visible = true
	view.visible = true
	plane.visible = false
	sticker.visible = false
	stamp.visible = false
	toast.modulate.a = 0.0
	mirror = Audio.mirror_default
	_finger = -1
	_idle = 0.0
	_refresh_drawer()
	view.show_sheet(sheet)
	_refresh(true)
	root.open()
	get_tree().call_group("speaker_badge", "step_aside", true)


func close() -> void:
	active = false
	_finger = -1
	root.close()
	get_tree().call_group("speaker_badge", "step_aside", false)
	visible = false
	layer.visible = false


## Forgets the sheet: a new run.
func wipe() -> void:
	sheet = FoldSheet.new("square")
	blueprint = -1
	_matched.clear()
	view.hide_ghost()


func _leave() -> void:
	if busy or not active:
		return
	active = false
	closed.emit()


func choose_shape(shape: String, keep_blueprint: bool = false) -> void:
	if busy:
		return
	if not keep_blueprint:
		blueprint = -1
	var sides := sheet.sides
	_matched.clear()
	_stamped = false
	sheet = FoldSheet.new(shape, sides)
	_swap_paper()


func _step_sides(delta: int) -> void:
	if busy:
		return
	var n := clampi(sheet.sides + delta, 3, 12)
	blueprint = -1
	_matched.clear()
	sheet = FoldSheet.new("polygon", n)
	_swap_paper()


func restart() -> void:
	if busy:
		return
	_matched.clear()
	_stamped = false
	sheet.reset()
	_swap_paper()


func _swap_paper() -> void:
	busy = true
	view.hide_preview()
	view.hide_ghost()
	Audio.play("paper", 0.08)
	var t := create_tween()
	t.tween_property(view, "position:y", -2.6, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		view.show_sheet(sheet)
		view.position.y = 2.6)
	t.tween_property(view, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void:
		busy = false
		view.squash()
		_refresh())


func choose_blueprint(i: int) -> void:
	if busy or not Game.blueprints_owned[i]:
		return
	blueprint = i
	var bp: BlueprintData = Game.blueprints[i]
	_target = bp.build()
	_flat_match = FoldStats.match_raster(FoldStats.raster(FoldSheet.new(bp.shape)), FoldStats.raster(_target))
	choose_shape(bp.shape, true)


func undo() -> void:
	if busy or not sheet.undo():
		return
	if not _matched.is_empty():
		_matched.pop_back()
	_stamped = false
	stamp.visible = false
	Audio.play("paper", 0.1)
	view.show_sheet(sheet)
	view.squash()
	_refresh()


func _toggle_mirror() -> void:
	mirror = not mirror
	Audio.set_option("mirror_default", mirror)
	_refresh()


func _guided() -> int:
	var n := 0
	for m in _matched:
		if not m:
			return n
		n += 1
	return n


func _refresh(instant: bool = false) -> void:
	var stats: Dictionary = Game.evaluate(sheet)
	glide.set_value(stats["glide"], instant)
	stability.set_value(stats["stability"], instant)
	speed.set_value(stats["speed"], instant)
	for i in SHAPES.size():
		(shape_buttons.get_child(i) as JuiceButton).button_pressed = SHAPES[i] == sheet.shape
	stepper.visible = sheet.shape == "polygon"
	sides_label.text = str(sheet.sides)
	(shape_buttons.get_child(4).get_node("Icon") as Icon).sides = sheet.sides
	undo_button.modulate.a = 1.0 if sheet.fold_count() > 0 else 0.45
	mirror_button.button_pressed = mirror
	(mirror_button.get_node("Label") as Label).text = "Mirror on" if mirror else "Mirror off"
	fold_count.text = "%d / %d folds" % [sheet.fold_count(), FoldSheet.MAX_FOLDS]
	hint.visible = sheet.fold_count() == 0 and blueprint < 0
	_refresh_ghost()


func _refresh_drawer() -> void:
	var any := false
	for i in 3:
		var card := drawer.get_child(i) as JuiceButton
		card.visible = Game.blueprints_owned[i]
		any = any or card.visible
		(card.get_node("Match") as Label).text = ""
	drawer.visible = any
	if blueprint >= 0 and not Game.blueprints_owned[blueprint]:
		blueprint = -1


func _refresh_ghost() -> void:
	for i in 3:
		var card := drawer.get_child(i) as JuiceButton
		card.button_pressed = i == blueprint
		(card.get_node("Match") as Label).text = ""
	if blueprint < 0:
		view.hide_ghost()
		return
	var bp: BlueprintData = Game.blueprints[blueprint]
	var step := _guided()
	var has_next := step < bp.folds.size() and step == sheet.fold_count()
	view.show_ghost(_target, bp.folds[mini(step, bp.folds.size() - 1)], has_next, sheet)
	var raw := FoldStats.match_raster(FoldStats.raster(sheet), FoldStats.raster(_target))
	var pct := clampf((raw - _flat_match) / maxf(0.001, 1.0 - _flat_match), 0.0, 1.0)
	if step == bp.folds.size() and step == sheet.fold_count():
		pct = 1.0
	(drawer.get_child(blueprint).get_node("Match") as Label).text = "%d%%" % roundi(pct * 100.0)
	if pct >= 0.999 and not _stamped:
		_stamped = true
		_show_stamp()
	if not has_next and step < sheet.fold_count() and pct < 0.999:
		say("Not quite on the line. Undo?", Color("#8b5cf6"))


func _show_stamp() -> void:
	(stamp.get_node("Body/Name") as Label).text = Game.blueprints[blueprint].specialist + " approves!"
	(stamp.get_node("Body/Face") as TextureRect).texture = FACES[blueprint]
	stamp.visible = true
	stamp.pivot_offset = stamp.size * 0.5
	stamp.scale = Vector2.ONE * 2.4
	stamp.modulate.a = 0.0
	var t := create_tween()
	t.set_parallel()
	t.tween_property(stamp, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(stamp, "modulate:a", 1.0, 0.15)
	t.chain().tween_interval(1.6)
	t.chain().tween_property(stamp, "modulate:a", 0.0, 0.4)
	Audio.play("cheer", 0.0)
	Audio.buzz(30)
	portrait.hop(0.8)


func say(text: String, color: Color) -> void:
	toast.text = text
	toast.add_theme_color_override(&"font_outline_color", color.darkened(0.25))
	toast.modulate.a = 1.0
	toast.pivot_offset = toast.size * 0.5
	toast.scale = Vector2.ONE * 0.8
	var t := create_tween()
	t.tween_property(toast, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(1.4)
	t.tween_property(toast, "modulate:a", 0.0, 0.35)


func _sheet_point(screen: Vector2) -> Vector2:
	var origin := camera.project_ray_origin(screen)
	var dir := camera.project_ray_normal(screen)
	var stage := view.global_transform
	var surface := Plane(stage.basis.z.normalized(), stage.origin)
	var hit: Variant = surface.intersects_ray(origin, dir)
	if hit == null:
		return Vector2.INF
	var local := view.to_local(hit)
	return Vector2(local.x, local.y) / view.sheet_scale


func _over_ui(at: Vector2) -> bool:
	for c in [shape_buttons, stepper, drawer, $UI/Root/Bars, $UI/Root/Tools, done_button, close_button]:
		if (c as Control).is_visible_in_tree() and (c as Control).get_global_rect().has_point(at):
			return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if not active or busy:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			if _finger >= 0 or _over_ui(t.position):
				return
			var p := _sheet_point(t.position)
			if p == Vector2.INF:
				return
			var near := sheet.closest_outline_point(p)
			if near["distance"] > grab_distance:
				if sheet.contains(p):
					say("Grab an edge or a corner, then drag inward", Color("#8b5cf6"))
				return
			_finger = t.index
			_from = near["point"]
			_to = p
			_plan = {}
			_was_snapped = false
			Audio.play("crinkle", 0.12)
		elif t.index == _finger:
			_release()
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == _finger:
		var p := _sheet_point((event as InputEventScreenDrag).position)
		if p != Vector2.INF:
			_to = p
			_preview()


func _ghost_match(point: Vector2, normal: Vector2) -> bool:
	if blueprint < 0:
		return false
	var bp: BlueprintData = Game.blueprints[blueprint]
	var step := _guided()
	if step >= bp.folds.size() or step != sheet.fold_count():
		return false
	var f := bp.folds[step]
	var from := Vector2(f.x, f.y)
	var to := Vector2(f.z, f.w)
	for flip in [1.0, -1.0]:
		var a := Vector2(from.x * flip, from.y)
		var b := Vector2(to.x * flip, to.y)
		var gp := (a + b) * 0.5
		var gn := (a - b).normalized()
		if absf(angle_difference(gn.angle(), normal.angle())) <= deg_to_rad(ghost_angle_deg) and absf((gp - point).dot(gn)) <= ghost_offset:
			return true
	return false


func _preview() -> void:
	if _from.distance_to(_to) < 0.04:
		view.hide_preview()
		_plan = {}
		return
	_snap = sheet.snap_drag(_from, _to)
	var point: Vector2 = _snap["point"]
	var normal: Vector2 = _snap["normal"]
	_ghost_hit = _ghost_match((_from + _to) * 0.5, (_from - _to).normalized())
	var use_mirror := mirror
	if _ghost_hit:
		var f: Vector4 = Game.blueprints[blueprint].folds[_guided()]
		point = (Vector2(f.x, f.y) + Vector2(f.z, f.w)) * 0.5
		normal = (Vector2(f.x, f.y) - Vector2(f.z, f.w)).normalized()
		use_mirror = true
		_snap = {"point": point, "normal": normal, "snapped": true}
	_plan = sheet.plan(point, normal, use_mirror)
	_plan["mirror"] = use_mirror
	if _plan["moving"].is_empty():
		view.hide_preview()
		return
	var on_snap: bool = _snap["snapped"]
	if on_snap and not _was_snapped:
		Audio.play("tick", 0.05)
	_was_snapped = on_snap
	view.show_preview(sheet, _plan, on_snap)


func _release() -> void:
	_finger = -1
	view.hide_preview()
	if _plan.is_empty():
		return
	if not _plan["ok"]:
		view.shake()
		Audio.play("nope", 0.0)
		var why := {"max": "Ten folds is the limit. Undo or fly it!", "small": "That flap is too tiny", "whole": "That would flip the whole sheet"}
		say(why[_plan["reason"]], Color("#ff5f6d"))
		_plan = {}
		return
	busy = true
	var before := FoldSheet.deserialize(sheet.serialize())
	var res := sheet.fold(_snap["point"], _snap["normal"], _plan["mirror"])
	_matched.append(_ghost_hit)
	if _ghost_hit:
		Audio.play("ding", 0.0)
		view.ding(_snap["point"])
	Audio.buzz(20)
	view.hide_ghost()
	view.animate_fold(before, res, sheet)
	_plan = {}


func _on_landed() -> void:
	busy = false
	_idle = 0.0
	portrait.play("Yes", 0.2)
	_refresh()


## The crease along the axis closes into a plane, shown from three quarters.
func finish() -> void:
	if busy or not active:
		return
	busy = true
	view.hide_preview()
	view.hide_ghost()
	var best_before: float = Game.best_plane.get("efficiency", 0.0)
	Game.set_plane(sheet.serialize())
	Audio.play("paper", 0.05)
	root.close()
	var t := create_tween()
	t.tween_property(view, "scale", Vector3(0.12, 1.0, 1.0), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	view.visible = false
	view.scale = Vector3.ONE
	plane.set_design(Game.plane, Game.ECONOMY.size_factor[Game.size_level], Game.hard_level)
	plane.visible = true
	plane.rotation = Vector3(0.5, 2.6, 0.0)
	plane.pop()
	Audio.play("pop", 0.03)
	create_tween().tween_property(plane, "rotation:y", 3.9, 1.3).set_trans(Tween.TRANS_SINE)
	if best_before > 0.0 and Game.plane_stats["efficiency"] > best_before + 0.012:
		sticker.visible = true
		root.open()
		for c in root.get_children():
			(c as CanvasItem).visible = c == sticker
		sticker.pivot_offset = sticker.size * 0.5
		sticker.scale = Vector2.ONE * 0.3
		create_tween().tween_property(sticker, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Audio.play("cheer", 0.0)
		await get_tree().create_timer(0.7).timeout
	await get_tree().create_timer(1.2).timeout
	for c in root.get_children():
		(c as CanvasItem).visible = true
	busy = false
	done.emit()


func _process(delta: float) -> void:
	if not active:
		return
	_idle += delta
	if hint.visible:
		hint.modulate.a = 0.75 + 0.25 * sin(_idle * 4.0)
	if portrait.clip != "Idle" and _idle > 1.4:
		portrait.play("Idle", 0.4)
