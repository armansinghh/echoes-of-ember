extends Node2D

@export var level_height := 360
@export var headroom := 300

@onready var win_label: Label = $UI/WinLabel
@onready var camera: Camera2D = $Player/Camera2D
@onready var tile_map: TileMapLayer = $TileMapBottom

func _ready() -> void:
	var rect: Rect2i = tile_map.get_used_rect()
	var cell: Vector2i = tile_map.tile_set.tile_size
	SoundManager.play_music(preload("res://assets/sounds/music/012_Sirens_in_Darkness.mp3"))
	camera.limit_left = 0
	camera.limit_top = -headroom
	camera.limit_right = (rect.end.x * cell.x) + int(tile_map.position.x)
	camera.limit_bottom = level_height

	$Lantern.reached.connect(_on_lantern_reached)

func _on_lantern_reached() -> void:
	get_tree().call_group("moths", "return_home")
	win_label.show()
	$Player.set_physics_process(false)
	await get_tree().create_timer(3.0).timeout
	SceneTransition.change_scene("res://scenes/ui/level_select.tscn")
