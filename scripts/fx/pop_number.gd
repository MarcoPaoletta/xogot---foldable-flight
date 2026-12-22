class_name PopNumber
extends Node3D
## A "+3" that leaps out of a coin and fades.

@onready var label: Label3D = $Label


func show_value(text: String, color: Color) -> void:
	label.text = text
	label.modulate = color
	scale = Vector3.ONE * 0.3
	var t := create_tween().set_parallel()
	t.tween_property(self, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position:y", position.y + 1.1, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(label, "modulate:a", 0.0, 0.25).set_delay(0.45)
	t.tween_property(label, "outline_modulate:a", 0.0, 0.25).set_delay(0.45)
	t.chain().tween_callback(queue_free)
