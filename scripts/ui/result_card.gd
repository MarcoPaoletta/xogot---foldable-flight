class_name ResultCard
extends Screen
## The splash tally: distance, best, coins per band, and two ways on.

signal fly_again
signal go_back

@onready var card: Control = $Card
@onready var title: Label = $Card/Body/Title
@onready var distance_label: Label = $Card/Body/Distance
@onready var best_label: Label = $Card/Body/Best
@onready var copper: Label = $Card/Body/Bands/Copper/Count
@onready var silver: Label = $Card/Body/Bands/Silver/Count
@onready var gold: Label = $Card/Body/Bands/Gold/Count
@onready var bonus_label: Label = $Card/Body/Bonus
@onready var total_label: Label = $Card/Body/Total/Value
@onready var ribbon: Control = $Card/Ribbon
@onready var confetti: CPUParticles2D = $Confetti


func _ready() -> void:
	($Card/Body/Buttons/Again as JuiceButton).pressed.connect(func() -> void: fly_again.emit())
	($Card/Body/Buttons/Back as JuiceButton).pressed.connect(func() -> void: go_back.emit())


func show_result(distance: float, best: float, new_best: bool, coins: int, tally: Array, bonus: int) -> void:
	open()
	title.text = "Soft splash!"
	best_label.text = "Best %d m" % roundi(best)
	copper.text = "x%d" % tally[0]
	silver.text = "x%d" % tally[1]
	gold.text = "x%d" % tally[2]
	bonus_label.text = "Distance bonus +%d" % bonus
	ribbon.visible = false
	distance_label.text = "0 m"
	total_label.text = "0"
	var t := create_tween()
	t.tween_method(func(v: float) -> void: distance_label.text = "%d m" % roundi(v), 0.0, distance, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_method(func(v: float) -> void:
		if str(roundi(v)) != total_label.text:
			total_label.text = str(roundi(v))
			Audio.play_pitched("coin", 1.0 + v / maxf(1.0, coins + bonus) * 0.6, -6.0)
	, 0.0, float(coins + bonus), 0.6)
	if new_best:
		t.tween_callback(func() -> void:
			ribbon.visible = true
			ribbon.pivot_offset = ribbon.size * 0.5
			ribbon.scale = Vector2.ONE * 0.2
			create_tween().tween_property(ribbon, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			confetti.restart()
			Audio.play("cheer", 0.02))
