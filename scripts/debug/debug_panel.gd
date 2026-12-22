class_name DebugPanel
extends PanelContainer
## The presenter panel (F1 or a three finger tap). Development builds only.

signal action(name: String)

var _touches := {}


func _ready() -> void:
	visible = false
	for b in find_children("*", "Button", true, false):
		var button := b as Button
		button.pressed.connect(func() -> void: action.emit(String(button.name)))


func toggle() -> void:
	if OS.is_debug_build():
		visible = not visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_panel"):
		toggle()
	elif event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_touches[t.index] = true
			if _touches.size() == 3:
				toggle()
		else:
			_touches.erase(t.index)
