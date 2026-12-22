extends Node
## GDD Section 9.3: a scripted first time player. It folds the best blueprint it owns,
## collects 60 percent of the trail coins on the way, and buys the cheapest pad that raises
## expected distance. The target is a crossing after 22 to 30 flights in 15 to 25 minutes.
## Run it alone (F6) or with `xo game eval --file tests/eval_sim_route.gd.txt`.

const TRAIL := "res://scenes/props/coin_trail.tscn"
const LAUNCH_Z := -1.2
const FREESTYLE_EFFICIENCY := 0.55
const COLLECTED := 0.6
## Seconds a first time player spends outside the flight itself.
const INTRO := 45.0
const FIRST_FOLD := 35.0
const BLUEPRINT_FOLD := 35.0
const RESULT_AND_RELOAD := 9.0
const WALK_TO_PAD := 7.0
const WALK_BACK_TO_PLANE := 6.0

var lines: Array[String] = []
var failures := 0


func _ready() -> void:
	run()
	for l in lines:
		print(l)


func run() -> Dictionary:
	lines.clear()
	failures = 0
	var saved := [Game.fan_level, Game.size_level, Game.hard_level, Game.blueprints_owned.duplicate(), Game.coins, Game.coins_collected]
	Game.fan_level = 0
	Game.size_level = 0
	Game.hard_level = 0
	Game.blueprints_owned = [false, false, false]
	var economy: EconomyData = Game.ECONOMY
	var trail := load(TRAIL).instantiate() as Node3D
	var coins: Array[float] = []
	for c in trail.get_node("Coins").get_children():
		coins.append(LAUNCH_Z - (c as Node3D).position.z)
	trail.free()
	coins.sort()

	var wallet := 0
	var clock := INTRO + FIRST_FOLD
	var flights := 0
	var crossed := false
	var first_buy := -1.0
	var earned := 0
	var spent := 0
	while flights < 60 and not crossed:
		flights += 1
		var reach: float = _expected(_best_efficiency())
		var flown := minf(reach, economy.void_width)
		clock += _flight_seconds(flown, reach)
		var haul := 0.0
		for x in coins:
			if x <= flown:
				haul += CoinTrail.value_at(x) * COLLECTED
		var got := roundi(haul) + int(flown / 10.0)
		wallet += got
		earned += got
		crossed = reach >= economy.void_width
		var bought: Array[String] = []
		while not crossed:
			var pick := _cheapest_useful()
			if pick.is_empty() or pick["price"] > wallet:
				break
			wallet -= pick["price"]
			spent += pick["price"]
			Game.grant(pick["kind"], pick["level"])
			bought.append("%s %d (%d)" % [pick["kind"], pick["level"], pick["price"]])
			clock += WALK_TO_PAD
			if first_buy < 0.0:
				first_buy = clock
			if str(pick["kind"]).begins_with("bp"):
				clock += BLUEPRINT_FOLD
		clock += RESULT_AND_RELOAD + (WALK_BACK_TO_PLANE if not bought.is_empty() else 0.0)
		lines.append("flight %2d: %5.1f m, +%3d coins, wallet %3d, %s%s" % [flights, flown, got, wallet, _clock(clock), "" if bought.is_empty() else ", bought " + ", ".join(bought)])

	var minutes := clock / 60.0
	_check("flights to cross: %d (22 to 30)" % flights, crossed and flights >= 22 and flights <= 30)
	_check("play time: %.1f minutes (15 to 25)" % minutes, minutes >= 15.0 and minutes <= 25.0)
	_check("first purchase at %s (about 2 minutes or sooner)" % _clock(first_buy), first_buy >= 0.0 and first_buy <= 150.0)
	lines.append("earned %d, spent %d of %d" % [earned, spent, _total_price()])
	lines.append("RESULT: %s" % ("ALL PASS" if failures == 0 else "%d FAILED" % failures))

	Game.fan_level = saved[0]
	Game.size_level = saved[1]
	Game.hard_level = saved[2]
	Game.blueprints_owned = saved[3]
	Game.coins = saved[4]
	Game.coins_collected = saved[5]
	return {"failures": failures, "lines": lines, "flights": flights, "minutes": minutes}


func _check(label: String, ok: bool) -> void:
	failures += 0 if ok else 1
	lines.append("%s %s" % ["PASS" if ok else "FAIL", label])


func _clock(seconds: float) -> String:
	var whole := int(seconds)
	return "%d:%02d" % [floori(whole / 60.0), whole % 60]


func _best_efficiency() -> float:
	var best := FREESTYLE_EFFICIENCY
	for i in Game.blueprints.size():
		if Game.blueprints_owned[i]:
			best = maxf(best, _design_efficiency(i))
	return best


func _design_efficiency(i: int) -> float:
	var r: Dictionary = Game.refs[i]
	return FoldStats.pack(r["glide"], r["stability"], r["speed"], 1.0, 0.0)["efficiency"]


func _expected(efficiency: float) -> float:
	return Game.ECONOMY.fan_range[Game.fan_level] * efficiency * (1.0 + Game.bonus())


## Seconds in the air for `flown` metres of a flight whose range is `reach`.
func _flight_seconds(flown: float, reach: float) -> float:
	var t := 0.0
	var x := 0.0
	while x < flown and t < 90.0:
		x += FlightMath.speed_at(t, reach, 55.0) * 0.05
		t += 0.05
	return t


## The cheapest pad on offer that makes the plane fly farther.
func _cheapest_useful() -> Dictionary:
	var best := {}
	var rows := {"fan": Game.ECONOMY.fan_prices.size(), "size": Game.ECONOMY.size_prices.size(), "hard": Game.ECONOMY.hard_prices.size(), "bp0": 1, "bp1": 1, "bp2": 1}
	for kind in rows:
		var level: int = Game.level_of(kind) + 1
		if level > rows[kind]:
			continue
		var price: int = Game.price_of(kind, level)
		var gain := false
		if str(kind).begins_with("bp"):
			# the specialists stand in a row and unlock in order
			var i := int(str(kind).trim_prefix("bp"))
			if i > 0 and not Game.blueprints_owned[i - 1]:
				continue
			gain = _design_efficiency(i) > _best_efficiency() + 0.001
		else:
			gain = true
		if gain and (best.is_empty() or price < best["price"]):
			best = {"kind": kind, "level": level, "price": price}
	return best


func _total_price() -> int:
	var total := 0
	for list in [Game.ECONOMY.fan_prices, Game.ECONOMY.size_prices, Game.ECONOMY.hard_prices, Game.ECONOMY.specialist_prices]:
		for p in list:
			total += p
	return total
