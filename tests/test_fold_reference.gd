extends Node
## GDD 6.5 acceptance: the reference planes, built from their fold history, land within 0.03
## of their expected efficiency, and random folding never breaks the sheet.
## Run it alone (F6) or with `xo game eval --file tests/eval_fold_reference.gd`.

const BLUEPRINTS: Array[String] = ["res://data/blueprints/dart.tres", "res://data/blueprints/glider.tres", "res://data/blueprints/long_wing.tres"]
const EXPECTED := {"dart": 0.73, "glider": 0.87, "long_wing": 0.97}
const SHAPES: Array[String] = ["square", "rect", "circle", "hexagon", "polygon"]
const TOLERANCE := 0.03

var lines: Array[String] = []
var failures := 0


func _ready() -> void:
	run()
	for l in lines:
		print(l)


func run() -> Dictionary:
	lines.clear()
	failures = 0
	var refs: Array = []
	var blueprints: Array[BlueprintData] = []
	for path in BLUEPRINTS:
		var bp := load(path) as BlueprintData
		blueprints.append(bp)
		refs.append(bp.design_reference())

	var flat := FoldStats.evaluate(FoldSheet.new("square"), refs)
	_check("flat square", flat["efficiency"], 0.53)

	for bp in blueprints:
		var sheet := FoldSheet.new(bp.shape)
		for f in bp.folds:
			sheet.drag_fold(Vector2(f.x, f.y), Vector2(f.z, f.w), true)
		var s := FoldStats.evaluate(sheet, refs)
		_check("%s (%s, %d folds) G %.0f S %.0f Sp %.0f" % [bp.title, bp.shape, sheet.fold_count(), s["glide"], s["stability"], s["speed"]], s["efficiency"], EXPECTED[bp.id])

	var rng := RandomNumberGenerator.new()
	rng.seed = 20261221
	var sum := 0.0
	var count := 60
	for i in count:
		sum += FoldStats.evaluate(_random_sheet(rng, 6), refs)["efficiency"]
	var mean := sum / count
	var ok := mean >= 0.45 and mean <= 0.55
	failures += 0 if ok else 1
	lines.append("%s crumpled, 6 random folds, mean of %d: %.3f (0.45 to 0.55)" % ["PASS" if ok else "FAIL", count, mean])

	var low := 1.0
	var broken := 0
	var most := 0
	for i in 200:
		var sheet := _random_sheet(rng, 10)
		most = maxi(most, sheet.fold_count())
		low = minf(low, FoldStats.evaluate(sheet, refs)["efficiency"])
		var mesh: ArrayMesh = PaperMesh.plane(sheet, 1.0).mesh
		if mesh.get_surface_count() == 0 or not mesh.get_aabb().size.is_finite() or mesh.get_aabb().size.length() < 0.05:
			broken += 1
	ok = broken == 0 and low >= 0.35
	failures += 0 if ok else 1
	lines.append("%s 200 random sheets up to %d folds: %d invalid meshes, lowest efficiency %.3f" % ["PASS" if ok else "FAIL", most, broken, low])
	lines.append("RESULT: %s" % ("ALL PASS" if failures == 0 else "%d FAILED" % failures))
	return {"failures": failures, "lines": lines}


func _check(label: String, got: float, want: float) -> void:
	var ok := absf(got - want) <= TOLERANCE
	failures += 0 if ok else 1
	lines.append("%s %s: efficiency %.3f (expected %.2f)" % ["PASS" if ok else "FAIL", label, got, want])


## Folds a random sheet until it holds `folds` folds (rejected drags are simply retried).
func _random_sheet(rng: RandomNumberGenerator, folds: int) -> FoldSheet:
	var sheet := FoldSheet.new(SHAPES[rng.randi() % SHAPES.size()], rng.randi_range(3, 12))
	for i in folds * 8:
		if sheet.fold_count() >= folds:
			break
		var facet: Dictionary = sheet.facets[rng.randi() % sheet.facets.size()]
		var pts := FoldSheet.apply(facet["xf"], facet["src"])
		var from := pts[rng.randi() % pts.size()]
		var to := from.lerp(Vector2.ZERO, rng.randf_range(0.2, 1.4)) + Vector2(rng.randf_range(-0.2, 0.2), rng.randf_range(-0.2, 0.2))
		if from.distance_to(to) > 0.05:
			sheet.drag_fold(from, to, rng.randf() < 0.6)
	return sheet
