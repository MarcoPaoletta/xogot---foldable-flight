class_name DistanceBar
extends Control
## Rabbit to heart: how far across the void, with the best flight marked.

var value := 0.0
var best := 0.0
var _shown := 0.0

@onready var meters: Label = $Meters


func _process(delta: float) -> void:
	_shown = lerpf(_shown, value, 1.0 - exp(-14.0 * delta))
	meters.text = "%d m" % roundi(value)
	queue_redraw()


func reset(best_distance: float) -> void:
	value = 0.0
	_shown = 0.0
	best = best_distance


func _draw() -> void:
	var void_width: float = Game.ECONOMY.void_width
	var bar := Rect2(50, 34, size.x - 100, 34)
	var back := StyleBoxFlat.new()
	back.set_corner_radius_all(17)
	back.bg_color = Color(1, 1, 1, 0.92)
	back.shadow_color = Color(0.2, 0.15, 0.35, 0.25)
	back.shadow_size = 8
	draw_style_box(back, bar.grow(6))
	var track := back.duplicate() as StyleBoxFlat
	track.bg_color = Color("#b9b6e8")
	track.shadow_size = 0
	draw_style_box(track, bar)
	var fill := clampf(_shown / void_width, 0.0, 1.0)
	if fill > 0.02:
		var f := track.duplicate() as StyleBoxFlat
		f.bg_color = Color("#ffc53d")
		draw_style_box(f, Rect2(bar.position, Vector2(bar.size.x * fill, bar.size.y)))
	if best > 1.0:
		var x := bar.position.x + bar.size.x * clampf(best / void_width, 0.0, 1.0)
		draw_line(Vector2(x, bar.position.y - 10), Vector2(x, bar.end.y + 10), Color("#ff6f91"), 7.0, true)
		draw_circle(Vector2(x, bar.position.y - 12), 9.0, Color("#ff6f91"))
