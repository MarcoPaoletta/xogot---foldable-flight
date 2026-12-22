extends Node
## Run state: wallet, owned upgrades, the current plane. Nothing here is saved to disk.

signal coins_changed(total: int)
signal upgrade_bought(kind: String, level: int)
signal plane_changed

## A variable, not a const, so prices are read from the resource when used.
var ECONOMY := preload("res://data/economy.tres")
const BLUEPRINTS: Array[String] = ["res://data/blueprints/dart.tres", "res://data/blueprints/glider.tres", "res://data/blueprints/long_wing.tres"]

var coins: int = 0
var fan_level: int = 0
var size_level: int = 0
var hard_level: int = 0
var blueprints_owned: Array[bool] = [false, false, false]
var best_distance: float = 0.0
var flights: int = 0
var coins_collected: int = 0
var run_seconds: float = 0.0
var plane: Dictionary = {}
var plane_stats: Dictionary = {}
var best_plane: Dictionary = {}
var blueprints: Array[BlueprintData] = []
var refs: Array = []
var clock_running: bool = false


func _ready() -> void:
	for path in BLUEPRINTS:
		var bp := load(path) as BlueprintData
		blueprints.append(bp)
		refs.append(bp.design_reference())


func _process(delta: float) -> void:
	if clock_running:
		run_seconds += delta / maxf(Engine.time_scale, 0.01)


func reset() -> void:
	coins = 0
	fan_level = 0
	size_level = 0
	hard_level = 0
	blueprints_owned = [false, false, false]
	best_distance = 0.0
	flights = 0
	coins_collected = 0
	run_seconds = 0.0
	plane = {}
	plane_stats = {}
	best_plane = {}
	coins_changed.emit(coins)
	plane_changed.emit()


func add_coins(amount: int) -> void:
	coins += amount
	if amount > 0:
		coins_collected += amount
	coins_changed.emit(coins)


func spend(amount: int) -> bool:
	if coins < amount:
		return false
	coins -= amount
	coins_changed.emit(coins)
	return true


func level_of(kind: String) -> int:
	match kind:
		"fan":
			return fan_level
		"size":
			return size_level
		"hard":
			return hard_level
	return 1 if blueprints_owned[_bp_index(kind)] else 0


func _bp_index(kind: String) -> int:
	return int(kind.trim_prefix("bp"))


## Price of level number `level` (1 based) of a row.
func price_of(kind: String, level: int) -> int:
	match kind:
		"fan":
			return ECONOMY.fan_prices[level - 1]
		"size":
			return ECONOMY.size_prices[level - 1]
		"hard":
			return ECONOMY.hard_prices[level - 1]
	return ECONOMY.specialist_prices[_bp_index(kind)]


## Applies a purchase that has already been paid for.
func grant(kind: String, level: int) -> void:
	match kind:
		"fan":
			fan_level = level
		"size":
			size_level = level
		"hard":
			hard_level = level
		_:
			blueprints_owned[_bp_index(kind)] = true
	upgrade_bought.emit(kind, level)
	if not plane.is_empty():
		set_plane(plane)


func bonus() -> float:
	return ECONOMY.size_bonus[size_level] + ECONOMY.hard_bonus[hard_level]


## Stats of a folded sheet including the hardness of the paper.
func evaluate(sheet: FoldSheet) -> Dictionary:
	var s := FoldStats.evaluate(sheet, refs)
	if hard_level > 0:
		var add: float = ECONOMY.hard_stability[hard_level]
		var eff: float = s["efficiency"]
		s["stability"] = minf(100.0, s["stability"] + add)
		s["efficiency"] = eff
	return s


func set_plane(data: Dictionary) -> void:
	plane = data.duplicate(true)
	var sheet := FoldSheet.deserialize(plane)
	plane_stats = evaluate(sheet)
	if best_plane.is_empty() or plane_stats["efficiency"] > best_plane["efficiency"] + 0.001:
		best_plane = {"efficiency": plane_stats["efficiency"], "name": design_name(sheet), "shape": sheet.shape, "sides": sheet.sides, "data": plane.duplicate(true)}
	plane_changed.emit()


## The blueprint a sheet reproduces, or an empty string for an invention.
func design_name(sheet: FoldSheet) -> String:
	var cells := FoldStats.raster(sheet)
	for i in refs.size():
		if FoldStats.match_raster(cells, refs[i]["raster"]) > 0.95:
			return blueprints[i].title
	return ""


func distance_for(efficiency: float) -> float:
	return ECONOMY.fan_range[fan_level] * efficiency * (1.0 + bonus())
