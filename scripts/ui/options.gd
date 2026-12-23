extends Control

@export var music: AudioStream

const GOLD := Color("ffc14f")

@onready var rows: VBoxContainer = $Rows
@onready var music_slider: HSlider = $Rows/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $Rows/SfxRow/SfxSlider
@onready var fullscreen_check: CheckButton = $Rows/FullscreenRow/FullscreenCheck
@onready var shake_check: CheckButton = $Rows/ShakeRow/ShakeCheck
@onready var back_button: Button = $Rows/BackButton

func _ready() -> void:
	SoundManager.play_music(music)
	music_slider.value = Settings.music
	sfx_slider.value = Settings.sfx
	fullscreen_check.button_pressed = Settings.fullscreen
	shake_check.button_pressed = Settings.screen_shake

	music_slider.value_changed.connect(func(v):
		Settings.music = v
		Settings.apply())
	sfx_slider.value_changed.connect(func(v):
		Settings.sfx = v
		Settings.apply())
	fullscreen_check.toggled.connect(func(on):
		Settings.fullscreen = on
		Settings.apply())
	shake_check.toggled.connect(func(on):
		Settings.screen_shake = on
		Settings.apply())
	back_button.pressed.connect(_back)

	for row in rows.get_children():
		if row is HBoxContainer:
			var label: Label = row.get_child(0)
			var control: Control = row.get_child(1)
			control.focus_entered.connect(func(): label.add_theme_color_override("font_color", GOLD))
			control.focus_exited.connect(func(): label.remove_theme_color_override("font_color"))

	music_slider.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()

func _back() -> void:
	set_process_unhandled_input(false)
	SceneTransition.change_scene("res://scenes/ui/main_menu.tscn")

func _exit_tree() -> void:
	Settings.save()
