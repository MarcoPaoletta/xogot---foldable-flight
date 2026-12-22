class_name PadData
extends Resource
## What one floor pad sells.

@export_enum("fan", "size", "hard", "bp0", "bp1", "bp2") var kind: String = "size"
@export var level: int = 1
@export var color: Color = Color("#7ee0b0")
@export var caption: String = ""
