@tool
class_name Icon
extends Control
## Crisp vector icons drawn in code, so they stay sharp on every screen.

@export var kind: String = "plane":
	set(v):
		kind = v
		queue_redraw()
@export var color: Color = Color.WHITE:
	set(v):
		color = v
		queue_redraw()
@export var accent: Color = Color("#3b3357"):
	set(v):
		accent = v
		queue_redraw()
@export var sides: int = 7:
	set(v):
		sides = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _p(x: float, y: float) -> Vector2:
	var s := minf(size.x, size.y)
	return size * 0.5 + Vector2(x, y) * s * 0.5


func _poly(pts: Array, c: Color) -> void:
	var out := PackedVector2Array()
	for q in pts:
		out.append(_p(q[0], q[1]))
	draw_colored_polygon(out, c)
	out.append(out[0])
	draw_polyline(out, c, 1.5, true)


func _regular(n: int, r: float, c: Color, phase: float = -PI / 2) -> void:
	var pts := []
	for i in n:
		var a := phase + TAU * i / n
		pts.append([cos(a) * r, sin(a) * r])
	_poly(pts, c)


func _circle(x: float, y: float, r: float, c: Color) -> void:
	draw_circle(_p(x, y), r * minf(size.x, size.y) * 0.5, c, true, -1.0, true)


func _line(pts: Array, c: Color, w: float) -> void:
	var out := PackedVector2Array()
	for q in pts:
		out.append(_p(q[0], q[1]))
	draw_polyline(out, c, w * minf(size.x, size.y) * 0.5, true)
	for q in [out[0], out[out.size() - 1]]:
		draw_circle(q, w * minf(size.x, size.y) * 0.25, c)


func _draw() -> void:
	match kind:
		"plane":
			_poly([[0.9, -0.75], [-0.9, -0.12], [-0.28, 0.18]], color)
			_poly([[0.9, -0.75], [-0.28, 0.18], [-0.16, 0.75]], color.darkened(0.16))
			_poly([[0.9, -0.75], [-0.16, 0.75], [0.12, 0.34]], color.darkened(0.3))
			_poly([[0.9, -0.75], [0.12, 0.34], [0.55, 0.58]], color.darkened(0.06))
		"fan":
			for i in 4:
				var a := TAU * i / 4
				var pts := PackedVector2Array()
				for k in 14:
					var t := TAU * k / 14
					var local := Vector2(0.48 + cos(t) * 0.38, sin(t) * 0.24).rotated(a + 0.25)
					pts.append(_p(local.x, local.y))
				draw_colored_polygon(pts, color)
			_circle(0, 0, 0.2, accent)
		"coin":
			_circle(0, 0, 0.95, Color("#e8970f"))
			_circle(0, -0.04, 0.86, Color("#ffd23f"))
			_circle(0, -0.04, 0.62, Color("#f7b522"))
			_poly([[0.42, -0.34], [-0.42, -0.08], [-0.12, 0.05]], Color("#fff3c4"))
			_poly([[0.42, -0.34], [-0.12, 0.05], [0.06, 0.36]], Color("#ffe58a"))
		"heart":
			var pts := []
			for k in 36:
				var t := TAU * k / 36
				pts.append([16 * pow(sin(t), 3) / 17.0, -(13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)) / 17.0])
			_poly(pts, color)
			_circle(-0.42, -0.38, 0.13, Color(1, 1, 1, 0.75))
		"rabbit":
			for s in [-1.0, 1.0]:
				var pts := PackedVector2Array()
				var inner := PackedVector2Array()
				for k in 20:
					var t := TAU * k / 20
					var v := Vector2(cos(t) * 0.17, sin(t) * 0.46).rotated(s * 0.2) + Vector2(s * 0.27, -0.42)
					pts.append(_p(v.x, v.y))
					var w := Vector2(cos(t) * 0.08, sin(t) * 0.33).rotated(s * 0.2) + Vector2(s * 0.27, -0.42)
					inner.append(_p(w.x, w.y))
				draw_colored_polygon(pts, color)
				draw_colored_polygon(inner, Color("#ff9cc0"))
			_circle(0, 0.28, 0.6, color)
			_circle(-0.22, 0.2, 0.08, accent)
			_circle(0.22, 0.2, 0.08, accent)
			_poly([[-0.1, 0.36], [0.1, 0.36], [0.0, 0.47]], Color("#ff6fa0"))
		"wing":
			_poly([[-0.9, 0.3], [-0.5, -0.35], [0.1, -0.7], [0.95, -0.75], [0.55, -0.42], [0.82, -0.3], [0.38, -0.05], [0.58, 0.12], [0.1, 0.28], [0.2, 0.5], [-0.35, 0.55]], color)
		"balance":
			_line([[0, -0.7], [0, 0.7]], color, 0.14)
			_line([[-0.68, -0.5], [0.68, -0.5]], color, 0.14)
			_line([[-0.45, 0.75], [0.45, 0.75]], color, 0.16)
			for s in [-1.0, 1.0]:
				_line([[s * 0.68, -0.48], [s * 0.9, 0.08]], color, 0.07)
				_line([[s * 0.68, -0.48], [s * 0.46, 0.08]], color, 0.07)
				_poly([[s * 0.95, 0.1], [s * 0.41, 0.1], [s * 0.54, 0.34], [s * 0.82, 0.34]], color)
		"gauge":
			var pts := PackedVector2Array()
			for k in 25:
				var a := PI + PI * k / 24
				pts.append(_p(cos(a) * 0.8, sin(a) * 0.8 + 0.3))
			draw_polyline(pts, color, minf(size.x, size.y) * 0.11, true)
			_line([[0, 0.3], [0.38, -0.2]], color, 0.14)
			_circle(0, 0.3, 0.18, color)
		"square":
			_poly([[-0.62, -0.62], [0.62, -0.62], [0.62, 0.62], [-0.62, 0.62]], color)
		"rect":
			_poly([[-0.48, -0.7], [0.48, -0.7], [0.48, 0.7], [-0.48, 0.7]], color)
		"circle":
			_circle(0, 0, 0.7, color)
		"hexagon":
			_regular(6, 0.74, color, 0.0)
		"polygon":
			_regular(sides, 0.74, color)
		"gear":
			for i in 8:
				var a := TAU * i / 8
				_line([[cos(a) * 0.5, sin(a) * 0.5], [cos(a) * 0.78, sin(a) * 0.78]], color, 0.3)
			_circle(0, 0, 0.56, color)
			_circle(0, 0, 0.24, accent)
		"undo":
			var pts := PackedVector2Array()
			for k in 22:
				var a := -PI * 0.85 + PI * 1.45 * k / 21
				pts.append(_p(cos(a) * 0.55 + 0.06, sin(a) * 0.55 + 0.1))
			draw_polyline(pts, color, minf(size.x, size.y) * 0.1, true)
			_poly([[-0.82, -0.3], [-0.2, -0.42], [-0.46, 0.18]], color)
		"reset":
			_poly([[-0.55, -0.72], [0.25, -0.72], [0.55, -0.42], [0.55, 0.72], [-0.55, 0.72]], color)
			_poly([[0.25, -0.72], [0.55, -0.42], [0.25, -0.42]], accent)
		"mirror":
			_line([[0, -0.75], [0, 0.75]], color, 0.09)
			_poly([[-0.16, -0.5], [-0.82, 0.45], [-0.16, 0.45]], color)
			_poly([[0.16, -0.5], [0.82, 0.45], [0.16, 0.45]], Color(color, 0.6))
		"close":
			_line([[-0.45, -0.45], [0.45, 0.45]], color, 0.22)
			_line([[0.45, -0.45], [-0.45, 0.45]], color, 0.22)
		"check":
			_line([[-0.55, 0.0], [-0.12, 0.45], [0.6, -0.42]], color, 0.24)
		"play":
			_poly([[-0.42, -0.62], [0.66, 0.0], [-0.42, 0.62]], color)
		"skip":
			_poly([[-0.7, -0.5], [0.05, 0.0], [-0.7, 0.5]], color)
			_poly([[0.0, -0.5], [0.75, 0.0], [0.0, 0.5]], color)
		"speaker_on", "speaker_off":
			_poly([[-0.75, -0.25], [-0.4, -0.25], [0.0, -0.62], [0.0, 0.62], [-0.4, 0.25], [-0.75, 0.25]], color)
			if kind == "speaker_on":
				for r in [0.34, 0.62]:
					var pts := PackedVector2Array()
					for k in 13:
						var a := -0.8 + 1.6 * k / 12
						pts.append(_p(0.08 + cos(a) * r, sin(a) * r))
					draw_polyline(pts, color, minf(size.x, size.y) * 0.07, true)
			else:
				_line([[0.25, -0.28], [0.75, 0.28]], color, 0.14)
				_line([[0.75, -0.28], [0.25, 0.28]], color, 0.14)
		"star":
			var pts := []
			for i in 10:
				var a := -PI / 2 + TAU * i / 10
				var r := 0.88 if i % 2 == 0 else 0.4
				pts.append([cos(a) * r, sin(a) * r])
			_poly(pts, color)
		"rotate":
			_poly([[-0.3, -0.7], [0.3, -0.7], [0.3, 0.7], [-0.3, 0.7]], color)
			_line([[0.45, -0.55], [0.8, -0.2], [0.7, 0.15]], color, 0.12)
