class_name Bubble
extends Screen
## A speech card: coloured name tab, text typed at 40 characters a second, a pop per word.

signal advanced

@export var chars_per_second: float = 40.0

var typing := false
var _shown := 0.0
var _total := 0
var _words := 0

@onready var card: PanelContainer = $Card
@onready var text: Label = $Card/Text
@onready var tab: PanelContainer = $Tab
@onready var who: Label = $Tab/Who
@onready var hint: Control = $Hint


func say(speaker: String, line: String, tab_color: Color) -> void:
	who.text = speaker
	var box := tab.get_theme_stylebox(&"panel").duplicate() as StyleBoxFlat
	box.bg_color = tab_color
	tab.add_theme_stylebox_override(&"panel", box)
	text.text = line
	text.visible_characters = 0
	_total = line.length()
	_shown = 0.0
	_words = 0
	typing = true
	hint.visible = false
	open()
	Audio.play("squeak", 0.08)
	Audio.duck(true)


func _process(delta: float) -> void:
	if not typing:
		if hint.visible:
			hint.modulate.a = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.006)
		return
	_shown += delta * chars_per_second
	var n := mini(int(_shown), _total)
	text.visible_characters = n
	var words := text.text.left(n).count(" ")
	if words > _words:
		_words = words
		Audio.play("pop_soft", 0.1, -6.0)
	if n >= _total:
		finish()


func finish() -> void:
	typing = false
	text.visible_characters = -1
	hint.visible = true


## A tap finishes the line first, then moves on.
func tap() -> void:
	if not is_open:
		return
	if typing:
		finish()
	else:
		advanced.emit()


func dismiss() -> void:
	typing = false
	Audio.duck(false)
	close()
