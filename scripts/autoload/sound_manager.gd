extends Node

var music_players: Array[AudioStreamPlayer] = []
var active_idx := 0
var current_track: AudioStream
var fade_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = &"Music" if AudioServer.get_bus_index(&"Music") != -1 else &"Master"
		add_child(p)
		music_players.append(p)

func play_music(stream: AudioStream, fade := 1.0) -> void:
	if stream == current_track and music_players[active_idx].playing:
		return
	current_track = stream
	var old_player := music_players[active_idx]
	active_idx = 1 - active_idx
	var new_player := music_players[active_idx]

	if fade_tween:
		fade_tween.kill()
	fade_tween = create_tween().set_parallel(true)

	if old_player.playing:
		fade_tween.tween_property(old_player, "volume_db", -40.0, fade)
		fade_tween.tween_callback(old_player.stop).set_delay(fade)

	if stream:
		new_player.stream = stream
		new_player.volume_db = -40.0 if fade > 0.0 else 0.0
		new_player.play()
		fade_tween.tween_property(new_player, "volume_db", 0.0, fade)

func stop_music(fade := 1.0) -> void:
	play_music(null, fade)

func play_sfx(stream: AudioStream, pitch_jitter := 0.05, volume_db := 0.0) -> void:
	if not stream:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") != -1 else &"Master"
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()
