extends Node

const CLICK := preload("res://assets/sounds/sfx/click.wav")

var music_players: Array[AudioStreamPlayer] = []
var active_idx := 0
var current_track: AudioStream
var fade_tween: Tween
var initial_focus := true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = &"Music" if AudioServer.get_bus_index(&"Music") != -1 else &"Master"
		add_child(p)
		music_players.append(p)

	get_tree().node_added.connect(_on_node_added)
	_register_existing()


func _register_existing() -> void:
	for node in get_tree().root.find_children("*", "BaseButton", true, false):
		_connect_ui_sounds(node)
		
	for node in get_tree().root.find_children("*", "Range", true, false):
			_connect_ui_sounds(node)

func _on_node_added(node: Node) -> void:
	if node is BaseButton or node is Range:
		_connect_ui_sounds.call_deferred(node)

func _connect_ui_sounds(node: Node) -> void:
	if not is_instance_valid(node):
		return

	if node is BaseButton:
		if not node.pressed.is_connected(_click):
			node.pressed.connect(_click)

	if node is BaseButton or node is Range:
		if not node.focus_entered.is_connected(_on_focus_entered):
			node.focus_entered.connect(_on_focus_entered)

func _on_focus_entered() -> void:
	if initial_focus:
		return
	play_sfx(CLICK, 0.03, -16.0)

func _click() -> void:
	play_sfx(CLICK, 0.03, -8.0)
	
func play_click(quiet := false) -> void:
	play_sfx(CLICK, 0.03, -12.0 if quiet else -8.0)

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
		fade_tween.tween_property(old_player, "volume_db", -80.0, fade)
		fade_tween.tween_callback(old_player.stop).set_delay(fade)

	if stream:
		new_player.stream = stream
		new_player.volume_db = -80.0 if fade > 0.0 else 0.0
		new_player.play()
		fade_tween.tween_property(new_player, "volume_db", 0.0, fade)
	else:
		new_player.stop()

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
