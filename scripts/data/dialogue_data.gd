class_name DialogueData
extends Resource
## Every spoken line. Each entry is [speaker, text].

@export var lines: Dictionary = {}
@export var biscuit_color: Color = Color("#4f9d69")
@export var mochi_color: Color = Color("#a77be0")
@export var specialist_colors: PackedColorArray = PackedColorArray([Color("#e9b21f"), Color("#f08a2c"), Color("#3f9be0")])


func speaker(id: String) -> String:
	return lines[id][0]


func text(id: String) -> String:
	return lines[id][1]


func color_of(id: String) -> Color:
	match speaker(id):
		"Biscuit":
			return biscuit_color
		"Mochi":
			return mochi_color
		"Rivet":
			return specialist_colors[0]
		"Ruler":
			return specialist_colors[1]
	return specialist_colors[2]
