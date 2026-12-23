extends Control

@export var music: AudioStream

const SPEED := 30.0
const ORDER := ["person", "music", "sfx" , "font", "engine", "thanks"]
const HEADINGS := {"music": "Music", "sfx":"SFX" , "font": "Font", "engine": "Engine", "thanks": "Special thanks"}
const GOLD := Color("ffc14f")
const WHITE := Color("e8eaf0")
const MUTED := Color("6b7288", 0.7)

@onready var lines: VBoxContainer = $Lines
@onready var skip_hint: Label = $SkipHint

func _ready() -> void:
	SoundManager.play_music(music)
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/attributions.json"))
	if data:
		_build(data["assets"])
	_gap(20.0)
	var thanks := _add("Thank you for playing", 24, GOLD)

	create_tween().tween_property(skip_hint, "modulate:a", 0.0, 1.0).set_delay(2.5)

	await get_tree().process_frame
	lines.position = Vector2((size.x - lines.size.x) * 0.5, size.y)

	var end_y := (size.y - thanks.size.y) * 0.5 - thanks.position.y
	var brake_y := end_y + 45.0

	var t := create_tween()
	t.tween_property(lines, "position:y", brake_y, (size.y - brake_y) / SPEED)
	t.tween_callback(_fade_others.bind(thanks))
	t.tween_property(lines, "position:y", end_y, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_interval(2.0)
	t.tween_callback(_exit)

func _build(assets: Array) -> void:
	_add("Echoes of Ember", 24, GOLD)
	for cat in ORDER:
		var group := assets.filter(func(a): return a.show_in_credits and a.category == cat)
		if group.is_empty():
			continue
		if HEADINGS.has(cat):
			_gap(20.0)
			_add(HEADINGS[cat], 11, GOLD)
		for i in group.size():
			var a: Dictionary = group[i]
			if cat == "person":
				_gap(20.0)
				_add(a.role, 11, GOLD)
			elif i > 0:
				_gap(8.0)
			_add(_name(a, cat), 15, WHITE)
			var sub: String = a.get("credits_text", "")
			_add(sub if sub else a.get("license", ""), 10, MUTED)

func _name(a: Dictionary, cat: String) -> String:
	if cat in ["person", "thanks"]:
		return a.author
	if cat == "engine":
		return a.title
	var who: String = a.get("designer", "")
	return "%s by %s" % [a.title, who if who else a.author]

func _fade_others(keep: Label) -> void:
	var t := create_tween().set_parallel(true)
	for child in lines.get_children():
		if child != keep:
			t.tween_property(child, "modulate:a", 0.0, 1.5)

func _add(text: String, font_size: int, color: Color) -> Label:
	if text.is_empty():
		return null
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	lines.add_child(label)
	return label

func _gap(height: float) -> void:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	lines.add_child(gap)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_exit()

func _exit() -> void:
	set_process_unhandled_input(false)
	SceneTransition.change_scene("res://scenes/ui/main_menu.tscn")
