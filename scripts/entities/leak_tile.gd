extends Node2D

@export var droplet_scene: PackedScene
@export var spawn_frame := 2
@export var loop_delay := 1.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var drop_point: Marker2D = $DropPoint
@onready var puddle: Sprite2D = $Puddle

func _ready() -> void:
	puddle.hide()
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_finished)
	sprite.play()

func _on_frame_changed() -> void:
	if sprite.frame == spawn_frame and droplet_scene:
		var droplet := droplet_scene.instantiate()
		droplet.position = drop_point.position
		add_child(droplet)
		droplet.splashed.connect(_show_puddle)

func _on_finished() -> void:
	await get_tree().create_timer(loop_delay, false).timeout
	sprite.frame = 0
	sprite.play()

func _show_puddle(pos: Vector2) -> void:
	puddle.global_position = pos
	puddle.show()
