class_name StatBar
extends PanelContainer
## One flight stat with its icon, a bar that tweens and a big number.

@export var fill_color: Color = Color("#5fd9a2")
@export var icon_kind: String = "wing"

var value := 20.0
var _tween: Tween

@onready var bar: ProgressBar = $Row/Bar
@onready var number: Label = $Row/Number


func _ready() -> void:
	var icon := $Row/Icon as Icon
	icon.kind = icon_kind
	icon.color = fill_color.darkened(0.12)
	var box := bar.get_theme_stylebox(&"fill").duplicate() as StyleBoxFlat
	box.bg_color = fill_color
	bar.add_theme_stylebox_override(&"fill", box)


func set_value(v: float, instant: bool = false) -> void:
	var up := v > value + 0.5
	var down := v < value - 0.5
	value = v
	if _tween:
		_tween.kill()
	if instant:
		bar.value = v
		number.text = str(roundi(v))
		return
	_tween = create_tween().set_parallel()
	var from := bar.value
	_tween.tween_method(func(x: float) -> void:
		bar.value = x
		number.text = str(roundi(x))
	, from, v, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	pivot_offset = size * 0.5
	if up or down:
		scale = Vector2.ONE * (1.07 if up else 0.95)
		_tween.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
