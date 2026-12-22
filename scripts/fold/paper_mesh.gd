class_name PaperMesh
extends RefCounted
## Turns sheet facets into meshes. Behaviour over data: the planes are shapes the player invented.

const EDGE := Color(0.62, 0.60, 0.72, 1.0)
const FRONT := Color(1.0, 0.99, 0.965)
const BACK := Color(0.93, 0.915, 0.945)


static func _tone(xf: Transform2D, layer: int) -> Color:
	var c := FRONT if xf.determinant() > 0.0 else BACK
	return c.darkened(0.012 * (layer % 3))


static func _poly(st: SurfaceTool, pts: PackedVector3Array, uvs: PackedVector2Array, color: Color, normal: Vector3) -> void:
	for i in range(1, pts.size() - 1):
		# Godot draws clockwise triangles as front faces, whichever way the facet was mirrored.
		var turn := (pts[i] - pts[0]).cross(pts[i + 1] - pts[0]).dot(normal)
		for k in ([0, i + 1, i] if turn > 0.0 else [0, i, i + 1]):
			st.set_normal(normal)
			st.set_color(color)
			st.set_uv(uvs[k])
			st.add_vertex(pts[k])


static func _ribbon(st: SurfaceTool, a: Vector3, b: Vector3, width: float, up: Vector3, color: Color) -> void:
	var d := (b - a)
	if d.length() < 0.0001:
		return
	var side := d.normalized().cross(up).normalized() * width * 0.5
	var q := [a - side, a + side, b + side, b - side]
	for k in [0, 2, 1, 0, 3, 2]:
		st.set_normal(up)
		st.set_color(color)
		st.add_vertex(q[k])


static func _new() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _finish(paper: SurfaceTool, lines: SurfaceTool, has_lines: bool) -> ArrayMesh:
	var mesh := paper.commit()
	if has_lines:
		lines.commit(mesh)
	return mesh


## Flat sheet on the cutting mat: XY plane, layers stack toward +Z. Surface 0 paper, surface 1 edges.
static func flat(facets: Array, scale: float, step: float, edge_width: float = 0.006) -> ArrayMesh:
	var paper := _new()
	var lines := _new()
	for f in facets:
		var xf: Transform2D = f["xf"]
		var src: PackedVector2Array = f["src"]
		var cur := FoldSheet.apply(xf, src)
		var z: float = float(f["layer"]) * step
		var pts := PackedVector3Array()
		var uvs := PackedVector2Array()
		for i in cur.size():
			pts.append(Vector3(cur[i].x * scale, cur[i].y * scale, z))
			uvs.append(src[i] + Vector2(0.7, 0.7))
		if xf.determinant() < 0.0:
			pts.reverse()
			uvs.reverse()
		_poly(paper, pts, uvs, _tone(xf, f["layer"]), Vector3.BACK)
		for i in pts.size():
			_ribbon(lines, pts[i] + Vector3(0, 0, step * 0.4), pts[(i + 1) % pts.size()] + Vector3(0, 0, step * 0.4), edge_width, Vector3.BACK, EDGE)
	return _finish(paper, lines, not facets.is_empty())


## The flying plane: nose toward -Z, wings lifted by the dihedral, keel strip below the axis.
## Returns {mesh, seat (Vector3), span, length, nose_z, tail_z}.
static func plane(sheet: FoldSheet, scale: float, dihedral_deg: float = 11.0) -> Dictionary:
	var paper := _new()
	var lines := _new()
	var slope := tan(deg_to_rad(dihedral_deg))
	var step := 0.012 * scale / 2.4
	var min_y := 9.0
	var max_y := -9.0
	var min_x := 9.0
	var max_x := -9.0
	var sum := Vector2.ZERO
	var weight := 0.0
	var top_layer := 0
	for f in sheet.facets:
		var xf: Transform2D = f["xf"]
		var cur := FoldSheet.apply(xf, f["src"])
		var area := FoldSheet.area_of(cur)
		var mid := Vector2.ZERO
		for p in cur:
			mid += p
			min_y = minf(min_y, p.y)
			max_y = maxf(max_y, p.y)
			min_x = minf(min_x, p.x)
			max_x = maxf(max_x, p.x)
		sum += mid / cur.size() * area
		weight += area
		top_layer = maxi(top_layer, f["layer"])
		var parts := FoldSheet.split(cur, Vector2.ZERO, Vector2.RIGHT)
		for side in [parts[0], parts[1]]:
			var poly: PackedVector2Array = side
			if poly.is_empty():
				continue
			var pts := PackedVector3Array()
			var uvs := PackedVector2Array()
			var inv := xf.affine_inverse()
			for p in poly:
				pts.append(Vector3(p.x * scale, (absf(p.x) * slope) * scale + float(f["layer"]) * step, -p.y * scale))
				uvs.append(inv * p + Vector2(0.7, 0.7))
			var normal := (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
			if normal.y < 0.0:
				normal = -normal
			# wind every face so its front looks up
			if (pts[2] - pts[0]).cross(pts[1] - pts[0]).y > 0.0:
				pts.reverse()
				uvs.reverse()
			_poly(paper, pts, uvs, _tone(xf, f["layer"]), normal)
			for i in pts.size():
				var a := pts[i]
				var b := pts[(i + 1) % pts.size()]
				_ribbon(lines, a + Vector3(0, step * 0.45, 0), b + Vector3(0, step * 0.45, 0), 0.012 * scale / 2.4, Vector3.UP, EDGE)
	# keel: a folded fin under the axis, the part a hand would hold
	var center := sum / maxf(weight, 0.001)
	var depth := 0.13 * scale
	var nose := Vector3(0, -0.004, -max_y * scale)
	var tail := Vector3(0, -0.004, -min_y * scale)
	var low_front := Vector3(0, -depth * 0.55, -(max_y - (max_y - min_y) * 0.28) * scale)
	var low_back := Vector3(0, -depth, tail.z - 0.03 * scale)
	for s in [-1.0, 1.0]:
		var off := Vector3(0.006 * s, 0, 0)
		var pts := PackedVector3Array([nose + off, tail + off, low_back + off, low_front + off])
		var uvs := PackedVector2Array([Vector2(0.1, 0.1), Vector2(0.9, 0.1), Vector2(0.9, 0.3), Vector2(0.3, 0.3)])
		_poly(paper, pts, uvs, BACK, Vector3(s, -0.2, 0).normalized())
		_ribbon(lines, low_front + off * 1.3, low_back + off * 1.3, 0.012, Vector3(s, 0, 0), EDGE)
	var seat := Vector3(0, float(top_layer) * step + 0.01, -(center.y - (max_y - min_y) * 0.06) * scale)
	return {"mesh": _finish(paper, lines, true), "seat": seat, "span": (max_x - min_x) * scale,
		"length": (max_y - min_y) * scale, "nose_z": -max_y * scale, "tail_z": -min_y * scale}


## Lines on the mat: solid or dashed ribbons between points, in sheet space.
static func path(points: PackedVector2Array, scale: float, z: float, width: float, color: Color, dash: float = 0.0, closed: bool = false, arrow: bool = false) -> ArrayMesh:
	var st := _new()
	var n := points.size()
	var count := n if closed else n - 1
	var run := 0.0
	var any := false
	for i in count:
		var a := points[i] * scale
		var b := points[(i + 1) % n] * scale
		var seg_len := a.distance_to(b)
		if seg_len < 0.0001:
			continue
		if dash <= 0.0:
			_ribbon(st, Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), width, Vector3.BACK, color)
			any = true
		else:
			var t := 0.0
			while t < seg_len:
				var phase := fmod(run + t, dash * 1.7)
				if phase < dash:
					var e := minf(seg_len, t + (dash - phase))
					var p := a.lerp(b, t / seg_len)
					var q := a.lerp(b, e / seg_len)
					_ribbon(st, Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), width, Vector3.BACK, color)
					any = true
					t = e + 0.0001
				else:
					t += dash * 1.7 - phase + 0.0001
		run += seg_len
	if arrow and n >= 2:
		var tip := points[n - 1] * scale
		var dir := (tip - points[n - 2] * scale).normalized()
		var s := Vector2(-dir.y, dir.x)
		var tri := [tip + dir * width * 3.2, tip + s * width * 2.4, tip - s * width * 2.4]
		for k in [0, 2, 1, 0, 1, 2]:
			st.set_normal(Vector3.BACK)
			st.set_color(color)
			st.add_vertex(Vector3(tri[k].x, tri[k].y, z))
		any = true
	if not any:
		return ArrayMesh.new()
	return st.commit()
