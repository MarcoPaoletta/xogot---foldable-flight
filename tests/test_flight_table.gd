extends Node
## GDD Section 8 acceptance: the real flight director, stepped at 60 Hz with no steering,
## lands every cell of the distance table within 5 percent, fan L2 never crosses and
## Long Wing with fan L3 alone does.
## Run it alone (F6) or with `xo game eval --file tests/eval_flight_table.gd.txt`.

const DIRECTOR := "res://scenes/flight/flight_director.tscn"
const TRAIL := "res://scenes/props/coin_trail.tscn"
const PLANES := {"bad": 0.45, "dart": 0.73, "glider": 0.87, "long_wing": 0.97}
const TABLE := [
	[41.0, 66.0, 78.0, 87.0],
	[63.0, 102.0, 122.0, 136.0],
	[90.0, 146.0, 174.0, 194.0],
	[113.0, 183.0, 218.0, 243.0],
]
const TOLERANCE := 0.05
const STEP := 1.0 / 60.0

var lines: Array[String] = []
var failures := 0


func _ready() -> void:
	run()
	for l in lines:
		print(l)


func run() -> Dictionary:
	lines.clear()
	failures = 0
	var saved := [Game.fan_level, Game.size_level, Game.hard_level, Game.plane, Game.plane_stats, Game.coins, Game.flights, Game.coins_collected]
	var rig := Node3D.new()
	add_child(rig)
	var director := load(DIRECTOR).instantiate() as FlightDirector
	var trail := load(TRAIL).instantiate() as CoinTrail
	var cradle := Node3D.new()
	rig.add_child(cradle)
	rig.add_child(trail)
	rig.add_child(director)
	cradle.position = Vector3(0, 0, -1.2)
	director.cradle = cradle
	director.trail = trail
	director.set_process(false)
	Game.plane = FoldSheet.new("square").serialize()

	for level in 4:
		var row := "L%d:" % level
		var i := 0
		for plane_name in PLANES:
			var got := _fly(director, level, 0, 0, PLANES[plane_name])
			var want: float = TABLE[level][i]
			var ok := absf(got - want) <= want * TOLERANCE
			failures += 0 if ok else 1
			row += "  %s %.1f/%.0f%s" % [plane_name, got, want, "" if ok else " FAIL"]
			i += 1
		lines.append(row)

	var best_l2 := _fly(director, 2, 3, 2, 1.0)
	var ok2: bool = best_l2 < Game.ECONOMY.void_width
	failures += 0 if ok2 else 1
	lines.append("%s fan L2, everything else maxed, efficiency 1.0: %.1f m (must stay under 240)" % ["PASS" if ok2 else "FAIL", best_l2])
	var long_wing := _fly(director, 3, 0, 0, 0.971)
	var ok3: bool = long_wing >= Game.ECONOMY.void_width
	failures += 0 if ok3 else 1
	lines.append("%s fan L3 with the Long Wing alone: %.1f m (must cross 240)" % ["PASS" if ok3 else "FAIL", long_wing])
	lines.append("RESULT: %s" % ("ALL PASS" if failures == 0 else "%d FAILED" % failures))

	rig.queue_free()
	Game.fan_level = saved[0]
	Game.size_level = saved[1]
	Game.hard_level = saved[2]
	Game.plane = saved[3]
	Game.plane_stats = saved[4]
	Game.coins = saved[5]
	Game.flights = saved[6]
	Game.coins_collected = saved[7]
	return {"failures": failures, "lines": lines}


func _fly(director: FlightDirector, fan: int, size: int, hard: int, efficiency: float) -> float:
	Game.fan_level = fan
	Game.size_level = size
	Game.hard_level = hard
	Game.plane_stats = {"efficiency": efficiency, "speed": 50.0, "stability": 80.0, "symmetry": 1.0, "drift": 0.0}
	director.load_plane()
	director.launch()
	for i in 60 * 120:
		if not director.flying:
			break
		director._process(STEP)
	return director.distance
