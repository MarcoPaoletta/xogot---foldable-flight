class_name CoinCounter
extends PanelContainer
## Coin icon and a number that rolls up as coins land, never before.

@export var follow_wallet: bool = true

var shown := 0.0
var _target := 0
var _punch: Tween

@onready var label: Label = $Row/Value


func _ready() -> void:
	if follow_wallet:
		Game.coins_changed.connect(set_value)
		set_value(Game.coins)
		shown = _target
		label.text = str(_target)


func set_value(v: int) -> void:
	var up := v > _target
	_target = v
	if up:
		pivot_offset = size * 0.5
		if _punch:
			_punch.kill()
		_punch = create_tween()
		scale = Vector2.ONE * 1.12
		_punch.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if absf(shown - _target) < 0.5:
		shown = _target
	else:
		shown = lerpf(shown, _target, 1.0 - exp(-16.0 * delta))
	label.text = str(roundi(shown))
