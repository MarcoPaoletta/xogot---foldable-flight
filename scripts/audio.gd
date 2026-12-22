extends Node
## Music, one shots and the wind bed. Boots muted while developing; M or the speaker toggles it.

signal mute_changed(muted: bool)

const DIR := "res://assets/audio/"
const SETTINGS := "user://settings.cfg"
const MUSIC: Array[String] = ["music_island", "music_flight", "music_ending"]

var sound_on := true
var music_on := true
var vibration_on := true
var mirror_default := true
var muted := false

var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: Array[AudioStreamPlayer] = []
var _current := ""
var _active := 0
var _wind: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	for f in ResourceLoader.list_directory(DIR):
		if f.ends_with(".ogg") or f.ends_with(".wav"):
			_streams[f.get_basename()] = load(DIR + f)
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_pool.append(p)
	for i in 2:
		var m := AudioStreamPlayer.new()
		m.bus = &"Music"
		m.volume_db = -60.0
		add_child(m)
		_music.append(m)
	_wind = AudioStreamPlayer.new()
	_wind.bus = &"SFX"
	add_child(_wind)
	if _streams.has("wind"):
		_wind.stream = _looped(_streams["wind"])
	# Silent while building and recording; players of the exported game hear it from the start.
	muted = OS.is_debug_build()
	_apply()


func _looped(stream: AudioStream) -> AudioStream:
	var s := stream.duplicate() as AudioStream
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	return s


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_mute"):
		toggle_mute()


func toggle_mute() -> void:
	muted = not muted
	_apply()
	mute_changed.emit(muted)


func _apply() -> void:
	AudioServer.set_bus_mute(0, muted)
	var sfx := AudioServer.get_bus_index(&"SFX")
	var ui := AudioServer.get_bus_index(&"UI")
	var mus := AudioServer.get_bus_index(&"Music")
	if sfx >= 0:
		AudioServer.set_bus_mute(sfx, not sound_on)
	if ui >= 0:
		AudioServer.set_bus_mute(ui, not sound_on)
	if mus >= 0:
		AudioServer.set_bus_mute(mus, not music_on)


func set_option(key: String, value: bool) -> void:
	set(key, value)
	_apply()
	save_settings()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) != OK:
		return
	for k in ["sound_on", "music_on", "vibration_on", "mirror_default"]:
		set(k, cfg.get_value("settings", k, get(k)))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	for k in ["sound_on", "music_on", "vibration_on", "mirror_default"]:
		cfg.set_value("settings", k, get(k))
	cfg.save(SETTINGS)


func buzz(ms: int) -> void:
	if vibration_on and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
	elif vibration_on and OS.has_feature("web"):
		JavaScriptBridge.eval("if (navigator.vibrate) navigator.vibrate(%d);" % ms)


func play(sound: String, variation: float = 0.06, volume_db: float = 0.0) -> void:
	play_pitched(sound, 1.0 + randf_range(-variation, variation), volume_db)


func play_pitched(sound: String, pitch: float, volume_db: float = 0.0) -> void:
	if not _streams.has(sound):
		return
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = _streams[sound]
	p.pitch_scale = pitch
	p.volume_db = volume_db
	p.play()


## Cross fades to a music track.
func music(track: String, fade: float = 1.2) -> void:
	if track == _current or not _streams.has(track):
		return
	_current = track
	var old := _music[_active]
	_active = 1 - _active
	var new := _music[_active]
	new.stream = _looped(_streams[track])
	new.volume_db = -40.0
	new.play()
	var t := create_tween().set_parallel()
	t.tween_property(new, "volume_db", -7.0, fade)
	t.tween_property(old, "volume_db", -50.0, fade)
	t.chain().tween_callback(old.stop)


func duck(on: bool) -> void:
	var bus := AudioServer.get_bus_index(&"Music")
	if bus >= 0:
		var t := create_tween()
		t.tween_method(func(v: float) -> void: AudioServer.set_bus_volume_db(bus, v), AudioServer.get_bus_volume_db(bus), -4.0 if on else 0.0, 0.25)


## 0 silences the wind; 1 is full speed.
func wind(level: float) -> void:
	if not _wind.stream:
		return
	if level <= 0.01:
		_wind.stop()
		return
	if not _wind.playing:
		_wind.play()
	_wind.volume_db = linear_to_db(clampf(level, 0.05, 1.0)) - 4.0
	_wind.pitch_scale = 0.85 + level * 0.35
