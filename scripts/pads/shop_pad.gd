class_name ShopPad
extends Node3D
## A floor pad: stand on it, coins pour in, the upgrade pops into the world.

signal bought(pad: ShopPad)

@export var data: PadData
## The thing on sale, floating beside the pad. It leaves once bought.
@export var display_path: NodePath
## The pad that must be bought before this one rises.
@export var requires: NodePath
@export var coin_scene: PackedScene
@export var dust_scene: PackedScene
@export var confetti_scene: PackedScene

var kind := ""
var level := 1
var color := Color.WHITE
var done := false
var available := false
var paid := 0
var price := 0
var _inside := false
var _wait := 0.0
var _rate := 0.0
var _carry := 0.0
var _coin_clock := 0.0
var _denied := false
var _preview := 0.0
var player: Node3D

@onready var body: Node3D = $Body
@onready var top: MeshInstance3D = $Body/Top
@onready var ring: MeshInstance3D = $Body/Ring
@onready var price_label: Label3D = $Body/Price
@onready var coin_icon: Node3D = $Body/CoinIcon
@onready var caption_label: Label3D = $Caption
@onready var check: Node3D = $Body/Check
@onready var area: Area3D = $Area

var display: Node3D
var _display_home := Vector3.ZERO

var _ring_mat: ShaderMaterial
var _top_mat: StandardMaterial3D
var _time := 0.0


func _ready() -> void:
	# flat things on the ground: their shadows cost draw calls and show nothing
	for mesh in find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kind = data.kind
	level = data.level
	color = data.color
	display = get_node_or_null(display_path) as Node3D
	if display:
		_display_home = display.position
	_top_mat = top.mesh.surface_get_material(0).duplicate()
	top.set_surface_override_material(0, _top_mat)
	_ring_mat = ring.get_surface_override_material(0).duplicate()
	ring.set_surface_override_material(0, _ring_mat)
	area.body_entered.connect(_on_enter)
	area.body_exited.connect(_on_exit)
	caption_label.text = data.caption
	reset.call_deferred()


func reset() -> void:
	price = Game.price_of(kind, level)
	done = Game.level_of(kind) >= level
	paid = price if done else 0
	_inside = false
	_top_mat.albedo_color = Color(0.62, 0.6, 0.72) if done else Color.WHITE
	var prev: ShopPad = get_node_or_null(requires) as ShopPad
	available = prev == null or Game.level_of(prev.kind) >= prev.level
	visible = available
	area.monitoring = available
	body.position.y = 0.0
	_refresh()


func _refresh() -> void:
	price_label.text = str(price - paid)
	price_label.visible = not done
	coin_icon.visible = not done
	check.visible = done
	if display:
		display.visible = not done and available
	_ring_mat.set_shader_parameter("fill", 1.0 if done else float(paid) / float(price))
	_ring_mat.set_shader_parameter("tint", Color("#b9f7c8") if done else Color("#ffffff"))


## Raises the pad from the ground once the one before it is bought.
func rise() -> void:
	available = true
	visible = true
	area.monitoring = true
	body.position.y = -0.7
	scale = Vector3.ONE * 0.3
	if display:
		display.visible = not done
	var t := create_tween().set_parallel()
	t.tween_property(body, "position:y", 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Audio.play("pop", 0.04)
	FxOnce.spawn(dust_scene, get_parent(), global_position + Vector3.UP * 0.2)


func _on_enter(b: Node3D) -> void:
	if b is Biscuit:
		_inside = true
		player = b
		_wait = 0.3
		_rate = 0.0
		_carry = 0.0
		_denied = false
		_preview = float(paid) / float(maxi(1, price))
		if not done:
			create_tween().tween_property(body, "position:y", -0.06, 0.1)


func _on_exit(b: Node3D) -> void:
	if b is Biscuit:
		_inside = false
		create_tween().tween_property(body, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_time += delta
	coin_icon.rotation.y = _time * 2.0
	if display and display.visible:
		display.position.y = _display_home.y + sin(_time * 1.8 + position.x) * 0.1
		display.rotation.y += delta * 0.8
	if not _inside or done or not available or not player.get("control_enabled"):
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if paid >= price:
		return
	if Game.coins < price - paid:
		# not enough: the bar shows how far the wallet would reach, takes nothing, then says no
		if not _denied:
			var reach := float(paid + Game.coins) / price
			_preview = minf(reach, _preview + delta * 1.4)
			_ring_mat.set_shader_parameter("fill", _preview)
			if _preview >= reach:
				_deny()
		return
	# the drain accelerates: a cheap pad in 1.2 s, the dearest in 2 s
	var total := lerpf(1.2, 2.0, clampf((price - 35) / 485.0, 0.0, 1.0))
	_rate = minf(1.0, _rate + delta * 2.2)
	_carry += price / total * lerpf(0.45, 1.45, _rate) * delta
	var amount := mini(mini(int(_carry), Game.coins), price - paid)
	if amount > 0:
		_carry -= amount
		Game.spend(amount)
		paid += amount
		_refresh()
		_coin_clock -= delta
		if _coin_clock <= 0.0:
			_coin_clock = 0.07
			_fly_coin()
			Audio.play_pitched("tick", 0.9 + 0.9 * float(paid) / price)
	if paid >= price:
		_complete()


## Presenter shortcut: the full purchase feedback without walking there.
func force_buy() -> void:
	if not done:
		paid = price
		_complete()


func _fly_coin() -> void:
	var coin := coin_scene.instantiate() as Node3D
	get_parent().add_child(coin)
	coin.scale = Vector3.ONE * 1.15
	var from := player.global_position + Vector3.UP * 1.0
	var to := global_position + Vector3.UP * 0.25
	var t := coin.create_tween()
	t.tween_method(func(u: float) -> void:
		coin.global_position = from.lerp(to, u) + Vector3.UP * sin(u * PI) * 1.6
		coin.rotation.y = u * 9.0
	, 0.0, 1.0, 0.32)
	t.tween_callback(coin.queue_free)


func _deny() -> void:
	_denied = true
	Audio.play("nope", 0.0)
	_ring_mat.set_shader_parameter("tint", Color("#ff5f6d"))
	var t := create_tween()
	for x in [0.12, -0.1, 0.07, -0.04, 0.0]:
		t.tween_property(body, "position:x", x, 0.05)
	t.tween_interval(0.35)
	t.tween_callback(func() -> void:
		_ring_mat.set_shader_parameter("tint", Color.WHITE)
		_refresh())
	var p := create_tween()
	p.tween_property(price_label, "scale", Vector3.ONE * 1.35, 0.12)
	p.tween_property(price_label, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)


func _complete() -> void:
	done = true
	_top_mat.albedo_color = Color(2.0, 2.0, 2.0)
	create_tween().tween_property(_top_mat, "albedo_color", Color(0.62, 0.6, 0.72), 0.5)
	_refresh()
	Game.grant(kind, level)
	Audio.play("buy", 0.0)
	Audio.buzz(40)
	FxOnce.spawn(dust_scene, get_parent(), global_position + Vector3.UP * 0.2, 1.4)
	FxOnce.spawn(confetti_scene, get_parent(), global_position + Vector3.UP * 1.2)
	check.scale = Vector3.ONE * 0.2
	create_tween().tween_property(check, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bought.emit(self)
