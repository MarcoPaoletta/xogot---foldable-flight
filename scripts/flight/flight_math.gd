class_name FlightMath
extends RefCounted
## The forgiving glider: altitude is a function of distance flown, so a plane lands exactly
## where the gate formula says it will.

const START_Y := 1.7
const CLOUD_Y := -40.0
const CLIMB_X := 26.0
const PEAK := 9.0
const LAND_Y := 0.35


## Altitude at x metres for a plane whose range is `reach`. void_width or more lands on the meadow.
static func altitude(x: float, reach: float, void_width: float = 240.0) -> float:
	var peak := START_Y + PEAK * clampf(reach / 110.0, 0.55, 1.15)
	var rise_end := minf(CLIMB_X, reach * 0.4)
	if x <= rise_end:
		return lerpf(START_Y, peak, sin(x / rise_end * PI * 0.5))
	if reach >= void_width:
		var u := clampf((x - rise_end) / (void_width - rise_end), 0.0, 1.0)
		return lerpf(peak, LAND_Y, u * u * (3.0 - 2.0 * u))
	var t := maxf((x - rise_end) / (reach - rise_end), 0.0)
	return peak - (peak - CLOUD_Y) * pow(t, 2.6)


## Forward speed in metres per second: a fan blast that settles into a cruise.
static func speed_at(t: float, reach: float, speed_stat: float) -> float:
	var cruise := lerpf(6.6, 9.2, clampf((speed_stat - 20.0) / 80.0, 0.0, 1.0))
	var blast := lerpf(13.0, 19.0, clampf(reach / 250.0, 0.0, 1.0))
	return cruise + (blast - cruise) * exp(-t * 0.9)
