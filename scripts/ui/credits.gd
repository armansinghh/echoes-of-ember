extends Control

const SPEED := 30.0
const ORDER := ["person", "music", "font", "engine", "thanks"]
const HEADINGS := {"music": "Music", "font": "Font", "engine": "Engine", "thanks": "Special thanks"}
const GOLD := Color("ffc14f")
const WHITE := Color("e8eaf0")
const MUTED := Color("6b7288")

@onready var lines: VBoxContainer = $Lines

func _ready() -> void:
	set_process(false)
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/attributions.json"))
	if data == null:
		push_error("attributions.json is missing or invalid")
	else:
		_build(data["assets"])
	_gap(30.0)
	_add("Thank you for playing", 32, GOLD)
	await get_tree().process_frame
	lines.position = Vector2((size.x - lines.size.x) / 2.0, size.y)
	set_process(true)

func _build(assets: Array) -> void:
	_add("Echoes of Ember", 32, GOLD)
	for category in ORDER:
		var group := assets.filter(func(a): return a.show_in_credits and a.category == category)
		if group.is_empty():
			continue
		if HEADINGS.has(category):
			_gap(30.0)
			_add(HEADINGS[category], 14, GOLD)
		for i in group.size():
			var a: Dictionary = group[i]
			if category == "person":
				_gap(30.0)
				_add(a.role, 14, GOLD)
			elif i > 0:
				_gap(14.0)
			_add(_name(a, category), 20, WHITE)
			var sub: String = a.get("credits_text", "")
			if sub.is_empty():
				sub = a.get("license", "")
			_add(sub, 12, MUTED)

func _name(a: Dictionary, category: String) -> String:
	if category == "person" or category == "thanks":
		return a.author
	if category == "engine":
		return a.title
	var who: String = a.get("designer", "")
	if who.is_empty():
		who = a.author
	return "%s by %s" % [a.title, who]

func _add(text: String, font_size: int, color: Color) -> void:
	if text.is_empty():
		return
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	lines.add_child(label)

func _gap(height: float) -> void:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	lines.add_child(gap)

func _process(delta: float) -> void:
	lines.position.y -= SPEED * delta
	if lines.position.y + lines.size.y < 0.0:
		_exit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_exit()

func _exit() -> void:
	set_process(false)
	set_process_unhandled_input(false)
	SceneTransition.change_scene("res://scenes/ui/main_menu.tscn")
