class_name FoldStats
extends RefCounted
## Measures a folded sheet on a fine grid and turns the measures into flight stats.

const GRID := 120
const HALF := 0.9


## Raster of layer counts over [-HALF, HALF].
static func raster(sheet: FoldSheet) -> PackedInt32Array:
	var cells := PackedInt32Array()
	cells.resize(GRID * GRID)
	var step := 2.0 * HALF / GRID
	for f in sheet.facets:
		var poly := FoldSheet.apply(f["xf"], f["src"])
		var miny := 9.0
		var maxy := -9.0
		for p in poly:
			miny = minf(miny, p.y)
			maxy = maxf(maxy, p.y)
		var r0 := maxi(0, int(ceil((miny + HALF) / step - 0.5)))
		var r1 := mini(GRID - 1, int(floor((maxy + HALF) / step - 0.5)))
		for r in range(r0, r1 + 1):
			var y := -HALF + (r + 0.5) * step + 0.000013
			var x0 := 9.0
			var x1 := -9.0
			for i in poly.size():
				var a := poly[i]
				var b := poly[(i + 1) % poly.size()]
				if (a.y <= y) != (b.y <= y):
					var x := a.x + (y - a.y) / (b.y - a.y) * (b.x - a.x)
					x0 = minf(x0, x)
					x1 = maxf(x1, x)
			if x1 < x0:
				continue
			var c0 := maxi(0, int(ceil((x0 + HALF) / step - 0.5 + 0.0001)))
			var c1 := mini(GRID - 1, int(floor((x1 + HALF) / step - 0.5 - 0.0001)))
			for c in range(c0, c1 + 1):
				cells[r * GRID + c] += 1
	return cells


static func measure(sheet: FoldSheet) -> Dictionary:
	return measure_cells(raster(sheet))


static func measure_cells(cells: PackedInt32Array) -> Dictionary:
	var step := 2.0 * HALF / GRID
	var n := 0
	var layers := 0
	var minx := 9.0
	var maxx := -9.0
	var miny := 9.0
	var maxy := -9.0
	var sum_area_y := 0.0
	var sum_mass_y := 0.0
	var sum_x := 0.0
	var both := 0
	var either := 0
	for r in GRID:
		var y := -HALF + (r + 0.5) * step
		for c in GRID:
			var v := cells[r * GRID + c]
			var m := cells[r * GRID + (GRID - 1 - c)]
			if v > 0 or m > 0:
				either += 1
				if v > 0 and m > 0:
					both += 1
			if v == 0:
				continue
			var x := -HALF + (c + 0.5) * step
			n += 1
			layers += v
			sum_area_y += y
			sum_mass_y += y * v
			sum_x += x
			minx = minf(minx, x)
			maxx = maxf(maxx, x)
			miny = minf(miny, y)
			maxy = maxf(maxy, y)
	if n == 0:
		return {"area": 1.0, "span": 1.0, "length": 1.0, "aspect": 1.0, "nose_weight": 0.0, "symmetry": 1.0, "nose_width": 1.0, "thickness": 1.0, "offset": 0.0}
	var area := n * step * step
	var span := maxx - minx + step
	var length := maxy - miny + step
	var tip_rows := int(ceil(length * 0.15 / step))
	var top_r := int((maxy + HALF) / step)
	var tip := 0.0
	for r in range(maxi(0, top_r - tip_rows + 1), mini(GRID, top_r + 1)):
		var w := 0
		for c in GRID:
			if cells[r * GRID + c] > 0:
				w += 1
		tip += w * step
	tip /= tip_rows
	return {
		"area": area,
		"span": span,
		"length": length,
		"aspect": span * span / area,
		"nose_weight": (sum_mass_y / layers - sum_area_y / n) / length,
		"symmetry": float(both) / float(maxi(1, either)),
		"nose_width": clampf(tip / span, 0.0, 1.0),
		"thickness": float(layers) / n,
		"offset": sum_x / n,
	}


## Glide, Stability, Speed (20..100) from the measures alone: the rule every freestyle plane obeys.
static func stats(m: Dictionary, folds: int = 0, pieces: int = 0) -> Dictionary:
	var sym := clampf((float(m["symmetry"]) - 0.72) / 0.28, 0.0, 1.0)
	var nose := clampf(float(m["nose_weight"]) / 0.085, -1.0, 1.0)
	var sharp := 1.0 - float(m["nose_width"])
	var thick := clampf((float(m["thickness"]) - 1.0) / 1.6, 0.0, 1.0)
	var glide := 30.0 + 45.0 * (float(m["aspect"]) - 1.0) + 34.0 * (1.0 - float(m["area"])) + 25.0 * (float(m["span"]) - 1.0)
	var stab := 20.0 + 30.0 * maxf(nose, 0.0) + 22.0 * thick + 20.0 * sharp + minf(nose, 0.0) * 14.0
	var speed := 20.0 + 24.0 * thick + 34.0 * sharp + 10.0 * maxf(nose, 0.0)
	# crumpling: folds past the fourth tire the paper
	var tired := 1.0 - clampf(0.035 * maxi(0, pieces - 12) + 0.04 * maxi(0, folds - 5), 0.0, 0.45)
	glide *= (0.55 + 0.45 * sym) * tired
	stab *= (0.45 + 0.55 * sym) * tired
	speed *= (0.55 + 0.45 * sym) * tired
	return pack(glide, stab, speed, float(m["symmetry"]), float(m["offset"]))


static func pack(glide: float, stab: float, speed: float, symmetry: float, drift: float) -> Dictionary:
	glide = clampf(glide, 20.0, 100.0)
	stab = clampf(stab, 20.0, 100.0)
	speed = clampf(speed, 20.0, 100.0)
	var q := (0.45 * glide + 0.35 * stab + 0.20 * speed) / 100.0
	return {"glide": glide, "stability": stab, "speed": speed, "efficiency": 0.35 + 0.65 * q,
		"symmetry": symmetry, "drift": drift}


## How close two folded sheets are: shared layers over total layers (silhouette times stacking).
static func match_raster(a: PackedInt32Array, b: PackedInt32Array) -> float:
	var lo := 0
	var hi := 0
	for i in a.size():
		lo += mini(a[i], b[i])
		hi += maxi(a[i], b[i])
	return float(lo) / float(maxi(1, hi))


## Full evaluation. refs: the specialists' designs as {raster, glide, stability, speed}.
## A plane that reproduces an engineered design earns that design's numbers.
static func evaluate(sheet: FoldSheet, refs: Array) -> Dictionary:
	var cells := raster(sheet)
	var out := stats(measure_cells(cells), sheet.fold_count(), sheet.facets.size())
	if sheet.fold_count() == 0:
		return out
	for ref in refs:
		var w := smoothstep(0.80, 0.985, match_raster(cells, ref["raster"]))
		if w > 0.0:
			var blend := pack(lerpf(out["glide"], ref["glide"], w), lerpf(out["stability"], ref["stability"], w),
				lerpf(out["speed"], ref["speed"], w), out["symmetry"], out["drift"])
			# an exact copy of a design flies like that design; near copies only ever gain
			if w > 0.92 or blend["efficiency"] > out["efficiency"]:
				out = blend
	return out
