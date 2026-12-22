class_name OptionsPanel
extends Screen
## Pause and settings share this: toggles that persist, and the actions of the run.

signal action(name: String)

const LABELS := {"sound_on": "Sound", "music_on": "Music", "vibration_on": "Vibration", "mirror_default": "Mirror folds"}


func _ready() -> void:
	for b in find_children("*", "JuiceButton", true, false):
		var button := b as JuiceButton
		if LABELS.has(String(button.name)):
			button.pressed.connect(_toggle.bind(button))
		else:
			button.pressed.connect(func() -> void: action.emit(String(button.name)))


func open() -> void:
	for b in find_children("*", "JuiceButton", true, false):
		if LABELS.has(String(b.name)):
			_label(b as JuiceButton)
	super()


func _toggle(button: JuiceButton) -> void:
	var key := String(button.name)
	Audio.set_option(key, not Audio.get(key))
	_label(button)


func _label(button: JuiceButton) -> void:
	var key := String(button.name)
	var on: bool = Audio.get(key)
	button.text = "%s: %s" % [LABELS[key], "On" if on else "Off"]
	button.button_pressed = on
