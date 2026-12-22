class_name TitleScreen
extends Screen
## Logo, Play and Settings over the key art.

signal play_pressed
signal settings_pressed


func _ready() -> void:
	($Play as JuiceButton).pressed.connect(func() -> void: play_pressed.emit())
	($Settings as JuiceButton).pressed.connect(func() -> void: settings_pressed.emit())


func _process(_delta: float) -> void:
	if is_open:
		var b := $Play as Control
		if (b as JuiceButton).scale.x > 0.98 and (b as JuiceButton).scale.x < 1.03 and not (b as JuiceButton).is_hovered():
			($Play/Glow as CanvasItem).modulate.a = 0.35 + 0.35 * sin(Time.get_ticks_msec() * 0.004)
