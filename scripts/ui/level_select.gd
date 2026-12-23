extends Control

@export var music: AudioStream

const LEVELS := [
	{"name": "Tutorial", "path": "res://scenes/levels/level_00.tscn"},
	{"name": "Level 1", "path": "res://scenes/levels/level_01.tscn"},
	{"name": "Level 2", "path": "res://scenes/levels/level_02.tscn"},
	{"name": "Level 3", "path": "res://scenes/levels/level_03.tscn"},
	{"name": "Level 4", "path": "res://scenes/levels/level_04.tscn"},
	{"name": "Level 5", "path": "res://scenes/levels/level_05.tscn"},
]

const CARD_SIZE := Vector2(192, 108)
const SPACING := 180.0
const SIDE_SCALE := 0.75
const SLIDE_SPEED := 10.0

const GOLD := Color("ffc14f")
const DIM_BORDER := Color("2a3a66")
const CARD_BG := Color(0.06, 0.09, 0.18, 0.9)
const TEXT := Color("b8bcc8")
const LOCKED_TEXT := Color("5a6070")

@onready var cards_root: Control = $Cards
@onready var back_button: Button = $BackButton

var cards: Array[Panel] = []
var selected := 0
var scroll := 0.0

func _ready() -> void:
	SoundManager.play_music(music)
	back_button.focus_mode = Control.FOCUS_NONE
	back_button.pressed.connect(_on_back)
	for i in LEVELS.size():
		_make_card(i)
	_layout()

func _make_card(i: int) -> void:
	var data: Dictionary = LEVELS[i]
	var playable := ResourceLoader.exists(data["path"])

	var card := Panel.new()
	card.size = CARD_SIZE
	card.pivot_offset = CARD_SIZE * 0.5
	card.gui_input.connect(_on_card_input.bind(i))

	var style := StyleBoxFlat.new()
	style.bg_color = CARD_BG
	style.set_border_width_all(3)
	card.add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 2)
	card.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var color := TEXT if playable else LOCKED_TEXT
	vbox.add_child(_make_label(str(i), 48, color))
	vbox.add_child(_make_label(data["name"] if playable else "Locked", 16, color))

	cards_root.add_child(card)
	cards.append(card)

func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _process(delta: float) -> void:
	scroll = lerpf(scroll, float(selected), 1.0 - exp(-SLIDE_SPEED * delta))
	if absf(scroll - selected) < 0.001:
		scroll = float(selected)
	_layout()

func _layout() -> void:
	var center := size * 0.5
	for i in cards.size():
		var offset := float(i) - scroll
		var t := clampf(1.0 - absf(offset), 0.0, 1.0)
		var s := lerpf(SIDE_SCALE, 1.0, t)
		cards[i].scale = Vector2(s, s)
		cards[i].modulate.a = clampf(1.0 - absf(offset) * 0.55, 0.0, 1.0)
		cards[i].position = Vector2(center.x + offset * SPACING, center.y) - CARD_SIZE * 0.5
		cards[i].get_theme_stylebox("panel").border_color = DIM_BORDER.lerp(GOLD, t)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_right", true) or event.is_action_pressed("ui_right", true):
		_move(1)
	elif event.is_action_pressed("move_left", true) or event.is_action_pressed("ui_left", true):
		_move(-1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
		_play()
	elif event.is_action_pressed("ui_cancel"):
		_on_back()

func _on_card_input(event: InputEvent, i: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if i == selected:
			_play()
		else:
			SoundManager.play_click(true)
			selected = i

func _move(step: int) -> void:
	var next := clampi(selected + step, 0, LEVELS.size() - 1)
	if next != selected:
		SoundManager.play_click(true)
	selected = next

func _play() -> void:
	var path: String = LEVELS[selected]["path"]
	if ResourceLoader.exists(path):
		SoundManager.play_click()
		SceneTransition.change_scene(path)

func _on_back() -> void:
	SceneTransition.change_scene("res://scenes/ui/main_menu.tscn")
