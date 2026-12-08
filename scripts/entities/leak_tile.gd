extends Node2D

@export var droplet_scene: PackedScene
@export var spawn_frame := 2
@export var loop_delay := 1.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var drop_point: Marker2D = $DropPoint

func _ready() -> void:
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_finished)
	sprite.play()

func _on_frame_changed() -> void:
	if sprite.frame == spawn_frame:
		_spawn()

func _spawn() -> void:
	if droplet_scene == null:
		return
	var drop := droplet_scene.instantiate()
	drop.global_position = drop_point.global_position
	get_parent().add_child(drop)

func _on_finished() -> void:
	await get_tree().create_timer(loop_delay, false).timeout
	sprite.frame = 0
	sprite.play()
