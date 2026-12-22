class_name FoldSheet
extends RefCounted
## Pure folding model. The sheet is a set of convex facets: each keeps its original polygon in
## sheet space plus the 2D transform that maps it to where it lies now. Nose is +Y, axis is x = 0.

const EPS := 0.0008
const MAX_FOLDS := 10
const MIN_FLAP := 0.02

var shape: String = "square"
var sides: int = 7
var facets: Array[Dictionary] = []
var history: Array[Dictionary] = []
var creases: Array[PackedVector2Array] = []


func _init(p_shape: String = "square", p_sides: int = 7) -> void:
	reset(p_shape, p_sides)


func reset(p_shape: String = shape, p_sides: int = sides) -> void:
	shape = p_shape
	sides = clampi(p_sides, 3, 12)
	history.clear()
	creases.clear()
	facets = [{"src": outline(shape, sides), "xf": Transform2D.IDENTITY, "layer": 0}]


## Every shape has area 1 and its centroid on the origin.
static func outline(p_shape: String, p_sides: int = 7) -> PackedVector2Array:
	var pts := PackedVector2Array()
	match p_shape:
		"square":
			pts = PackedVector2Array([Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)])
		"rect":
			var w := 1.0 / sqrt(1.414)
			var h := w * 1.414
			pts = PackedVector2Array([Vector2(-w, -h) * 0.5, Vector2(w, -h) * 0.5, Vector2(w, h) * 0.5, Vector2(-w, h) * 0.5])
		_:
			var n := 32 if p_shape == "circle" else (6 if p_shape == "hexagon" else p_sides)
			var r := sqrt(2.0 / (n * sin(TAU / n)))
			for i in n:
				var a := PI * 0.5 + TAU * i / n
				pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


static func apply(xf: Transform2D, pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(pts.size())
	for i in pts.size():
		out[i] = xf * pts[i]
	return out


static func area_of(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		a += p[i].cross(p[(i + 1) % p.size()])
	return absf(a) * 0.5


static func reflection(point: Vector2, normal: Vector2) -> Transform2D:
	var n := normal.normalized()
	var x := Vector2(1, 0) - 2.0 * n.x * n
	var y := Vector2(0, 1) - 2.0 * n.y * n
	var o := 2.0 * point.dot(n) * n
	return Transform2D(x, y, o)


## Splits a convex polygon by a line. Returns [positive side, negative side, cut segment].
static func split(poly: PackedVector2Array, point: Vector2, normal: Vector2) -> Array:
	var pos := PackedVector2Array()
	var neg := PackedVector2Array()
	var cut := PackedVector2Array()
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var da := (a - point).dot(normal)
		var db := (b - point).dot(normal)
		if da >= -EPS:
			pos.append(a)
		if da <= EPS:
			neg.append(a)
		if absf(da) <= EPS:
			cut.append(a)
		if (da > EPS and db < -EPS) or (da < -EPS and db > EPS):
			var m := a.lerp(b, da / (da - db))
			pos.append(m)
			neg.append(m)
			cut.append(m)
	if pos.size() < 3 or area_of(pos) < 0.00002:
		pos = PackedVector2Array()
	if neg.size() < 3 or area_of(neg) < 0.00002:
		neg = PackedVector2Array()
	return [pos, neg, cut]


func max_layer() -> int:
	var m := 0
	for f in facets:
		m = maxi(m, f["layer"])
	return m


func fold_count() -> int:
	return history.size()


## Computes a fold without committing it. point is on the crease, normal points at the moving side.
## Returns {ok, reason, staying, moving, creases, mirrored, lines}.
func plan(point: Vector2, normal: Vector2, mirror: bool) -> Dictionary:
	var n := normal.normalized()
	var lines: Array = [[point, n]]
	var mirrored := false
	if mirror:
		var first := _cut(lines)
		var min_x := 9.0
		var max_x := -9.0
		for f in first["moving"]:
			for p in apply(f["xf"], f["src"]):
				min_x = minf(min_x, p.x)
				max_x = maxf(max_x, p.x)
		if min_x > -0.012 or max_x < 0.012:
			lines.append([Vector2(-point.x, point.y), Vector2(-n.x, n.y)])
			mirrored = true
	var res := _cut(lines)
	res["mirrored"] = mirrored
	res["lines"] = lines
	var moving_area := 0.0
	for f in res["moving"]:
		moving_area += area_of(f["src"])
	var staying_area := 0.0
	for f in res["staying"]:
		staying_area += area_of(f["src"])
	res["ok"] = true
	res["reason"] = ""
	if history.size() >= MAX_FOLDS:
		res["ok"] = false
		res["reason"] = "max"
	elif moving_area < MIN_FLAP:
		res["ok"] = false
		res["reason"] = "small"
	elif staying_area < MIN_FLAP:
		res["ok"] = false
		res["reason"] = "whole"
	return res


func _cut(lines: Array) -> Dictionary:
	var staying: Array[Dictionary] = []
	var moving: Array[Dictionary] = []
	var cuts: Array[PackedVector2Array] = []
	for f in facets:
		var xf: Transform2D = f["xf"]
		var inv := xf.affine_inverse()
		var rest: Array = [f["src"]]
		for li in lines.size():
			var line: Array = lines[li]
			var lp: Vector2 = inv * (line[0] as Vector2)
			var ln: Vector2 = inv.basis_xform(line[1]).normalized()
			var next_rest: Array = []
			for poly in rest:
				var parts := split(poly, lp, ln)
				if not (parts[0] as PackedVector2Array).is_empty():
					moving.append({"src": parts[0], "xf": xf, "layer": f["layer"], "line": li})
				if not (parts[1] as PackedVector2Array).is_empty():
					next_rest.append(parts[1])
					if not (parts[0] as PackedVector2Array).is_empty() and (parts[2] as PackedVector2Array).size() >= 2:
						cuts.append(PackedVector2Array([parts[2][0], parts[2][parts[2].size() - 1]]))
			rest = next_rest
		for poly in rest:
			staying.append({"src": poly, "xf": xf, "layer": f["layer"]})
	return {"staying": staying, "moving": moving, "creases": cuts}


## Commits a planned fold: moving facets are reflected and stacked on top in reverse order.
func commit(res: Dictionary) -> void:
	var top := max_layer()
	var moving_top := 0
	for f in res["moving"]:
		moving_top = maxi(moving_top, f["layer"])
	var out: Array[Dictionary] = []
	out.append_array(res["staying"])
	var lines: Array = res["lines"]
	for f in res["moving"]:
		var line: Array = lines[f["line"]]
		var r := reflection(line[0], line[1])
		out.append({"src": f["src"], "xf": r * (f["xf"] as Transform2D), "layer": top + 1 + moving_top - int(f["layer"])})
	facets = out
	creases.append_array(res["creases"])
	_compress_layers()


func _compress_layers() -> void:
	var used := {}
	for f in facets:
		used[f["layer"]] = true
	var keys := used.keys()
	keys.sort()
	var order := {}
	for i in keys.size():
		order[keys[i]] = i
	for f in facets:
		f["layer"] = order[f["layer"]]


## Plans and commits. Returns the plan result (check "ok").
func fold(point: Vector2, normal: Vector2, mirror: bool) -> Dictionary:
	var res := plan(point, normal, mirror)
	if res["ok"]:
		commit(res)
		history.append({"p": point, "n": normal.normalized(), "m": mirror})
	return res


## Fold "bring this point to there": the crease is the perpendicular bisector of the drag.
func drag_fold(from: Vector2, to: Vector2, mirror: bool) -> Dictionary:
	return fold((from + to) * 0.5, from - to, mirror)


func undo() -> bool:
	if history.is_empty():
		return false
	var keep := history.slice(0, history.size() - 1)
	reset()
	replay(keep)
	return true


func replay(folds: Array) -> void:
	for h in folds:
		fold(h["p"], h["n"], h["m"])


func serialize() -> Dictionary:
	return {"shape": shape, "sides": sides, "history": history.duplicate(true)}


static func deserialize(d: Dictionary) -> FoldSheet:
	var s := FoldSheet.new(d.get("shape", "square"), d.get("sides", 7))
	s.replay(d.get("history", []))
	return s


## Snaps a raw crease (from a drag) to 7.5 degree angles and to nearby features.
func snap_drag(from: Vector2, to: Vector2) -> Dictionary:
	var point := (from + to) * 0.5
	var normal := (from - to).normalized()
	var step := deg_to_rad(7.5)
	var raw := normal.angle()
	var ang := roundf(raw / step) * step
	var snapped_angle := absf(angle_difference(raw, ang)) < deg_to_rad(2.5)
	normal = Vector2.from_angle(ang)
	var best := 0.04
	var target := Vector2.INF
	var feats: Array[Vector2] = [Vector2.ZERO]
	for f in facets:
		var poly := apply(f["xf"], f["src"])
		for i in poly.size():
			feats.append(poly[i])
			feats.append((poly[i] + poly[(i + 1) % poly.size()]) * 0.5)
	for p in feats:
		var d := absf((p - point).dot(normal))
		if d < best:
			best = d
			target = p
	var is_snapped := snapped_angle
	if target != Vector2.INF:
		point += normal * (target - point).dot(normal)
		is_snapped = true
	if absf(normal.y) < 0.01 and absf(point.x) < 0.04:
		point.x = 0.0
		is_snapped = true
	return {"point": point, "normal": normal, "snapped": is_snapped}


## Closest point of the folded outline to p, and its distance (for grabbing corners and edges).
func closest_outline_point(p: Vector2) -> Dictionary:
	var best := 99.0
	var bp := p
	for f in facets:
		var poly := apply(f["xf"], f["src"])
		for i in poly.size():
			var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
			var d := p.distance_to(q)
			if d < best:
				best = d
				bp = q
		for v in poly:
			if p.distance_to(v) < minf(best + 0.05, 0.08):
				best = p.distance_to(v)
				bp = v
	return {"point": bp, "distance": best}


func contains(p: Vector2) -> bool:
	for f in facets:
		if Geometry2D.is_point_in_polygon(p, apply(f["xf"], f["src"])):
			return true
	return false
