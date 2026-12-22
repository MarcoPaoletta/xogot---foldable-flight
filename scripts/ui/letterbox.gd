extends Control
## Cinema bars, eight percent of the height each.

@onready var top: ColorRect = $Top
@onready var bottom: ColorRect = $Bottom


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(0.0)


func _place(amount: float) -> void:
	var h := size.y * 0.08
	top.position = Vector2(0, -h + h * amount)
	top.size = Vector2(size.x, h)
	bottom.position = Vector2(0, size.y - h * amount)
	bottom.size = Vector2(size.x, h)


func show_bars(on: bool) -> void:
	visible = true
	var from := 0.0 if on else 1.0
	var t := create_tween()
	t.tween_method(_place, from, 1.0 - from, 0.5).set_trans(Tween.TRANS_SINE)
	if not on:
		t.tween_callback(hide)
