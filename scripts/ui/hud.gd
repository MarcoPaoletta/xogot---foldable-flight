class_name Hud
extends Screen
## Island HUD: wallet, best flight, joystick, one context button and the gear.

signal context_pressed
signal gear_pressed

var context := ""
var _spin := 0.0

@onready var joystick: Joystick = $Joystick
@onready var button: JuiceButton = $Context
@onready var button_icon: Icon = $Context/Icon
@onready var button_label: Label = $Context/Label
@onready var best_chip: Control = $Best
@onready var best_label: Label = $Best/Row/Value
@onready var toast: Label = $Toast


func _ready() -> void:
	button.pressed.connect(func() -> void: context_pressed.emit())
	($Gear as JuiceButton).pressed.connect(func() -> void: gear_pressed.emit())
	button.visible = false
	toast.modulate.a = 0.0


## "" hides the button, "fold" or "fan" shows it.
func set_context(kind: String) -> void:
	if kind == context:
		return
	context = kind
	button.visible = kind != ""
	if kind == "":
		return
	var fan := kind == "fan"
	button_icon.kind = "fan" if fan else "plane"
	button_label.text = "FAN" if fan else "FOLD"
	button.button_pressed = fan
	button.pivot_offset = button.size * 0.5
	button.scale = Vector2.ONE * 0.4
	create_tween().tween_property(button, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_best(meters: float) -> void:
	best_chip.visible = meters > 0.0
	best_label.text = "Best %d m" % roundi(meters)


func say(text: String) -> void:
	toast.text = text
	toast.modulate.a = 1.0
	toast.pivot_offset = toast.size * 0.5
	toast.scale = Vector2.ONE * 0.7
	var t := create_tween()
	t.tween_property(toast, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(2.0)
	t.tween_property(toast, "modulate:a", 0.0, 0.4)


func _process(delta: float) -> void:
	if context == "fan":
		_spin += delta * (9.0 if button.get_draw_mode() == BaseButton.DRAW_PRESSED else 2.2)
		button_icon.pivot_offset = button_icon.size * 0.5
		button_icon.rotation = _spin
		var pulse := 1.0 + 0.03 * sin(Time.get_ticks_msec() * 0.006)
		button_icon.scale = Vector2.ONE * pulse
	else:
		button_icon.rotation = 0.0
