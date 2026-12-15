extends Control

@onready var play_button: Button = $Buttons/PlayButton
@onready var options_button: Button = $Buttons/OptionsButton
@onready var credits_button: Button = $Buttons/CreditsButton
@onready var quit_button: Button = $Buttons/QuitButton

func _ready() -> void:
	play_button.pressed.connect(_on_play)
	options_button.pressed.connect(_on_options)
	credits_button.pressed.connect(_on_credits)
	quit_button.pressed.connect(get_tree().quit)
	play_button.grab_focus()

func _on_play() -> void:
	SceneTransition.change_scene("res://scenes/ui/level_select.tscn")

func _on_options() -> void:
	pass # placeholder

func _on_credits() -> void:
	SceneTransition.change_scene("res://scenes/ui/credits.tscn")
