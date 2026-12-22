class_name EndCard
extends Screen
## The run in numbers, after the hug.

signal action(name: String)


func _ready() -> void:
	for b in find_children("*", "JuiceButton", true, false):
		var button := b as JuiceButton
		button.pressed.connect(func() -> void: action.emit(String(button.name)))


func show_stats() -> void:
	var best: Dictionary = Game.best_plane
	var shape := String(best.get("shape", "square"))
	var names := {"square": "Square", "rect": "Rectangle", "circle": "Circle", "hexagon": "Hexagon", "polygon": "%d sided" % int(best.get("sides", 7))}
	var design := String(best.get("name", ""))
	($Card/Body/Stats/Flights/Value as Label).text = str(Game.flights)
	($Card/Body/Stats/Coins/Value as Label).text = str(Game.coins_collected)
	($Card/Body/Stats/Plane/Value as Label).text = "%d%% %s" % [roundi(best.get("efficiency", 0.0) * 100.0), design if design != "" else names[shape]]
	var s := int(Game.run_seconds)
	($Card/Body/Stats/Time/Value as Label).text = "%d:%02d" % [floori(s / 60.0), s % 60]
	open()
