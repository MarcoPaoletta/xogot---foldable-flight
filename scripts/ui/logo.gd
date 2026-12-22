@tool
class_name Logo
extends Control
## The title, folded out of paper.

@export var font: Font
@export var line_one: String = "Foldable"
@export var line_two: String = "Flight"

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	if not Engine.is_editor_hint():
		queue_redraw()


func _banner(top: float, h: float, inset: float, tilt: float) -> void:
	var w := size.x
	var a := PackedVector2Array([Vector2(inset, top + tilt), Vector2(w - inset, top - tilt), Vector2(w - inset - 34, top + h - tilt), Vector2(inset + 34, top + h + tilt)])
	var shadow := PackedVector2Array()
	for p in a:
		shadow.append(p + Vector2(0, 14))
	draw_colored_polygon(shadow, Color(0.25, 0.16, 0.42, 0.25))
	draw_colored_polygon(a, Color("#fffaf1"))
	draw_colored_polygon(PackedVector2Array([a[0], Vector2(inset + 110, top + tilt * 0.6), a[3]]), Color("#e7dcf6"))
	draw_colored_polygon(PackedVector2Array([a[1], a[2], Vector2(w - inset - 120, top + h * 0.7)]), Color("#f1e8fb"))


func _word(text: String, baseline: float, px: int, color: Color) -> void:
	if not font:
		return
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var at := Vector2((size.x - w) * 0.5, baseline)
	draw_string_outline(font, at + Vector2(0, 7), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 22, Color("#4a3a78"))
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 20, Color("#4a3a78"))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


func _draw() -> void:
	var bob := sin(_time * 1.6) * 6.0
	_banner(46 + bob, 176, 20, 16)
	_banner(214 - bob * 0.5, 176, 96, -10)
	_word(line_one, 180 + bob, 154, Color("#ff8a6b"))
	_word(line_two, 352 - bob * 0.5, 162, Color("#62d4a4"))
	var p := Vector2(size.x - 110, 30 - bob)
	draw_colored_polygon(PackedVector2Array([p + Vector2(130, -50), p + Vector2(-40, 0), p + Vector2(20, 24)]), Color.WHITE)
	draw_colored_polygon(PackedVector2Array([p + Vector2(130, -50), p + Vector2(20, 24), p + Vector2(34, 74)]), Color("#d9cdf0"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(130, -50), p + Vector2(34, 74), p + Vector2(58, 34)]), Color("#b9a8de"))
